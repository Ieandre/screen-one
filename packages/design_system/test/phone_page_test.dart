import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

void main() {
  test('styles the phone page with the colors of the board', () {
    const champagne = 'rgba(227, 192, 126, 1.0)';
    const alert = 'rgba(255, 107, 99, 1.0)';
    const muted = 'rgba(245, 245, 247, 0.6)';

    expect(ScreenOnePhonePage.style, contains(champagne));
    expect(ScreenOnePhonePage.style, contains(alert));
    expect(ScreenOnePhonePage.style, contains(muted));
    expect(ScreenOnePhonePage.checkIcon, contains(champagne));
  });

  test('shows the logo, its 1 in plain champagne', () {
    const white = 'rgba(245, 245, 247, 1.0)';
    const champagne = 'rgba(227, 192, 126, 1.0)';
    final logo = ScreenOnePhonePage.logo;

    expect(logo, startsWith('<svg aria-hidden="true"'));
    expect(logo, contains('fill="$white"'));
    expect(logo, contains('fill="$champagne"'));
    expect(logo, isNot(contains('Gradient')));
    // The brand guide wants the logo at least 120 px wide.
    final width = RegExp('width="([0-9.]+)"').firstMatch(logo)![1]!;
    expect(double.parse(width), greaterThanOrEqualTo(120));
  });

  test('loads nothing from the Internet', () {
    for (final part in [
      ScreenOnePhonePage.style,
      ScreenOnePhonePage.lockIcon,
      ScreenOnePhonePage.eyeIcon,
      ScreenOnePhonePage.checkIcon,
      ScreenOnePhonePage.logo,
    ]) {
      expect(part, isNot(contains('url(')));
      expect(part, isNot(contains('@import')));
    }
  });

  test('closes every rule it opens', () {
    final style = ScreenOnePhonePage.style;

    expect('{'.allMatches(style).length, '}'.allMatches(style).length);
  });
}
