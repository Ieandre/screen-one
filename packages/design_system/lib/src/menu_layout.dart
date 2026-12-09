import 'package:flutter/widgets.dart';
import 'package:screen_one_design_system/src/shapes.dart';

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
