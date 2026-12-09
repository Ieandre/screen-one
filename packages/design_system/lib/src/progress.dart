import 'package:flutter/widgets.dart';
import 'package:screen_one_design_system/src/colors.dart';
import 'package:screen_one_design_system/src/effects.dart';
import 'package:screen_one_design_system/src/glass.dart';
import 'package:screen_one_design_system/src/shapes.dart';
import 'package:screen_one_design_system/src/text.dart';

/// The playback bar of the player: what is loaded, what is played, the time
/// played and the time left under it. [selected], it thickens and shows
/// its knob; while the viewer moves through the video, a bubble above the
/// knob shows the time aimed at and the jump: « 28:12 +1 min ».
///
/// It lies over the video: its bubble is tinted glass, never blurred.
class PlaybackBar extends StatelessWidget {
  /// The bar, [played] and [buffered] from 0 to 1.
  const new({
    required this.played,
    required this.buffered,
    required this.elapsed,
    required this.remaining,
    this.selected = false,
    this.aim,
    this.jump,
    super.key,
  });

  /// How much was played, from 0 to 1.
  final double played;

  /// How much is loaded, from 0 to 1.
  final double buffered;

  /// The time played: « 28:12 ».
  final String elapsed;

  /// The time left: « −40:48 ».
  final String remaining;

  /// The bar has the remote's attention.
  final bool selected;

  /// The time aimed at, while moving through the video: the bubble shows it.
  final String? aim;

  /// The jump, in the bubble: « +1 min ».
  final String? jump;

  /// Its height: the bubble, the bar and the times.
  static const height = 130.0;

  static const _barCenter = 75.0;
  static const _timesTop = 98.0;
  static const _bar = 6.0;
  static const _barSelected = 10.0;
  static const _knob = 28.0;
  static const _bubbleRise = 10.0;
  static const _bubblePadding = EdgeInsets.symmetric(
    horizontal: 18,
    vertical: 10,
  );
  static const _bubbleRadius = 24.0;
  static const _bubbleGap = 10.0;

  @override
  Widget build(BuildContext context) {
    final full = Effects.of(context) == EffectsLevel.full;
    final played = this.played.clamp(0.0, 1.0);
    final buffered = this.buffered.clamp(0.0, 1.0);
    final aim = this.aim;
    final jump = this.jump;
    return SizedBox(
      height: height,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final knobX = width * played;
          return Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: 0,
                right: 0,
                top: _barCenter - _barSelected / 2,
                height: _barSelected,
                child: Center(
                  child: AnimatedContainer(
                    duration: ScreenOneMotion.bar,
                    curve: ScreenOneMotion.ease,
                    height: selected ? _barSelected : _bar,
                    child: CustomPaint(
                      size: Size.infinite,
                      painter: _BarPainter(played: played, buffered: buffered),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: knobX - _knob / 2,
                top: _barCenter - _knob / 2,
                child: AnimatedScale(
                  scale: selected ? 1 : 0,
                  duration: ScreenOneMotion.bar,
                  curve: ScreenOneMotion.curve,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: ScreenOneColors.selection,
                      shape: BoxShape.circle,
                      boxShadow: full ? ScreenOneShadows.playbackKnob : null,
                    ),
                    child: const SizedBox.square(dimension: _knob),
                  ),
                ),
              ),
              Positioned(
                left: knobX,
                top: 0,
                child: FractionalTranslation(
                  translation: const Offset(-0.5, 0),
                  child: AnimatedOpacity(
                    opacity: aim == null ? 0 : 1,
                    duration: ScreenOneMotion.color,
                    curve: ScreenOneMotion.ease,
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(end: aim == null ? _bubbleRise : 0),
                      duration: ScreenOneMotion.grow,
                      curve: ScreenOneMotion.curve,
                      builder: (context, rise, bubble) => Transform.translate(
                        offset: Offset(0, rise),
                        child: bubble,
                      ),
                      child: Glass(
                        borderRadius: BorderRadius.circular(_bubbleRadius),
                        tint: ScreenOneColors.playbackBubble,
                        overVideo: true,
                        child: Padding(
                          padding: _bubblePadding,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            spacing: _bubbleGap,
                            children: [
                              Text(
                                aim ?? elapsed,
                                style: ScreenOneListText.bubbleTime,
                              ),
                              if (jump != null)
                                Text(jump, style: ScreenOneListText.bubbleJump),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 0,
                top: _timesTop,
                child: Text(elapsed, style: ScreenOneListText.playbackTime),
              ),
              Positioned(
                right: 0,
                top: _timesTop,
                child: Text(
                  remaining,
                  style: ScreenOneListText.playbackTime.copyWith(
                    color: ScreenOneColors.playbackTimeLeft,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _BarPainter extends CustomPainter {
  new({required this.played, required this.buffered});

  final double played;
  final double buffered;

  @override
  void paint(Canvas canvas, Size size) {
    final shape = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(size.height / 2),
    );
    canvas
      ..save()
      ..clipRRect(shape)
      ..drawRect(
        Offset.zero & size,
        Paint()..color = ScreenOneColors.playbackTrack,
      )
      ..drawRect(
        Rect.fromLTWH(0, 0, size.width * buffered, size.height),
        Paint()..color = ScreenOneColors.playbackBuffered,
      )
      ..drawRect(
        Rect.fromLTWH(0, 0, size.width * played, size.height),
        Paint()..color = ScreenOneColors.champagne,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_BarPainter oldDelegate) =>
      played != oldDelegate.played || buffered != oldDelegate.buffered;
}

/// A thin progress line, in champagne: what was watched of a title to
/// resume, or of a programme on air. [ProgressLine.thin] counts down to a
/// new attempt.
class ProgressLine extends StatelessWidget {
  /// A line, [progress] from 0 to 1.
  const new(this.progress, {super.key})
    : _height = 5,
      _track = ScreenOneColors.progressTrack;

  /// A thinner, fainter line, [progress] from 0 to 1.
  const new thin(this.progress, {super.key})
    : _height = 3,
      _track = ScreenOneColors.thinTrack;

  /// How much is done, from 0 to 1.
  final double progress;

  final double _height;
  final Color _track;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(_height / 2);
    return Container(
      height: _height,
      alignment: AlignmentDirectional.centerStart,
      decoration: BoxDecoration(color: _track, borderRadius: radius),
      child: FractionallySizedBox(
        widthFactor: progress.clamp(0, 1),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: ScreenOneColors.champagne,
            borderRadius: radius,
          ),
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}
