import 'package:screen_one_core/screen_one_core.dart';

/// What the search is asked: the words typed, where to look, and how many
/// times the catalogs were imported again while the app runs (`revision`):
/// what the search keeps in memory is read again when it changes.
typedef SearchRequest = ({SearchText query, SearchScope scope, int revision});

/// The search of what the device holds: the movies and series, the
/// channels, the programmes of tonight and the countries.
abstract interface class SearchBackend {
  /// What [request] finds; null when a later request came meanwhile, and
  /// this one was not run.
  Future<LocalFindings?> find(SearchRequest request);

  /// Reads what the search keeps in memory for [request], ahead of the
  /// first letter typed.
  Future<void> prepare(SearchRequest request);

  /// Stops the search; it cannot be used afterwards.
  Future<void> close();
}

/// How long the programmes of tonight run after the half hour of now: as
/// far as the TV guide shows (`GuideTimes`).
const tonightSpan = Duration(hours: 12);

/// The half hour [time] is in, on the device: 21:47 is in 21:30.
DateTime halfHourOf(DateTime time) {
  final local = time.toLocal();
  return DateTime(
    local.year,
    local.month,
    local.day,
    local.hour,
    local.minute - local.minute % 30,
  );
}

/// The search of the titles, the channels and the TV guide, keeping in
/// memory what it reads each time otherwise: the words of the titles, the
/// channels of the source, and the programmes of tonight of the countries
/// shown and of « Mes chaînes ».
///
/// It runs where it is called: the app runs it on an isolate of its own
/// (`SearchWorker`).
final class SearchEngine implements SearchBackend {
  /// The search of [_titles], [_channels] and [_guide].
  new({required this._titles, required this._channels, required this._guide});

  final TitleSearchRepository _titles;
  final ChannelRepository _channels;
  final GuideRepository _guide;

  /// The channels read at most: more than any subscription has.
  static const _channelsRead = 200000;

  int? _revision;
  LocalSearch? _search;
  SourceId? _channelsOf;
  List<SearchChannel> _channelList = const [];
  Object? _tonightKey;
  List<TonightProgram> _tonight = const [];

  @override
  Future<LocalFindings?> find(SearchRequest request) async {
    final (:query, :scope, revision: _) = request;
    await prepare(request);
    final now = scope.now;
    return await _search!.find(
      query,
      scope,
      channels: _channelList,
      programs: [
        for (final program in _tonight)
          if (program.end?.isAfter(now) ?? true) program,
      ],
    );
  }

  @override
  Future<void> prepare(SearchRequest request) async {
    final (query: _, :scope, :revision) = request;
    if (revision != _revision || _search == null) {
      _revision = revision;
      _search = LocalSearch(
        titles: _titles,
        vocabulary: () async => SearchVocabulary(await _titles.vocabulary()),
      );
      _channelsOf = null;
      _tonightKey = null;
    }
    final source = scope.source;
    if (source == null) {
      _channelList = const [];
      _tonight = const [];
      return;
    }
    if (_channelsOf != source) {
      _channelsOf = source;
      _channelList = [
        for (final channel in await _channels.channels(
          source,
          limit: _channelsRead,
        ))
          if (channel.genre != ChannelGenre.adult) SearchChannel(channel),
      ];
    }
    final from = halfHourOf(scope.now);
    final mine = scope.numbers.keys.toSet();
    final key = (
      source,
      from,
      Object.hashAllUnordered(scope.countries),
      Object.hashAllUnordered(mine),
    );
    if (key == _tonightKey) return;
    _tonightKey = key;
    _tonight = await _tonightOf(source, scope, mine, from: from);
  }

  /// The programmes of tonight, from [from], on the channels of the
  /// countries shown and of « Mes chaînes ».
  Future<List<TonightProgram>> _tonightOf(
    SourceId source,
    SearchScope scope,
    Set<String> mine, {
    required DateTime from,
  }) async {
    final until = from.add(tonightSpan);
    final watched = [
      for (final entry in _channelList)
        if (scope.countries.contains(entry.channel.country) ||
            mine.contains(entry.channel.key))
          entry.channel,
    ];
    final found = await _guide.programs(
      source,
      {for (final channel in watched) ...channel.guideIds},
      from: scope.now,
      until: until,
    );
    return [
      for (final channel in watched)
        ...tonightOf(
          channel,
          // The guide of the first identifier that has one.
          channel.guideIds
                  .map((id) => found[id] ?? const <GuideProgram>[])
                  .where((programs) => programs.isNotEmpty)
                  .firstOrNull ??
              const [],
          now: scope.now,
          until: until,
        ),
    ];
  }

  @override
  Future<void> close() async {}
}

/// The search failed, on its isolate: an error of the app.
final class SearchStopped implements Exception {
  /// The search stopped on [error], whose description it keeps.
  const new(this.error);

  /// What the error said, and where.
  final String error;

  @override
  String toString() => 'SearchStopped: $error';
}
