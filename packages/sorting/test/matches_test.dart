import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_sorting/src/matches.dart';
import 'package:test/test.dart';

void main() {
  final evening = MatchClocks(now: DateTime.utc(2026, 12, 7, 18));

  group('readMatch', () {
    test('reads a dated match in the time of the server', () {
      final clocks = MatchClocks(
        now: DateTime.utc(2026, 12, 7, 18),
        serverOffset: const Duration(hours: 1),
      );
      expect(
        readMatch('Lens vs Lille (2026-12-07 20:45:00)', clocks),
        ChannelEvent(
          title: 'Lens – Lille',
          start: DateTime.utc(2026, 12, 7, 19, 45),
          end: DateTime.utc(2026, 12, 7, 21, 45),
        ),
      );
    });

    test('reads the competition before or around the match', () {
      expect(
        readMatch('UEFA Champions League | Lens vs Lille', evening),
        const ChannelEvent(
          title: 'Lens – Lille',
          competition: 'UEFA Champions League',
        ),
      );
      expect(
        readMatch('Premier League - Arsenal v Chelsea', evening)?.competition,
        'Premier League',
      );
      expect(readMatch('Round 2 | Lens vs Lille', evening)?.competition, null);
    });

    test('reads a channel that announces no opponents', () {
      expect(
        readMatch('Formula 1 | Abu Dhabi Grand Prix', evening),
        const ChannelEvent(
          title: 'Formula 1',
          competition: 'Abu Dhabi Grand Prix',
        ),
      );
    });

    test('cleans the title', () {
      expect(
        readMatch(
          'Quebec Remparts vs Baie-Comeau Drakkar (Quebec vs Baie-Comeau)',
          evening,
        )?.title,
        'Quebec Remparts – Baie-Comeau Drakkar',
      );
      expect(
        readMatch('Dec 7 - Lens vs Lille LIVE NOW', evening)?.title,
        'Lens – Lille',
      );
    });

    test('gives each sport its length', () {
      Duration? length(String info) {
        final event = readMatch(info, evening)!;
        return event.end?.difference(event.start!);
      }

      expect(length('Lens vs Lille 9pm'), const Duration(minutes: 120));
      expect(
        length('NBA | Lakers vs Celtics 9pm'),
        const Duration(minutes: 150),
      );
      expect(
        length('Tennis | Alcaraz vs Sinner 9pm'),
        const Duration(hours: 3),
      );
    });

    test('reads a time of day as today in the time of the server', () {
      final clocks = MatchClocks(
        now: DateTime.utc(2026, 12, 7, 23, 30),
        serverOffset: const Duration(hours: 2),
      );
      expect(
        readMatch('Celtic vs Rangers 8pm', clocks)?.start,
        DateTime.utc(2026, 12, 8, 18),
      );
      expect(
        readMatch('Celtic vs Rangers 17:15 pm', clocks)?.start,
        DateTime.utc(2026, 12, 8, 15, 15),
      );
      expect(
        readMatch('Celtic vs Rangers 12:30am', clocks)?.start,
        DateTime.utc(2026, 12, 7, 22, 30),
      );
    });

    test('reads a US date in Eastern time, summer time included', () {
      expect(
        readMatch('Lakers vs Celtics @ Dec 7 7:00 PM', evening)?.start,
        DateTime.utc(2026, 12, 8),
      );
      expect(
        readMatch(
          'Round 4 - Game 2: OSH @ LDN | UPCOMING | Sat May 10th 7:00PM',
          evening,
        ),
        ChannelEvent(
          title: 'Game 2: OSH – LDN',
          competition: 'Round 4',
          start: DateTime.utc(2026, 5, 10, 23),
          end: DateTime.utc(2026, 5, 11, 1),
        ),
      );
    });

    test('puts a US date in the coming year when it is close', () {
      final newYearsEve = MatchClocks(now: DateTime.utc(2026, 12, 30));
      expect(
        readMatch('Knicks vs Nets Jan 2 7:30 PM', newYearsEve)?.start,
        DateTime.utc(2027, 1, 3, 0, 30),
      );
    });

    test('leaves out a time that does not exist', () {
      expect(
        readMatch('Lens vs Lille (2026-02-30 20:00)', evening),
        const ChannelEvent(title: 'Lens – Lille'),
      );
      expect(readMatch('Lens vs Lille Feb 30 7:00 PM', evening)?.start, null);
      expect(readMatch('Lens vs Lille 25:00', evening)?.start, null);
    });

    test('reads no match without a title', () {
      expect(readMatch('(2026-12-07 20:45)', evening), null);
      expect(readMatch('  ', evening), null);
    });
  });

  group('usEasternOffset', () {
    test('is summer time from the second Sunday of March at 2:00', () {
      expect(usEasternOffset(DateTime.utc(2026, 3, 8, 1, 59)).inHours, -5);
      expect(usEasternOffset(DateTime.utc(2026, 3, 8, 2)).inHours, -4);
      expect(usEasternOffset(DateTime.utc(2027, 3, 13, 12)).inHours, -5);
      expect(usEasternOffset(DateTime.utc(2027, 3, 14, 12)).inHours, -4);
    });

    test('until the first Sunday of November at 2:00', () {
      expect(usEasternOffset(DateTime.utc(2026, 11, 1, 1, 59)).inHours, -4);
      expect(usEasternOffset(DateTime.utc(2026, 11, 1, 2)).inHours, -5);
    });
  });
}
