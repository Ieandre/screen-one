import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:screen_one_design_system/src/colors.dart';
import 'package:screen_one_design_system/src/glass.dart';
import 'package:screen_one_design_system/src/icons/icons.dart';
import 'package:screen_one_design_system/src/shapes.dart';
import 'package:screen_one_design_system/src/text.dart';

/// A short notification, in a glass pill: « Liste mise à jour ». It fades
/// in, rising a little, while [visible], and fades out after: the app shows
/// it for [ScreenOneMotion.notification], at the bottom of the screen
/// ([ScreenOneSpace.notificationBottom]) or at the top.
class NotificationToast extends StatelessWidget {
  /// The notification [message].
  const new(
    this.message, {
    required this.visible,
    this.overVideo = false,
    super.key,
  });

  /// What it says.
  final String message;

  /// In sight.
  final bool visible;

  /// Laid over the video: tinted glass, never blurred.
  final bool overVideo;

  static const _rise = 14.0;
  static const _radius = 40.0;
  static const _padding = EdgeInsets.symmetric(horizontal: 32, vertical: 18);

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: AnimatedOpacity(
      opacity: visible ? 1 : 0,
      duration: ScreenOneMotion.fade,
      curve: ScreenOneMotion.ease,
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: visible ? 0 : _rise),
        duration: ScreenOneMotion.fade,
        curve: ScreenOneMotion.ease,
        builder: (context, rise, pill) =>
            Transform.translate(offset: Offset(0, rise), child: pill),
        child: Glass(
          borderRadius: BorderRadius.circular(_radius),
          tint: ScreenOneColors.notification,
          overVideo: overVideo,
          child: Padding(
            padding: _padding,
            child: Text(
              message,
              maxLines: 1,
              softWrap: false,
              style: ScreenOneListText.notification,
            ),
          ),
        ),
      ),
    ),
  );
}

/// What lies above the screen, and how to reach it: « ⌃ Menu ».
class UpHint extends StatelessWidget {
  /// The hint that [label] lies above.
  const new(this.label, {super.key});

  /// What lies above: « Menu ».
  final String label;

  static const _icon = 20.0;
  static const _gap = 8.0;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: _gap,
    children: [
      const ScreenOneIcon(
        ScreenOneIcons.chevronUp,
        size: _icon,
        color: ScreenOneColors.textSecondary,
      ),
      Text(label, style: ScreenOneListText.hint),
    ],
  );
}

/// The ring that turns while a channel or a film connects: the only wait
/// the app shows; elsewhere, screens show at once, from the local database.
///
/// The ring is drawn once: each frame only turns it.
class LoadingRing extends StatefulWidget {
  /// A ring; screen readers say [label].
  const new({required this.label, super.key});

  /// What screen readers say: « Connexion ».
  final String label;

  /// Its width and height.
  static const size = 84.0;

  @override
  State<LoadingRing> createState() => _LoadingRingState();
}

class _LoadingRingState extends State<LoadingRing>
    with SingleTickerProviderStateMixin {
  late final _turns = AnimationController(
    vsync: this,
    duration: ScreenOneMotion.spin,
  );

  @override
  void initState() {
    super.initState();
    _turns.repeat().ignore();
  }

  @override
  void dispose() {
    _turns.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: widget.label,
    child: RotationTransition(
      turns: _turns,
      child: const RepaintBoundary(
        child: CustomPaint(
          size: Size.square(LoadingRing.size),
          painter: _RingPainter(),
        ),
      ),
    ),
  );
}

class _RingPainter extends CustomPainter {
  const new();

  static const _stroke = 4.0;

  @override
  void paint(Canvas canvas, Size size) {
    final ring = (Offset.zero & size).deflate(_stroke / 2);
    canvas
      ..drawOval(
        ring,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = _stroke
          ..color = ScreenOneColors.ringTrack,
      )
      // The top quarter, as a CSS border-top on a circle.
      ..drawArc(
        ring,
        -3 * pi / 4,
        pi / 2,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = _stroke
          ..color = ScreenOneColors.selection,
      );
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) => false;
}

/// What is searched for, as it is typed: large, with a champagne caret and
/// a champagne line under it: « dune ».
class SearchField extends StatelessWidget {
  /// The field, showing [query].
  const new(this.query, {this.width = 620, super.key});

  /// What was typed.
  final String query;

  /// Its width.
  final double width;

  static const _caretWidth = 3.0;
  static const _caretHeight = 44.0;
  static const _caretGap = 4.0;
  static const _lineGap = 14.0;
  static const _line = 2.0;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: _lineGap,
      children: [
        Row(
          children: [
            Flexible(
              child: Text(
                query,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: ScreenOneListText.searchQuery,
              ),
            ),
            const SizedBox(width: _caretGap),
            const SizedBox(
              width: _caretWidth,
              height: _caretHeight,
              child: ColoredBox(color: ScreenOneColors.champagne),
            ),
          ],
        ),
        const SizedBox(
          height: _line,
          child: ColoredBox(color: ScreenOneColors.champagne),
        ),
      ],
    ),
  );
}
