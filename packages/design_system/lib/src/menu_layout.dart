import 'package:flutter/widgets.dart';
import 'package:screen_one_design_system/src/shapes.dart';

/// Tells the main screens whether the page shows its top: the hint
/// « ⌃ Menu » hides while the page went down, as it would lie over it.
/// Sent by [PageTop].
class PageTopNotification extends Notification {
  /// The page [page] shows its top, or not.
  const new({required this.atTop, required this.page});

  /// The page shows its top.
  final bool atTop;

  /// What went down: once it is gone, the page shows its top again.
  final BuildContext page;
}

/// Tells the main screens above, through a [PageTopNotification], whether
/// [child] shows its top: a grid scrolled down does not.
class PageTop extends StatefulWidget {
  /// [child], which shows its top when [atTop].
  const new({required this.atTop, required this.child, super.key});

  /// [child] shows its top.
  final bool atTop;

  /// The page, or what moves in it.
  final Widget child;

  @override
  State<PageTop> createState() => _PageTopState();
}

class _PageTopState extends State<PageTop> {
  @override
  void initState() {
    super.initState();
    if (!widget.atTop) _tell();
  }

  @override
  void didUpdateWidget(PageTop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.atTop != oldWidget.atTop) _tell();
  }

  /// Told once the frame is built: not while the tree is.
  void _tell() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!mounted) return;
    PageTopNotification(atTop: widget.atTop, page: context).dispatch(context);
  });

  @override
  Widget build(BuildContext context) => widget.child;
}

/// The main screens: the page, with the menu at the top.
///
/// The menu hides while the page is in use. Going up, it fades in and drops
/// into place; meanwhile, the hint « ⌃ Menu » says it lies above the page,
/// while the page is at its top.
///
/// Out of sight, the menu can still take the focus: going up gives it, and
/// it shows. It cannot be pointed at, and screen readers skip it.
class MenuLayout extends StatelessWidget {
  /// The [page], with [menu] above it, shown or not.
  const new({
    required this.page,
    required this.menu,
    required this.menuShown,
    required this.hint,
    required this.hintShown,
    super.key,
  });

  /// The page, under the menu.
  final Widget page;

  /// The menu: a `TopMenu`.
  final Widget menu;

  /// The menu in sight.
  final bool menuShown;

  /// What says the menu lies above: an `UpHint`.
  final Widget hint;

  /// The hint in sight.
  final bool hintShown;

  /// How far above its place the menu waits, out of sight.
  static const _menuRise = 24.0;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      page,
      Positioned(
        top: ScreenOneSpace.menuHintTop,
        left: 0,
        right: 0,
        child: ExcludeSemantics(
          child: IgnorePointer(
            child: Center(
              child: AnimatedOpacity(
                opacity: hintShown ? 1 : 0,
                duration: ScreenOneMotion.fade,
                curve: ScreenOneMotion.ease,
                child: hint,
              ),
            ),
          ),
        ),
      ),
      Positioned(
        top: ScreenOneSpace.menuTop,
        left: 0,
        right: 0,
        child: ExcludeSemantics(
          excluding: !menuShown,
          child: IgnorePointer(
            ignoring: !menuShown,
            child: Center(
              child: AnimatedOpacity(
                opacity: menuShown ? 1 : 0,
                duration: ScreenOneMotion.menuFade,
                curve: ScreenOneMotion.ease,
                child: TweenAnimationBuilder<double>(
                  tween: Tween(end: menuShown ? 0 : -_menuRise),
                  duration: ScreenOneMotion.menuSlide,
                  curve: ScreenOneMotion.curve,
                  builder: (context, rise, menu) =>
                      Transform.translate(offset: Offset(0, rise), child: menu),
                  child: menu,
                ),
              ),
            ),
          ),
        ),
      ),
    ],
  );
}
