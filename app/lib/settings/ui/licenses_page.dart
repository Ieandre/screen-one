import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/navigation/go_back.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

/// The keys that press what is selected.
final Set<LogicalKeyboardKey> _okKeys = {
  LogicalKeyboardKey.enter,
  LogicalKeyboardKey.numpadEnter,
  LogicalKeyboardKey.select,
  LogicalKeyboardKey.gameButtonA,
};

/// The software of the app and the text of their licenses, by package, in
/// the order of their names.
typedef SoftwareLicenses = List<({String package, String text})>;

/// The licenses of [entries], gathered by package: a package may have
/// several, one after the other.
SoftwareLicenses licensesByPackage(List<LicenseEntry> entries) {
  final texts = <String, List<String>>{};
  for (final entry in entries) {
    final text = [
      for (final paragraph in entry.paragraphs)
        '${'  ' * max(0, paragraph.indent)}${paragraph.text}',
    ].join('\n\n');
    for (final package in entry.packages) {
      (texts[package] ??= []).add(text);
    }
  }
  final packages = texts.keys.toList()
    ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
  return [
    for (final package in packages)
      (package: package, text: texts[package]!.join('\n\n')),
  ];
}

/// « Logiciels utilisés » (Paramètres › À propos): the software the app is
/// built with on the left, the text of the license of the one selected on
/// the right. ↑ and ↓ go through the software; → goes to its license, which
/// ↑ and ↓ then read, and ← comes back.
class LicensesPage extends StatefulWidget {
  /// The licenses.
  const new({super.key});

  @override
  State<LicensesPage> createState() => _LicensesPageState();
}

class _LicensesPageState extends State<LicensesPage> {
  final _license = ScrollController();
  SoftwareLicenses? _licenses;
  var _selected = 0;
  var _reading = false;

  /// How far the license moves at each press: most of what is in sight.
  static const double _step = LicensesLayout.licenseHeight * 0.8;

  @override
  void initState() {
    super.initState();
    unawaited(_read());
  }

  @override
  void dispose() {
    _license.dispose();
    super.dispose();
  }

  Future<void> _read() async {
    final entries = await LicenseRegistry.licenses.toList();
    if (mounted) setState(() => _licenses = licensesByPackage(entries));
  }

  void _select(int index) {
    setState(() => _selected = index);
    if (_license.hasClients) _license.jumpTo(0);
  }

  /// Reads the license further down, or back up.
  void _scroll(int direction) {
    if (!_license.hasClients) return;
    final position = _license.position;
    _license.animateTo(
      (position.pixels + direction * _step).clamp(0, position.maxScrollExtent),
      duration: ScreenOneMotion.settingsScroll,
      curve: ScreenOneMotion.curve,
    );
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final count = _licenses?.length ?? 0;
    if (count == 0) return KeyEventResult.ignored;
    final key = event.logicalKey;
    final VoidCallback? action;
    if (_reading) {
      action = switch (key) {
        LogicalKeyboardKey.arrowUp => () => _scroll(-1),
        LogicalKeyboardKey.arrowDown => () => _scroll(1),
        LogicalKeyboardKey.arrowLeft => () => setState(() => _reading = false),
        _ => null,
      };
    } else {
      action = switch (key) {
        LogicalKeyboardKey.arrowUp when _selected > 0 => () => _select(
          _selected - 1,
        ),
        LogicalKeyboardKey.arrowDown when _selected < count - 1 =>
          () => _select(_selected + 1),
        LogicalKeyboardKey.arrowUp || LogicalKeyboardKey.arrowDown => () {},
        LogicalKeyboardKey.arrowRight => () => setState(() => _reading = true),
        _ when _okKeys.contains(key) => () => setState(() => _reading = true),
        _ => null,
      };
    }
    if (action == null) return KeyEventResult.ignored;
    action();
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    final licenses = _licenses ?? const [];
    final shown = licenses.isEmpty ? null : licenses[_selected];
    return Actions(
      actions: {
        GoBackIntent: CallbackAction<GoBackIntent>(
          onInvoke: (_) {
            if (_reading) {
              setState(() => _reading = false);
            } else {
              Actions.maybeInvoke(this.context, const GoBackIntent());
            }
            return null;
          },
        ),
      },
      child: Focus(
        autofocus: true,
        onKeyEvent: _onKey,
        child: LicensesLayout(
          logo: ScreenOneLogo.small(text.appTitle),
          title: text.settingsSoftware,
          software: SettingsList(
            width: LicensesLayout.softwareWidth,
            selected: _selected,
            items: [
              for (final (index, license) in licenses.indexed)
                SettingsItems.tab(
                  SettingsSectionTab(
                    license.package,
                    current: index == _selected,
                    selected: !_reading && index == _selected,
                    onPressed: () => _select(index),
                  ),
                ),
            ],
          ),
          license:
              shown?.text ??
              (_licenses == null ? '' : text.settingsSoftwareEmpty),
          controller: _license,
        ),
      ),
    );
  }
}
