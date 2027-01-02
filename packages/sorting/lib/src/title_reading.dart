import 'package:screen_one_sorting/src/place_names.dart';
import 'package:screen_one_sorting/src/titles.dart';

/// The start of a title that the list writes before it, and the rest.
typedef TitleLead = ({String code, List<String> tags, String rest});

/// How one list of movies or series writes its titles, learned from the
/// whole list: « FR - Iron Man 3 (2013) » in « `VOD - ACTION [FR]` ».
///
/// Nothing in « X-Men - Apocalypse » or « IT - Chapter Two » alone tells a
/// prefix from a title. The list does: a prefix leads most of a category,
/// where a title comes back a few times.
final class TitleReading {
  new _(this._leads, this._endsWithOrigin, this._categories);

  /// Learns how the list of [titles], each with the identifier of its
  /// category, is written. [categoryNames] gives the names of these.
  factory of(
    Iterable<(String name, String? categoryId)> titles,
    Map<String, String> categoryNames,
  ) {
    final sizes = <String?, int>{};
    final leads = <_Lead, Map<String?, int>>{};
    final origins = <String>{};
    var origin = 0;
    var count = 0;
    for (final (name, category) in titles) {
      count++;
      sizes[category] = (sizes[category] ?? 0) + 1;
      if (_originAtEnd.firstMatch(name) case final match?) {
        origin++;
        origins.add(match[1]!);
      }
      final lead = _leadOf(name);
      if (lead == null) continue;
      final of = leads[lead.$1] ??= {};
      of[category] = (of[category] ?? 0) + 1;
    }
    bool leading(Map<String?, int> counts) =>
        counts.values.fold(0, (a, b) => a + b) >= _manyTitles ||
        counts.entries.any(
          (it) => it.value >= _fewTitles && it.value * 2 > sizes[it.key]!,
        );
    // The mark between the prefix and the title, once a language shows it.
    final marks = {
      for (final MapEntry(key: lead, value: counts) in leads.entries)
        if (languageOfCode(lead.code) != null && leading(counts)) lead.mark,
    };
    // The marks of a list that starts most of its titles with a language:
    // even a rare prefix is one there.
    final usual = {
      for (final mark in marks)
        if (leads.entries
                    .where(
                      (it) =>
                          it.key.mark == mark &&
                          languageOfCode(it.key.code) != null,
                    )
                    .expand((it) => it.value.values)
                    .fold(0, (a, b) => a + b) *
                2 >
            count)
          mark,
    };
    bool often(_Lead lead, Map<String?, int> counts) =>
        usual.contains(lead.mark) &&
        (languageOfCode(lead.code) != null ||
            counts.values.fold(0, (a, b) => a + b) >= _fewTitles);
    final kept = {
      for (final MapEntry(key: lead, value: counts) in leads.entries)
        if (marks.contains(lead.mark) &&
            (leading(counts) || _isQuality(lead.code) || often(lead, counts)))
          lead,
    };
    return TitleReading._(
      kept,
      origins.length >= 5 && origin * 50 >= count,
      _readCategories(categoryNames, leads, kept, sizes),
    );
  }

  /// A list that writes its titles in the form that `readTitle` knows.
  static final none = TitleReading._(const {}, false, const {});

  final Set<_Lead> _leads;
  final bool _endsWithOrigin;
  final Map<String, TitleCategory> _categories;

  /// What the category [id] says.
  TitleCategory category(String? id) =>
      _categories[id] ?? const TitleCategory();

  /// The start of [name], when it is one that the list writes before its
  /// titles.
  TitleLead? leadOf(String name) {
    if (_leads.isEmpty) return null;
    final found = _leadOf(name);
    if (found == null) return null;
    final (lead, rest, tags) = found;
    return rest.isNotEmpty && _leads.contains(lead)
        ? (code: lead.code, tags: tags, rest: rest)
        : null;
  }

  /// [name] without the country of origin that the list writes at the end
  /// of its titles (« BMF (2021) (US) »). « The Office (US) » keeps it in a
  /// list that does not.
  String withoutOrigin(String name) =>
      _endsWithOrigin ? name.replaceFirst(_originAtEnd, '') : name;
}

/// A prefix fewer titles have may be the name of a few movies, unless it
/// leads most of a category.
const _manyTitles = 20;
const _fewTitles = 3;

/// A prefix in capitals, and the mark between it and the title.
typedef _Lead = ({String code, String mark});

final RegExp _leadPattern = RegExp(
  r'^[^A-Za-z0-9\[(\u00c0-\u1fff\u2c00-\uffff]*'
  r'([A-Za-z0-9]{1,5}\+?)'
  r'((?:-(?:\[[A-Za-z0-9]{2,5}\]|[A-Z0-9]{2,5})(?=\s?[-–—:|▎│┃•]))*)'
  r'(?:(\s?[-–—])\s+|\s?([:▎│┃•])\s*)',
);
final RegExp _tagsOfLead = RegExp('[A-Za-z0-9]+');

final RegExp _enclosedLead = RegExp(
  r'^\s*(?:\[\s*([A-Z]{2,5})\s*\]|\|\s*([A-Z]{2,5})\s*\|)\s*[-:]?\s*',
);

(_Lead, String rest, List<String> tags)? _leadOf(String name) {
  if (_enclosedLead.firstMatch(name) case final match?) {
    final code = match[1] ?? match[2]!;
    final mark = match[1] == null ? '||' : '[]';
    return ((code: code, mark: mark), name.substring(match.end), const []);
  }
  final match = _leadPattern.firstMatch(name);
  if (match == null) return null;
  final tags = [
    for (final tag in _tagsOfLead.allMatches(match[2]!)) tag[0]!.toUpperCase(),
  ];
  var code = match[1]!.toUpperCase();
  // « 4K-FR - »: the language is the prefix.
  if (_isQuality(code) && tags.isNotEmpty) {
    final quality = code;
    code = tags.removeAt(0);
    tags.add(quality);
  }
  final mark = match[3] != null ? '-' : match[4]!;
  return ((code: code, mark: mark), name.substring(match.end), tags);
}

bool _isQuality(String code) => const {'4K', 'UHD', 'FHD', 'HD'}.contains(code);

final RegExp _originAtEnd = RegExp(
  r'\s*\(([A-Z]{2})\)(?=\s*(?:\(\d{4}\))?\s*$)',
);

/// Reads the categories, whose names may start with a word that most of
/// them share (« VOD - ») and end with their code (« `[FR]` »). One that says
/// no language has the one of its titles.
Map<String, TitleCategory> _readCategories(
  Map<String, String> names,
  Map<_Lead, Map<String?, int>> leads,
  Set<_Lead> kept,
  Map<String?, int> sizes,
) {
  final shared = <String, int>{};
  for (final name in names.values) {
    final word = _firstWord.firstMatch(name)?[1];
    if (word != null) shared[word] = (shared[word] ?? 0) + 1;
  }
  bool isShared(String? word) =>
      word != null &&
      languageOfCode(word) == null &&
      shared[word]! >= 4 &&
      shared[word]! * 3 >= names.length;

  final languages = <String, String>{};
  for (final MapEntry(key: lead, value: counts) in leads.entries) {
    final language = kept.contains(lead) ? languageOfCode(lead.code) : null;
    if (language == null) continue;
    for (final MapEntry(key: id, value: count) in counts.entries) {
      if (id != null && count * 5 >= sizes[id]! * 3) languages[id] = language;
    }
  }
  return {
    for (final MapEntry(key: id, value: name) in names.entries)
      id: _readCategory(
        name,
        rest: isShared(_firstWord.firstMatch(name)?[1])
            ? name.replaceFirst(_firstWord, '')
            : name,
        titles: languages[id],
      ),
  };
}

final RegExp _firstWord = RegExp(r'^\s*([A-Z]{2,8})\s*[-|:]\s*');
final RegExp _codeAtEnd = RegExp(
  r'^(.*?)\s*[\[(|]\s*([A-Z]{2,5}|MULTI[A-Z-]*)\s*[\])|]?\s*$',
);

TitleCategory _readCategory(
  String name, {
  required String rest,
  required String? titles,
}) {
  final read = readTitleCategory(rest);
  if (read.code != null) return read;
  final end = _codeAtEnd.firstMatch(rest);
  final code = end?[2];
  if (code != null && (languageOfCode(code) != null || rest != name)) {
    return readTitleCategory('[$code] ${end![1]}');
  }
  final label = foldedLabel(rest);
  return read.withGuess(
    languageOfWords(read.words) ??
        titles ??
        _languageOfPlace(placesIn(label).countries.firstOrNull) ??
        (_english.hasMatch(label) ? 'en' : null),
  );
}

final RegExp _english = RegExp(r'\bENGLISH\b');

/// The language of the country [place], as `placesIn` writes it.
String? _languageOfPlace(String? place) => switch (place) {
  null || 'CH' || 'BE' || 'CA' => null,
  'QC' => 'fr',
  'SE' => 'sv',
  'ARB' || 'EG' || 'TN' || 'DZ' || 'SY' || 'LB' || 'IQ' => 'ar',
  'MX' || 'AR' || 'CO' || 'LA' => 'es',
  'SO' => 'so',
  _ => languageOfCode(place),
};
