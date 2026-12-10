import 'package:flutter/widgets.dart';
import 'package:screen_one_design_system/src/colors.dart';
import 'package:screen_one_design_system/src/live_options.dart';
import 'package:screen_one_design_system/src/pick_panel.dart';
import 'package:screen_one_design_system/src/shapes.dart';
import 'package:screen_one_design_system/src/trouble.dart';

/// A panel that slides in from the right over a darker screen while [child]
/// is given, and out when it is not, then is no longer built: the options of
/// a live channel (`Direct.dc.html`), the details of a trouble
/// (`ErreurChaine.dc.html`), a panel of the guide (`GuideTV.dc.html`).
class SlidingPanel extends StatefulWidget {
  /// The panel, open while [child] is given, [panelWidth] wide.
  const new({this.child, this.onDismiss, this.panelWidth = width, super.key});

  /// A [LiveOptions] or [TroubleDetails], [SlidingPanel.width] wide; a
  /// [PickPanel], [PickPanel.width] wide; none to close the panel.
  final Widget? child;

  /// What a tap on the darker screen does: it closes the panel.
  final VoidCallback? onDismiss;

  /// The width of [child].
  final double panelWidth;

  /// The width of the panels of a live channel.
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
  static const _beyond = 40.0;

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
              width: widget.panelWidth,
              child: Transform.translate(
                offset: Offset((widget.panelWidth + _beyond) * (1 - slide), 0),
                child: last,
              ),
            ),
          ],
        ),
      );
    },
  );
}
