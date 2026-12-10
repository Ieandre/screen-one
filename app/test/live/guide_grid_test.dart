import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one/live/state/guide_grid.dart';
import 'package:screen_one/live/state/live_programs.dart';
import 'package:screen_one_core/screen_one_core.dart';

const _france2 = SortedChannel(
  name: 'France 2',
  country: 'FR',
  genre: ChannelGenre.general,
  versions: [ChannelVersion(streamId: 21, quality: ChannelQuality.hd)],
  guideIds: ['France2.fr'],
);

DateTime _at(int hour, [int minute = 0]) =>
    DateTime(2026, 12, 10, hour, minute);

TimedProgram _program(String title, DateTime start, DateTime? end) => (
  program: GuideProgram(
    channelId: 'France2.fr',
    start: start,
    end: end,
    title: title,
  ),
  end: end,
);

SortedChannel _event(ChannelEvent? event) => SortedChannel(
  name: 'Ligue 1+ 2',
  country: 'FR',
  genre: ChannelGenre.events,
  versions: const [ChannelVersion(streamId: 2, quality: ChannelQuality.hd)],
  event: event,
);

void main() {
  final from = _at(20);
  final until = _at(23);

  List<(DateTime, DateTime, GuideSlotKind, String?)> shape(
    List<GuideTimeSlot> slots,
  ) => [
    for (final slot in slots)
      (slot.start, slot.end, slot.kind, slot.program?.program.title),
  ];

  test('the grid follows the half hours of the device', () {
    expect(GuideTimes.halfHourOf(_at(21, 47)), _at(21, 30));
    expect(GuideTimes.halfHourOf(_at(21, 12)), _at(21));
    expect(GuideTimes.windowAt(_at(21, 47)), _at(21, 30));
    expect(GuideTimes.gridStartAt(_at(21, 47)), _at(20));
    expect(GuideTimes.gridEndOf(_at(20)), DateTime(2026, 12, 11, 9, 30));
    expect(GuideTimes.minutesBetween(_at(20), _at(21, 47)), 107);
  });

  test('a channel without a guide is « Programme non communiqué » all '
      'along', () {
    expect(shape(slotsOf(_france2, const [], from: from, until: until)), [
      (from, until, GuideSlotKind.noGuide, null),
    ]);
  });

  test('the gaps of the guide are « Programme non communiqué », and the '
      'first programme may start before the grid', () {
    final slots = slotsOf(
      _france2,
      [
        _program('Le journal', _at(19, 30), _at(20, 30)),
        _program('Rugby', _at(21), _at(22, 45)),
        // Overlapping the one before: it starts where that one ends.
        _program('Le journal de la nuit', _at(22, 30), null),
      ],
      from: from,
      until: until,
    );

    expect(shape(slots), [
      (_at(19, 30), _at(20, 30), GuideSlotKind.program, 'Le journal'),
      (_at(20, 30), _at(21), GuideSlotKind.noGuide, null),
      (_at(21), _at(22, 45), GuideSlotKind.program, 'Rugby'),
      // Without an end, it runs to the end of the grid.
      (_at(22, 45), until, GuideSlotKind.program, 'Le journal de la nuit'),
    ]);
  });

  test('programmes out of the grid are left out, and the end is filled', () {
    final slots = slotsOf(
      _france2,
      [
        _program('Before', _at(18), _at(19)),
        _program('Rugby', _at(21), _at(22)),
        _program('After', _at(23, 30), _at(23, 45)),
      ],
      from: from,
      until: until,
    );

    expect(shape(slots), [
      (from, _at(21), GuideSlotKind.noGuide, null),
      (_at(21), _at(22), GuideSlotKind.program, 'Rugby'),
      (_at(22), until, GuideSlotKind.noGuide, null),
    ]);
  });

  test('an event channel without a guide shows its match', () {
    final match = ChannelEvent(
      title: 'Lens – Lille',
      start: _at(21),
      end: _at(22, 45),
    );
    expect(shape(slotsOf(_event(match), const [], from: from, until: until)), [
      (from, _at(21), GuideSlotKind.notStarted, null),
      (_at(21), _at(22, 45), GuideSlotKind.event, null),
      (_at(22, 45), until, GuideSlotKind.noEvent, null),
    ]);
    // Without an end: two hours.
    expect(
      shape(
        slotsOf(
          _event(ChannelEvent(title: 'Lens – Lille', start: _at(19, 30))),
          const [],
          from: from,
          until: until,
        ),
      ),
      [
        (_at(19, 30), _at(21, 30), GuideSlotKind.event, null),
        (_at(21, 30), until, GuideSlotKind.noEvent, null),
      ],
    );
  });

  test('an event channel shows nothing without a match, or once it is '
      'over', () {
    for (final event in [
      null,
      ChannelEvent(title: 'Over', start: _at(17), end: _at(19)),
    ]) {
      expect(
        shape(slotsOf(_event(event), const [], from: from, until: until)),
        [(from, until, GuideSlotKind.noEvent, null)],
      );
    }
    for (final event in [
      const ChannelEvent(title: 'Some day'),
      ChannelEvent(title: 'Tomorrow', start: _at(23, 30)),
    ]) {
      expect(
        shape(slotsOf(_event(event), const [], from: from, until: until)),
        [(from, until, GuideSlotKind.notStarted, null)],
      );
    }
  });

  test('finds the cell at a time', () {
    final slots = slotsOf(
      _france2,
      [_program('Rugby', _at(21), _at(22))],
      from: from,
      until: until,
    );
    expect(slotAt(slots, _at(20, 10)), 0);
    expect(slotAt(slots, _at(21)), 1);
    expect(slotAt(slots, _at(22, 30)), 2);
    expect(slotAt(slots, _at(19)), 0);
    expect(slotAt(slots, _at(23, 30)), 2);
    expect(slotAt(const [], _at(21)), 0);
  });
}
