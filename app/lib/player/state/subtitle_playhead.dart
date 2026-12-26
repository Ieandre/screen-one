import 'dart:async';

import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_player/screen_one_player.dart';

/// Where [_player] is, at any moment: it only says it now and then, twice a
/// second on Android, too seldom to show subtitles in time.
final class SubtitlePlayhead {
  /// Follows [_player], by [_clock].
  new(this._player, this._clock)
    : _state = _player.state,
      _at = _clock.now(),
      _said = _player.state.position {
    _states = _player.states.listen(_follow);
  }

  /// A smaller gap with what the player says is left alone: a line at its
  /// edge would blink.
  static const _tolerance = Duration(milliseconds: 100);

  final MediaPlayer _player;
  final Clock _clock;
  late final StreamSubscription<PlaybackState> _states;
  final _moves = StreamController<void>.broadcast();

  /// What the player said last that counts, and when.
  PlaybackState _state;
  DateTime _at;

  /// The place it said last: it says it again when something else changes,
  /// though the video went on.
  Duration _said;

  /// Where the video is now.
  Duration get position => _state.isPlaying
      ? _state.position + _clock.now().difference(_at) * _state.speed
      : _state.position;

  /// The video jumped, stopped, started, or changed its speed.
  Stream<void> get moves => _moves.stream;

  /// How long until the video is at [to]; null while it does not play.
  Duration? until(Duration to) => _state.isPlaying && _state.speed > 0
      ? (to - position) * (1 / _state.speed)
      : null;

  void _follow(PlaybackState state) {
    final same =
        state.isPlaying == _state.isPlaying && state.speed == _state.speed;
    final again = state.position == _said;
    _said = state.position;
    if (same && (again || (state.position - position).abs() < _tolerance)) {
      return;
    }
    _state = state;
    _at = _clock.now();
    _moves.add(null);
  }

  /// Stops following the player.
  Future<void> dispose() async {
    await _states.cancel();
    await _moves.close();
  }
}

/// The lines of [timeline] while the video of [playhead] plays, shown
/// [delay] later.
Stream<List<String>> subtitlesInTime(
  SubtitleTimeline timeline,
  SubtitlePlayhead playhead, {
  required Duration delay,
}) {
  final lines = StreamController<List<String>>();
  StreamSubscription<void>? moves;
  Timer? next;
  List<String>? told;
  void show() {
    next?.cancel();
    final position = playhead.position - delay;
    final now = timeline.linesAt(position);
    if (!identical(now, told)) lines.add(told = now);
    final change = timeline.nextChange(position);
    if (change == null) return;
    final wait = playhead.until(change + delay);
    if (wait != null) next = Timer(wait, show);
  }

  lines
    ..onListen = () {
      moves = playhead.moves.listen((_) => show());
      show();
    }
    ..onCancel = () {
      next?.cancel();
      unawaited(moves?.cancel());
    };
  return lines.stream;
}
