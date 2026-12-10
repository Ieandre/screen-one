import 'package:flutter/widgets.dart';
import 'package:screen_one_design_system/src/colors.dart';
import 'package:screen_one_design_system/src/shapes.dart';
import 'package:screen_one_design_system/src/text.dart';

/// A tip of « Bonne séance » (`Organisation.dc.html`): the [keys] to press,
/// what they do, its [title], then a line of [text]. A rule sets it apart
/// from the tip before it.
class GoodShowTip extends StatelessWidget {
  /// The tip of the [keys]: « ↑ ↓ ».
  const new(
    this.keys, {
    required this.title,
    required this.text,
    this.first = false,
    super.key,
  });

  /// « ↑ ↓ », « 1 2 3 », « Recherche ».
  final String keys;

  /// « Zapper ».
  final String title;

  /// « ← pour la chaîne précédente. »
  final String text;

  /// The first tip, with no rule before it.
  final bool first;

  static const _firstWidth = 340.0;
  static const _width = 376.0;
  static const _gap = 36.0;
  static const _lineGap = 8.0;
  static const _rule = Color(0x24F5F5F7);

  @override
  Widget build(BuildContext context) => Container(
    width: first ? _firstWidth : _width,
    padding: EdgeInsets.only(left: first ? 0 : _gap, right: _gap),
    decoration: first
        ? null
        : const BoxDecoration(
            border: Border(left: BorderSide(color: _rule)),
          ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: _lineGap,
      children: [
        Text(keys, style: ScreenOneGoodShowText.keys),
        Text(title, style: ScreenOneGoodShowText.tipTitle),
        Text(text, style: ScreenOneGoodShowText.tipText),
      ],
    ),
  );
}

/// « Bonne séance », the end of the first sorting (`Organisation.dc.html`),
/// laid out on the board: the [title], the [tips] side by side, then the
/// [actions]. The title and the tips fade in, as the show starts.
class GoodShowLayout extends StatelessWidget {
  /// The last screen of the first sorting.
  const new({
    required this.title,
    required this.tips,
    required this.actions,
    super.key,
  });

  /// « Bonne séance ».
  final String title;

  /// The [GoodShowTip]s, the first one first.
  final List<Widget> tips;

  /// The buttons: a `ButtonRow`.
  final Widget actions;

  static const _titleTop = 470.0;
  static const _tipsTop = 636.0;
  static const _actionsTop = 860.0;

  @override
  Widget build(BuildContext context) {
    const left = ScreenOneSpace.screenMargin;
    return Stack(
      children: [
        Positioned.fill(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: ScreenOneMotion.showStart,
            curve: ScreenOneMotion.ease,
            builder: (context, opacity, child) =>
                Opacity(opacity: opacity, child: child),
            child: Stack(
              children: [
                Positioned(
                  left: left,
                  top: _titleTop,
                  child: Semantics(
                    header: true,
                    child: Text(title, style: ScreenOneGoodShowText.title),
                  ),
                ),
                Positioned(
                  left: left,
                  top: _tipsTop,
                  // The rules run the height of the tallest tip.
                  child: IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      children: tips,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Positioned(left: left, top: _actionsTop, child: actions),
      ],
    );
  }
}

/// The type of « Bonne séance ».
abstract final class ScreenOneGoodShowText {
  static const _package = 'screen_one_design_system';

  /// « Bonne séance ».
  static const title = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.titles,
    fontWeight: FontWeight.w600,
    fontSize: 104,
    height: 108 / 104,
    letterSpacing: 104 * -0.035,
    color: ScreenOneColors.text,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// The keys of a tip: « ↑ ↓ ».
  static const keys = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.titles,
    fontWeight: FontWeight.w500,
    fontSize: 30,
    height: 36 / 30,
    letterSpacing: 30 * -0.01,
    color: ScreenOneColors.text,
    fontFeatures: [FontFeature.tabularFigures()],
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// The title of a tip: « Zapper ».
  static const tipTitle = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w600,
    fontSize: 21,
    height: 28 / 21,
    color: ScreenOneColors.text,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// The line of a tip: « ← pour la chaîne précédente. »
  static const tipText = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w400,
    fontSize: 18,
    height: 27 / 18,
    color: Color(0x99F5F5F7),
    leadingDistribution: TextLeadingDistribution.even,
  );
}
