import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:screen_one_core/src/subtitles/online_subtitles.dart';

/// What subtitles show at each moment of a video.
@immutable
final class SubtitleTimeline {
  const new _(this._times, this._shown);

  /// The timeline of [cues]: those that overlap show together, the first
  /// one above.
  factory of(List<SubtitleCue> cues) {
    final sorted = [...cues]..sort((a, b) => a.start.compareTo(b.start));
    final moments = {
      for (final cue in sorted) ...[cue.start, cue.end],
    }.toList()..sort();
    final times = <Duration>[];
    final shown = <List<String>>[];
    final active = <SubtitleCue>[];
    var next = 0;
    for (final moment in moments) {
      active.removeWhere((cue) => cue.end <= moment);
      while (next < sorted.length && sorted[next].start <= moment) {
        final cue = sorted[next++];
        if (cue.end > moment) active.add(cue);
      }
      times.add(moment);
      shown.add(
        List.unmodifiable({
          // Some files draw the same text twice, for its outline.
          for (final cue in active) ...cue.text.split('\n'),
        }),
      );
    }
    return SubtitleTimeline._(times, shown);
  }

  /// When what is shown changes, in order.
  final List<Duration> _times;

  /// What is shown from each of [_times] to the next.
  final List<List<String>> _shown;

  /// The lines shown at [position]; none between two cues.
  List<String> linesAt(Duration position) {
    final index = _after(position) - 1;
    return index < 0 ? const [] : _shown[index];
  }

  /// When what is shown changes next, after [position]; null when it does
  /// not any more.
  Duration? nextChange(Duration position) {
    final index = _after(position);
    return index < _times.length ? _times[index] : null;
  }

  /// The index of the first of [_times] after [position].
  int _after(Duration position) {
    var low = 0;
    var high = _times.length;
    while (low < high) {
      final middle = (low + high) ~/ 2;
      if (_times[middle] <= position) {
        low = middle + 1;
      } else {
        high = middle;
      }
    }
    return low;
  }
}
