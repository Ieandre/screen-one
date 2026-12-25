import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:screen_one/device/computer.dart';
import 'package:screen_one/device/state/full_screen.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/player/state/sound_volume.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

/// A mouse over a video: moving it shows what covers the video, the arrow
/// goes with it, a double click changes to the full screen and back, and
/// the wheel changes the volume.
class VideoMouse extends ConsumerStatefulWidget {
  /// The mouse over [child], the video and what covers it.
  const new({
    required this.child,
    required this.arrowShown,
    required this.onMove,
    required this.onClick,
    required this.onTouch,
    required this.onVolume,
    super.key,
  });

  /// The video and what covers it.
  final Widget child;

  /// Whether the arrow of the mouse is shown.
  final bool arrowShown;

  /// The mouse moves.
  final VoidCallback onMove;

  /// A click on the video itself.
  final VoidCallback onClick;

  /// A finger on the video itself.
  final VoidCallback onTouch;

  /// The wheel changed the volume.
  final VoidCallback onVolume;

  @override
  ConsumerState<VideoMouse> createState() => _VideoMouseState();
}

class _VideoMouseState extends ConsumerState<VideoMouse> {
  /// Runs after a click: another one makes a double click.
  Timer? _again;

  @override
  void dispose() {
    _again?.cancel();
    super.dispose();
  }

  void _onTapUp(TapUpDetails details) {
    if (details.kind != PointerDeviceKind.mouse) {
      widget.onTouch();
      return;
    }
    // Answered at once, and undone by the second click: waiting for it
    // would make every pause late.
    widget.onClick();
    if (_again?.isActive ?? false) {
      _again?.cancel();
      unawaited(ref.read(fullScreenProvider.notifier).toggle());
    } else {
      _again = Timer(kDoubleTapTimeout, () {});
    }
  }

  void _onMove(PointerEvent event) {
    if (event.kind == PointerDeviceKind.mouse && event.delta != Offset.zero) {
      widget.onMove();
    }
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerHover: _onMove,
    onPointerMove: _onMove,
    child: MouseRegion(
      cursor: widget.arrowShown ? MouseCursor.defer : SystemMouseCursors.none,
      child: WheelSteps(
        onVertical: onComputer
            ? (step) {
                ref
                    .read(soundVolumeProvider.notifier)
                    .change(-step * volumeStep);
                widget.onVolume();
              }
            : null,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapUp: _onTapUp,
          child: widget.child,
        ),
      ),
    ),
  );
}

/// What the keys of a computer do on any video: F for the full screen, M
/// for the sound, and Escape out of the full screen first. Null for the
/// other keys, and on a TV.
VoidCallback? videoKey(
  WidgetRef ref,
  LogicalKeyboardKey key, {
  required VoidCallback onVolume,
}) {
  if (!onComputer) return null;
  void fullScreen() =>
      unawaited(ref.read(fullScreenProvider.notifier).toggle());
  return switch (key) {
    LogicalKeyboardKey.keyF => fullScreen,
    LogicalKeyboardKey.escape when ref.read(fullScreenProvider) => fullScreen,
    LogicalKeyboardKey.keyM => () {
      ref.read(soundVolumeProvider.notifier).toggleMute();
      onVolume();
    },
    _ => null,
  };
}

/// The volume chosen, said: « Volume : 60 % ».
String volumeSaid(BuildContext context, WidgetRef ref) =>
    AppLocalizations.of(context)
        .playerVolume((ref.read(soundVolumeProvider).heard * 100).round());

/// The volume, among the buttons of a video.
class SoundControl extends ConsumerWidget {
  /// The volume; [lineFirst] puts its line at the left of the button.
  const new({this.selected = false, this.lineFirst = false, super.key});

  /// Whether it is selected with the keyboard.
  final bool selected;

  /// Its line is at the left of the button.
  final bool lineFirst;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = AppLocalizations.of(context);
    final (:level, :muted) = ref.watch(soundVolumeProvider);
    final volume = ref.read(soundVolumeProvider.notifier);
    return VolumeControl(
      level: level,
      muted: muted,
      label: muted || level == 0 ? text.playerUnmute : text.playerMute,
      selected: selected,
      lineFirst: lineFirst,
      onMute: volume.toggleMute,
      onLevel: volume.choose,
    );
  }
}

/// A button over the video that lights up under the mouse.
class VideoButton extends StatelessWidget {
  /// The button that shows [icon], named by [label].
  const new({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.selected = false,
    super.key,
  });

  /// What it shows.
  final IconShape icon;

  /// What it does.
  final String label;

  /// What pressing it does.
  final VoidCallback onPressed;

  /// Whether it is selected with the keyboard.
  final bool selected;

  @override
  Widget build(BuildContext context) => Hovered(
    builder: (context, hovered) => RoundButton(
      icon: icon,
      label: label,
      size: RoundButtonSize.player,
      overVideo: true,
      selected: hovered || selected,
      onPressed: onPressed,
    ),
  );
}

/// To the full screen, or back to the window.
class FullScreenButton extends ConsumerWidget {
  /// The button.
  const new({this.selected = false, super.key});

  /// Whether it is selected with the keyboard.
  final bool selected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = AppLocalizations.of(context);
    final full = ref.watch(fullScreenProvider);
    return VideoButton(
      icon: full ? ScreenOneIcons.windowed : ScreenOneIcons.fullScreen,
      label: full ? text.playerWindowed : text.playerFullScreen,
      selected: selected,
      onPressed: () =>
          unawaited(ref.read(fullScreenProvider.notifier).toggle()),
    );
  }
}
