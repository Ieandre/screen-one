/// Source of the current time.
///
/// Logic never calls `DateTime.now()` itself: it receives a [Clock], so that
/// tests can set the time and stay reproducible.
abstract interface class Clock {
  /// The current local time.
  DateTime now();
}

/// The device clock, used by the app.
final class SystemClock implements Clock {
  /// Creates the device clock.
  const new();

  @override
  DateTime now() => DateTime.now();
}

/// A clock that only moves when told to, for tests.
final class ManualClock implements Clock {
  /// Creates a clock that reads [time] until it is moved.
  new(this.time);

  /// The time this clock reads. Set it to move the clock.
  DateTime time;

  @override
  DateTime now() => time;

  /// Moves the clock forward by [duration].
  void advance(Duration duration) => time = time.add(duration);
}
