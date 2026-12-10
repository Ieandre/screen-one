import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/live/state/live_channels.dart';
import 'package:screen_one_core/screen_one_core.dart';

part 'live_programs.g.dart';

/// The time, at the start of each minute: what the clock and the guide
/// show follows it.
@riverpod
Stream<DateTime> minute(Ref ref) {
  final clock = ref.watch(clockProvider);
  final minutes = StreamController<DateTime>();
  Timer? timer;
  void next() {
    final now = clock.now();
    timer = Timer(
      Duration(
        seconds: Duration.secondsPerMinute - now.second,
        milliseconds: -now.millisecond,
      ),
      () {
        minutes.add(clock.now());
        next();
      },
    );
  }

  minutes.add(clock.now());
  next();
  ref.onDispose(() {
    timer?.cancel();
    unawaited(minutes.close());
  });
  return minutes.stream;
}

/// A programme of the guide, with its end: the start of the next one when
/// the guide does not give it.
typedef TimedProgram = ({GuideProgram program, DateTime? end});

/// What a channel shows: the programme on air, if the guide knows it, and
/// the ones after it.
typedef LivePrograms = ({TimedProgram? now, List<TimedProgram> next});

/// What [channel] shows now, and next, as the minutes go by.
@riverpod
Future<LivePrograms> livePrograms(Ref ref, SortedChannel channel) async {
  final now = await ref.watch(minuteProvider.future);
  const none = (now: null, next: <TimedProgram>[]);
  final source = await ref.watch(liveSourceProvider.future);
  if (source == null || channel.guideIds.isEmpty) return none;
  final guide = await ref.watch(guideRepositoryProvider.future);
  final found = await guide.onNow(source.id, channel.guideIds, at: now);
  // The guide of the first identifier that has one.
  final first = channel.guideIds
      .map((id) => found[id] ?? const <GuideProgram>[])
      .where((list) => list.isNotEmpty)
      .firstOrNull;
  if (first == null) return none;
  final timed = [
    for (final (index, program) in first.indexed)
      (
        program: program,
        end:
            program.end ??
            (index + 1 < first.length ? first[index + 1].start : null),
      ),
  ];
  final current = timed.first;
  final onAir =
      !current.program.start.isAfter(now) &&
      (current.end == null || current.end!.isAfter(now));
  return onAir
      ? (now: current, next: timed.skip(1).toList())
      : (now: null, next: timed);
}
