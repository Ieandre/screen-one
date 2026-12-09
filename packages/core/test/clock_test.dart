import 'package:screen_one_core/screen_one_core.dart';
import 'package:test/test.dart';

void main() {
  group('SystemClock', () {
    test('reads the device time', () {
      final before = DateTime.now();
      final now = const SystemClock().now();
      final after = DateTime.now();

      expect(now.isBefore(before), isFalse);
      expect(now.isAfter(after), isFalse);
    });
  });

  group('ManualClock', () {
    final start = DateTime(2026, 12, 9, 20, 30);

    test('reads the initial time until moved', () {
      final clock = ManualClock(start);

      expect(clock.now(), start);
      expect(clock.now(), start);
    });

    test('advances by a duration', () {
      final clock = ManualClock(start)..advance(const Duration(minutes: 90));

      expect(clock.now(), DateTime(2026, 12, 9, 22));
    });

    test('can be set to any time', () {
      final later = DateTime(2027);
      final clock = ManualClock(start)..time = later;

      expect(clock.now(), later);
    });
  });
}
