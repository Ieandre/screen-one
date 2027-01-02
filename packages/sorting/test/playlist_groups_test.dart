import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_sorting/screen_one_sorting.dart';
import 'package:screen_one_sorting/src/list_reading.dart';
import 'package:test/test.dart';

void main() {
  test('reads the country and the genre of a group', () {
    const groups = {
      'France': ('FR', null),
      'FR| TNT': ('FR', null),
      'FR: Sport': ('FR', ChannelGenre.sports),
      '[FR] Infos': ('FR', ChannelGenre.news),
      'Chaînes françaises': ('FR', null),
      'FRANCE| SPORTS': ('FR', ChannelGenre.sports),
      'Belgique française': ('BE', null),
      'Canada français': ('QC', null),
      'Royaume-Uni Jeunesse': ('GB', ChannelGenre.kids),
      'UK - Movies': ('GB', ChannelGenre.movies),
      'Turkey': ('TR', null),
      'Arabic News': ('ARB', ChannelGenre.news),
      'Kids': ('INT', ChannelGenre.kids),
      'Généralistes': ('INT', ChannelGenre.general),
      'Films': ('INT', ChannelGenre.movies),
      'Religious': ('INT', ChannelGenre.other),
      'XXX': ('INT', ChannelGenre.adult),
      'Adultes 18+': ('INT', ChannelGenre.adult),
      'Undefined': ('INT', null),
      'TV: Favoris': ('INT', null),
      '': ('INT', null),
    };
    for (final MapEntry(key: group, value: (country, genre))
        in groups.entries) {
      final info = ListReading.of([
        CatalogCategory(kind: CatalogKind.live, id: '1', name: group),
      ], const []).category('1');
      expect((info.country, info.genre), (country, genre), reason: group);
    }
  });

  List<(String, String, int?)> sorted(
    List<(String name, String? group, String? guideId)> entries, {
    String? home,
  }) {
    final groups = {for (final (_, group, _) in entries) ?group};
    final result = sortChannels(
      categories: [
        for (final group in groups)
          CatalogCategory(kind: CatalogKind.live, id: group, name: group),
      ],
      entries: [
        for (final (index, (name, group, guideId)) in entries.indexed)
          LiveEntry(
            streamId: index,
            name: name,
            categoryId: group,
            guideId: guideId,
          ),
      ],
      clocks: MatchClocks(now: DateTime.utc(2026, 12, 9)),
      playlist: true,
      home: home,
    );
    return [
      for (final channel in result.channels)
        (channel.name, channel.country, channel.countryNumber),
    ];
  }

  test('finds the country of a channel its group does not tell', () {
    expect(
      sorted([
        ('TF1 HD', 'France', null),
        ('FR: France 2', 'Généralistes', null),
        ('[FR] M6', null, null),
        ('Arte (576p) [Not 24/7]', 'Undefined', 'Arte.fr@SD'),
        ('BBC One', null, 'BBCOne.uk'),
        ('Canal Nueve', null, 'elnueve.ar'),
        ('AR| Al Jazeera', null, null),
        ('Somewhere TV', null, 'somewhere.tv'),
      ]),
      [
        ('TF1', 'FR', 1),
        ('France 2', 'FR', 2),
        ('M6', 'FR', 6),
        ('Arte', 'FR', 7),
        ('BBC One', 'GB', 1),
        ('Canal Nueve', 'AR', null),
        ('Al Jazeera', 'ARB', null),
        ('Somewhere TV', 'INT', null),
      ],
    );
  });

  test('a known channel nothing tells the country of is of home', () {
    const entries = [('TF1', 'TV', null), ('Obscure', 'TV', null)];

    expect(sorted(entries, home: 'FR').map((it) => it.$2), ['FR', 'INT']);
    expect(sorted(entries, home: 'DE').map((it) => it.$2), ['INT', 'INT']);
    expect(sorted(entries).map((it) => it.$2), ['INT', 'INT']);
  });

  test('gathers the versions of a channel, whatever tells its country', () {
    expect(
      sorted([('TF1 HD', 'France', null), ('FR| TF1 FHD', 'Divers', null)]),
      [('TF1', 'FR', 1)],
    );
  });
}
