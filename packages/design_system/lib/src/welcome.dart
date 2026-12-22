import 'package:flutter/widgets.dart';
import 'package:screen_one_design_system/src/pairing.dart';
import 'package:screen_one_design_system/src/shapes.dart';

/// « Bienvenue » (`PremierLancement.dc.html`), laid out on the board: the
/// large [logo] at the bottom left, the [actions] under it, then the
/// [legal] line, and the title of the picture shown, its [caption], on the
/// right.
class WelcomeLayout extends StatelessWidget {
  /// The first screen of the app.
  const new({
    required this.logo,
    required this.actions,
    required this.legal,
    this.caption,
    super.key,
  });

  /// A large `ScreenOneLogo`.
  final Widget logo;

  /// The buttons: a [ButtonRow].
  final Widget actions;

  /// « Lecteur gratuit et open source. Screen One ne fournit aucune chaîne
  /// ni aucun contenu. »
  final String legal;

  /// The title of the picture behind, if any.
  final String? caption;

  /// From the top of the screen to the large logo.
  static const logoTop = 660.0;

  static const _actionsTop = 820.0;
  static const _legalTop = 986.0;
  static const _legalWidth = 1240.0;

  @override
  Widget build(BuildContext context) {
    const left = ScreenOneSpace.screenMargin;
    final caption = this.caption;
    return Stack(
      children: [
        Positioned(
          left: left,
          top: logoTop,
          child: Semantics(container: true, header: true, child: logo),
        ),
        Positioned(left: left, top: _actionsTop, child: actions),
        Positioned(
          left: left,
          top: _legalTop,
          width: _legalWidth,
          child: Text(legal, style: ScreenOneFirstLaunchText.legal),
        ),
        if (caption != null)
          Positioned(
            right: left,
            top: _legalTop,
            child: Text(
              caption,
              maxLines: 1,
              softWrap: false,
              textAlign: TextAlign.right,
              style: ScreenOneFirstLaunchText.legal,
            ),
          ),
      ],
    );
  }
}

/// Buttons side by side, as the first launch lines them up.
class ButtonRow extends StatelessWidget {
  /// [children], from the left.
  const new({required this.children, super.key});

  /// The buttons.
  final List<Widget> children;

  static const _gap = 18.0;

  @override
  Widget build(BuildContext context) =>
      Row(mainAxisSize: MainAxisSize.min, spacing: _gap, children: children);
}

/// A screen of the first launch after « Bienvenue »: [child], with the small
/// [logo] at the top left.
class FirstLaunchFrame extends StatelessWidget {
  /// [child] under the small [logo].
  const new({required this.logo, required this.child, this.corner, super.key});

  /// A small `ScreenOneLogo`.
  final Widget logo;

  /// At the top right, facing the logo: an `ImportFollower`.
  final Widget? corner;

  /// The screen.
  final Widget child;

  static const _logoTop = 62.0;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Positioned.fill(child: child),
      Positioned(
        left: ScreenOneSpace.screenMargin,
        top: _logoTop,
        child: ExcludeSemantics(child: logo),
      ),
      if (corner case final corner?)
        Positioned(
          right: ScreenOneSpace.screenMargin,
          top: _logoTop,
          child: corner,
        ),
    ],
  );
}
