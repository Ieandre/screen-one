import 'package:logging/logging.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_player/screen_one_player.dart';
import 'package:screen_one_sources/screen_one_sources.dart';

final _log = Logger('SubscriptionClient');

/// What the app asks of the subscription in use, whatever its kind: the
/// pages of its titles, and what the player needs to play its videos.
///
/// The requests hold the credentials of the source: they go to the player
/// only, never to a log or an error.
abstract interface class SubscriptionClient {
  /// Whether its pages are on the device: they cost nothing to read, and
  /// change with each import.
  bool get pagesOnDevice;

  /// What the provider says about the subscription. Fails with a
  /// [SourceFailure], as `XtreamClient.account` does.
  Future<AccountInfo> account();

  /// The provider's page of the movie [id]. Fails with a [SourceFailure].
  Future<MovieInfo> movieInfo(int id);

  /// The provider's page of the series [id]. Fails with a [SourceFailure].
  Future<SeriesInfo> seriesInfo(int id);

  /// What plays [version] of a channel; null when it left the catalog.
  Future<MediaRequest?> live(ChannelVersion version);

  /// What plays the movie [id], a file of type [extension]; null when it
  /// left the catalog.
  Future<MediaRequest?> movie(int id, {String? extension});

  /// What plays each of [episodes], by identifier; those that left the
  /// catalog are missing.
  Future<Map<int, MediaRequest>> episodes(List<ProviderEpisode> episodes);

  /// Closes the connections of the source.
  void close();
}

/// A subscription reached through the Xtream Codes API.
final class XtreamSubscriptionClient implements SubscriptionClient {
  /// The client of the source given.
  new(this._source, {required Redactor redactor, required Clock clock})
    : _client = XtreamClient(source: _source, redactor: redactor, clock: clock);

  /// A client over [_client], for tests.
  const new over(this._source, this._client);

  final XtreamSource _source;
  final XtreamClient _client;

  MediaRequest _request(Uri address, {bool live = false}) => MediaRequest(
    address,
    live: live,
    userAgent: _source.userAgent ?? XtreamClient.defaultUserAgent,
  );

  @override
  bool get pagesOnDevice => false;

  @override
  Future<AccountInfo> account() => _client.account();

  @override
  Future<MovieInfo> movieInfo(int id) => _client.movieInfo(id);

  @override
  Future<SeriesInfo> seriesInfo(int id) => _client.seriesInfo(id);

  @override
  Future<MediaRequest> live(ChannelVersion version) async =>
      _request(_client.liveUrl(version.streamId), live: true);

  @override
  Future<MediaRequest> movie(int id, {String? extension}) async => _request(
    _client.movieUrl(
      MovieEntry(streamId: id, name: '', containerExtension: extension),
    ),
  );

  @override
  Future<Map<int, MediaRequest>> episodes(
    List<ProviderEpisode> episodes,
  ) async => {
    for (final episode in episodes)
      episode.id: _request(_client.episodeUrl(episode)),
  };

  @override
  void close() => _client.close();
}

/// A subscription given as a playlist: its videos are those stored at the
/// last import, their addresses put together again from the vault.
final class PlaylistSubscriptionClient implements SubscriptionClient {
  /// The client of the source given.
  new(
    this._source, {
    required this._videos,
    required this._vault,
    required this._redactor,
  });

  final PlaylistSource _source;
  final PlaylistVideoRepository _videos;
  final VideoPlaceVault _vault;
  final Redactor _redactor;

  Map<int, VideoPlace>? _places;
  PlaylistClient? _client;

  @override
  bool get pagesOnDevice => true;

  /// A playlist says nothing of the subscription: whether it still answers
  /// is all there is to know.
  @override
  Future<AccountInfo> account() async {
    final client = _client ??= PlaylistClient(
      source: _source,
      redactor: _redactor,
    );
    await client.guideUrls();
    return const AccountInfo(status: AccountStatus.unknown);
  }

  @override
  Future<MovieInfo> movieInfo(int id) async => MovieInfo(streamId: id);

  @override
  Future<SeriesInfo> seriesInfo(int id) async => SeriesInfo(
    seriesId: id,
    episodes: await _videos.episodes(_source.id, id),
  );

  @override
  Future<MediaRequest?> live(ChannelVersion version) async {
    final id = version.streamId;
    return (await _requests(CatalogKind.live, [id], live: true))[id];
  }

  @override
  Future<MediaRequest?> movie(int id, {String? extension}) async =>
      (await _requests(CatalogKind.movie, [id]))[id];

  @override
  Future<Map<int, MediaRequest>> episodes(List<ProviderEpisode> episodes) =>
      _requests(CatalogKind.series, [
        for (final episode in episodes) episode.id,
      ]);

  @override
  void close() => _client?.close();

  Future<Map<int, MediaRequest>> _requests(
    CatalogKind kind,
    List<int> ids, {
    bool live = false,
  }) async {
    final spots = await _videos.spots(_source.id, kind, ids);
    final places = await _placesOf(spots.values);
    return {
      for (final MapEntry(key: id, value: spot) in spots.entries)
        if (places[spot.place] case final place?)
          id: _request(place, spot.file, live: live),
    };
  }

  /// The places in the vault: read again when an import added those of
  /// [spots] since. Without the vault, nothing can be played.
  Future<Map<int, VideoPlace>> _placesOf(Iterable<VideoSpot> spots) async {
    final read = _places;
    if (read != null && spots.every((spot) => read.containsKey(spot.place))) {
      return read;
    }
    try {
      return _places = await _vault.places(_source.id);
    } on VaultFailure catch (failure) {
      _log.warning('The places of the videos cannot be read: $failure');
      return const {};
    }
  }

  MediaRequest _request(VideoPlace place, String file, {required bool live}) {
    final address = place.address(file);
    addLinkSecrets(_redactor, address);
    final headers = {...place.headers};
    final userAgent = headers.remove('User-Agent');
    headers.values.forEach(_redactor.addSecret);
    return MediaRequest(
      address,
      live: live,
      userAgent:
          userAgent ?? _source.userAgent ?? XtreamClient.defaultUserAgent,
      headers: headers,
    );
  }
}
