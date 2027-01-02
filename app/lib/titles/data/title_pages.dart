import 'dart:async';
import 'dart:convert';
import 'dart:isolate';

import 'package:logging/logging.dart';
import 'package:screen_one/subscriptions/data/subscription_client.dart';
import 'package:screen_one_core/screen_one_core.dart';

final _log = Logger('TitlePages');

/// What the pages of the movies and the series show, from the metadata
/// source and from the provider, through the cache of the device: a page
/// opens at once the second time, and without the network.
///
/// What is kept is used again until it is older than its age limit. When the
/// network fails, what was kept is used whatever its age. The trends kept
/// are shown at once whatever their age, and renewed meanwhile for the next
/// time: the first row of a screen never waits for the network.
final class TitlePages {
  /// Reads the metadata source and the provider through the cache.
  new({required this._metadata, required this._cache, required this._clock});

  final MetadataService _metadata;
  final MetadataCache _cache;
  final Clock _clock;

  /// The keys of the texts being renewed, and when they are done.
  final _renewing = <String, Future<void>>{};

  /// The episodes of the series pages kept that were read for the rows, by
  /// key, the last read last: at most [rememberedSeries].
  final _episodes = <String, List<(int, int)>>{};

  /// The titles whose details were just kept.
  final _detailsKept = StreamController<(CatalogKind, int)>.broadcast();

  /// How many pages of the provider were written: episodes read from a page
  /// that was renewed meanwhile are not remembered.
  var _written = 0;

  /// How many series [keptEpisodes] remembers: as many as the row
  /// « Reprendre la lecture » looks through.
  static const rememberedSeries = 40;

  /// How long the details of a title are used again: its cast and its
  /// pictures change little.
  static const detailsAge = Duration(days: 7);

  /// How long the trends are used before they are renewed: they change
  /// every day.
  static const trendsAge = Duration(hours: 12);

  /// How long the provider's page of a movie is used again.
  static const movieAge = Duration(days: 30);

  /// How long the provider's page of a series is used again: episodes are
  /// added to it as they air.
  static const seriesAge = Duration(hours: 12);

  /// Whether the metadata source can be asked: without its key, the pages
  /// show what the provider gives.
  bool get hasMetadata => _metadata.isAvailable;

  /// The titles whose details were just kept, as they are: the cards of the
  /// rows then show their logo.
  Stream<(CatalogKind, int)> get detailsKept => _detailsKept.stream;

  /// The details of the title [id] of [kind], in [language]. Null when the
  /// metadata source cannot give them and none were kept.
  Future<TitleDetails?> details(
    CatalogKind kind,
    int id,
    MetadataLanguage language,
  ) => _metadataText(
    _detailsKey(kind, id, language),
    detailsAge,
    () async => jsonEncode(
      (await _metadata.details(kind, id, language: language)).toJson(),
    ),
    (text) => TitleDetails.fromJson(_object(text)),
    onKept: () {
      if (!_detailsKept.isClosed) _detailsKept.add((kind, id));
    },
  );

  /// The details of the title [id] of [kind], in [language], if they were
  /// kept, whatever their age: without asking the network, for the cards
  /// of the rows.
  Future<TitleDetails?> keptDetails(
    CatalogKind kind,
    int id,
    MetadataLanguage language,
  ) async {
    final kept = await _cache.read(_detailsKey(kind, id, language));
    return kept == null ? null : TitleDetails.fromJson(_object(kept.text));
  }

  /// The episodes of the season [number] of the series [seriesId], in
  /// [language]. Null when the metadata source cannot give them and none
  /// were kept.
  Future<SeasonDetails?> season(
    int seriesId,
    int number,
    MetadataLanguage language,
  ) => _metadataText(
    'tmdb|season|$seriesId|$number|${_tag(language)}',
    detailsAge,
    () async => jsonEncode(
      (await _metadata.season(seriesId, number, language: language)).toJson(),
    ),
    (text) => SeasonDetails.fromJson(_object(text)),
  );

  /// The trends of the week of [kind], in [language], most popular first.
  /// Empty when the metadata source cannot give them and none were kept.
  ///
  /// They are kept as summaries too, so the rows show their pictures.
  Future<List<TitleSummary>> trending(
    CatalogKind kind,
    MetadataLanguage language,
  ) async {
    final trends = await _metadataText(
      'tmdb|trending|${kind.name}|${_tag(language)}',
      trendsAge,
      () async {
        final titles = [
          for (var page = 1; page <= trendPages; page++)
            ...await _metadata.trending(kind, language: language, page: page),
        ];
        await _cache.saveSummaries(titles, language, at: _clock.now());
        return jsonEncode([for (final title in titles) title.toJson()]);
      },
      (text) => [
        for (final title in jsonDecode(text) as List<Object?>)
          TitleSummary.fromJson(title! as Map<String, Object?>),
      ],
      renewLater: true,
    );
    return trends ?? const [];
  }

  /// How many pages of trends are asked: 20 titles each. Many are not in
  /// the catalog; 3 pages leave enough for a row.
  static const trendPages = 3;

  /// The provider's page of the movie [streamId] of [source], asked of
  /// [client]. Throws a [SourceFailure] when the provider cannot give it
  /// and none was kept.
  Future<MovieInfo> movie(
    SubscriptionClient client,
    SourceId source,
    int streamId,
  ) async {
    final info = await _providerText(
      'provider|${source.value}|movie|$streamId',
      client.pagesOnDevice ? null : movieAge,
      () async => jsonEncode((await client.movieInfo(streamId)).toJson()),
    );
    return MovieInfo.fromJson(_object(info));
  }

  /// The provider's page of the series [seriesId] of [source], asked of
  /// [client]. Throws a [SourceFailure] when the provider cannot give it
  /// and none was kept.
  Future<SeriesInfo> series(
    SubscriptionClient client,
    SourceId source,
    int seriesId,
  ) async {
    final info = await _providerText(
      _seriesKey(source, seriesId),
      client.pagesOnDevice ? null : seriesAge,
      () async => jsonEncode((await client.seriesInfo(seriesId)).toJson()),
    );
    // A long series runs to hundreds of kilobytes: read on another isolate.
    return info.length < _readHereBelow
        ? _series(info)
        : await Isolate.run(_seriesJob(info));
  }

  /// The episodes of the series [seriesId] of [source], by season and
  /// number, as its page lists them, if it was kept, whatever its age:
  /// without asking the network, for the row « Reprendre la lecture ». The
  /// row is read each time the home comes back: a page is read once, and
  /// its episodes are remembered until it is renewed.
  Future<List<(int, int)>?> keptEpisodes(SourceId source, int seriesId) async {
    final key = _seriesKey(source, seriesId);
    final known = _episodes.remove(key);
    if (known != null) return _episodes[key] = known;
    final written = _written;
    final kept = await _cache.read(key);
    if (kept == null) return null;
    final text = kept.text;
    final episodes = text.length < _readHereBelow
        ? _episodePlaces(text)
        : await Isolate.run(_episodePlacesJob(text));
    if (written == _written) {
      _episodes[key] = episodes;
      if (_episodes.length > rememberedSeries) {
        _episodes.remove(_episodes.keys.first);
      }
    }
    return episodes;
  }

  /// Tells no more what is kept.
  void close() => unawaited(_detailsKept.close());

  /// The texts being renewed in the background are done.
  Future<void> renewed() => Future.wait(_renewing.values);

  /// The text [key] read by [read]: the one kept, unless it is older than
  /// [age], else the one [ask] gives. With [renewLater], an old text kept is
  /// given at once, and renewed in the background for the next time.
  /// [onKept] is called once a new text is kept.
  Future<T?> _metadataText<T>(
    String key,
    Duration age,
    Future<String> Function() ask,
    T Function(String text) read, {
    bool renewLater = false,
    void Function()? onKept,
  }) async {
    final kept = await _cache.read(key);
    if (kept != null && !_old(kept, age)) return read(kept.text);
    if (!_metadata.isAvailable) return kept == null ? null : read(kept.text);
    if (kept != null && renewLater) {
      _renewing[key] ??= _renew(key, ask);
      return read(kept.text);
    }
    try {
      final text = await ask();
      await _cache.write(key, text, at: _clock.now());
      onKept?.call();
      return read(text);
    } on MetadataFailure catch (failure) {
      _log.warning('The metadata source did not answer: $failure');
      return kept == null ? null : read(kept.text);
    }
  }

  Future<void> _renew(String key, Future<String> Function() ask) async {
    try {
      await _cache.write(key, await ask(), at: _clock.now());
    } on MetadataFailure catch (failure) {
      _log.warning('The metadata source did not answer: $failure');
    } finally {
      // The renewal taken off is this one, which ends here.
      unawaited(_renewing.remove(key));
    }
  }

  /// As [_metadataText], for the provider. Without an [age], what was kept
  /// is only used when it cannot be asked again.
  Future<String> _providerText(
    String key,
    Duration? age,
    Future<String> Function() ask,
  ) async {
    final kept = await _cache.read(key);
    if (kept != null && age != null && !_old(kept, age)) return kept.text;
    try {
      final text = await ask();
      if (text == kept?.text) return text;
      await _cache.write(key, text, at: _clock.now());
      _written++;
      _episodes.remove(key);
      return text;
    } on SourceFailure catch (failure) {
      if (kept == null) rethrow;
      _log.warning(
        'The provider did not answer, the page kept is used: '
        '$failure',
      );
      return kept.text;
    }
  }

  bool _old(CachedText kept, Duration age) =>
      _clock.now().difference(kept.savedAt) > age;
}

/// Below this length, a page is read where it is asked; above, on another
/// isolate.
const int _readHereBelow = 64 * 1024;

String _tag(MetadataLanguage language) =>
    '${language.language}-${language.country}';

String _detailsKey(CatalogKind kind, int id, MetadataLanguage language) =>
    'tmdb|details|${kind.name}|$id|${_tag(language)}';

String _seriesKey(SourceId source, int seriesId) =>
    'provider|${source.value}|series|$seriesId';

Map<String, Object?> _object(String text) =>
    jsonDecode(text) as Map<String, Object?>;

SeriesInfo _series(String text) => SeriesInfo.fromJson(_object(text));

/// What reads the page [text] on another isolate. It is made here, out of
/// the class: a function made in a method would carry along what that
/// method holds, the provider's client and its open connections among
/// them, which cannot go to another isolate (CLAUDE.md, « Travail lourd »).
SeriesInfo Function() _seriesJob(String text) =>
    () => _series(text);

/// The seasons and numbers of the episodes of the series page [text]:
/// only they go back from another isolate.
List<(int, int)> _episodePlaces(String text) => [
  for (final episode in _series(text).episodes)
    (episode.season, episode.number),
];

/// What reads the episodes of the page [text] on another isolate, made out
/// of the class as [_seriesJob] is.
List<(int, int)> Function() _episodePlacesJob(String text) =>
    () => _episodePlaces(text);
