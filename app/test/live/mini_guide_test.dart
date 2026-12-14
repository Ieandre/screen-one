import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/live/state/guide_lists.dart';
import 'package:screen_one/live/state/live_list.dart';
import 'package:screen_one/live/state/mini_guide.dart';
import 'package:screen_one/subscriptions/state/subscription_vault.dart';
import 'package:screen_one_core/screen_one_core.dart';

import '../support/kept.dart';
import '../support/profiles.dart';
import '../support/settings.dart';
import '../support/sorting.dart';

const _bein = ChannelSubgroup.brand('beIN SPORTS');

SortedChannel _sports(String name, {ChannelSubgroup? subgroup}) =>
    SortedChannel(
      name: name,
      country: 'FR',
      genre: ChannelGenre.sports,
      subgroup: subgroup,
      versions: const [
        ChannelVersion(streamId: 30, quality: ChannelQuality.hd),
      ],
    );

final SortedChannel _france2 = frenchChannel('France 2');
final SortedChannel _bein1 = _sports('beIN SPORTS 1', subgroup: _bein);
final SortedChannel _bein2 = _sports('beIN SPORTS 2', subgroup: _bein);
final SortedChannel _equipe = _sports('L’Équipe');

/// The lists of the left column: two genres, the second with subgroups.
final GuideShelf _shelf = (
  mine: 2,
  recent: 0,
  genres: [
    (
      genre: ChannelGenre.general,
      lists: [(list: const GenreList(ChannelGenre.general), count: 2)],
    ),
    (
      genre: ChannelGenre.sports,
      lists: [
        (list: const GenreList(ChannelGenre.sports), count: 3),
        (list: const GenreList.subgroup(ChannelGenre.sports, _bein), count: 2),
        (list: const GenreList.others(ChannelGenre.sports), count: 1),
      ],
    ),
  ],
  visit: null,
  countries: const [],
  categories: 0,
);

void main() {
  late MemoryMyChannels mine;
  late ProviderContainer container;

  MiniGuideFocus? focus() => container.read(miniGuideProvider);
  MiniGuide guide() => container.read(miniGuideProvider.notifier);

  setUp(() {
    mine = MemoryMyChannels();
    mine.kept[aSubscription.id] = {tf1.key: 1, _france2.key: 2};
    container = ProviderContainer(
      overrides: [
        ...settingsOverrides(),
        ...profiled(),
        subscriptionVaultProvider.overrideWithValue(
          MemoryVault([aSubscription]),
        ),
        ...sorted(
          SortedSource(
            sortedChannels: [tf1, _france2, _bein1, _bein2, _equipe],
          ),
        ),
        myChannelsRepositoryProvider.overrideWith((ref) => mine),
        clockProvider.overrideWithValue(
          ManualClock(DateTime(2026, 12, 10, 21, 47)),
        ),
      ],
    );
    addTearDown(container.dispose);
    // The page keeps the mini-guide while it is open.
    container.listen(miniGuideProvider, (_, _) {});
  });

  test('opens on the list watched, on the channel watched', () async {
    expect(focus(), isNull);

    await guide().open(const MineList(), watching: _france2.key);
    expect(focus(), const MiniGuideFocus(list: MineList(), row: 1));

    guide().close();
    expect(focus(), isNull);
  });

  test('opens on the first channel when the list has not the one '
      'watched', () async {
    await guide().open(const MineList(), watching: _equipe.key);
    expect(focus()?.row, 0);
  });

  test('moves through the channels, and goes to their star', () async {
    await guide().open(const MineList(), watching: tf1.key);

    guide().step(1, rows: 2);
    expect(focus()?.row, 1);
    guide().step(1, rows: 2);
    expect(focus()?.row, 1);
    guide().step(-7, rows: 2);
    expect(focus()?.row, 0);

    guide().toStar(rows: 2);
    expect(focus()?.onStar, isTrue);
    guide().step(1, rows: 2);
    expect(focus(), const MiniGuideFocus(list: MineList(), row: 1));

    // Nothing to put a star on.
    guide().toStar(rows: 0);
    expect(focus()?.onStar, isFalse);
  });

  test('← leaves the star, then opens the genres on the list shown', () async {
    await guide().open(const MineList(), watching: tf1.key);
    guide()
      ..toStar(rows: 2)
      ..left(_shelf);
    expect(focus()?.onStar, isFalse);
    expect(focus()?.listsOpen, isFalse);

    guide().left(_shelf);
    expect(focus(), const MiniGuideFocus(list: MineList(), listsOpen: true));
    expect(focus()?.itemsOf(_shelf), hasLength(4));
  });

  test('opens the lists of a genre, and shows one of them', () async {
    await guide().open(const MineList(), watching: tf1.key);
    guide()
      ..left(_shelf)
      ..itemStep(3, _shelf);
    expect(focus()?.item, 3);

    await guide().itemPress(_shelf, watching: _bein2.key);
    expect(focus()?.opened, ChannelGenre.sports);
    // On « Tout », after « back ».
    expect(focus()?.item, 1);

    guide().itemStep(1, _shelf);
    await guide().itemPress(_shelf, watching: _bein2.key);
    expect(
      focus(),
      const MiniGuideFocus(
        list: GenreList.subgroup(ChannelGenre.sports, _bein),
        row: 1,
        opened: ChannelGenre.sports,
        item: 2,
      ),
    );

    // ← opens the lists of the genre, on the one shown.
    guide().left(_shelf);
    expect(focus()?.listsOpen, isTrue);
    expect(focus()?.opened, ChannelGenre.sports);
    expect(focus()?.item, 2);
  });

  test('shows a genre without subgroups at once', () async {
    await guide().open(const MineList(), watching: _france2.key);
    guide()
      ..left(_shelf)
      ..itemStep(2, _shelf);

    await guide().itemPress(_shelf, watching: _france2.key);
    expect(focus()?.list, const GenreList(ChannelGenre.general));
    expect(focus()?.listsOpen, isFalse);
    expect(focus()?.row, 1);

    // Its genre has no lists: ← opens the genres, on it.
    guide().left(_shelf);
    expect(focus()?.opened, isNull);
    expect(focus()?.item, 2);
  });

  test('goes back from the lists of a genre to the genres, then to the '
      'channels', () async {
    await guide().open(
      const GenreList.others(ChannelGenre.sports),
      watching: _equipe.key,
    );
    guide().left(_shelf);
    expect(focus()?.opened, ChannelGenre.sports);
    expect(focus()?.item, 3);

    guide().back(_shelf);
    expect(focus()?.opened, isNull);
    expect(focus()?.item, 3);
    expect(focus()?.listsOpen, isTrue);

    guide().back(_shelf);
    expect(focus()?.listsOpen, isFalse);
    expect(focus()?.list, const GenreList.others(ChannelGenre.sports));
  });

  test('OK on « back » goes back to the genres', () async {
    await guide().open(
      const GenreList(ChannelGenre.sports),
      watching: _equipe.key,
    );
    guide()
      ..left(_shelf)
      ..itemStep(-1, _shelf);
    expect(focus()?.item, 0);

    await guide().itemPress(_shelf, watching: _equipe.key);
    expect(focus()?.opened, isNull);
    expect(focus()?.item, 3);

    // The ends of the column hold.
    guide().itemStep(10, _shelf);
    expect(focus()?.item, 3);
  });

  test('adds a channel to « Mes chaînes », then takes it out', () async {
    await guide().open(
      const GenreList(ChannelGenre.sports),
      watching: _equipe.key,
    );

    expect(await guide().toggleMine(_equipe), (added: true, number: 3));
    expect(mine.kept[aSubscription.id]?[_equipe.key], 3);

    expect(await guide().toggleMine(_equipe), (added: false, number: 3));
    expect(mine.kept[aSubscription.id], {tf1.key: 1, _france2.key: 2});
  });

  test('nothing moves while closed', () async {
    guide()
      ..step(1, rows: 3)
      ..toStar(rows: 3)
      ..left(_shelf)
      ..itemStep(1, _shelf)
      ..back(_shelf);
    await guide().itemPress(_shelf, watching: tf1.key);
    expect(focus(), isNull);
  });
}
