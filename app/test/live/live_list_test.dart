import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one/live/state/live_list.dart';
import 'package:screen_one_core/screen_one_core.dart';

SortedChannel _sport(String name, {ChannelSubgroup? subgroup}) => SortedChannel(
  name: name,
  country: 'FR',
  genre: ChannelGenre.sports,
  versions: const [ChannelVersion(streamId: 1, quality: ChannelQuality.hd)],
  subgroup: subgroup,
);

SortedChannel _event(String name, {DateTime? start, DateTime? end}) =>
    SortedChannel(
      name: name,
      country: 'FR',
      genre: ChannelGenre.events,
      versions: const [ChannelVersion(streamId: 1, quality: ChannelQuality.hd)],
      event: start == null && end == null
          ? null
          : ChannelEvent(title: '$name match', start: start, end: end),
    );

void main() {
  const bein = ChannelSubgroup.brand('beIN SPORTS');
  const football = ChannelSubgroup.named(SubgroupName.football);

  test('names its lists, and finds them by their name', () {
    final lists = [
      const MineList(),
      const RecentList(),
      const GenreList(ChannelGenre.sports),
      const GenreList.subgroup(ChannelGenre.sports, bein),
      const GenreList.subgroup(ChannelGenre.events, football),
      const GenreList.others(ChannelGenre.sports),
      const GenreList.subgroup(
        ChannelGenre.sports,
        ChannelSubgroup.brand('A: B'),
      ),
      const ProviderList('12', 'EU | FRANCE GENERALE'),
      const ProviderList('a:"b"', 'VIP: « FIFA+ »'),
    ];
    for (final list in lists) {
      expect(LiveList.parse(list.id), list, reason: list.id);
    }
    expect(const GenreList(ChannelGenre.sports).id, 'genre:sports');
    expect(
      const GenreList.subgroup(ChannelGenre.sports, bein).id,
      'genre:sports:brand:beIN SPORTS',
    );
    expect(
      const GenreList.others(ChannelGenre.sports).id,
      'genre:sports:others',
    );
  });

  test('takes a name it does not know for « Mes chaînes »', () {
    for (final id in [
      null,
      'nothing',
      'genre:nothing',
      'genre:sports:named:nothing',
      'provider:',
      'provider:12',
      'provider:["12"]',
      'provider:{"12": "FR"}',
      'genre:sports:brand',
      'genre:sports:what:x',
    ]) {
      expect(LiveList.parse(id), const MineList(), reason: id);
    }
  });

  test('a genre holds all its channels, a part those of a subgroup or of '
      'none', () {
    final canal = _sport('Canal+ Sport');
    final beinOne = _sport('beIN SPORTS 1', subgroup: bein);
    final beinTwo = _sport('beIN SPORTS 2', subgroup: bein);
    final channels = [canal, beinOne, beinTwo];
    final now = DateTime.utc(2026, 12, 10, 20);

    expect(const GenreList(ChannelGenre.sports).pick(channels, now), channels);
    expect(const GenreList(ChannelGenre.sports).whole, isTrue);
    expect(
      const GenreList.subgroup(ChannelGenre.sports, bein).pick(channels, now),
      [beinOne, beinTwo],
    );
    expect(const GenreList.others(ChannelGenre.sports).pick(channels, now), [
      canal,
    ]);
  });

  test('the events of tonight are the matches not over, soonest first', () {
    final now = DateTime.utc(2026, 12, 10, 20);
    final over = _event(
      'Over',
      start: DateTime.utc(2026, 12, 10, 17),
      end: DateTime.utc(2026, 12, 10, 19),
    );
    final late = _event(
      'Late',
      start: DateTime.utc(2026, 12, 10, 22),
      end: DateTime.utc(2026, 12, 11),
    );
    final on = _event(
      'On',
      start: DateTime.utc(2026, 12, 10, 19),
      end: DateTime.utc(2026, 12, 10, 21),
    );
    final sometime = _event('Sometime', end: DateTime.utc(2026, 12, 11));
    final soon = _event(
      'Soon',
      start: DateTime.utc(2026, 12, 10, 21),
      end: DateTime.utc(2026, 12, 10, 23),
    );
    final alsoSoon = _event(
      'Also soon',
      start: DateTime.utc(2026, 12, 10, 21),
      end: DateTime.utc(2026, 12, 10, 23),
    );
    final nothing = _event('Nothing');

    expect(
      const GenreList(ChannelGenre.events)
          .pick([over, late, sometime, on, nothing, soon, alsoSoon], now),
      [on, soon, alsoSoon, late, sometime],
    );
  });
}
