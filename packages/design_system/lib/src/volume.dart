import 'package:flutter/widgets.dart';
import 'package:screen_one_design_system/src/buttons.dart';
import 'package:screen_one_design_system/src/colors.dart';
import 'package:screen_one_design_system/src/icons/icons.dart';
import 'package:screen_one_design_system/src/pointer.dart';
import 'package:screen_one_design_system/src/shapes.dart';

/// The volume of a video, on a computer: a round button that mutes, and a
/// line beside it while the mouse is on it.
class VolumeControl extends StatelessWidget {
  /// The volume [level], from 0 to 1.
  const new({
    required this.level,
    required this.muted,
    required this.label,
    required this.onMute,
    required this.onLevel,
    this.selected = false,
    this.lineFirst = false,
    super.key,
  });

  /// From 0 to 1.
  final double level;

  /// Without sound, whatever [level].
  final bool muted;

  /// What the button does: « Couper le son ».
  final String label;

  /// Whether it is selected with the keyboard.
  final bool selected;

  /// The line is at the left of the button.
  final bool lineFirst;

  /// The button is pressed.
  final VoidCallback onMute;

  /// Another volume is chosen on the line.
  final ValueChanged<double> onLevel;

  static const _line = 150.0;
  static const _gap = 18.0;
  static const _height = 6.0;
  static const _knob = 20.0;

  double get _shown => muted ? 0 : level.clamp(0.0, 1.0);

  @override
  Widget build(BuildContext context) => WheelSteps(
    onVertical: (step) => onLevel((_shown - step * volumeStep).clamp(0.0, 1.0)),
    child: Hovered(
      builder: (context, hovered) {
        final line = AnimatedContainer(
          duration: ScreenOneMotion.color,
          curve: ScreenOneMotion.ease,
          width: hovered ? _line + _gap : 0,
          height: RoundButtonSize.player.diameter,
          alignment: lineFirst ? Alignment.centerLeft : Alignment.centerRight,
          child: hovered
              ? OverflowBox(
                  minWidth: _line,
                  maxWidth: _line,
                  alignment: lineFirst
                      ? Alignment.centerLeft
                      : Alignment.centerRight,
                  child: _slider(),
                )
              : null,
        );
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (lineFirst) line,
            RoundButton(
              icon: _shown == 0 ? ScreenOneIcons.muted : ScreenOneIcons.volume,
              label: label,
              size: RoundButtonSize.player,
              overVideo: true,
              selected: hovered || selected,
              onPressed: onMute,
            ),
            if (!lineFirst) line,
          ],
        );
      },
    ),
  );

  Widget _slider() {
    void choose(Offset at) => onLevel((at.dx / _line).clamp(0.0, 1.0));
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (details) => choose(details.localPosition),
        onHorizontalDragUpdate: (details) => choose(details.localPosition),
        child: SizedBox(
          width: _line,
          height: RoundButtonSize.player.diameter,
          child: Stack(
            alignment: Alignment.centerLeft,
            clipBehavior: Clip.none,
            children: [
              _part(1, ScreenOneColors.playbackTrack),
              _part(_shown, ScreenOneColors.champagne),
              Positioned(
                left: _shown * _line - _knob / 2,
                child: const DecoratedBox(
                  decoration: BoxDecoration(
                    color: ScreenOneColors.selection,
                    shape: BoxShape.circle,
                  ),
                  child: SizedBox.square(dimension: _knob),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static Widget _part(double share, Color color) => Container(
    width: _line * share,
    height: _height,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(_height / 2),
    ),
  );
}

/// How much a step of the wheel changes the volume.
const volumeStep = 0.05;
