import 'dart:math';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/live/state/live_channels.dart';
import 'package:screen_one/live/state/live_programs.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

part 'guide_grid.g.dart';

/// The times of the TV guide (`GuideTV.dc.html`).
abstract final class GuideTimes {
  /// The grid starts this long before the window of now.
  static const before = Duration(minutes: 90);

  /// The grid ends this long after the window of now.
  static const after = Duration(hours: 12);

  /// The window in sight.
  static const window = Duration(minutes: GuideMetrics.windowMinutes);

  /// The window moves by this much.
  static const step = Duration(minutes: GuideMetrics.step);

  /// An event without an end is expected to last this long.
  static const event = Duration(hours: 2);

  /// The half hour [time] is in, on the device: 21:47 is in 21:30.
  static DateTime halfHourOf(DateTime time) {
    final local = time.toLocal();
    return DateTime(
      local.year,
      local.month,
      local.day,
      local.hour,
      local.minute - local.minute % GuideMetrics.step,
    );
  }

  /// The window of [now]: from its half hour.
  static DateTime windowAt(DateTime now) => halfHourOf(now);

  /// Where the grid of [now] starts.
  static DateTime gridStartAt(DateTime now) => windowAt(now).subtract(before);

  /// Where a grid that starts at [start] ends.
  static DateTime gridEndOf(DateTime start) => start.add(before + after);

  /// From [from] to [to], in minutes.
  static double minutesBetween(DateTime from, DateTime to) =>
      to.difference(from).inSeconds / Duration.secondsPerMinute;
}

/// What a cell of the guide holds.
enum GuideSlotKind {
  /// A programme of the guide.
  program,

  /// The guide says nothing of this time: « Programme non communiqué ».
  noGuide,

  /// An event channel shows nothing: « Pas d'événement ».
  noEvent,

  /// An event channel, before its match: « Pas encore commencé ».
  notStarted,

  /// The match an event channel announces.
  event,
}

/// A cell of a row of the guide: from its start to its end, with its
/// programme if the guide has one.
typedef GuideTimeSlot = ({
  DateTime start,
  DateTime end,
  GuideSlotKind kind,
  TimedProgram? program,
});

/// The cells of [channel] from [from] to [until], with [programs], its
/// programmes in order: the gaps of the guide are « Programme non
/// communiqué », and an event channel without a guide shows its match.
List<GuideTimeSlot> slotsOf(
  SortedChannel channel,
  List<TimedProgram> programs, {
  required DateTime from,
  required DateTime until,
}) {
  GuideTimeSlot gap(DateTime start, DateTime end, GuideSlotKind kind) =>
      (start: start, end: end, kind: kind, program: null);
  if (programs.isEmpty) {
    return channel.genre == ChannelGenre.events
        ? _eventSlots(channel.event, from: from, until: until)
        : [gap(from, until, GuideSlotKind.noGuide)];
  }
  final slots = <GuideTimeSlot>[];
  var cursor = from;
  for (final timed in programs) {
    final start = timed.program.start;
    final end = timed.end ?? until;
    if (!end.isAfter(cursor) || !start.isBefore(until)) continue;
    if (start.isAfter(cursor)) {
      slots.add(gap(cursor, start, GuideSlotKind.noGuide));
    }
    // The first one may start before the grid; the others start where the
    // one before ends, should the guide make them overlap.
    final shown = slots.isEmpty || start.isAfter(cursor) ? start : cursor;
    slots.add((
      start: shown,
      end: end,
      kind: GuideSlotKind.program,
      program: timed,
    ));
    cursor = end;
  }
  if (cursor.isBefore(until)) {
    slots.add(gap(cursor, until, GuideSlotKind.noGuide));
  }
  if (slots.isEmpty) return [gap(from, until, GuideSlotKind.noGuide)];
  return slots;
}

List<GuideTimeSlot> _eventSlots(
  ChannelEvent? event, {
  required DateTime from,
  required DateTime until,
}) {
  GuideTimeSlot slot(DateTime start, DateTime end, GuideSlotKind kind) =>
      (start: start, end: end, kind: kind, program: null);
  final start = event?.start;
  if (event == null) return [slot(from, until, GuideSlotKind.noEvent)];
  if (start == null) return [slot(from, until, GuideSlotKind.notStarted)];
  final end = event.end ?? start.add(GuideTimes.event);
  if (!end.isAfter(from)) return [slot(from, until, GuideSlotKind.noEvent)];
  if (!start.isBefore(until)) {
    return [slot(from, until, GuideSlotKind.notStarted)];
  }
  return [
    if (start.isAfter(from)) slot(from, start, GuideSlotKind.notStarted),
    slot(start, end, GuideSlotKind.event),
    if (end.isBefore(until)) slot(end, until, GuideSlotKind.noEvent),
  ];
}

/// The cell of [slots] at [time]: the first if [time] is before them, the
/// last if after.
int slotAt(List<GuideTimeSlot> slots, DateTime time) {
  for (final (index, slot) in slots.indexed) {
    if (!slot.start.isAfter(time) && slot.end.isAfter(time)) return index;
  }
  return slots.isNotEmpty && time.isBefore(slots.first.start)
      ? 0
      : max(0, slots.length - 1);
}

/// The programmes of [channel] from [from] to [until], in order, each
/// with its end; none when the guide has none.
@riverpod
Future<List<TimedProgram>> guideRow(
  Ref ref,
  SortedChannel channel,
  DateTime from,
  DateTime until,
) async {
  final source = await ref.watch(liveSourceProvider.future);
  if (source == null || channel.guideIds.isEmpty) return const [];
  final guide = await ref.watch(guideRepositoryProvider.future);
  final found = await guide.programs(
    source.id,
    channel.guideIds,
    from: from,
    until: until,
  );
  return timedOf(firstGuideOf(channel.guideIds, found));
}
