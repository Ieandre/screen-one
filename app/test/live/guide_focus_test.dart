import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/live/state/guide_focus.dart';
import 'package:screen_one/live/state/guide_grid.dart';
import 'package:screen_one/live/state/guide_lists.dart';
import 'package:screen_one/live/state/live_channels.dart';
import 'package:screen_one/live/state/live_list.dart';
import 'package:screen_one/live/state/live_programs.dart';
import 'package:screen_one/subscriptions/state/subscription_vault.dart';
import 'package:screen_one_core/screen_one_core.dart';

import '../support/kept.dart';
import '../support/live.dart';
import '../support/profiles.dart';
import '../support/settings.dart';
import '../support/sorting.dart';

const _france2 = SortedChannel(
  name: 'France 2',
  country: 'FR',
  genre: ChannelGenre.general,
  versions: [ChannelVersion(streamId: 21, quality: ChannelQuality.hd)],
  guideIds: ['France2.fr'],
);

DateTime _at(int hour, [int minute = 0]) =>
    DateTime(2026, 12, 10, hour, minute);

TimedProgram _program(String title, DateTime start, DateTime end) => (
  program: GuideProgram(
    channelId: 'France2.fr',
    start: start,
    end: end,
    title: title,
  ),
  end: end,
);

void main() {
  const bein = ChannelSubgroup.brand('beIN SPORTS');
  final now = _at(21, 47);
  late MemoryMyChannels mine;
  late MemoryRecentChannels recent;
  late ProviderContainer container;
  late List<GuideTimeSlot> slots;

  GuideFocus focus() => container.read(guideNavigatorProvider);
  GuideNavigator navigator() => container.read(guideNavigatorProvider.notifier);
  String? selected() =>
      slots[focus().selectedIn(slots, now)].program?.program.title;

  setUp(() {
    mine = MemoryMyChannels();
    recent = MemoryRecentChannels();
    mine.kept[aSubscription.id] = {tf1.key: 1, 'FR/Arte': 7};
    container = ProviderContainer(
      overrides: [
        ...settingsOverrides(),
        ...profiled(),
        subscriptionVaultProvider.overrideWithValue(
          MemoryVault([aSubscription]),
        ),
        ...sorted(SortedSource(sortedChannels: [tf1, _france2])),
        myChannelsRepositoryProvider.overrideWith((ref) => mine),
        recentChannelsRepositoryProvider.overrideWith((ref) => recent),
        clockProvider.overrideWithValue(ManualClock(now)),
      ],
    );
    addTearDown(container.dispose);
    final start = GuideTimes.gridStartAt(now);
    slots = slotsOf(
      _france2,
      [
        _program('Le journal', _at(20), _at(20, 40)),
        _program('Météo', _at(20, 40), _at(21, 10)),
        _program('Rugby', _at(21, 10), _at(22, 45)),
        _program('Le journal de la nuit', _at(22, 45), _at(23, 10)),
        _program('Grand format', _at(23, 10), DateTime(2026, 12, 11, 0, 30)),
      ],
      from: start,
      until: GuideTimes.gridEndOf(start),
    );
  });

  test('opens on « Mes chaînes », at now, on the programme on air', () {
    expect(focus().list, const MineList());
    expect(focus().zone, GuideZone.grid);
    expect(focus().gridStart, _at(20));
    expect(focus().window, _at(21, 30));
    expect(selected(), 'Rugby');
  });

  test('→ goes from programme to programme, the window following by half '
      'hours', () {
    navigator().step(1, slots, now);
    expect(selected(), 'Le journal de la nuit');
    expect(focus().window, _at(21, 30));

    navigator().step(1, slots, now);
    expect(selected(), 'Grand format');
    expect(focus().window, _at(21, 30));

    navigator().step(1, slots, now);
    expect(slots[focus().selectedIn(slots, now)].kind, GuideSlotKind.noGuide);
    expect(focus().window, DateTime(2026, 12, 11));

    navigator().step(-1, slots, now);
    expect(selected(), 'Grand format');
    expect(focus().window, _at(23));
  });

  test('← goes back to the start of the grid, then to the channel; → '
      'comes back at now', () {
    navigator().step(-1, slots, now);
    expect(selected(), 'Météo');
    expect(focus().window, _at(20, 30));

    navigator().step(-1, slots, now);
    expect(selected(), 'Le journal');
    expect(focus().window, _at(20));

    navigator().step(-1, slots, now);
    expect(focus().onChannel, isTrue);
    navigator().step(-1, slots, now);
    expect(focus().onChannel, isTrue);

    navigator().step(1, slots, now);
    expect(focus().onChannel, isFalse);
    expect(selected(), 'Rugby');
  });

  test('← on a programme that started before the window moves the window '
      'first', () {
    final long = slotsOf(
      _france2,
      [_program('Film', _at(20), _at(23))],
      from: _at(20),
      until: GuideTimes.gridEndOf(_at(20)),
    );
    navigator().step(-1, long, now);
    expect(focus().window, _at(21));
    expect(focus().onChannel, isFalse);
    navigator()
      ..step(-1, long, now)
      ..step(-1, long, now);
    expect(focus().window, _at(20));
    expect(focus().onChannel, isFalse);
    navigator().step(-1, long, now);
    expect(focus().onChannel, isTrue);
  });

  test('↑ and ↓ go from row to row, the rows in sight following', () {
    const shelf = (
      mine: 8,
      recent: 0,
      genres: <GuideGenre>[],
      visit: null,
      countries: <String>[],
      categories: 0,
    );
    for (var i = 0; i < 6; i++) {
      navigator().rowStep(1, rows: 8, shelf: shelf);
    }
    expect(focus().row, 6);
    expect(focus().topRow, 2);

    navigator().rowStep(GuideFocus.shown, rows: 8, shelf: shelf);
    expect(focus().row, 7);
    expect(focus().topRow, 3);

    navigator().rowStep(-5, rows: 8, shelf: shelf);
    expect(focus().row, 2);
    expect(focus().topRow, 2);

    navigator()
      ..rowStep(-2, rows: 8, shelf: shelf)
      ..rowStep(-1, rows: 8, shelf: shelf);
    expect(focus().row, 0);
    expect(focus().zone, GuideZone.pills);
    // « Mes chaînes », after the search.
    expect(focus().pill, 1);
  });

  test('a list that became shorter moves from its last row', () {
    const shelf = (
      mine: 8,
      recent: 0,
      genres: <GuideGenre>[],
      visit: null,
      countries: <String>[],
      categories: 0,
    );
    navigator()
      ..showRow(const MineList(), 7, rows: 8)
      ..rowStep(-1, rows: 3, shelf: shelf);
    expect(focus().row, 1);
  });

  test('the pills change the list at once, and open the lists of a '
      'genre', () {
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
    final shelf = (
      mine: 3,
      recent: 0,
      genres: [news, sports],
      visit: null,
      countries: <String>[],
      categories: 0,
    );

    navigator()
      ..toPills(shelf)
      ..pillStep(1, shelf);
    expect(focus().list, const RecentList());
    expect(focus().pill, 2);

    // Nothing in it: OK stays on the pills.
    navigator().pillPress(shelf);
    expect(focus().zone, GuideZone.pills);

    navigator()
      ..pillStep(1, shelf)
      ..pillStep(1, shelf);
    expect(focus().list, const GenreList(ChannelGenre.sports));

    navigator().pillPress(shelf);
    expect(focus().opened, ChannelGenre.sports);
    expect(focus().pill, 1);

    navigator().pillStep(1, shelf);
    expect(focus().list, const GenreList.subgroup(ChannelGenre.sports, bein));
    navigator().pillPress(shelf);
    expect(focus().zone, GuideZone.grid);

    // Up again: among the lists of the genre.
    navigator().toPills(shelf);
    expect(focus().opened, ChannelGenre.sports);
    expect(focus().pill, 2);

    expect(navigator().pillBack(shelf), isTrue);
    expect(focus().opened, isNull);
    expect(focus().pill, 4);
    // The menu answers.
    expect(navigator().pillBack(shelf), isFalse);
    expect(focus().zone, GuideZone.pills);

    // To the search, before « Mes chaînes »: the list shown stays.
    navigator()
      ..pillStep(-1, shelf)
      ..pillStep(-1, shelf)
      ..pillStep(-1, shelf);
    expect(focus().list, const MineList());
    navigator().pillStep(-1, shelf);
    expect(focus().pill, 0);
    expect(focus().list, const MineList());
    // The page opens it.
    navigator().pillPress(shelf);
    expect(focus().zone, GuideZone.pills);
  });

  group('each list', () {
    const news = GenreList(ChannelGenre.news);

    test('is found again where it was left', () {
      navigator()
        ..showRow(const MineList(), 6, rows: 8)
        ..show(news);
      expect(focus().row, 0);
      expect(focus().topRow, 0);

      navigator()
        ..showRow(news, 3, rows: 9)
        ..show(const MineList());
      expect(focus().row, 6);
      expect(focus().topRow, 2);

      navigator().show(news);
      expect(focus().row, 3);
      expect(focus().topRow, 0);
    });

    test('starts from its first row when asked, and « Récentes » always', () {
      navigator()
        ..showRow(news, 3, rows: 9)
        ..showRow(const RecentList(), 2, rows: 4)
        ..show(news, fromTop: true);
      expect(focus().row, 0);
      navigator().show(const RecentList());
      expect(focus().row, 0);
    });

    test('starts over in another country', () async {
      navigator()
        ..showRow(news, 3, rows: 9)
        ..show(const MineList());
      await navigator().visit('BR');
      navigator().show(news);
      expect(focus().row, 0);
    });
  });

  group('the channel watched', () {
    const general = GenreList(ChannelGenre.general);

    Future<void> watched(SortedChannel channel, LiveList list) =>
        recent.watched(aSubscription.id, channel.key, list: list.id, at: now);

    test('is where the guide opens, once', () async {
      await watched(_france2, general);
      await navigator().openOnLastWatched();
      expect(focus().list, general);
      expect(focus().row, 1);
      expect(focus().zone, GuideZone.grid);

      // Then the guide stays where the viewer leaves it.
      navigator().show(const MineList());
      await navigator().openOnLastWatched();
      expect(focus().list, const MineList());
    });

    test('is looked for in « Mes chaînes » when its list no longer has '
        'it', () async {
      mine.kept[aSubscription.id] = {tf1.key: 1, _france2.key: 2};
      await watched(_france2, const GenreList(ChannelGenre.kids));
      await navigator().openOnLastWatched();
      expect(focus().list, const MineList());
      expect(focus().row, 1);
    });

    test('changes nothing when it is nowhere, or when there is none', () async {
      final before = focus();
      await navigator().openOnLastWatched();
      expect(focus(), before);
    });

    test('changes nothing once the guide was set on a programme', () async {
      await watched(_france2, general);
      navigator().showAt(const MineList(), 0, rows: 1, at: _at(23));
      await navigator().openOnLastWatched();
      expect(focus().list, const MineList());
      expect(focus().at, _at(23));
    });

    test('changes nothing if the viewer moved meanwhile', () async {
      await watched(_france2, general);
      final opening = navigator().openOnLastWatched();
      navigator().show(const GenreList(ChannelGenre.news));
      await opening;
      expect(focus().list, const GenreList(ChannelGenre.news));
    });

    test('changes nothing when what was watched cannot be read', () async {
      recent.failure = Exception('unreadable');
      final before = focus();
      await navigator().openOnLastWatched();
      expect(focus(), before);
    });

    test('is where the guide comes back', () async {
      final back = navigator().showWatched(
        _france2,
        list: general,
        position: 1,
        channels: 2,
      );
      // At once.
      expect(focus().list, general);
      expect(focus().row, 1);
      await back;
      expect(focus().row, 1);
    });

    test('comes first in « Récentes »', () async {
      await watched(tf1, general);
      await watched(_france2, const RecentList());
      await navigator().showWatched(
        _france2,
        list: const RecentList(),
        position: 1,
        channels: 2,
      );
      expect(focus().list, const RecentList());
      expect(focus().row, 0);
    });

    test('is shown in its genre when it is out of the list', () async {
      await navigator().showWatched(
        _france2,
        list: const MineList(),
        position: null,
        channels: 1,
      );
      expect(focus().list, general);
      expect(focus().row, 1);
    });
  });

  test('a genre opened from the top keeps a part of it already shown', () {
    final sports = (
      genre: ChannelGenre.sports,
      lists: [
        (list: const GenreList(ChannelGenre.sports), count: 3),
        (list: const GenreList.subgroup(ChannelGenre.sports, bein), count: 2),
      ],
    );
    final shelf = (
      mine: 3,
      recent: 0,
      genres: [sports],
      visit: null,
      countries: <String>[],
      categories: 0,
    );
    navigator()
      ..show(const GenreList.subgroup(ChannelGenre.sports, bein))
      ..toPills(shelf)
      ..pillBack(shelf);
    expect(focus().opened, isNull);
    expect(focus().pill, 3);

    navigator().pillPress(shelf);
    expect(focus().opened, ChannelGenre.sports);
    expect(focus().pill, 2);
    expect(focus().list, const GenreList.subgroup(ChannelGenre.sports, bein));
  });

  test('Back goes back to now, once', () {
    navigator()
      ..step(1, slots, now)
      ..step(1, slots, now)
      ..step(1, slots, now);
    expect(navigator().atNow(slots, now), isFalse);

    expect(navigator().backToNow(slots, now), isTrue);
    expect(focus().window, _at(21, 30));
    expect(selected(), 'Rugby');
    expect(navigator().backToNow(slots, now), isFalse);
  });

  test('follows now, unless the viewer went to another time', () {
    navigator().follow(_at(23, 5));
    expect(focus().gridStart, _at(21, 30));
    expect(focus().window, _at(23));

    navigator()
      ..step(1, slots, _at(23, 5))
      ..follow(_at(23, 40));
    expect(focus().window, _at(23));
  });

  test('goes to a row of « Mes chaînes »', () {
    navigator()
      ..show(const RecentList())
      ..showRow(const MineList(), 6, rows: 8);
    expect(focus().list, const MineList());
    expect(focus().row, 6);
    expect(focus().topRow, 2);
    expect(focus().zone, GuideZone.grid);
  });

  test('adds a channel to « Mes chaînes » after the last number, and takes '
      'it out', () async {
    expect(await container.read(myNumbersProvider.future), {
      tf1.key: 1,
      'FR/Arte': 7,
    });

    expect(await navigator().toggleMine(_france2), (added: true, number: 8));
    expect(mine.kept[aSubscription.id]?[_france2.key], 8);
    expect(mine.times, [now]);
    expect(await container.read(myNumbersProvider.future), {
      tf1.key: 1,
      'FR/Arte': 7,
      _france2.key: 8,
    });

    expect(await navigator().toggleMine(tf1), (added: false, number: 1));
    expect(mine.kept[aSubscription.id], {'FR/Arte': 7, _france2.key: 8});
  });
}
