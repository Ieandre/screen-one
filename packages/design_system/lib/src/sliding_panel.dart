import 'package:flutter/widgets.dart';
import 'package:screen_one_design_system/src/colors.dart';
import 'package:screen_one_design_system/src/live_options.dart';
import 'package:screen_one_design_system/src/shapes.dart';
import 'package:screen_one_design_system/src/trouble.dart';

/// A panel that slides in from the right over a darker screen while [child]
/// is given, and out when it is not, then is no longer built: the options of
/// a live channel (`Direct.dc.html`), the details of a trouble
/// (`ErreurChaine.dc.html`).
class SlidingPanel extends StatefulWidget {
  /// The panel, open while [child] is given.
  const new({this.child, this.onDismiss, super.key});

  /// A [LiveOptions] or [TroubleDetails], [SlidingPanel.width] wide; none
  /// to close the panel.
  final Widget? child;

  /// What a tap on the darker screen does: it closes the panel.
  final VoidCallback? onDismiss;

  /// Its width.
  static const width = 760.0;

  @override
  State<SlidingPanel> createState() => _SlidingPanelState();
}

class _SlidingPanelState extends State<SlidingPanel>
    with SingleTickerProviderStateMixin {
  late final _shown = AnimationController(
    vsync: this,
    duration: ScreenOneMotion.livePanelSlide,
    value: widget.child == null ? 0 : 1,
  );
  late Widget? _last = widget.child;

  /// It slides from a little further than its width, to hide its shadow.
  static const _hidden = 800.0;

  /// The darker screen fades in [ScreenOneMotion.livePanelFade] of the
  /// slide.
  static final _fade = Interval(
    0,
    ScreenOneMotion.livePanelFade.inMilliseconds /
        ScreenOneMotion.livePanelSlide.inMilliseconds,
    curve: ScreenOneMotion.ease,
  );

  @override
  void didUpdateWidget(SlidingPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    final child = widget.child;
    if (child != null) {
      _last = child;
      _shown.forward();
    } else {
      _shown.reverse();
    }
  }

  @override
  void dispose() {
    _shown.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _shown,
    builder: (context, _) {
      final last = _last;
      if (_shown.isDismissed || last == null) return const SizedBox.shrink();
      final slide = ScreenOneMotion.curve.transform(_shown.value);
      return IgnorePointer(
        ignoring: widget.child == null,
        child: Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: widget.onDismiss,
                child: Opacity(
                  opacity: _fade.transform(_shown.value),
                  child: const ColoredBox(color: ScreenOneColors.scrim),
                ),
              ),
            ),
            Positioned(
              top: 0,
              bottom: 0,
              right: 0,
              width: SlidingPanel.width,
              child: Transform.translate(
                offset: Offset(_hidden * (1 - slide), 0),
                child: last,
              ),
            ),
          ],
        ),
      );
    },
  );
}
