import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_sources/src/m3u/scan.dart';

/// Turns the entries of a playlist into a catalog: channels, movies, series
/// and their episodes, each with a stable identifier.
///
/// - The address of a video is cut in two: its [VideoPlace], which holds
///   the credentials and goes to the vault, and the name of its file.
/// - An identifier comes from the name and the file, never from the rest of
///   the address: it stays the same when the provider changes its domain or
///   the user their password.
/// - A series is the episodes that share a name and a category. An episode
///   whose name does not tell its season and its number is a movie.
final class PlaylistCatalog {
  /// A catalog whose places are numbered after those already [known], which
  /// keep their numbers: the videos stored before still refer to them.
  new({Map<int, VideoPlace> known = const {}})
    : _places = {
        for (final MapEntry(:key, :value) in known.entries) value: key,
      },
      _nextPlace = known.keys.fold(
        0,
        (next, key) => key < next ? next : key + 1,
      );

  final Map<VideoPlace, int> _places;
  int _nextPlace;
  final _used = <int>{};
  final Map<CatalogKind, Set<int>> _ids = {
    for (final kind in CatalogKind.values) kind: {},
  };
  final Map<CatalogKind, Set<String>> _categories = {
    for (final kind in CatalogKind.values) kind: {},
  };
  final _series = <(String, String?), SeriesEntry>{};

  /// Every place, by number: those known, and those of the videos added.
  Map<int, VideoPlace> get places => {
    for (final MapEntry(:key, :value) in _places.entries) value: key,
  };

  /// The places of the videos added, by number.
  Map<int, VideoPlace> get usedPlaces => {
    for (final MapEntry(:key, :value) in _places.entries)
      if (_used.contains(value)) value: key,
  };

  /// The series of the episodes added, in the order of the playlist.
  Iterable<SeriesEntry> get series => _series.values;

  /// The categories of the videos added, in the order of the playlist.
  List<CatalogCategory> categories(CatalogKind kind) => [
    for (final name in _categories[kind]!)
      CatalogCategory(id: name, name: name, kind: kind),
  ];

  /// Adds [entry], and gives what to store of it.
  ListedVideo add(PlaylistEntry entry) {
    final (place, file) = splitAddress(entry.url, entry.headers);
    final spot = (place: _numberOf(place), file: file);
    final category = _categoryOf(entry.group);
    final episode = entry.kind == CatalogKind.live
        ? null
        : readEpisodeName(entry.name);
    if (episode != null) return _episode(entry, episode, category, spot);
    if (entry.kind == CatalogKind.live) {
      _note(CatalogKind.live, category);
      return ListedVideo.channel(
        LiveEntry(
          streamId: _idOf(CatalogKind.live, '${entry.name}\n$file'),
          name: entry.name,
          categoryId: category,
          number: entry.number,
          logo: entry.logo,
          guideId: entry.guideId,
          archiveDays: entry.archiveDays,
        ),
        spot,
      );
    }
    _note(CatalogKind.movie, category);
    return ListedVideo.movie(
      MovieEntry(
        streamId: _idOf(CatalogKind.movie, '${entry.name}\n$file'),
        name: entry.name,
        categoryId: category,
        poster: entry.logo,
        containerExtension: _extensionOf(file),
      ),
      spot,
    );
  }

  ListedVideo _episode(
    PlaylistEntry entry,
    EpisodeName name,
    String? category,
    VideoSpot spot,
  ) {
    _note(CatalogKind.series, category);
    final series = _series[(name.series, category)] ??= SeriesEntry(
      seriesId: _hash('${name.series}\n${category ?? ''}'),
      name: name.series,
      categoryId: category,
      cover: entry.logo,
    );
    return ListedVideo.episode(
      series.seriesId,
      ProviderEpisode(
        id: _idOf(CatalogKind.series, '${entry.name}\n$category\n${spot.file}'),
        season: name.season,
        number: name.number,
        title: name.title,
        extension: _extensionOf(spot.file),
        picture: entry.logo,
      ),
      spot,
    );
  }

  /// The place of the last video, and its number: most videos in a row
  /// share theirs.
  (VideoPlace, int)? _last;

  int _numberOf(VideoPlace place) {
    if (_last case (final last, final number)
        when last.before == place.before &&
            last.after == place.after &&
            last.headers.isEmpty &&
            place.headers.isEmpty) {
      return number;
    }
    final number = _places[place] ??= _nextPlace++;
    _used.add(number);
    _last = (place, number);
    return number;
  }

  void _note(CatalogKind kind, String? category) {
    if (category != null) _categories[kind]!.add(category);
  }

  /// An identifier for [identity], different from those given already: a
  /// playlist may list the same video twice.
  int _idOf(CatalogKind kind, String identity) {
    var id = _hash(identity);
    while (!_ids[kind]!.add(id)) {
      id++;
    }
    return id;
  }
}

/// The first category of [group]: some playlists give several, separated by
/// semicolons.
String? _categoryOf(String? group) {
  if (group == null) return null;
  final end = group.indexOf(';');
  final first = (end < 0 ? group : group.substring(0, end)).trim();
  return first.isEmpty ? null : first;
}

/// 40 bits of the FNV-1a hash of [text]: the same on every device and at
/// every import, and few enough collisions among a million videos.
int _hash(String text) {
  // The app never runs in JavaScript, whose integers are shorter.
  // ignore: avoid_js_rounded_ints
  var hash = 0xcbf29ce484222325;
  for (var i = 0; i < text.length; i++) {
    hash = (hash ^ text.codeUnitAt(i)) * 0x100000001b3;
  }
  return (hash ^ (hash >>> 40)) & 0xffffffffff;
}

/// What the name of an episode says.
typedef EpisodeName = ({String series, int season, int number, String? title});

// Each is tried only where a character shows that it may match.

/// « S01 E02 », « S01E02 », « S1.EP2 ».
final _seasonLetter = RegExp(
  r'S(\d{1,2})[\s._\-]*EP?[\s._]*(\d{1,4})\b',
  caseSensitive: false,
);

/// « Saison 1 Épisode 2 », « Season 1 Episode 2 ».
final _seasonWord = RegExp(
  r'(?:saison|season)\s*(\d{1,2})[\s._\-–—,|:]*[ée]pisode\s*(\d{1,4})\b',
  caseSensitive: false,
);

/// « 1x02 ».
final _seasonNumber = RegExp(r'(\d{1,2})x(\d{2,3})\b');

/// What may separate the name of a series from its season: a bracket only
/// where it is left alone, « Dark (2017) » keeps its own.
const _separators = ' \t._-–—|:\u00a0';
final Set<int> _separatorsFirst = {...'$_separators)]'.codeUnits};
final Set<int> _separatorsLast = {...'$_separators(['.codeUnits};

String _stripped(String text) =>
    stripUnits(text, first: _separatorsFirst, last: _separatorsLast);

/// Reads the series, the season and the number in the [name] of an episode;
/// null when it does not tell them.
EpisodeName? readEpisodeName(String name) =>
    _episodeAt(name, _maybeLetter, _seasonLetter) ??
    _episodeAt(name, _maybeWord, _seasonWord) ??
    _episodeAt(name, _maybeNumber, _seasonNumber);

bool _maybeLetter(String name, int at) =>
    _isS(name.codeUnitAt(at)) &&
    at + 1 < name.length &&
    isDigit(name.codeUnitAt(at + 1));

/// The letter after the first tells « Saison » and « Season » from most
/// other words.
bool _maybeWord(String name, int at) {
  if (!_isS(name.codeUnitAt(at)) || at + 5 >= name.length) return false;
  final next = name.codeUnitAt(at + 1) | 0x20;
  return next == 0x61 || next == 0x65;
}

/// Digits say less than words: a separator comes before them.
bool _maybeNumber(String name, int at) {
  if (!isDigit(name.codeUnitAt(at)) ||
      !_separatorsLast.contains(name.codeUnitAt(at - 1))) {
    return false;
  }
  bool isX(int index) => index < name.length && name.codeUnitAt(index) == 0x78;
  return isX(at + 1) || isX(at + 2);
}

bool _isS(int unit) => unit == 0x53 || unit == 0x73;

/// Reads [name] around the first match of [pattern] that begins a word, with
/// a series before it. It is tried only where [mayStart].
EpisodeName? _episodeAt(
  String name,
  bool Function(String name, int at) mayStart,
  RegExp pattern,
) {
  for (var at = 1; at < name.length; at++) {
    if (!mayStart(name, at)) continue;
    final before = name.codeUnitAt(at - 1);
    if (isLetter(before) || isDigit(before)) continue;
    final match = pattern.matchAsPrefix(name, at);
    if (match == null) continue;
    final series = _stripped(name.substring(0, at));
    if (series.isEmpty) continue;
    final title = _stripped(name.substring(match.end));
    return (
      series: series,
      season: int.parse(match[1]!),
      number: int.parse(match[2]!),
      title: title.isEmpty ? null : title,
    );
  }
  return null;
}

/// The file extensions of videos and streams: they mark the end of an
/// address as the name of a file.
const _fileExtensions = {
  'ts', 'm3u8', 'mpd', 'mp4', 'mkv', 'avi', 'mov', 'm4v', 'wmv', 'webm', //
  'flv', 'mpg', 'mpeg', 'm2ts', 'aac', 'mp3',
};

final _token = RegExp(r'^(?=.*\d)(?=.*[A-Za-z])[A-Za-z0-9_\-=]{24,}$');

/// Cuts the address of a video into its place and the name of its file.
///
/// The name of the file is stored in the clear: when it does not look like
/// one, or may be an access token, the whole address is the place, and the
/// name is empty.
(VideoPlace, String) splitAddress(
  Uri address, [
  Map<String, String> headers = const {},
]) {
  final text = address.toString();
  final fragment = text.indexOf('#');
  final query = text.indexOf('?');
  final end = query < 0 || (fragment >= 0 && fragment < query)
      ? fragment
      : query;
  final path = end < 0 ? text : text.substring(0, end);
  final cut = path.lastIndexOf('/') + 1;
  final file = path.substring(cut);
  final whole = !_isPlainFile(file);
  return (
    VideoPlace(
      before: whole ? text : path.substring(0, cut),
      after: whole || end < 0 ? '' : text.substring(end),
      headers: headers,
    ),
    whole ? '' : file,
  );
}

bool _isPlainFile(String file) {
  final extension = _extensionOf(file);
  final stem = extension == null
      ? file
      : file.substring(0, file.length - extension.length - 1);
  if (_isNumber(stem)) return true;
  return extension != null &&
      _fileExtensions.contains(extension) &&
      !_token.hasMatch(stem);
}

bool _isNumber(String text) =>
    text.isNotEmpty && text.length <= 18 && text.codeUnits.every(isDigit);

String? _extensionOf(String file) {
  final dot = file.lastIndexOf('.');
  return dot <= 0 || dot == file.length - 1
      ? null
      : file.substring(dot + 1).toLowerCase();
}
