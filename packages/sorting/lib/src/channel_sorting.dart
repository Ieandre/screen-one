import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_sorting/src/categories.dart';
import 'package:screen_one_sorting/src/data/house_channels.dart';
import 'package:screen_one_sorting/src/genres.dart';
import 'package:screen_one_sorting/src/matches.dart';
import 'package:screen_one_sorting/src/names.dart';
import 'package:screen_one_sorting/src/references.dart';
import 'package:screen_one_sorting/src/similarity.dart';
import 'package:screen_one_sorting/src/text.dart';

/// The live channels once sorted, and what the sorting did.
final class SortingResult {
  /// Creates the result of a sorting.
  const new({required this.channels, required this.summary});

  /// The channels, in the order the provider first lists them.
  final List<SortedChannel> channels;

  /// What the sorting did, for the screen that shows it.
  final SortingSummary summary;
}

/// What the sorting did with the provider's entries.
final class SortingSummary {
  /// Creates the summary.
  const new({
    required this.entries,
    required this.categories,
    required this.separators,
    required this.junk,
    required this.typos,
    required this.missingTnt,
  });

  /// The provider's entries.
  final int entries;

  /// The provider's categories that hold entries.
  final int categories;

  /// Decorations listed as channels, left out.
  final int separators;

  /// Entries that are not channels, left out.
  final int junk;

  /// Channels whose names differed by a typo, gathered.
  final int typos;

  /// The channels of French digital terrestrial television that the
  /// provider lacks: their number stays free.
  final List<HouseChannel> missingTnt;
}

/// Variants of names found in real lists, by country: the key of the
/// variant, then the dictionary name it stands for.
const _aliases = {
  'FR': {
    '13emerue': '13e Rue',
    '13emeruee': '13e Rue',
    'nationalgeo': 'National Geographic',
    'rmcsports1': 'RMC Sport 1',
    'rmcsports2': 'RMC Sport 2',
    'rmcsports3': 'RMC Sport 3',
    'rmcsports4': 'RMC Sport 4',
    'canalplus360': 'Canal+ Sport 360',
    'canalpluscinema': 'Canal+ Cinéma(s)',
    'franceinfo': 'franceinfo',
    'bfmtv': 'BFMTV',
    'tv5monde': 'TV5Monde',
    'euronewsfrench': 'Euronews',
    'i24news': 'i24NEWS',
    'lcp100': 'LCP',
    'piwiplus': 'Piwi+',
    'cineplusoocs': 'Ciné+ OCS',
    'ocsgeants': 'OCS Géants',
    'sciencetvie': 'Science & Vie TV',
    'toutelhistoire': "Toute l'Histoire",
    'ushuaiatv': 'Ushuaïa TV',
    'ushuaia': 'Ushuaïa TV',
    'comedieplus': 'Comédie+',
    'nickelodeon': 'Nickelodeon',
    'nickelodeonjunior': 'Nickelodeon Junior',
    'nickelodeonteen': 'Nickelodeon Teen',
    'planeteplus': 'Planète+',
    'planetepluscrime': 'Planète+ Crime',
    'planeteplusaventure': 'Planète+ Aventure',
    'rmcdecouverte': 'RMC Découverte',
    'mtvfrance': 'MTV',
    'scifi': 'Syfy',
    'tf1seriesfilm': 'TF1 Séries Films',
    'tcmcinema': 'TCM Cinéma',
    'lequipe': 'L’Équipe',
    'publicsenat': 'Public Sénat',
  },
};

/// The house dictionary, by country and name key.
final Map<(String, String), HouseChannel> _house = {
  for (final channel in houseChannels)
    (channel.country, nameKey(channel.name)): channel,
};

/// The prefix of the feeds for the French West Indies.
const _caribbeanPrefix = 'FR-CAR';

final RegExp _eventSlot = pattern(
  r'\b(EVENTS?|PPV|LIVE ONLY|DIRECT|COURT|FIXTURES)\b\s*\d*|\bLIVE\s+\d+$',
  ignoreCase: true,
);
final RegExp _numberedSlot = pattern(r'\s\d{2,3}$');
final _digits = RegExp(r'\d+');

/// The entries of one channel, as they are gathered.
final class _Channel {
  new(
    this.key,
    this.country,
    this.base,
    this.caribbean,
    this.first,
    this.kind,
    this.number,
  );

  final (String, String) key;
  final String country;
  final String base;
  final bool caribbean;

  /// The category of the first entry: it sets the genre and subgroup.
  final CategoryInfo first;
  ChannelGenre? kind;
  final int? number;
  final entries = <(LiveEntry, EntryName)>[];
  final categoryIds = <String>[];
  final categoryNames = <String>[];
  final guideIds = <String>[];
  final infos = <String>[];

  void absorb(_Channel other) {
    entries.addAll(other.entries);
    guideIds.addAll(other.guideIds);
    infos.addAll(other.infos);
    _addNew(categoryNames, other.categoryNames);
    _addNew(categoryIds, other.categoryIds);
  }
}

void _addNew(List<String> list, Iterable<String> items) {
  for (final item in items) {
    if (!list.contains(item)) list.add(item);
  }
}

/// Sorts the live channels of a provider: one channel for all its
/// versions, under a clean name, with its country, genre and subgroup, and
/// the match it announces.
///
/// It reproduces the prototype in `outils/rangement/rangement.py`, checked
/// on the test list. Run it away from the interface: a list of 30,000
/// entries takes about a second.
SortingResult sortChannels({
  required List<CatalogCategory> categories,
  required List<LiveEntry> entries,
  required MatchClocks clocks,
  ReferenceChannels? references,
}) {
  final infos = <String, CategoryInfo>{
    for (final category in categories) category.id: readCategory(category.name),
  };
  final unknown = readCategory('');
  final found = <(String, String), _Channel>{};
  var separators = 0;
  var junk = 0;
  for (final entry in entries) {
    final category = infos[entry.categoryId] ?? unknown;
    final raw = entry.name;
    if (category.junk || accountInformation.hasMatch(raw)) {
      junk++;
      continue;
    }
    if (separator.hasMatch(raw)) {
      separators++;
      continue;
    }
    final name = readEntryName(raw);
    if (name.base.isEmpty) {
      junk++;
      continue;
    }
    final categoryGenre = name.prefix == 'XXX'
        ? ChannelGenre.adult
        : category.genre;
    final caribbean = name.prefix == _caribbeanPrefix;
    final eventSlot =
        name.info.isNotEmpty ||
        name.eventOnly ||
        _eventSlot.hasMatch(name.base) ||
        category.eventLike && _numberedSlot.hasMatch(name.base);
    final kind = categoryGenre == ChannelGenre.nonStop || name.loop
        ? ChannelGenre.nonStop
        : categoryGenre == ChannelGenre.adult
        ? ChannelGenre.adult
        : eventSlot &&
              (categoryGenre == null ||
                  categoryGenre == ChannelGenre.sports ||
                  categoryGenre == ChannelGenre.events)
        ? ChannelGenre.events
        : null;
    final key = (
      category.country,
      nameKey(name.base) + (caribbean ? '|car' : ''),
    );
    final channel = found[key] ??= _Channel(
      key,
      category.country,
      name.base,
      caribbean,
      CategoryInfo(
        name: category.name,
        country: category.country,
        genre: categoryGenre,
        subgroup: category.subgroup,
      ),
      kind,
      entry.number,
    );
    channel.entries.add((entry, name));
    _addNew(channel.categoryNames, [category.name]);
    if (entry.categoryId case final id?) _addNew(channel.categoryIds, [id]);
    if (entry.guideId case final guideId? when guideId.isNotEmpty) {
      channel.guideIds.add(guideId);
    }
    if (name.info.isNotEmpty) channel.infos.add(name.info);
    if (kind == ChannelGenre.events) channel.kind = ChannelGenre.events;
  }
  final typos = _gatherTypos(found);
  final sorted = <_Sorted>[];
  final byName = <(String, String), _Sorted>{};
  for (final channel in found.values) {
    final item = _sort(channel, references ?? ReferenceChannels.none, clocks);
    final same = byName[(item.channel.country, item.shownName)];
    if (same == null) {
      byName[(item.channel.country, item.shownName)] = item;
      sorted.add(item);
    } else {
      same.absorb(item);
    }
  }
  _dropSmallSubgroups(sorted);
  final channels = [for (final item in sorted) item.build()];
  final tntFound = {for (final channel in channels) ?channel.tntNumber};
  return SortingResult(
    channels: channels,
    summary: SortingSummary(
      entries: entries.length,
      categories: {for (final entry in entries) entry.categoryId}.length,
      separators: separators,
      junk: junk,
      typos: typos,
      missingTnt: [
        for (final channel in _house.values)
          if (channel.tnt case final number? when !tntFound.contains(number))
            channel,
      ],
    ),
  );
}

/// Gathers two channels of one country whose names differ by a typo and
/// that share a guide identifier. Never two names whose numbers differ
/// (Sky Sport 1 and Sky Sport 2), nor a channel and its +1.
int _gatherTypos(Map<(String, String), _Channel> found) {
  final byGuide = <(String, String), List<(String, String)>>{};
  for (final channel in found.values) {
    for (final guideId in {for (final id in channel.guideIds) lower(id)}) {
      (byGuide[(channel.country, guideId)] ??= []).add(channel.key);
    }
  }
  var typos = 0;
  for (final keys in byGuide.values) {
    final present = [
      for (final key in {...keys})
        if (found.containsKey(key)) key,
    ];
    for (final (index, a) in present.indexed) {
      for (final b in present.skip(index + 1)) {
        final first = found[a];
        final second = found[b];
        if (first == null || second == null) continue;
        final (keyA, keyB) = (a.$2, b.$2);
        if (keyA.contains('plus1') ||
            keyB.contains('plus1') ||
            first.caribbean != second.caribbean) {
          continue;
        }
        if (!_sameNumbers(keyA, keyB) || similarity(keyA, keyB) < 0.9) {
          continue;
        }
        first.absorb(found.remove(b)!);
        typos++;
      }
    }
  }
  return typos;
}

bool _sameNumbers(String a, String b) {
  List<int> numbers(String text) => [
    for (final match in _digits.allMatches(text)) int.parse(match[0]!),
  ];
  final (first, second) = (numbers(a), numbers(b));
  if (first.length != second.length) return false;
  for (var i = 0; i < first.length; i++) {
    if (first[i] != second[i]) return false;
  }
  return true;
}

/// A channel being sorted.
final class _Sorted {
  new(this.channel, this.shownName, this.genre, this.subgroup);

  final _Channel channel;

  /// The name, with the region of a Caribbean feed: two channels of one
  /// country with the same shown name are one.
  final String shownName;
  String name = '';
  ChannelGenre genre;
  ChannelSubgroup? subgroup;
  int? tnt;
  ChannelEvent? event;
  final extra = <_Channel>[];

  void absorb(_Sorted other) {
    extra
      ..add(other.channel)
      ..addAll(other.extra);
    event ??= other.event;
    tnt ??= other.tnt;
  }

  SortedChannel build() {
    final all = [channel, ...extra];
    final versions = [
      for (final part in all)
        for (final (entry, name) in part.entries) (entry, name),
    ];
    final order = [for (var i = 0; i < versions.length; i++) i]
      ..sort((a, b) {
        final (_, nameA) = versions[a];
        final (_, nameB) = versions[b];
        final quality = nameA.quality.index.compareTo(nameB.quality.index);
        if (quality != 0) return quality;
        if (nameA.backup != nameB.backup) return nameA.backup ? 1 : -1;
        return a.compareTo(b);
      });
    final categoryIds = <String>[];
    final guideIds = <String>[];
    for (final part in all) {
      _addNew(categoryIds, part.categoryIds);
      _addNew(guideIds, [
        for (final (entry, _) in part.entries) ?entry.guideId,
      ]);
    }
    guideIds.removeWhere((id) => id.isEmpty);
    final best = versions[order.first].$1;
    return SortedChannel(
      name: name,
      country: channel.country,
      genre: genre,
      subgroup: subgroup,
      versions: [
        for (final index in order)
          ChannelVersion(
            streamId: versions[index].$1.streamId,
            quality: versions[index].$2.quality,
            backup: versions[index].$2.backup,
          ),
      ],
      categoryIds: categoryIds,
      guideIds: guideIds,
      tntNumber: tnt,
      providerNumber: channel.number,
      logo: best.logo ?? versions.map((v) => v.$1.logo).nonNulls.firstOrNull,
      event: event,
      caribbeanFeed: channel.caribbean,
    );
  }
}

/// Names, genre, subgroup, match and TNT number of a gathered channel.
_Sorted _sort(
  _Channel channel,
  ReferenceChannels references,
  MatchClocks clocks,
) {
  final country = channel.country;
  final french = frenchSpeaking.contains(country);
  final house = channel.caribbean ? null : _houseChannel(channel);
  final guideIds = [for (final id in channel.guideIds) lower(id)];
  final reference = house == null
      ? references.find(channel.base, country, guideIds)
      : null;
  final kind = channel.kind;
  final name =
      house?.name ??
      (reference != null && kind == null
          ? reference.name
          : smartCase(channel.base, french: french));
  // The prototype reads the name with the region of a Caribbean feed.
  final shown = channel.caribbean ? '$name (Antilles)' : name;
  final categoryGenre = channel.first.genre;
  var genre =
      kind ??
      house?.genre ??
      (categoryGenre != null && categoryGenre != ChannelGenre.events
          ? categoryGenre
          : null) ??
      genreOfName(shown) ??
      (reference != null && reference.categories.isNotEmpty
          ? referenceGenres[reference.categories.first] ?? ChannelGenre.other
          : null) ??
      (categoryGenre == ChannelGenre.events ? ChannelGenre.sports : null) ??
      ChannelGenre.other;
  if (channel.caribbean) genre = ChannelGenre.regional;
  final simple = simplify(shown);
  final categorySubgroup = country == Regions.international
      ? channel.first.subgroup
      : null;
  ChannelSubgroup? brandOfEvent() =>
      categorySubgroup ?? _brand(eventBrand(shown, french: french));
  var subgroup = switch (genre) {
    ChannelGenre.events => brandOfEvent(),
    ChannelGenre.sports => sportsBrand(simple),
    ChannelGenre.nonStop =>
      kind == ChannelGenre.nonStop &&
              channel.categoryNames.any(
                (category) => upper(category).contains('ON DEMAND'),
              )
          ? const ChannelSubgroup.named(SubgroupName.series)
          : nonStopBrand(simple),
    ChannelGenre.regional =>
      channel.caribbean
          ? const ChannelSubgroup.named(SubgroupName.overseas)
          : otherBrand(genre, simple) ??
                const ChannelSubgroup.named(SubgroupName.local),
    _ => otherBrand(genre, simple),
  };
  if (country == Regions.international &&
      (genre == ChannelGenre.sports || genre == ChannelGenre.other) &&
      categorySubgroup != null) {
    subgroup = categorySubgroup;
  }
  ChannelEvent? event;
  for (final info in channel.infos) {
    event = readMatch(info, clocks);
    if (event != null) break;
  }
  if (event != null && genre != ChannelGenre.events) {
    genre = ChannelGenre.events;
    subgroup = brandOfEvent();
  }
  final tnt =
      house != null &&
          house.country == 'FR' &&
          !channel.key.$2.contains('plus1')
      ? house.tnt
      : null;
  return _Sorted(channel, shown, genre, subgroup)
    ..name = name
    ..tnt = tnt
    ..event = event;
}

ChannelSubgroup? _brand(String name) =>
    name.isEmpty ? null : ChannelSubgroup.brand(name);

HouseChannel? _houseChannel(_Channel channel) {
  final key = nameKey(channel.base);
  final alias = _aliases[channel.country]?[key];
  return _house[(channel.country, key)] ??
      (alias == null ? null : _house[(channel.country, nameKey(alias))]);
}

/// Subgroups of a single channel are dropped, except in regions: a
/// subgroup is there to split a big genre.
void _dropSmallSubgroups(List<_Sorted> sorted) {
  final sizes = <(String, ChannelGenre, ChannelSubgroup), int>{};
  for (final item in sorted) {
    if (item.subgroup case final subgroup?) {
      final key = (item.channel.country, item.genre, subgroup);
      sizes[key] = (sizes[key] ?? 0) + 1;
    }
  }
  for (final item in sorted) {
    final subgroup = item.subgroup;
    if (subgroup != null &&
        item.genre != ChannelGenre.regional &&
        sizes[(item.channel.country, item.genre, subgroup)]! < 2) {
      item.subgroup = null;
    }
  }
}
