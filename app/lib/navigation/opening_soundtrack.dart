import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:screen_one/device/data/opening_sound.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

part 'opening_soundtrack.g.dart';

/// What plays the sound of the opening. Tests note what it is asked.
@Riverpod(keepAlive: true)
OpeningSound openingSound(Ref ref) => DeviceOpeningSound();

/// The sound of one opening, in time with its movements (DECISIONS.md,
/// point 6, « Son de l'ouverture »).
final class OpeningSoundtrack {
  /// The sound of an opening, played by [_sound].
  new(this._sound);

  /// How long after a movement starts it is seen: the first frame that
  /// moves is built, drawn, then shown.
  @visibleForTesting
  static const pictureDelay = Duration(milliseconds: 60);

  /// The longest a movement waits for its sound. Beyond, the device is
  /// mistaken, or a Bluetooth speaker is late for everything.
  @visibleForTesting
  static const longestLead = Duration(milliseconds: 250);

  /// After the breath, how long the hit is still expected. Later, as when
  /// the catalog is updated, it would only startle.
  static const suspense = Duration(seconds: 4);

  /// How long the hit rings.
  static const _ringing = Duration(seconds: 4);

  final OpeningSound _sound;
  var _asked = false;
  var _over = false;
  var _ready = false;
  var _breathed = false;
  Timer? _end;

  /// Gets the sound ready, once.
  Future<void> prepare() async {
    if (_asked || _over) return;
    _asked = true;
    final ready = await _sound.prepare();
    if (_over) {
      await _sound.release();
    } else {
      _ready = ready;
    }
  }

  /// Plays the sound of [move], and tells how long to wait before moving
  /// for both to come together. Nothing when [silent], or without the
  /// breath before.
  Duration play(CurtainMove move, {required bool silent}) {
    final cue = switch (move) {
      CurtainMove.name => OpeningCue.breath,
      CurtainMove.lift => OpeningCue.hit,
    };
    if (silent || !_ready || (cue == OpeningCue.hit && !_breathed)) {
      stop();
      return Duration.zero;
    }
    _breathed = true;
    unawaited(_sound.play(cue));
    _end?.cancel();
    _end = Timer(cue == OpeningCue.breath ? suspense : _ringing, stop);
    final lead = _sound.latency + openingCueAttack - pictureDelay;
    if (lead <= Duration.zero) return Duration.zero;
    return lead < longestLead ? lead : longestLead;
  }

  /// Ends the sound of this opening, for good.
  void stop() {
    _end?.cancel();
    if (_over) return;
    _over = true;
    if (_ready) unawaited(_sound.release());
    _ready = false;
  }
}
