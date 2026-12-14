import 'dart:math';

import 'package:flutter/foundation.dart';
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
  int _topFor(int row, int rows, {int? from}) {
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
/// the app runs.
@Riverpod(keepAlive: true)
class GuideNavigator extends _$GuideNavigator {
  @override
  GuideFocus build() {
    final now = ref.read(clockProvider).now();
    return GuideFocus(
      list: const MineList(),
      gridStart: GuideTimes.gridStartAt(now),
      window: GuideTimes.windowAt(now),
    );
  }

  /// Shows [list] from its first row, at now.
  void show(LiveList list, {int? pill, GuideZone? zone}) => state = state._with(
    list: list,
    row: 0,
    topRow: 0,
    at: null,
    onChannel: false,
    pill: pill,
    zone: zone,
  );

  /// Goes to [row] of [list], which has [rows], in the grid.
  void showRow(LiveList list, int row, {required int rows}) {
    final focus = state;
    state = focus._with(
      list: list,
      zone: GuideZone.grid,
      opened: null,
      row: row,
      topRow: focus._topFor(row, rows, from: list == focus.list ? null : 0),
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
    final now = ref.read(clockProvider).now();
    final moved = state._with(gridStart: GuideTimes.gridStartAt(now));
    state = moved._with(
      list: list,
      window: moved._windowAt(GuideFocus._floor(moved._minutesOf(at))),
      zone: GuideZone.grid,
      opened: null,
      row: row,
      topRow: moved._topFor(row, rows, from: 0),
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

  /// OK on the pill selected: into a genre, back out of it, or down to the
  /// channels of a list. The visit and the panels are for the page.
  void pillPress(GuideShelf shelf) {
    final focus = state;
    final pills = guidePillsOf(shelf, opened: focus.opened);
    if (focus.pill >= pills.length) return;
    switch (pills[focus.pill]) {
      case VisitPill() || CountriesPill() || CategoriesPill():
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

  /// Back on the pills: out of a genre, else down to the [rows] of the
  /// list. False when there is nothing to do.
  bool pillBack(GuideShelf shelf, {required int rows}) {
    if (state.opened != null) {
      _closeGenre(shelf);
      return true;
    }
    if (rows == 0) return false;
    state = state._with(zone: GuideZone.grid);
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
    if (ref.mounted) await _settle(wholeGenre: false, toPills: false);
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
    if (focus.row + step < 0) {
      toPills(shelf);
      return;
    }
    final row = min(max(focus.row + step, 0), max(rows - 1, 0));
    if (row == focus.row) return;
    state = focus._with(row: row, topRow: focus._topFor(row, rows));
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

  // ---------- « Mes chaînes »

  /// Adds [channel] to « Mes chaînes », after the last number, or takes it
  /// out: whether it was added, and its number. Null without a
  /// subscription.
  Future<MineChange?> toggleMine(SortedChannel channel) =>
      toggleMineOf(ref, channel);

  static DateTime _latest(DateTime a, DateTime b) => a.isAfter(b) ? a : b;
}
