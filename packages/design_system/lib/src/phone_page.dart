import 'package:flutter/widgets.dart';
import 'package:screen_one_design_system/src/colors.dart';
import 'package:screen_one_design_system/src/logo_art.dart';

/// The page the phone opens to send a subscription to the TV
/// (`SaisieTelephone.dc.html`): its style and its icons, for the phone's
/// browser.
///
/// The page is served by the TV, on the home network, and loads nothing from
/// the Internet: no web font, the phone's own font stands in for Inter.
abstract final class ScreenOnePhonePage {
  /// The style sheet of the page.
  static final String style =
      '''
* { box-sizing: border-box }
html { -webkit-text-size-adjust: 100% }
body {
  margin: 0; min-height: 100vh; background: ${_css(_page)};
  color: ${_css(ScreenOneColors.text)}; font-family: $_font;
}
[hidden] { display: none !important }
main { max-width: 430px; margin: 0 auto; padding: 28px 24px 48px }
button { font-family: inherit; cursor: pointer }
button:focus-visible, .box:focus-within {
  outline: 2px solid ${_css(ScreenOneColors.champagne)}; outline-offset: 2px;
}
.brand svg { display: block }
section {
  margin-top: 28px; display: flex; flex-direction: column;
  animation: in 400ms ease;
}
h1 {
  margin: 0; font-family: $_display; font-weight: 600; font-size: 30px;
  line-height: 36px; letter-spacing: -.025em;
}
.lead {
  margin: 6px 0 0; font-size: 15px; line-height: 22px;
  color: ${_css(_textMuted)};
}
.tabs {
  margin-top: 18px; height: 42px; padding: 4px; border-radius: 12px;
  background: ${_css(_tabs)}; display: flex;
}
.tabs button {
  flex: 1; height: 34px; border: 0; border-radius: 9px;
  background: transparent; color: ${_css(_tabText)}; font-size: 15px;
  font-weight: 600; transition: background 200ms ease, color 200ms ease;
}
.tabs button[aria-selected=true] {
  background: ${_css(ScreenOneColors.selection)};
  color: ${_css(ScreenOneColors.onSelection)};
}
.fields { margin-top: 16px; display: flex; flex-direction: column; gap: 12px }
.field { display: flex; flex-direction: column; gap: 6px }
.field > label {
  font-size: 14px; font-weight: 500; color: ${_css(_textMuted)};
}
.box {
  height: 50px; padding: 0 6px 0 14px; border-radius: 12px;
  background: ${_css(_field)}; display: flex; align-items: center; gap: 8px;
}
.box input {
  flex: 1; min-width: 0; height: 100%; padding: 0; border: 0;
  background: transparent; color: ${_css(ScreenOneColors.text)};
  font-family: $_mono; font-size: 15px; outline: 0;
}
.box input::placeholder { color: ${_css(_placeholder)} }
.missing .box { box-shadow: inset 0 0 0 1px ${_css(ScreenOneColors.alert)} }
.message { font-size: 13px; line-height: 18px; color: ${_css(_alertText)} }
.eye {
  flex: 0 0 38px; height: 38px; padding: 0; border: 0; border-radius: 9px;
  background: transparent; color: ${_css(_eye)}; display: flex;
  align-items: center; justify-content: center;
}
.send {
  margin-top: 22px; width: 100%; height: 54px; border: 0;
  border-radius: 14px;
  background: linear-gradient(180deg,
    ${_css(ScreenOneColors.champagneTop)} 0%,
    ${_css(ScreenOneColors.champagneBottom)} 100%);
  color: ${_css(ScreenOneColors.onSelection)}; font-size: 17px;
  font-weight: 600;
  box-shadow: inset 0 1px 0 ${_css(_sendGlint)},
    inset 0 -1px 0 ${_css(_sendShade)}, 0 8px 22px ${_css(_shadow)};
  display: flex; align-items: center; justify-content: center; gap: 10px;
}
.spin {
  width: 18px; height: 18px; border-radius: 50%;
  border: 2.5px solid ${_css(_spinTrack)};
  border-top-color: ${_css(ScreenOneColors.onSelection)};
  animation: spin 700ms linear infinite;
}
.note {
  margin-top: 16px; display: flex; align-items: flex-start; gap: 10px;
  font-size: 13px; line-height: 19px; color: ${_css(_note)};
}
.note svg { flex: 0 0 16px; margin-top: 1px }
.done h1 {
  font-size: 34px; line-height: 40px; display: flex; align-items: center;
  gap: 12px;
}
.done .lead {
  margin-top: 10px; font-size: 16px; line-height: 24px;
  color: ${_css(_textSoft)};
}
.done .after {
  margin: 18px 0 0; font-size: 14px; line-height: 21px;
  color: ${_css(ScreenOneColors.textHint)};
}
.again {
  margin-top: 30px; align-self: flex-start; height: 50px; padding: 0 22px;
  border: 0; border-radius: 14px; background: ${_css(_button)};
  color: ${_css(ScreenOneColors.text)}; font-size: 16px; font-weight: 600;
}
.toast {
  position: fixed; left: 20px; right: 20px; bottom: 40px; max-width: 390px;
  margin: 0 auto; padding: 14px 18px; border-radius: 14px;
  background: ${_css(_toast)}; font-size: 14px; line-height: 20px;
  text-align: center; animation: in 300ms ease;
}
@keyframes in {
  from { opacity: 0; transform: translateY(10px) }
  to { opacity: 1; transform: none }
}
@keyframes spin { to { transform: rotate(360deg) } }
''';

  /// The logo of the app, at the top of the page: the 1 in plain champagne at
  /// this size, as for every logo under 48 px.
  static final String logo =
      '<svg aria-hidden="true" width="$_logoWidth" height="$_logoHeight" '
      'viewBox="0 0 ${LogoArt.width} ${LogoArt.height}"> '
      '<path fill="${_css(ScreenOneColors.text)}" d="${LogoArt.lettersData}"/> '
      '<path fill="${_css(ScreenOneColors.champagne)}" '
      'd="${LogoArt.oneData}"/></svg>';

  // The smallest height that keeps the logo 120 px wide, as the brand guide
  // asks.
  static const _logoHeight = 21;
  static final String _logoWidth =
      (_logoHeight * LogoArt.width / LogoArt.height).toStringAsFixed(2);

  /// A padlock, before the line that says the page stays on the Wi-Fi.
  static const lockIcon = '''
<svg aria-hidden="true" width="16" height="16" viewBox="0 0 24 24" fill="none"
  stroke="currentColor" stroke-width="2" stroke-linecap="round"
  stroke-linejoin="round"><rect x="5" y="11" width="14" height="10" rx="2"/>
  <path d="M8 11V8a4 4 0 0 1 8 0v3"/></svg>''';

  /// An eye, to show or hide the password.
  static const eyeIcon = '''
<svg aria-hidden="true" width="20" height="20" viewBox="0 0 24 24" fill="none"
  stroke="currentColor" stroke-width="2" stroke-linecap="round"
  stroke-linejoin="round">
  <path d="M2 12s3.6-7 10-7 10 7 10 7-3.6 7-10 7S2 12 2 12z"/>
  <circle cx="12" cy="12" r="3"/></svg>''';

  /// A champagne check, before « Sent ».
  static final String checkIcon =
      '''
<svg aria-hidden="true" width="28" height="28" viewBox="0 0 24 24" fill="none"
  stroke="${_css(ScreenOneColors.champagne)}" stroke-width="2.6"
  stroke-linecap="round" stroke-linejoin="round">
  <path d="M5 12.5l4.5 4.5L19 7.5"/></svg>''';

  static const _font =
      "Inter, system-ui, -apple-system, 'Segoe UI', Roboto, sans-serif";
  static const _display = "'Inter Tight', $_font";
  static const _mono =
      'ui-monospace, SFMono-Regular, Menlo, Consolas, monospace';

  static const _page = Color(0xFF0B0B0E);
  static const _textMuted = Color(0x99F5F5F7);
  static const _textSoft = Color(0xB3F5F5F7);
  static const _tabText = Color(0xBFF5F5F7);
  static const _note = Color(0x8CF5F5F7);
  static const _placeholder = Color(0x59F5F5F7);
  static const _eye = Color(0xB3F5F5F7);
  static const _tabs = Color(0x12FFFFFF);
  static const _field = Color(0x0FFFFFFF);
  static const _button = Color(0x1AFFFFFF);
  static const _alertText = Color(0xFFFF8A84);
  static const _toast = Color(0xF528282E);
  static const _sendGlint = Color(0x6BFFFFFF);
  static const _sendShade = Color(0x24000000);
  static const _shadow = Color(0x66000000);
  static const _spinTrack = Color(0x400B0B0E);

  /// [color] as CSS writes it.
  static String _css(Color color) {
    int channel(double value) => (value * 255).round();
    final alpha = (color.a * 1000).round() / 1000;
    return 'rgba(${channel(color.r)}, ${channel(color.g)}, '
        '${channel(color.b)}, $alpha)';
  }
}
