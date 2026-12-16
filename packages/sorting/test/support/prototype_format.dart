import 'dart:convert';
import 'dart:io';

import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_sorting/screen_one_sorting.dart';
import 'package:screen_one_sorting/src/matches.dart';
import 'package:screen_one_sorting/src/text.dart';

// The output of the sorting in the format of tool/prototype_dump.py, to
// compare the port with the Python prototype.

/// The day the prototype reads the list: 7 December 2026, in Paris.
final prototypeNow = DateTime.utc(2026, 12, 7, 20, 47);

/// Midnight in Paris on that day: the prototype counts minutes from it.
final _parisMidnight = DateTime.utc(2026, 12, 6, 23);

/// A provider's list, in the files of the prototype.
typedef ProviderList = ({
  List<CatalogCategory> categories,
  List<LiveEntry> entries,
  ReferenceChannels references,
});

/// Reads a list folder: get_live_categories.json, get_live_streams.json
/// and the iptv-org channels in [references], or channels.json.
ProviderList readProviderList(String folder, {String? references}) {
  Object? read(String path) => jsonDecode(File(path).readAsStringSync());
  final categories = read('$folder/get_live_categories.json')! as List;
  final streams = read('$folder/get_live_streams.json')! as List;
  final channels = read(references ?? '$folder/channels.json')! as List;
  return (
    categories: [
      for (final json in categories.cast<Map<String, Object?>>())
        CatalogCategory(
          id: '${json['category_id']}',
          name: json['category_name']! as String,
          kind: CatalogKind.live,
        ),
    ],
    entries: [
      for (final json in streams.cast<Map<String, Object?>>())
        LiveEntry(
          streamId: (json['stream_id']! as num).toInt(),
          name: json['name']! as String,
          categoryId: json['category_id'] == null
              ? null
              : '${json['category_id']}',
          number: (json['num'] as num?)?.toInt(),
          guideId: json['epg_channel_id'] as String?,
        ),
    ],
    references: ReferenceChannels([
      for (final json in channels) ?ReferenceChannel.fromJson(json),
    ]),
  );
}

/// Sorts a list as the prototype does: on its day, with a server in UTC.
SortingResult sortLikePrototype(ProviderList list) => sortChannels(
  categories: list.categories,
  entries: list.entries,
  references: list.references,
  clocks: MatchClocks(now: prototypeNow),
);

const Map<ChannelGenre, String> _genres = {
  ChannelGenre.general: 'gen',
  ChannelGenre.news: 'info',
  ChannelGenre.sports: 'sport',
  ChannelGenre.movies: 'cine',
  ChannelGenre.series: 'series',
  ChannelGenre.kids: 'kids',
  ChannelGenre.documentaries: 'docs',
  ChannelGenre.music: 'music',
  ChannelGenre.entertainment: 'ent',
  ChannelGenre.regional: 'reg',
  ChannelGenre.events: 'event',
  ChannelGenre.nonStop: 'h24',
  ChannelGenre.other: 'other',
  ChannelGenre.adult: 'adult',
};

/// The prototype's French names of the subgroups that the screens
/// translate.
const Map<SubgroupName, String> _subgroupNames = {
  SubgroupName.football: 'Football',
  SubgroupName.latinSports: 'Sport latino',
  SubgroupName.asianSports: 'Sport asiatique',
  SubgroupName.multisport: 'Multisport',
  SubgroupName.olympics: 'Jeux olympiques',
  SubgroupName.formula1AndMotoGp: 'F1 et MotoGP',
  SubgroupName.christmas: 'Noël',
  SubgroupName.religious: 'Religieuses',
  SubgroupName.overseas: 'Outre-mer',
  SubgroupName.local: 'Locales',
  SubgroupName.series: 'Séries',
};

/// Brands the port writes without French words.
const _brandNames = {
  'RDS & TVA Sports': 'RDS et TVA Sports',
  'Play & VOO Sport': 'Play et VOO Sport',
  'France 3 Régions': 'France 3 régions',
  'BFM Régions': 'BFM régions',
};

const Map<ChannelQuality, String> _qualities = {
  ChannelQuality.uhd: '4K',
  ChannelQuality.fullHd: 'FHD',
  ChannelQuality.hd: 'HD',
  ChannelQuality.hevc: 'HEVC',
  ChannelQuality.sd: 'SD',
  ChannelQuality.unknown: 'Standard',
};

/// The result in the format of the prototype's dump.
Map<String, Object?> prototypeFormat(SortingResult result, ProviderList list) {
  final names = {for (final entry in list.entries) entry.streamId: entry.name};
  int? minutes(DateTime? time) => time?.difference(_parisMidnight).inMinutes;
  final channels = [
    for (final channel in result.channels)
      <String, Object?>{
        'name': channel.name + (channel.caribbeanFeed ? ' (Antilles)' : ''),
        'country': channel.country,
        'genre': _genres[channel.genre],
        'sub': switch (channel.subgroup) {
          null => '',
          BrandSubgroup(:final name) => _brandNames[name] ?? name,
          NamedSubgroup(:final name) => _subgroupNames[name],
        },
        'versions': [
          for (final quality in channel.qualities) _qualities[quality],
          if (channel.hasBackup) 'Secours',
        ],
        'tnt': channel.countryNumber ?? 0,
        'event': switch (channel.event) {
          null => null,
          final event => {
            'title': event.title,
            'competition': event.competition ?? '',
            'start': minutes(event.start),
            'end': minutes(event.end),
          },
        },
        'entries': [
          for (final version in channel.versions) names[version.streamId]!,
        ]..sort(compareCodePoints),
      },
  ]..sort(_byCountryAndName);
  final summary = result.summary;
  return {
    'summary': {
      'entries': summary.entries,
      'categories': summary.categories,
      'separators': summary.separators,
      'junk': summary.junk,
      'typos': summary.typos,
      'missingNumbered': [
        for (final channel in summary.missingNumbered) channel.name,
      ],
    },
    'channels': channels,
  };
}

/// French words to which the prototype gives back their accents in every
/// country, and the port only in French-speaking ones.
const _frenchAccents = {
  'Télévision': 'Television',
  'Télé': 'Tele',
  'Météo': 'Meteo',
  'Découverte': 'Decouverte',
  'Cinéma': 'Cinema',
  'Séries': 'Series',
  'Série': 'Serie',
  'Première': 'Premiere',
  'Écran': 'Ecran',
  'Équipe': 'Equipe',
  'Événements': 'Evenements',
  'Événement': 'Evenement',
};

/// [dump] without the accents that the port only gives in French-speaking
/// countries, so that both sides compare.
Map<String, Object?> withoutForeignAccents(Map<String, Object?> dump) {
  String plain(String text) {
    var out = text;
    for (final MapEntry(:key, :value) in _frenchAccents.entries) {
      out = out.replaceAll(pattern('\\b$key\\b'), value);
    }
    return out;
  }

  const french = {'FR', 'BE', 'CH', 'QC'};
  final channels = [
    for (final channel
        in (dump['channels']! as List).cast<Map<String, Object?>>())
      if (french.contains(channel['country']))
        channel
      else
        {
          ...channel,
          'name': plain(channel['name']! as String),
          'sub': plain(channel['sub']! as String),
        },
  ]..sort(_byCountryAndName);
  return {...dump, 'channels': channels};
}

/// What differs between the port's [port] and the prototype's [prototype],
/// both in the format of the prototype's dump: nothing when they match.
///
/// One difference is wanted: the prototype reads every US date in winter
/// time, the port in summer time when it applies, an hour earlier.
List<String> prototypeDifferences(
  Map<String, Object?> port,
  Map<String, Object?> prototype,
) {
  final differences = <String>[];
  final (portSummary, prototypeSummary) = (
    port['summary']! as Map,
    prototype['summary']! as Map,
  );
  for (final field in prototypeSummary.keys) {
    if (!_same(portSummary[field], prototypeSummary[field])) {
      differences.add(
        'summary $field: port ${portSummary[field]}, '
        'prototype ${prototypeSummary[field]}',
      );
    }
  }
  String key(Map<String, Object?> channel) =>
      (channel['entries']! as List).join('\n');
  Map<String, Map<String, Object?>> byEntries(Map<String, Object?> dump) => {
    for (final channel
        in (dump['channels']! as List).cast<Map<String, Object?>>())
      key(channel): channel,
  };
  final (portChannels, prototypeChannels) = (
    byEntries(port),
    byEntries(prototype),
  );
  for (final MapEntry(key: entries, value: expected)
      in prototypeChannels.entries) {
    final actual = portChannels[entries];
    final label = '${expected['country']} ${expected['name']}';
    if (actual == null) {
      differences.add('$label: gathered otherwise by the port');
      continue;
    }
    for (final field in expected.keys) {
      final (got, wanted) = (actual[field], expected[field]);
      if (_same(got, wanted)) continue;
      if (field == 'event' && _summerTimeShift(got, wanted)) continue;
      differences.add('$label: $field is $got, prototype $wanted');
    }
  }
  for (final entries in portChannels.keys) {
    if (!prototypeChannels.containsKey(entries)) {
      final channel = portChannels[entries]!;
      differences.add(
        '${channel['country']} ${channel['name']}: '
        'gathered otherwise by the prototype',
      );
    }
  }
  return differences;
}

/// Whether the event [port] is the event [prototype] an hour earlier,
/// because the prototype read a US date in summer time as winter time.
bool _summerTimeShift(Object? port, Object? prototype) {
  if (port is! Map || prototype is! Map) return false;
  final (start, wanted) = (port['start'], prototype['start']);
  if (start is! int || wanted is! int || start != wanted - 60) return false;
  if (port['end'] != (prototype['end']! as int) - 60) return false;
  final winterWall = _parisMidnight
      .add(Duration(minutes: wanted))
      .subtract(const Duration(hours: 5));
  return usEasternOffset(winterWall) == const Duration(hours: -4) &&
      _same(
        {...port, 'start': 0, 'end': 0},
        {...prototype, 'start': 0, 'end': 0},
      );
}

bool _same(Object? a, Object? b) {
  if (a is List && b is List) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (!_same(a[i], b[i])) return false;
    }
    return true;
  }
  if (a is Map && b is Map) {
    if (a.length != b.length) return false;
    return a.keys.every((key) => b.containsKey(key) && _same(a[key], b[key]));
  }
  return a == b;
}

int _byCountryAndName(Map<String, Object?> a, Map<String, Object?> b) {
  for (final field in ['country', 'name']) {
    final order = compareCodePoints(a[field]! as String, b[field]! as String);
    if (order != 0) return order;
  }
  final (entriesA, entriesB) = (
    (a['entries']! as List).cast<String>(),
    (b['entries']! as List).cast<String>(),
  );
  for (var i = 0; i < entriesA.length && i < entriesB.length; i++) {
    final order = compareCodePoints(entriesA[i], entriesB[i]);
    if (order != 0) return order;
  }
  return entriesA.length.compareTo(entriesB.length);
}

/// Compares two texts by code points, as Python sorts them.
int compareCodePoints(String a, String b) {
  final (runesA, runesB) = (a.runes.toList(), b.runes.toList());
  for (var i = 0; i < runesA.length && i < runesB.length; i++) {
    if (runesA[i] != runesB[i]) return runesA[i].compareTo(runesB[i]);
  }
  return runesA.length.compareTo(runesB.length);
}
