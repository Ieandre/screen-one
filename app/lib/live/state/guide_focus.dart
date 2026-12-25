import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:logging/logging.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/live/state/guide_grid.dart';
import 'package:screen_one/live/state/guide_lists.dart';
import 'package:screen_one/live/state/live_channels.dart';
import 'package:screen_one/live/state/live_list.dart';
import 'package:screen_one/live/state/read_once.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

part 'guide_focus.g.dart';

final _log = Logger('GuideFocus');

/// Where the remote is in the TV guide.
enum GuideZone {
  /// The row of pills, above the grid.
  pills,

  /// The grid of the channels and their programmes.
  grid,
}

/// Where the remote is in the TV guide (`GuideTV.dc.html`), and what the
/// guide shows: a [list] of channels, from [window].
@immutable
final class GuideFocus {
  /// The guide, showing [list] from [window], in a grid from [gridStart].
  const new({
    required this.list,
    required this.gridStart,
    required this.window,
    this.zone = GuideZone.grid,
    this.opened,
    this.pill = 0,
    this.row = 0,
    this.topRow = 0,
    this.onChannel = false,
    this.at,
  });

  /// The channels shown.
  final LiveList list;

  /// Where the grid starts.
  final DateTime gridStart;

  /// Where the window in sight starts.
  final DateTime window;

  /// Where the remote is.
  final GuideZone zone;

  /// The genre whose lists the pills show, if any.
  final ChannelGenre? opened;

  /// The pill selected, while on the pills.
  final int pill;

  /// The row selected.
  final int row;

  /// The first row in sight.
  final int topRow;

  /// Whether the remote is on the channel of [row], rather than on a
  /// programme: OK adds it to « Mes chaînes », or takes it out.
  final bool onChannel;

  /// The time the programme selected is at; null to follow now.
  final DateTime? at;

  /// The rows in sight.
  static const int shown = GuideMetrics.rowsShown;

  static final int _gridMinutes =
      (GuideTimes.before + GuideTimes.after).inMinutes;
  static const int _windowMinutes = GuideMetrics.windowMinutes;
  static const int _step = GuideMetrics.step;

  /// Where the grid ends.
  DateTime get gridEnd => GuideTimes.gridEndOf(gridStart);

  /// Where the window in sight ends.
  DateTime get windowEnd => window.add(GuideTimes.window);

  /// The time of the programme selected at [now]: within the window.
  DateTime focusTime(DateTime now) {
    final time = at ?? now;
    final last = windowEnd.subtract(const Duration(minutes: 1));
    if (time.isBefore(window)) return window;
    if (time.isAfter(last)) return last;
    return time;
  }

  /// The programme selected among [slots], those of [row], at [now].
  int selectedIn(List<GuideTimeSlot> slots, DateTime now) =>
      slotAt(slots, focusTime(now));

  double _minutesOf(DateTime time) =>
      GuideTimes.minutesBetween(gridStart, time);

  DateTime _windowAt(double minutes) => gridStart.add(
    Duration(minutes: minutes.clamp(0, _gridMinutes - _windowMinutes).round()),
  );

  static double _floor(double minutes) =>
      ((minutes / _step).floor() * _step).toDouble();

  /// The window that shows [slot], reached going [step]: the window moves
  /// by half hours, and only when it must.
  DateTime _reveal(GuideTimeSlot slot, int step) {
    final window = _minutesOf(this.window);
    final start = _minutesOf(slot.start);
    final end = _minutesOf(slot.end);
    if (step > 0 && start >= window + _windowMinutes - _step) {
      return _windowAt(_floor(start) - _step);
    }
    if (step < 0 && end <= window + _step) {
      return _windowAt(_floor(max(start, end - 3 * _step)));
    }
    if (end <= window || start >= window + _windowMinutes) {
      return _windowAt(_floor(start));
    }
    return this.window;
  }

  /// The first row in sight to show [row] of [rows], from [topRow].
  int _topFor(int row, int rows, {int? from, int shown = shown}) {
    var top = from ?? topRow;
    if (row < top) top = row;
    if (row > top + shown - 1) top = row - shown + 1;
    return top.clamp(0, max(0, rows - shown));
  }

  GuideFocus _with({
    LiveList? list,
    DateTime? gridStart,
    DateTime? window,
    GuideZone? zone,
    Object? opened = _keep,
    int? pill,
    int? row,
    int? topRow,
    bool? onChannel,
    Object? at = _keep,
  }) => GuideFocus(
    list: list ?? this.list,
    gridStart: gridStart ?? this.gridStart,
    window: window ?? this.window,
    zone: zone ?? this.zone,
    opened: identical(opened, _keep) ? this.opened : opened as ChannelGenre?,
    pill: pill ?? this.pill,
    row: row ?? this.row,
    topRow: topRow ?? this.topRow,
    onChannel: onChannel ?? this.onChannel,
    at: identical(at, _keep) ? this.at : at as DateTime?,
  );

  static const _keep = Object();

  @override
  bool operator ==(Object other) =>
      other is GuideFocus &&
      other.list == list &&
      other.gridStart == gridStart &&
      other.window == window &&
      other.zone == zone &&
      other.opened == opened &&
      other.pill == pill &&
      other.row == row &&
      other.topRow == topRow &&
      other.onChannel == onChannel &&
      other.at == at;

  @override
  int get hashCode => Object.hash(
    list,
    gridStart,
    window,
    zone,
    opened,
    pill,
    row,
    topRow,
    onChannel,
    at,
  );
}

/// What the remote does in the TV guide: it stays where it was left while
/// the app runs, in each list, and follows the channel watched.
@Riverpod(keepAlive: true)
class GuideNavigator extends _$GuideNavigator {
  /// Where each list was left: coming back to one finds its row again.
  final _places = <LiveList, ({int row, int topRow})>{};

  /// The rows in sight.
  int _inSight = GuideFocus.shown;

  /// The guide was set on a channel, a programme or a country: it no
  /// longer opens on the last channel watched.
  var _placed = false;

  @override
  GuideFocus build() {
    // Other countries, whoever asks for them: the lists hold other channels.
    ref.listen(countryVisitProvider, (_, _) => _places.clear());
    final now = ref.read(clockProvider).now();
    return GuideFocus(
      list: const MineList(),
      gridStart: GuideTimes.gridStartAt(now),
      window: GuideTimes.windowAt(now),
    );
  }

  /// Shows [list] at now, where it was left; from its first row the first
  /// time, or when [fromTop]. « Récentes » always start with the last
  /// channel watched.
  void show(LiveList list, {int? pill, GuideZone? zone, bool fromTop = false}) {
    _keepPlace();
    final place = fromTop || list is RecentList ? null : _places[list];
    state = state._with(
      list: list,
      row: place?.row ?? 0,
      topRow: place?.topRow ?? 0,
      at: null,
      onChannel: false,
      pill: pill,
      zone: zone,
    );
  }

  /// Keeps where the list shown is left.
  void _keepPlace() =>
      _places[state.list] = (row: state.row, topRow: state.topRow);

  /// Goes to [row] of [list], which has [rows], in the grid.
  void showRow(LiveList list, int row, {required int rows}) {
    _placed = true;
    _keepPlace();
    final focus = state;
    state = focus._with(
      list: list,
      zone: GuideZone.grid,
      opened: null,
      row: row,
      topRow: focus._topFor(
        row,
        rows,
        from: list == focus.list ? null : 0,
        shown: _inSight,
      ),
      at: null,
      onChannel: false,
    );
  }

  /// Goes to [row] of [list], which has [rows], in the grid, on the
  /// programme at [at]: one to come tonight, that the search opened.
  void showAt(
    LiveList list,
    int row, {
    required int rows,
    required DateTime at,
  }) {
    _placed = true;
    _keepPlace();
    final now = ref.read(clockProvider).now();
    final moved = state._with(gridStart: GuideTimes.gridStartAt(now));
    state = moved._with(
      list: list,
      window: moved._windowAt(GuideFocus._floor(moved._minutesOf(at))),
      zone: GuideZone.grid,
      opened: null,
      row: row,
      topRow: moved._topFor(row, rows, from: 0, shown: _inSight),
      at: at,
      onChannel: false,
    );
  }

  /// Follows now again, unless the viewer went to another time.
  void follow(DateTime now) {
    final focus = state;
    if (focus.at != null || focus.onChannel) return;
    state = focus._with(
      gridStart: GuideTimes.gridStartAt(now),
      window: GuideTimes.windowAt(now),
    );
  }

  // ---------- The channel watched

  /// The first time the guide shows while the app runs: on the last channel
  /// watched, in the list it was watched from (DECISIONS.md, point 6). OK
  /// then watches it again.
  Future<void> openOnLastWatched() async {
    if (_placed) return;
    _placed = true;
    final before = state;
    try {
      final source = await ref.once(liveSourceProvider.future);
      if (source == null || !ref.mounted) return;
      final recent = await ref.once(recentChannelsRepositoryProvider.future);
      final last = (await recent.recent(source.id)).firstOrNull;
      if (last == null || !ref.mounted) return;
      await _showIn(
        [LiveList.parse(last.list), const MineList()],
        last.channel,
        before: before,
      );
    } on Exception catch (error, stack) {
      // The guide says itself that it cannot be read: it only opens on its
      // first channel.
      _log.warning(
        ref
            .read(redactorProvider)
            .redact('The last channel could not be read: $error'),
        null,
        stack,
      );
    }
  }

  /// Back from watching [channel], zapped to through [list], where it was
  /// at [position] of [channels] channels, if it was in it: the guide shows
  /// it there. Else, in « Mes chaînes » or in its genre.
  Future<void> showWatched(
    SortedChannel channel, {
    required LiveList list,
    required int? position,
    required int channels,
  }) async {
    // At once, before the lists are read again: « Récentes » have it first.
    if (position != null) {
      showRow(list, list is RecentList ? 0 : position, rows: channels);
    }
    try {
      await _showIn(
        [list, const MineList(), GenreList(channel.genre)],
        channel.key,
        before: state,
      );
    } on Exception catch (error, stack) {
      _log.warning(
        ref
            .read(redactorProvider)
            .redact('The channel watched could not be shown: $error'),
        null,
        stack,
      );
    }
  }

  /// Goes to the channel whose key is [key], in the first of [lists] that
  /// holds it, unless the viewer moved since [before].
  Future<void> _showIn(
    List<LiveList> lists,
    String key, {
    required GuideFocus before,
  }) async {
    for (final list in lists) {
      final channels = await ref.once(liveChannelsProvider(list).future);
      if (!ref.mounted) return;
      final focus = state;
      if (focus.list != before.list ||
          focus.row != before.row ||
          focus.zone != before.zone ||
          focus.onChannel != before.onChannel ||
          focus.at != before.at) {
        return;
      }
      final row = channels.indexWhere((live) => live.channel.key == key);
      if (row < 0) continue;
      if (list != focus.list || row != focus.row) {
        showRow(list, row, rows: channels.length);
      }
      return;
    }
  }

  // ---------- The pills

  /// To the pills, on that of the list shown: among the lists of its genre
  /// when it is a part of one.
  void toPills(GuideShelf shelf) {
    final list = state.list;
    final opened = list is GenreList && !list.whole ? list.genre : null;
    state = state._with(
      zone: GuideZone.pills,
      opened: opened,
      pill: chosenPill(guidePillsOf(shelf, opened: opened), list),
    );
  }

  /// To the pill [step] away: the list of a list pill shows at once.
  void pillStep(int step, GuideShelf shelf) {
    final focus = state;
    final pills = guidePillsOf(shelf, opened: focus.opened);
    final index = (focus.pill + step).clamp(0, pills.length - 1);
    if (index == focus.pill) return;
    if (pills[index] case final ListPill pill when pill.list != focus.list) {
      show(pill.list, pill: index);
    } else {
      state = focus._with(pill: index);
    }
  }

  /// The mouse is on the pill at [index]: selected, its list waits for the
  /// click.
  void pointPill(int index) {
    final focus = state;
    if (focus.zone == GuideZone.pills && focus.pill == index) return;
    state = focus._with(zone: GuideZone.pills, pill: index);
  }

  /// OK on the pill selected: into a genre, back out of it, or down to the
  /// channels of a list. The search, the visit and the panels are for the
  /// page.
  void pillPress(GuideShelf shelf) {
    final focus = state;
    final pills = guidePillsOf(shelf, opened: focus.opened);
    if (focus.pill >= pills.length) return;
    switch (pills[focus.pill]) {
      case OpenSearchPill() ||
          VisitPill() ||
          CountriesPill() ||
          CategoriesPill():
        return;
      case BackPill():
        _closeGenre(shelf);
      case final ListPill pill when pill.opens && focus.opened == null:
        final genre = pill.genre!.genre;
        final list = pill.holds(focus.list) ? focus.list : pill.list;
        if (list != focus.list) show(list);
        state = state._with(
          zone: GuideZone.pills,
          opened: genre,
          pill: chosenPill(guidePillsOf(shelf, opened: genre), list),
        );
      case final ListPill pill:
        final zone = pill.count > 0 ? GuideZone.grid : GuideZone.pills;
        if (pill.list != focus.list) {
          show(pill.list, pill: focus.pill, zone: zone);
        } else {
          state = focus._with(zone: zone);
        }
    }
  }

  /// Back on the pills: out of a genre. False when the menu is to answer.
  bool pillBack(GuideShelf shelf) {
    if (state.opened == null) return false;
    _closeGenre(shelf);
    return true;
  }

  /// Down from the pills, if the list has [rows].
  void toGrid({required int rows}) {
    if (rows > 0) state = state._with(zone: GuideZone.grid);
  }

  void _closeGenre(GuideShelf shelf) => state = state._with(
    zone: GuideZone.pills,
    opened: null,
    pill: chosenPill(guidePillsOf(shelf), state.list),
  );

  // ---------- The countries and the provider's lists

  /// Visits [country] (`GuideTV.dc.html`): the guide shows its first
  /// genre, on the pills.
  Future<void> visit(String country) async {
    _placed = true;
    ref.read(countryVisitProvider.notifier).start(country);
    final shelf = await readShelf(ref);
    if (!ref.mounted) return;
    final genre = shelf.genres.firstOrNull;
    _land(
      genre == null ? const MineList() : genre.lists.first.list,
      shelf,
      toPills: true,
    );
  }

  /// Ends the visit, back to the countries shown, on the pills: the list
  /// shown stays if they have its channels, the whole genre for a part of
  /// one; else « Mes chaînes ».
  Future<void> endVisit() async {
    ref.read(countryVisitProvider.notifier).end();
    await _settle(wholeGenre: true, toPills: true);
  }

  /// Shows [country] along with the others, from the panel of the
  /// countries: a visit of it ends. False when nothing changed.
  Future<bool> showCountry(String country) async {
    if (!await chooseCountryOf(ref, country, shown: true)) return false;
    if (!ref.mounted) return true;
    final visited = ref.read(countryVisitProvider) == country;
    if (visited) ref.read(countryVisitProvider.notifier).end();
    await _settle(wholeGenre: visited, toPills: false);
    return true;
  }

  /// Stops showing [country], from the panel of the countries: the list
  /// shown goes to « Mes chaînes » if it has no channels left. False for
  /// the last country shown.
  Future<bool> hideCountry(String country) async {
    if (!await chooseCountryOf(ref, country, shown: false)) return false;
    if (!ref.mounted) return true;
    await _settle(wholeGenre: false, toPills: false);
    return true;
  }

  /// Shows [category], a list of the provider, from its first channel, in
  /// the grid; [shelf] is what the pills are made of.
  void showCategory(ProviderCategory category, GuideShelf shelf) {
    final list = ProviderList(category.id, category.name);
    show(
      list,
      pill: chosenPill(guidePillsOf(shelf), list),
      zone: category.channels > 0 ? GuideZone.grid : GuideZone.pills,
      fromTop: true,
    );
  }

  /// After the countries browsed changed: the list shown if it still has
  /// channels, the whole genre for a part of one when [wholeGenre], else
  /// « Mes chaînes »; on its pill when [toPills], else on « Pays et
  /// régions », whose panel is open.
  Future<void> _settle({
    required bool wholeGenre,
    required bool toPills,
  }) async {
    final shelf = await readShelf(ref);
    final categories = await ref.once(providerCategoriesProvider.future);
    if (!ref.mounted) return;
    final list = switch (state.list) {
      final GenreList list => switch (shelf.genres
          .where((genre) => genre.genre == list.genre)
          .firstOrNull) {
        null => const MineList(),
        _ when wholeGenre => GenreList(list.genre),
        final GuideGenre genre
            when genre.lists.any((part) => part.list == list) =>
          list,
        _ => GenreList(list.genre),
      },
      final ProviderList list
          when !categories.any((category) => category.id == list.categoryId) =>
        const MineList(),
      final list => list,
    };
    _land(list, shelf, toPills: toPills);
  }

  /// Shows [list] of [shelf]; on its pill when [toPills], else on « Pays
  /// et régions ».
  void _land(LiveList list, GuideShelf shelf, {required bool toPills}) {
    _places.clear();
    final focus = state;
    final pills = guidePillsOf(shelf);
    final same = list == focus.list;
    state = focus._with(
      list: list,
      zone: GuideZone.pills,
      opened: null,
      pill: toPills
          ? chosenPill(pills, list)
          : pills.indexWhere((pill) => pill is CountriesPill),
      row: same ? null : 0,
      topRow: same ? null : 0,
      at: same ? GuideFocus._keep : null,
      onChannel: same ? null : false,
    );
  }

  // ---------- The grid

  /// To the programme [step] away in the row, whose cells are [slots]: the
  /// window follows; before the first one, the channel.
  void step(int step, List<GuideTimeSlot> slots, DateTime now) {
    final focus = state;
    if (slots.isEmpty) return;
    if (focus.onChannel) {
      if (step > 0) state = focus._with(onChannel: false, at: null);
      return;
    }
    final index = focus.selectedIn(slots, now);
    final next = index + step;
    if (next >= slots.length ||
        (next >= 0 && !slots[next].start.isBefore(focus.gridEnd))) {
      return;
    }
    if (next < 0 || !slots[next].end.isAfter(focus.gridStart)) {
      if (focus.window.isAfter(focus.gridStart)) {
        state = focus._with(
          window: focus._windowAt(
            focus._minutesOf(focus.window) - GuideMetrics.step,
          ),
          at: _latest(slots[index].start, focus.gridStart),
        );
      } else {
        state = focus._with(onChannel: true);
      }
      return;
    }
    final slot = slots[next];
    state = focus._with(
      at: _latest(slot.start, focus.gridStart),
      window: focus._reveal(slot, step),
    );
  }

  /// To the row [step] away, among [rows]; up from the first, the pills of
  /// [shelf]. The time selected stays.
  void rowStep(int step, {required int rows, required GuideShelf shelf}) {
    final focus = state;
    final last = max(rows - 1, 0);
    // The list may have become shorter since the row was selected.
    final from = min(focus.row, last);
    if (from + step < 0) {
      toPills(shelf);
      return;
    }
    final row = min(from + step, last);
    if (row == focus.row) return;
    state = focus._with(
      row: row,
      topRow: focus._topFor(row, rows, shown: _inSight),
    );
  }

  /// Whether the guide shows now, with the programme on air selected in
  /// the row whose cells are [slots].
  bool atNow(List<GuideTimeSlot> slots, DateTime now) {
    final focus = state;
    if (focus.onChannel ||
        focus.gridStart != GuideTimes.gridStartAt(now) ||
        focus.window != GuideTimes.windowAt(now)) {
      return false;
    }
    return focus.at == null ||
        slots.isEmpty ||
        focus.selectedIn(slots, now) == slotAt(slots, now);
  }

  /// Back to now; false if the guide is there already.
  bool backToNow(List<GuideTimeSlot> slots, DateTime now) {
    if (atNow(slots, now)) return false;
    state = state._with(
      gridStart: GuideTimes.gridStartAt(now),
      window: GuideTimes.windowAt(now),
      at: null,
      onChannel: false,
    );
    return true;
  }

  // ---------- The mouse

  /// The guide shows [rows] rows: more in a tall window than on a TV.
  // ignore: use_setters_to_change_properties, a notifier has no setter.
  void showsRows(int rows) => _inSight = rows;

  /// The mouse is on [row]: on its channel, or on its programme from [at],
  /// null for the one at now. Nothing moves under the mouse.
  void point(int row, {DateTime? at, bool onChannel = false}) {
    final focus = state;
    final from = at == null ? null : _latest(at, focus.window);
    state = focus._with(
      zone: GuideZone.grid,
      row: row,
      at: onChannel ? focus.at : from,
      onChannel: onChannel,
    );
  }

  /// The wheel: [step] rows further, among [rows]. What is selected stays
  /// at its place on the screen.
  void scrollRows(int step, {required int rows}) {
    final focus = state;
    final top = (focus.topRow + step).clamp(0, max<int>(0, rows - _inSight));
    if (top == focus.topRow) return;
    state = focus._with(
      topRow: top,
      row: (focus.row + top - focus.topRow).clamp(0, max<int>(0, rows - 1)),
    );
  }

  /// The wheel sideways, or an arrow of the ruler: [step] half hours
  /// further, at [now].
  void scrollTime(int step, DateTime now) {
    final focus = state;
    final window = focus._windowAt(
      focus._minutesOf(focus.window) + step * GuideMetrics.step,
    );
    if (window == focus.window) return;
    state = focus._with(
      window: window,
      onChannel: false,
      at: window == GuideTimes.windowAt(now)
          ? null
          : focus.focusTime(now).add(window.difference(focus.window)),
    );
  }

  // ---------- « Mes chaînes »

  /// Adds [channel] to « Mes chaînes », after the last number, or takes it
  /// out: whether it was added, and its number. Null without a
  /// subscription.
  Future<MineChange?> toggleMine(SortedChannel channel) =>
      toggleMineOf(ref, channel);

  static DateTime _latest(DateTime a, DateTime b) => a.isAfter(b) ? a : b;
}
