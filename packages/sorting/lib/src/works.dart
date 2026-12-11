import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_sorting/src/title_genres.dart';
import 'package:screen_one_sorting/src/titles.dart';

/// Groups the provider's movies into works: the versions of a movie (VF,
/// VOSTFR, MULTI, 4K…) become one work (DECISIONS.md, point 4,
/// « regroupement des versions »).
///
/// [categoryNames] gives the name of each category by its identifier: it
/// tells the language and the tags of a whole list ([cleanTitle]). Entries
/// of adult categories (« ADULT », « XXX », « +18 », « PORN »…) or with the
/// « XXX| » prefix are left out.
///
/// Rules, where a wrong split is better than a wrong merge (DECISIONS.md,
/// point 5: « mieux vaut une fiche sobre qu'une fiche fausse »):
/// - Entries share a work when their titles have the same key
///   ([CleanTitle.key]) and their years are at most one year apart. Years
///   are taken in order, each work spanning two years at most: « Halloween
///   - 1978 » and « Halloween - 2018 » are two works. Two following years
///   stay apart when the list of one language gives them posters they do
///   not share (« Pitfall », 2025 and 2026, in the English list).
/// - An entry without a year joins the work of its title when that work is
///   the only dated one. When no entry of the title has a year, they make
///   one work, unless two of them with the same tags (same list language,
///   same sound…) have different posters: several works then share the
///   title, as « L'Emmerdeur » of 1973 and of 2008. Then, or when the title
///   has several dated works, an entry without a year joins the dated work
///   with a poster of the same file name, if only one has it; else it makes
///   a work with the other entries without a year that share its poster, or
///   a work of its own. A poster that more than a few titles share (a
///   placeholder) tells nothing.
/// - The versions of a work come best first: a normal copy before a
///   telesync, then a camera recording; 4K first; then dubbed or with
///   several tracks, then subtitled, then original; then the most recently
///   added; then the smallest identifier.
/// - The work takes its title from its best version, its poster from the
///   best version that has one, its year from its oldest version, its date
///   from its most recent version, and the languages of all its versions.
///
/// The key of a work is « `<title key>|<year>` », with an empty year when
/// it has none (« `halloween|1978` », « `halloween|` »). Works that would
/// share it are told apart by the smallest provider identifier of their
/// versions: the first keeps it, the next ones get « #2 », « #3 »…
/// (« `halloween|#2` »). A title key holds letters, digits and spaces only,
/// never « | » or « # ». The key changes only when the work's title or year
/// does, or when such a duplicate appears or goes.
///
/// The works come in the order their titles first appear in [movies]. It
/// runs in linear time, sorting aside: call it in a background isolate, at
/// import time.
List<Work> groupMovies(
  List<MovieEntry> movies,
  Map<String, String> categoryNames,
) {
  final categories = _Categories(categoryNames);
  return _group(CatalogKind.movie, [
    for (final movie in movies)
      if (_kept(movie.name, categories[movie.categoryId]))
        _Item(
          readTitle(movie.name, categories[movie.categoryId]),
          movie.streamId,
          movie.categoryId,
          movie.poster,
          movie.addedAt,
          extension: movie.containerExtension,
        ),
  ]);
}

/// Groups the provider's series into works, with the rules of
/// [groupMovies]. A work also takes its genres ([genresOf]) and its summary
/// from its best version that gives them, and its date from the last update
/// of its versions.
List<Work> groupSeries(
  List<SeriesEntry> series,
  Map<String, String> categoryNames,
) {
  final categories = _Categories(categoryNames);
  return _group(CatalogKind.series, [
    for (final entry in series)
      if (_kept(entry.name, categories[entry.categoryId]))
        _Item(
          readTitle(entry.name, categories[entry.categoryId]),
          entry.seriesId,
          entry.categoryId,
          entry.cover,
          entry.updatedAt,
          plot: entry.plot,
          genre: entry.genre,
        ),
  ]);
}

/// Whether an entry is kept: adult entries are left out.
bool _kept(String name, TitleCategory category) =>
    !category.adult && !isAdultName(name);

/// The categories, read once each.
final class _Categories {
  new(this._names);

  final Map<String, String> _names;
  final Map<String?, TitleCategory> _read = {};

  TitleCategory operator [](String? id) =>
      _read[id] ??= readTitleCategory(id == null ? null : _names[id]);
}

/// One entry of the provider, read.
final class _Item {
  new(
    this.title,
    this.id,
    this.categoryId,
    this.poster,
    this.addedAt, {
    this.extension,
    this.plot,
    this.genre,
  });

  final CleanTitle title;
  final int id;
  final String? categoryId;
  final Uri? poster;
  final DateTime? addedAt;
  final String? extension;
  final String? plot;
  final String? genre;

  /// The file name of the poster: the same picture, whatever the server
  /// and its size.
  late final String? posterName = _fileName(poster);

  WorkVersion get version => WorkVersion(
    id: id,
    tags: title.tags,
    categoryId: categoryId,
    poster: poster,
    addedAt: addedAt,
    extension: extension,
  );
}

String? _fileName(Uri? poster) {
  if (poster == null) return null;
  var path = poster.path;
  while (path.endsWith('/')) {
    path = path.substring(0, path.length - 1);
  }
  final name = path.substring(path.lastIndexOf('/') + 1);
  return name.isEmpty ? null : name;
}

/// How many titles can share a poster's file name before it is taken for a
/// placeholder (« default.jpg »): the same movie has a title per language.
const _maxTitlesPerPoster = 4;

List<Work> _group(CatalogKind kind, List<_Item> items) {
  final byKey = <String, List<_Item>>{};
  // The title key of a poster, or the set of its title keys when it has
  // several: most posters have one, and a set each would cost.
  final titlesByPoster = <String, Object>{};
  for (final item in items) {
    final key = item.title.key;
    (byKey[key] ??= []).add(item);
    final name = item.posterName;
    if (name == null) continue;
    switch (titlesByPoster[name]) {
      case null:
        titlesByPoster[name] = key;
      case final String title when title != key:
        titlesByPoster[name] = {title, key};
      case final Set<String> titles when titles.length <= _maxTitlesPerPoster:
        titles.add(key);
    }
  }
  bool telling(String? posterName) =>
      posterName != null &&
      switch (titlesByPoster[posterName]) {
        final Set<String> titles => titles.length <= _maxTitlesPerPoster,
        _ => true,
      };

  final works = <Work>[];
  for (final MapEntry(:key, value: entries) in byKey.entries) {
    final groups = key.isEmpty
        // Nothing to compare: each entry stands alone.
        ? [
            for (final entry in entries) [entry],
          ]
        : _splitTitle(entries, telling);
    works.addAll(
      _withUniqueKeys([for (final group in groups) _work(kind, group)]),
    );
  }
  return works;
}

/// Splits the entries that share a title key into works.
List<List<_Item>> _splitTitle(
  List<_Item> entries,
  bool Function(String? posterName) telling,
) {
  final undated = <_Item>[];
  final byYear = <int, List<_Item>>{};
  for (final entry in entries) {
    final year = entry.title.year;
    if (year == null) {
      undated.add(entry);
    } else {
      (byYear[year] ??= []).add(entry);
    }
  }
  final dated = <List<_Item>>[];
  final years = byYear.keys.toList()..sort();
  for (var i = 0; i < years.length; i++) {
    final work = byYear[years[i]]!;
    if (i + 1 < years.length &&
        years[i + 1] - years[i] <= 1 &&
        !_postersDisagree(work, byYear[years[i + 1]]!, telling)) {
      work.addAll(byYear[years[++i]]!);
    }
    dated.add(work);
  }
  if (undated.isEmpty) return dated;
  if (dated.length == 1) {
    return [
      [...dated.single, ...undated],
    ];
  }
  // Without a year at all, posters are the only clue.
  if (dated.isEmpty && !_twoPostersForOneVersion(undated, telling)) {
    return [undated];
  }
  // Ambiguous: an entry without a year joins a dated work by its poster
  // only.
  final postersOf = [
    for (final work in dated)
      {
        for (final entry in work)
          if (telling(entry.posterName)) entry.posterName,
      },
  ];
  final alone = <String, List<_Item>>{};
  final groups = [...dated];
  for (final entry in undated) {
    final name = entry.posterName;
    final matches = telling(name)
        ? [
            for (var i = 0; i < dated.length; i++)
              if (postersOf[i].contains(name)) i,
          ]
        : const <int>[];
    if (matches.length == 1) {
      groups[matches.single].add(entry);
    } else if (telling(name)) {
      (alone[name!] ??= []).add(entry);
    } else {
      groups.add([entry]);
    }
  }
  return [...groups, ...alone.values];
}

/// Whether two of [entries] with the same version tags (« FR », dubbed…)
/// have different posters: two works then share the title, as
/// « L'Emmerdeur » of 1973 and of 2008. The VF and the VOSTFR of a work
/// often have different posters: that tells nothing.
bool _twoPostersForOneVersion(
  List<_Item> entries,
  bool Function(String? posterName) telling,
) => _postersBy(
  entries,
  telling,
  (entry) => entry.title.tags,
).values.any((posters) => posters.length > 1);

/// Whether the list of one language gives [a] and [b] posters they do not
/// share: « Pitfall - 2025 » and « Pitfall - 2026 » are two movies when
/// the English list has a poster for each.
bool _postersDisagree(
  List<_Item> a,
  List<_Item> b,
  bool Function(String? posterName) telling,
) {
  String? list(_Item entry) => entry.title.tags.language;
  final postersOfB = _postersBy(b, telling, list);
  for (final MapEntry(key: language, value: posters) in _postersBy(
    a,
    telling,
    list,
  ).entries) {
    final others = postersOfB[language];
    if (others != null && !posters.any(others.contains)) return true;
  }
  return false;
}

/// The telling posters of [entries], gathered by [group].
Map<Object?, Set<String>> _postersBy(
  List<_Item> entries,
  bool Function(String? posterName) telling,
  Object? Function(_Item entry) group,
) {
  final posters = <Object?, Set<String>>{};
  for (final entry in entries) {
    final name = entry.posterName;
    if (name != null && telling(name)) {
      (posters[group(entry)] ??= {}).add(name);
    }
  }
  return posters;
}

Work _work(CatalogKind kind, List<_Item> entries) {
  if (entries.length > 1) entries.sort(_better);
  final best = entries.first;
  int? year;
  DateTime? addedAt;
  Uri? poster;
  String? plot;
  Set<Genre>? genres;
  final languages = <String>{};
  for (final entry in entries) {
    final entryYear = entry.title.year;
    if (entryYear != null && (year == null || entryYear < year)) {
      year = entryYear;
    }
    final added = entry.addedAt;
    if (added != null && (addedAt == null || added.isAfter(addedAt))) {
      addedAt = added;
    }
    poster ??= entry.poster;
    final language = entry.title.tags.language;
    if (language != null) languages.add(language);
    if (kind != CatalogKind.series) continue;
    final entryPlot = entry.plot?.trim();
    if (plot == null && entryPlot != null && entryPlot.isNotEmpty) {
      plot = entryPlot;
    }
    final genre = entry.genre;
    if (genres == null && genre != null) {
      final read = genresOf(genre);
      if (read.isNotEmpty) genres = read;
    }
  }
  final key = best.title.key;
  return Work(
    key: WorkKey('$key|${year ?? ''}'),
    kind: kind,
    title: best.title.title,
    titleKey: key,
    versions: [for (final entry in entries) entry.version],
    year: year,
    poster: poster,
    addedAt: addedAt,
    languages: languages,
    genres: genres ?? const {},
    plot: plot,
  );
}

/// Orders two versions of a work, the best first.
int _better(_Item a, _Item b) {
  final tagsA = a.title.tags;
  final tagsB = b.title.tags;
  var order = _recordingRank[tagsA.recording]!.compareTo(
    _recordingRank[tagsB.recording]!,
  );
  if (order != 0) return order;
  if (tagsA.uhd != tagsB.uhd) return tagsA.uhd ? -1 : 1;
  order = _audioRank[tagsA.audio]!.compareTo(_audioRank[tagsB.audio]!);
  if (order != 0) return order;
  final addedA = a.addedAt;
  final addedB = b.addedAt;
  if (addedA != addedB) {
    if (addedA == null) return 1;
    if (addedB == null) return -1;
    order = addedB.compareTo(addedA);
    if (order != 0) return order;
  }
  return a.id.compareTo(b.id);
}

const Map<RecordingQuality, int> _recordingRank = {
  RecordingQuality.normal: 0,
  RecordingQuality.telesync: 1,
  RecordingQuality.camera: 2,
};

const Map<AudioVersion, int> _audioRank = {
  AudioVersion.dubbed: 0,
  AudioVersion.multi: 0,
  AudioVersion.subtitled: 1,
  AudioVersion.original: 2,
};

/// [works], which share a title key, with a key of their own each: only
/// works of the same title can share one.
List<Work> _withUniqueKeys(List<Work> works) {
  if (works.length == 1) return works;
  final byKey = <WorkKey, List<Work>>{};
  for (final work in works) {
    (byKey[work.key] ??= []).add(work);
  }
  if (byKey.length == works.length) return works;
  final unique = <Work>[];
  for (final MapEntry(:key, value: shared) in byKey.entries) {
    shared.sort((a, b) => _firstId(a).compareTo(_firstId(b)));
    for (final (index, work) in shared.indexed) {
      unique.add(
        index == 0
            ? work
            : work.copyWith(key: WorkKey('${key.value}#${index + 1}')),
      );
    }
  }
  return unique;
}

int _firstId(Work work) =>
    work.versions.map((version) => version.id).reduce((a, b) => a < b ? a : b);
