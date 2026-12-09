import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

/// Shows [child] as the app does: with the shortcuts of the remote, at the
/// effects [level].
Future<void> show(
  WidgetTester tester,
  Widget child, {
  EffectsLevel level = EffectsLevel.full,
}) => tester.pumpWidget(
  WidgetsApp(
    color: ScreenOneColors.background,
    builder: (context, _) => Effects(
      level: level,
      child: Center(child: child),
    ),
  ),
);

/// The node that has the focus.
FocusNode? get focused => FocusManager.instance.primaryFocus;

/// The color of the text [text] is drawn in.
Color? textColor(WidgetTester tester, String text) =>
    tester.renderObject<RenderParagraph>(find.text(text)).text.style?.color;
