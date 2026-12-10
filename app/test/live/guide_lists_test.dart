import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/live/state/guide_lists.dart';
import 'package:screen_one/live/state/live_list.dart';
import 'package:screen_one/subscriptions/state/subscription_vault.dart';
import 'package:screen_one_core/screen_one_core.dart';

import '../support/kept.dart';
import '../support/sorting.dart';

SortedChannel _channel(
  String name,
  ChannelGenre genre, {
  String country = 'FR',
  ChannelSubgroup? subgroup,
}) => SortedChannel(
  name: name,
  country: country,
  genre: genre,
  versions: const [ChannelVersion(streamId: 1, quality: ChannelQuality.hd)],
  subgroup: subgroup,
);

void main() {
  const bein = ChannelSubgroup.brand('beIN SPORTS');
  const rmc = ChannelSubgroup.brand('RMC Sport');
  final now = DateTime.utc(2026, 12, 10, 20);

  test('a genre has its whole list, its subgroups in the provider’s order, '
      'then « Autres »', () {
    final lists = listsOf(ChannelGenre.sports, [
      _channel('RMC Sport 1', ChannelGenre.sports, subgroup: rmc),
      _channel('L’Équipe', ChannelGenre.sports),
      _channel('beIN SPORTS 1', ChannelGenre.sports, subgroup: bein),
      _channel('RMC Sport 2', ChannelGenre.sports, subgroup: rmc),
    ], now);

    expect(lists, [
      (list: const GenreList(ChannelGenre.sports), count: 4),
      (list: const GenreList.subgroup(ChannelGenre.sports, rmc), count: 2),
      (list: const GenreList.subgroup(ChannelGenre.sports, bein), count: 1),
      (list: const GenreList.others(ChannelGenre.sports), count: 1),
    ]);
  });

  test('a genre without subgroups has its whole list only', () {
    expect(
      listsOf(ChannelGenre.news, [
        _channel('franceinfo', ChannelGenre.news),
        _channel('BFMTV', ChannelGenre.news),
      ], now),
      [(list: const GenreList(ChannelGenre.news), count: 2)],
    );
  });

  group('the pills', () {
    final sports = (
      genre: ChannelGenre.sports,
      lists: [
        (list: const GenreList(ChannelGenre.sports), count: 3),
        (list: const GenreList.subgroup(ChannelGenre.sports, bein), count: 2),
        (list: const GenreList.others(ChannelGenre.sports), count: 1),
      ],
    );
    final news = (
      genre: ChannelGenre.news,
      lists: [(list: const GenreList(ChannelGenre.news), count: 4)],
    );
    final shelf = (mine: 5, recent: 2, genres: [news, sports]);

    test('are the lists, then the genres', () {
      final pills = pillsOf(shelf);

      expect(pills, [
        const ListPill(MineList(), 5),
        const ListPill(RecentList(), 2),
        ListPill(const GenreList(ChannelGenre.news), 4, genre: news),
        ListPill(const GenreList(ChannelGenre.sports), 3, genre: sports),
      ]);
      expect((pills[2] as ListPill).opens, isFalse);
      expect((pills[3] as ListPill).opens, isTrue);
    });

    test('within a genre, are back, then its lists', () {
      expect(pillsOf(shelf, opened: ChannelGenre.sports), [
        const BackPill(ChannelGenre.sports),
        const ListPill(GenreList(ChannelGenre.sports), 3),
        const ListPill(GenreList.subgroup(ChannelGenre.sports, bein), 2),
        const ListPill(GenreList.others(ChannelGenre.sports), 1),
      ]);
      // A genre gone: the top again.
      expect(pillsOf(shelf, opened: ChannelGenre.kids), pillsOf(shelf));
    });

    test('hold the list shown: a genre, any of its lists', () {
      final top = pillsOf(shelf);
      expect(chosenPill(top, const RecentList()), 1);
      expect(
        chosenPill(top, const GenreList.subgroup(ChannelGenre.sports, bein)),
        3,
      );
      expect(chosenPill(top, const GenreList(ChannelGenre.kids)), 0);

      final inner = pillsOf(shelf, opened: ChannelGenre.sports);
      expect(chosenPill(inner, const GenreList.others(ChannelGenre.sports)), 3);
      expect(chosenPill(inner, const GenreList(ChannelGenre.sports)), 1);
    });
  });

  test('the genres are those with channels in the countries shown, adult '
      'channels left out', () async {
    final container = ProviderContainer(
      overrides: [
        subscriptionVaultProvider.overrideWithValue(
          MemoryVault([aSubscription]),
        ),
        ...sorted(
          SortedSource(
            sortedChannels: [
              _channel('TF1', ChannelGenre.general),
              _channel('RTL-TVI', ChannelGenre.general, country: 'BE'),
              _channel('BBC News', ChannelGenre.news, country: 'GB'),
              _channel('beIN SPORTS 1', ChannelGenre.sports, subgroup: bein),
              _channel('Adult', ChannelGenre.adult),
            ],
          ),
        ),
        clockProvider.overrideWithValue(ManualClock(now)),
      ],
    );
    addTearDown(container.dispose);

    final genres = await container.read(guideGenresProvider.future);

    expect(
      [
        for (final (:genre, :lists) in genres) [genre, lists],
      ],
      [
        [
          ChannelGenre.general,
          [(list: const GenreList(ChannelGenre.general), count: 1)],
        ],
        [
          ChannelGenre.sports,
          [
            (list: const GenreList(ChannelGenre.sports), count: 1),
            (
              list: const GenreList.subgroup(ChannelGenre.sports, bein),
              count: 1,
            ),
          ],
        ],
      ],
    );
  });
}
