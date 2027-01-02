import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_sorting/src/categories.dart';
import 'package:screen_one_sorting/src/data/house_channels.dart';
import 'package:screen_one_sorting/src/names.dart';
import 'package:screen_one_sorting/src/place_names.dart';
import 'package:screen_one_sorting/src/text.dart';

/// How one list of live channels writes its categories and its names,
/// learned from the whole list: no two providers write alike, and the same
/// code is Sweden in one list and Serbia in the next.
///
/// The country of a category comes from, the surest first:
/// 1. the words of its name (« `[SE] SERBIA` » is not Sweden);
/// 2. its code, as the other categories of the list use it, then as most
///    lists do, unless its channels say otherwise;
/// 3. its channels: their identifiers in the guide, their own prefixes and
///    the main channels that only one country has.
/// When these disagree, the category is of no country rather than of a
/// wrong one.
final class ListReading {
  new _(this._categories, this._prefixes, this._meanings, this._segments);

  /// Learns how the list of [entries] in [categories] is written.
  factory of(List<CatalogCategory> categories, List<LiveEntry> entries) {
    final prefixes = _recurringPrefixes(entries);
    final segments = _recurringSegments(entries);
    final reading = ListReading._({}, prefixes, {}, segments);
    final labels = {
      for (final category in categories)
        category.id: _Label.read(category.name, _spacedCodes(categories)),
    };
    final contents = <String, _Content>{};
    for (final entry in entries) {
      final label = labels[entry.categoryId];
      if (label == null || label.known != null) continue;
      final name = reading.readName(entry.name);
      reading._names[entry.name] = name;
      (contents[entry.categoryId!] ??= _Content()).add(name, entry);
    }
    reading._meanings.addAll(_meaningsOfPrefixes(labels, contents));
    final codes = _meaningsOfCodes(labels);
    for (final MapEntry(key: id, value: label) in labels.entries) {
      reading._categories[id] =
          label.known ??
          label.withCountry(
            label.country ??
                _countryOf(label.code, contents[id], codes, reading._meanings),
          );
    }
    return reading;
  }

  final Map<String, CategoryInfo> _categories;
  final Set<String> _prefixes;

  /// The country of each prefix of the entries, where the list shows it.
  final Map<String, String?> _meanings;
  final Set<String> _segments;

  /// The names read while learning: the sorting asks for them again.
  final Map<String, EntryName> _names = {};

  /// What the category [id] says.
  CategoryInfo category(String? id) => _categories[id] ?? _noCategory;

  /// Whether the category [id] leaves its entries to tell their country: one
  /// of a theme (« VIP | UEFA PPV ») is of none, whatever they say.
  bool leavesCountry(String? id) {
    final info = category(id);
    return info.country == Regions.international &&
        info.genre != ChannelGenre.adult &&
        !_knownForm.hasMatch(upper(info.name));
  }

  static final CategoryInfo _noCategory = _Label.read(
    '',
    const {},
  ).withCountry(null);

  /// Reads the name of an entry, whatever way the list writes its prefix.
  EntryName readName(String raw) =>
      _names.remove(raw) ?? readEntryName(_canonical(raw));

  /// The country of an entry whose category tells none: its prefix, unless
  /// the category has the same and could not tell, else its identifier in
  /// the guide.
  String? countryOf(EntryName name, LiveEntry entry) {
    final prefix = name.prefix;
    if (prefix.isNotEmpty && !_undecided(prefix, entry.categoryId)) {
      final country = _meaningOf(prefix, _meanings);
      if (country != null) return country;
    }
    return countryOfGuideId(entry.guideId);
  }

  bool _undecided(String prefix, String? categoryId) {
    final name = _categories[categoryId]?.name;
    return name != null && _Label.read(name, const {}).code == prefix;
  }

  /// [raw] with its prefix before a bar (« `[FR] TF1` » and « FR - TF1 » give
  /// « FR| TF1 »), its quality as a plain word, and the match it announces
  /// between brackets.
  String _canonical(String raw) {
    var text = plainLetters(raw.trim());
    if (_segments.isNotEmpty && text.contains('|')) {
      final parts = text.split('|');
      final telling = [
        for (final part in parts)
          if (!_segments.contains(part.trim())) part,
      ];
      if (telling.isNotEmpty && telling.length < parts.length) {
        text = telling.join('|').trim();
      }
    }
    text = text.replaceFirst(_noEvent, ' ').trim();
    var quality = '';
    var prefix = '';
    for (var round = 0; round < 3; round++) {
      final match = _lead.firstMatch(text);
      if (match == null) break;
      final (lead, enclosed) = _leadOf(match);
      if (_qualityLead.hasMatch(lead)) {
        quality = lead == '4K' || lead.endsWith('K') ? ' UHD' : ' $lead';
      } else if (enclosed || prefix.isEmpty && _prefixes.contains(lead)) {
        if (!_prefixes.contains(lead) && countryOfCode(lead) == null) break;
        // « CA[FR] TVA »: the country comes first, then the language.
        if (prefix.isEmpty) prefix = lead;
      } else {
        break;
      }
      text = text.substring(match.end);
    }
    text = text
        .replaceAllMapped(_joinedQualities, (match) => match[2]!)
        .replaceAllMapped(_qualityPlus, (match) => match[1]!)
        .replaceFirst(_eventOnly, ' [EVENT ONLY]')
        .replaceAllMapped(_dashedBackup, (match) => '(BK${match[1]})')
        .replaceFirstMapped(_announced, (match) {
          final title = match[2]!.trim();
          final name = match[1]!.trim();
          return title.isEmpty ? name : '$name [$title ${match[3]}]';
        })
        .replaceFirstMapped(_wholeInParentheses, (match) => match[1]!);
    return '${prefix.isEmpty ? '' : '$prefix| '}$text$quality';
  }
}

// « [FR] TF1 », « |FR| TF1 », « (AU) ESPN », « FR - TF1 », « FR: TF1 »,
// « 4K| TF1 », « FR ▎TF1 ».
final RegExp _lead = RegExp(
  r'^\s*(?:\[\s*([A-Za-z0-9+/_-]{1,8})\s*\]|\|\s*([A-Za-z0-9+/_-]{1,8})\s*\|'
  r'|\(\s*([A-Z]{2,3})\s*\)'
  r'|([A-Z0-9][A-Z0-9+/_-]{1,7}?)\s*(?:[|▎│┃•»:]+|[-–—](?=\s)|(?=\[[A-Z]{2,3}\])))'
  r'\s*[-:|]*\s*',
);
final RegExp _qualityLead = RegExp(r'^(?:4K|8K|16K|UHD|FHD|HD|SD|HEVC)$');

/// The prefix that [match] found, and whether it was between brackets.
(String, bool) _leadOf(RegExpMatch match) {
  final enclosed = match[1] ?? match[2] ?? match[3];
  return (upper(enclosed ?? match[4]!), enclosed != null);
}

/// A prefix seen fewer times is taken for a word of the name.
const _minimumPrefixes = 3;

Set<String> _recurringPrefixes(List<LiveEntry> entries) {
  final sure = <String, int>{};
  final unsure = <String, int>{};
  var countries = 0;
  for (final entry in entries) {
    final match = _lead.firstMatch(plainLetters(entry.name));
    if (match == null) continue;
    final (lead, enclosed) = _leadOf(match);
    final ofCountry = countryOfCode(lead) != null;
    if (ofCountry && !enclosed) countries++;
    final counts = enclosed || ofCountry ? sure : unsure;
    counts[lead] = (counts[lead] ?? 0) + 1;
  }
  return {
    for (final MapEntry(:key, :value) in <MapEntry<String, int>>[
      ...sure.entries,
      // « NHL - 12 » is a name, unless the list starts its names so: most
      // of them have the code of a country there.
      if (countries * 2 > entries.length) ...unsure.entries,
    ])
      if (value >= _minimumPrefixes) key,
  };
}

/// Texts that many names repeat between bars, such as « | 8K EXCLUSIVE | »:
/// too long for a prefix, they tell nothing.
Set<String> _recurringSegments(List<LiveEntry> entries) {
  final counts = <String, int>{};
  for (final entry in entries) {
    final parts = entry.name.split('|');
    if (parts.length < 3) continue;
    for (final part in parts) {
      final text = part.trim();
      if (text.length > 8) counts[text] = (counts[text] ?? 0) + 1;
    }
  }
  return {
    for (final MapEntry(:key, :value) in counts.entries)
      if (value >= 10 && !separator.hasMatch(key)) key,
  };
}

final RegExp _noEvent = RegExp(
  r'(?:^|\s)-?\s*NO EVENT STREAMING(?: NOW)?\s*-?\s*\|?',
);
final RegExp _joinedQualities = RegExp(
  r'\b((?:HDR|UHD|FHD|HD|4K|8K)/)+(4K|8K|UHD|FHD|HD)\b',
);
final RegExp _qualityPlus = RegExp(r'\b(UHD|FHD|HD)\+(?=\s|$)');
final RegExp _eventOnly = RegExp(
  r'\s*[\[(](?:EVENTS?-ONLY|LIVE ?EVENT|SOLO-EVENTOS)[\])]',
  caseSensitive: false,
);
final RegExp _dashedBackup = RegExp(
  r'\((?:BK|BACKUP)-(\d+)\)',
  caseSensitive: false,
);
final RegExp _announced = RegExp(
  r'^([^|\[\]]+)\|([^|\[\]]*)(\(\d{4}-\d{2}-\d{2} \d{2}:\d{2}(?::\d{2})?\))\s*$',
);
final RegExp _wholeInParentheses = RegExp(r'^\(([^()]+)\)(?=\s*(?:\[|$))');

/// The codes that categories write before a space (« FR SPORTS »), when
/// enough of them do: « NO SIGNAL » is not Norway.
Set<String> _spacedCodes(List<CatalogCategory> categories) {
  final counts = <String, int>{};
  for (final category in categories) {
    final code = _spacedCode.firstMatch(foldedLabel(category.name))?[1];
    if (code != null && countryOfCode(code) != null) {
      counts[code] = (counts[code] ?? 0) + 1;
    }
  }
  return {
    for (final MapEntry(:key, :value) in counts.entries)
      if (value >= _minimumPrefixes) key,
  };
}

final RegExp _spacedCode = RegExp(r'^([A-Z]{2,4})\s+(?=\S)');
final RegExp _codeFirst = RegExp(
  r'^[^A-Z0-9\[(|]*(?:\[\s*([A-Z-]{2,6})\s*\]|\(\s*([A-Z-]{2,6})\s*\)'
  r'|\|\s*([A-Z-]{2,6})\s*\||([A-Z]{2,4})\s*(?:[|▎│┃•»:/]|[-–—](?=\s)))\s*',
);
final RegExp _codeLast = RegExp(
  r'\s*(?:\[\s*([A-Z]{2,4})\s*\]|\(\s*([A-Z]{2,4})\s*\)|[|▎│┃•:]\s*([A-Z]{2,3}))'
  r'\s*$',
);

/// The prefixes of `readCategory`, that tell a continent or a theme.
final RegExp _knownForm = RegExp(r'^(?:EU|AM|AS|AR|AF|VIP|BAB|XX|24/7)\s*\|');

/// What the name of a category says by itself.
final class _Label {
  new(this.name, {this.known, this.code, this.country, this.left = ''});

  factory read(String name, Set<String> spacedCodes) {
    final canonical = readCategory(name);
    if (canonical.junk || _knownForm.hasMatch(upper(name.trim()))) {
      return _Label(canonical.name, known: canonical);
    }
    var label = foldedLabel(name);
    String? code;
    final first = _codeFirst.firstMatch(label);
    if (first != null) {
      final found = first[1] ?? first[2] ?? first[3] ?? first[4]!;
      // « TV: FAVORIS » has no code, « [EXSP] SPORTS » has an unknown one.
      if (first[4] == null || countryOfCode(found) != null) {
        code = found;
        label = label.substring(first.end);
      }
    } else if (_spacedCode.firstMatch(label) case final spaced?
        when spacedCodes.contains(spaced[1])) {
      code = spaced[1];
      label = label.substring(spaced.end);
    }
    if (code == null) {
      if (_codeLast.firstMatch(label) case final last?) {
        final found = last[1] ?? last[2] ?? last[3]!;
        if (countryOfCode(found) != null) {
          code = found;
          label = label.substring(0, last.start);
        }
      } else if (countryOfCode(label) != null) {
        (code, label) = (label, '');
      }
    }
    final (:countries, :left) = placesIn(label);
    return _Label(
      canonical.name,
      code: code,
      country: _named(countries, code),
      left: left,
    );
  }

  final String name;

  /// What `readCategory` makes of it, when it is of the form it knows.
  final CategoryInfo? known;
  final String? code;

  /// The country its words name.
  final String? country;

  /// Its words, without the country.
  final String left;

  CategoryInfo withCountry(String? country) {
    final genre = left.isEmpty ? null : genreIn(left, _genres) ?? genreIn(left);
    return CategoryInfo(
      name: name,
      country: genre == ChannelGenre.adult
          ? Regions.international
          : country ?? Regions.international,
      genre: genre,
      eventLike: eventLike.hasMatch(left),
      countryOnly:
          country != null && left.replaceAll(_picture, '').trim().isEmpty,
    );
  }
}

/// The regions that hold the countries of their continent.
const Map<String, Continent> _regions = {
  Regions.arabWorld: Continent.arabWorld,
  Regions.africa: Continent.africa,
  'LA': Continent.americas,
  'CB': Continent.americas,
};

/// The country among those that a label names: the first one, unless it is
/// a region and [code] stands for another (« `[FR] FRANÇAIS CARAÏBES` »).
String? _named(List<String> countries, String? code) {
  if (countries.isEmpty) return null;
  // « [CA] FRANÇAIS » is Quebec.
  if (code == 'CA' && countries.first == 'FR') return 'QC';
  final meant = code == null ? null : countryOfCode(code);
  return _regions.containsKey(countries.first) && countries.contains(meant)
      ? meant
      : countries.first;
}

/// What the entries of a category say of its country.
final class _Content {
  final prefixes = <String, int>{};
  final votes = <String, int>{};
  int entries = 0;

  void add(EntryName name, LiveEntry entry) {
    entries++;
    if (name.prefix.isNotEmpty) {
      prefixes[name.prefix] = (prefixes[name.prefix] ?? 0) + 1;
    }
    final country =
        countryOfGuideId(entry.guideId) ?? _onlyCountryOf[nameKey(name.base)];
    if (country != null) votes[country] = (votes[country] ?? 0) + 1;
  }

  /// The country that most of the entries tell, if enough do. The
  /// [meanings] of their prefixes count, except for [code], the one of the
  /// category itself.
  String? country(Map<String, String?> meanings, String? code) {
    final all = {...votes};
    for (final MapEntry(key: prefix, value: count) in prefixes.entries) {
      if (prefix == code) continue;
      final country = _meaningOf(prefix, meanings);
      if (country != null) all[country] = (all[country] ?? 0) + count;
    }
    if (all.isEmpty) return null;
    final best = all.entries.reduce((a, b) => b.value > a.value ? b : a);
    final total = all.values.reduce((a, b) => a + b);
    return best.value >= 3 &&
            best.value * 10 >= total * 6 &&
            best.value * 5 >= entries
        ? best.key
        : null;
  }
}

/// The main channels that the dictionary knows in one country only.
final Map<String, String> _onlyCountryOf = () {
  final countries = <String, Set<String>>{};
  for (final channel in houseChannels) {
    (countries[nameKey(channel.name)] ??= {}).add(channel.country);
  }
  return {
    for (final MapEntry(:key, :value) in countries.entries)
      if (value.length == 1) key: value.single,
  };
}();

String? _meaningOf(String prefix, Map<String, String?> meanings) =>
    meanings.containsKey(prefix)
    ? meanings[prefix]
    : countryOfCode(prefix) ?? countryOfCode(prefix.split('-').first);

/// The country of each prefix of the entries, from the categories whose
/// words name one: null for a prefix that several countries share.
Map<String, String?> _meaningsOfPrefixes(
  Map<String, _Label> labels,
  Map<String, _Content> contents,
) {
  final counts = <String, Map<String, int>>{};
  for (final MapEntry(key: id, value: content) in contents.entries) {
    final country = labels[id]?.country;
    if (country == null) continue;
    for (final MapEntry(key: prefix, value: count)
        in content.prefixes.entries) {
      final of = counts[prefix] ??= {};
      of[country] = (of[country] ?? 0) + count;
    }
  }
  return {
    for (final MapEntry(key: prefix, value: of) in counts.entries)
      prefix: _agreed(of, countryOfCode(prefix)),
  };
}

/// The country that [counts] agree on. When they do not, [usual] if it is
/// one of them or a region that holds them, else none.
String? _agreed(Map<String, int> counts, String? usual) {
  final total = counts.values.reduce((a, b) => a + b);
  if (_holdsAll(usual, counts.keys)) return usual;
  for (final MapEntry(key: country, value: count) in counts.entries) {
    if (count * 5 >= total * 4) return country;
  }
  return counts.containsKey(usual) ? usual : null;
}

/// Whether [region] is a region, and each of [countries] is in it.
bool _holdsAll(String? region, Iterable<String> countries) {
  final continent = _regions[region];
  return continent != null &&
      countries.every((country) => continents[country] == continent);
}

/// The countries named by the categories of each code. A few exceptions
/// among many categories that name none are left out: « `[UK] IRELAND` » does
/// not change what « `[UK] SPORTS` » means.
Map<String, Set<String>> _meaningsOfCodes(Map<String, _Label> labels) {
  final meanings = <String, Set<String>>{};
  final named = <String, int>{};
  final silent = <String, int>{};
  for (final label in labels.values) {
    final code = label.code;
    if (code == null) continue;
    final counts = label.country == null ? silent : named;
    counts[code] = (counts[code] ?? 0) + 1;
    if (label.country case final country?) {
      (meanings[code] ??= {}).add(country);
    }
  }
  return meanings
    ..removeWhere((code, _) => named[code]! * 3 <= (silent[code] ?? 0));
}

/// The country of a category whose words name none.
String? _countryOf(
  String? code,
  _Content? content,
  Map<String, Set<String>> codes,
  Map<String, String?> meanings,
) {
  var told = content?.country(meanings, code);
  // The channels of the whole Arab world come from a few of its countries.
  if (continents[told] == Continent.arabWorld) told = Regions.arabWorld;
  if (code == null) return told;
  final usual = countryOfCode(code);
  final learned = codes[code] ?? const {};
  if (learned.isEmpty || learned.contains(usual)) {
    // The list uses the code as others do, or says nothing of it.
    if (usual != null) return usual;
    return told;
  }
  if (_holdsAll(usual, learned)) return usual;
  if (usual == 'CA' && learned.single == 'QC') return usual;
  // « [CR] » is Croatia here, and Costa Rica elsewhere: a category that has
  // only the code may be neither.
  return told;
}

final RegExp _guideDomain = RegExp(r'\.([a-z]{2})(?:@.*)?$');

/// The country that an identifier of the guide ends with (« TF1.fr »).
String? countryOfGuideId(String? guideId) {
  if (guideId == null || guideId.isEmpty) return null;
  final code = _guideDomain.firstMatch(guideId.toLowerCase())?[1];
  return code == null ? null : countryOfDomain(code.toUpperCase());
}

/// What a category says besides its country without telling a genre.
final RegExp _picture = RegExp(
  r'\b(?:4K|8K|16K|UHD|FHD|HD|SD|HEVC|RAW|TV|VIP)\b|[^A-Z0-9]+',
);

/// The genres of categories in the languages of the lists, besides those
/// of `readCategory`.
final List<(RegExp, ChannelGenre)> _genres = [
  (pattern(r'XXX|18 ?\+|\+ ?18|ADULT'), ChannelGenre.adult),
  (pattern('PPV|EVENTOS?'), ChannelGenre.events),
  (pattern('24/7'), ChannelGenre.nonStop),
  (
    pattern(
      r'\bINFOS?\b|ACTUALITE|NOTICIAS|NACHRICHTEN|INFORMACJE|NOTIZIE|NIEUWS',
    ),
    ChannelGenre.news,
  ),
  (
    pattern(
      'JEUNESSE|CHILDREN|ANIMATION|NINOS|CRIANCAS|BAMBINI|KINDER|DZIECI|'
      r'\bBARN\b|DETI|COPII',
    ),
    ChannelGenre.kids,
  ),
  (
    pattern(r'DEPORTE|SPORTOWE|FUTBOL|SOCCER|FORMULA 1|\bLIG(?:A|UE)|LEAGUE'),
    ChannelGenre.sports,
  ),
  (
    pattern(r'\bFILMS?\b|FILMES|PELICULA|FILMOWE|FILMY|FILMOVI'),
    ChannelGenre.movies,
  ),
  (pattern(r'\bSERIES?\b|SERIALE|SERIEN'), ChannelGenre.series),
  (pattern(r'NATUUR|\bNATUR\b'), ChannelGenre.documentaries),
  (pattern('MUZYKA|RADIO'), ChannelGenre.music),
  (
    pattern('UNTERHALTUNG|ROZRYWKA|INTRATTENIMENTO'),
    ChannelGenre.entertainment,
  ),
  (pattern(r'LOCALS?\b|DOM-TOM|REGIONAL'), ChannelGenre.regional),
  (pattern('ALLGEMEIN|ALGEMEEN|OGOLNE|EMGERAL|EM GERAL'), ChannelGenre.general),
  (pattern('RELIGI|ISLAM|CHRETIEN'), ChannelGenre.other),
];
