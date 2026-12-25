import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:screen_one/device/computer.dart';
import 'package:screen_one/first_launch/data/entry_reading.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/settings/state/own_api_key.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

/// What is typed on a [SettingsEntryPage].
enum SettingsEntryKind {
  /// The address of a server: a backup server.
  server,

  /// A link: a TV guide, a backup link of a playlist.
  link,

  /// Free text, spaces included: a User-Agent.
  text,

  /// A key of the TMDB API.
  apiKey,
}

/// What a [SettingsEntryPage] asks: its `title`, the `kind` of what is
/// typed, and what is typed already (`start`).
typedef SettingsEntry = ({String title, SettingsEntryKind kind, String start});

/// What [typed] gives as [kind], to keep: the address read, the text
/// trimmed. Null when it cannot be kept.
String? readSettingsEntry(SettingsEntryKind kind, String typed) =>
    switch (kind) {
      SettingsEntryKind.server => readServerAddress(typed)?.toString(),
      SettingsEntryKind.link => readLink(typed)?.toString(),
      SettingsEntryKind.text => typed.trim(),
      SettingsEntryKind.apiKey =>
        looksLikeApiKey(typed.trim().toLowerCase())
            ? typed.trim().toLowerCase()
            : null,
    };

/// A setting typed with the remote (Paramètres): one field, the keyboard
/// on screen, or a keyboard plugged in. « Enregistrer » goes back with what
/// was typed; Back, without anything.
class SettingsEntryPage extends StatefulWidget {
  /// The screen that types [entry].
  const new({required this.entry, super.key});

  /// What to type.
  final SettingsEntry entry;

  @override
  State<SettingsEntryPage> createState() => _SettingsEntryPageState();
}

class _SettingsEntryPageState extends State<SettingsEntryPage> {
  final _field = FocusNode();
  final _firstKey = FocusNode();
  final _keyboardArea = FocusNode(canRequestFocus: false, skipTraversal: true);

  late String _value = widget.entry.start;

  /// What a computer types.
  late final _typed = TextEditingController(text: widget.entry.start);
  var _capitals = false;

  String? _message;
  var _messageShown = false;
  Timer? _hideMessage;

  /// The keyboard, row after row.
  static const _letters = ['1234567890', 'abcdefghij', 'klmnopqrst', 'uvwxyz'];

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addListener(_selectionMoved);
    if (onComputer) _field.requestFocus();
  }

  /// The caret shows while the selection is on the field or the keyboard.
  void _selectionMoved() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    FocusManager.instance.removeListener(_selectionMoved);
    for (final node in [_field, _firstKey, _keyboardArea]) {
      node.dispose();
    }
    _typed.dispose();
    _hideMessage?.cancel();
    super.dispose();
  }

  bool get _spaces => widget.entry.kind == SettingsEntryKind.text;

  void _type(String text) => setState(() => _value += text);

  void _erase() {
    if (_value.isEmpty) return;
    setState(() => _value = _value.characters.skipLast(1).toString());
  }

  void _say(String message) {
    setState(() {
      _message = message;
      _messageShown = true;
    });
    _hideMessage?.cancel();
    _hideMessage = Timer(ScreenOneMotion.notification, () {
      if (mounted) setState(() => _messageShown = false);
    });
  }

  void _save(AppLocalizations text) {
    final kind = widget.entry.kind;
    final read = readSettingsEntry(kind, _value);
    if (read == null) {
      _say(switch (kind) {
        SettingsEntryKind.server => text.entryNotAnAddress,
        SettingsEntryKind.link => text.entryGuideNotAnAddress,
        SettingsEntryKind.apiKey => text.settingsTmdbKeyInvalid,
        SettingsEntryKind.text => '',
      });
      _field.requestFocus();
      return;
    }
    context.pop(read);
  }

  /// A keyboard plugged in types too, wherever the selection is.
  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    if (event.logicalKey == LogicalKeyboardKey.backspace) {
      _erase();
      return KeyEventResult.handled;
    }
    final character = event.character;
    if (character == null ||
        (character.trim().isEmpty && !(_spaces && character == ' ')) ||
        character.runes.any((rune) => rune < 0x20 || rune == 0x7F)) {
      return KeyEventResult.ignored;
    }
    _type(character);
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    final message = _message;
    return Focus(
      canRequestFocus: !onComputer,
      onKeyEvent: onComputer ? null : _onKey,
      child: FirstLaunchFrame(
        logo: ScreenOneLogo.small(text.appTitle),
        child: EntryLayout(
          title: widget.entry.title,
          tabs: const [],
          fields: [
            if (onComputer)
              TypedField.typed(
                label: widget.entry.title,
                focusNode: _field,
                input: (style, caret) => ScreenOneTextInput(
                  controller: _typed,
                  focusNode: _field,
                  style: style,
                  caretHeight: caret,
                  onChanged: (typed) => _value = typed,
                  onSubmitted: () => _save(text),
                  onCancel: context.pop,
                ),
              )
            else
              TypedField(
                label: widget.entry.title,
                value: _value,
                active: _field.hasFocus || _keyboardArea.hasFocus,
                autofocus: true,
                focusNode: _field,
                onPressed: _firstKey.requestFocus,
              ),
          ],
          keyboard: onComputer
              ? null
              : Focus(focusNode: _keyboardArea, child: _keyboard(text)),
          actions: ButtonRow(
            children: [
              PrimaryButton(
                label: text.settingsSave,
                icon: null,
                onPressed: () => _save(text),
              ),
              GlassButton(label: text.settingsCancel, onPressed: context.pop),
            ],
          ),
          notification: message == null
              ? null
              : NotificationToast(message, visible: _messageShown),
        ),
      ),
    );
  }

  Widget _keyboard(AppLocalizations text) {
    TypingKey key(String character) {
      final shown = _capitals ? character.toUpperCase() : character;
      return TypingKey(
        shown,
        focusNode: character == '1' ? _firstKey : null,
        onPressed: () => _type(shown),
      );
    }

    final wide = TypingKeyboard.keyWidth(4);
    return TypingKeyboard(
      rows: [
        [
          for (final character in _letters[0].characters) key(character),
          TypingKey.icon(
            ScreenOneIcons.backspace,
            label: text.entryErase,
            onPressed: _erase,
          ),
        ],
        [
          for (final character in _letters[1].characters) key(character),
          key(':'),
        ],
        [
          for (final character in _letters[2].characters) key(character),
          key('/'),
        ],
        [
          for (final character in [
            ..._letters[3].characters,
            '.',
            '-',
            '_',
            if (_spaces) ';' else '@',
          ])
            key(character),
          TypingKey.icon(
            ScreenOneIcons.shift,
            label: text.entryCapitals,
            on: _capitals,
            onPressed: () => setState(() => _capitals = !_capitals),
          ),
        ],
        [
          if (_spaces) ...[
            TypingKey(
              text.settingsSpace,
              width: wide,
              onPressed: () => _type(' '),
            ),
            for (final shortcut in const ['(', ')'])
              TypingKey(
                shortcut,
                width: wide,
                onPressed: () => _type(shortcut),
              ),
          ] else
            for (final shortcut in const ['http://', '.com', '.net'])
              TypingKey(
                shortcut,
                width: wide,
                onPressed: () => _type(shortcut),
              ),
          TypingKey(
            text.entryClearAll,
            width: wide,
            onPressed: () => setState(() => _value = ''),
          ),
        ],
      ],
    );
  }
}
