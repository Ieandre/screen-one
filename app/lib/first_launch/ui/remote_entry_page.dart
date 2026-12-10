import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:screen_one/first_launch/data/entry_reading.dart';
import 'package:screen_one/first_launch/data/subscription_entry.dart';
import 'package:screen_one/first_launch/state/remote_entry.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/navigation/paths.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

/// « Saisir à la télécommande » (`PremierLancement.dc.html`): the same tabs
/// as on the phone, typed with the keyboard on screen, or with a keyboard
/// plugged in.
///
/// It starts from [start], the entry to edit, when there is one.
class RemoteEntryPage extends ConsumerStatefulWidget {
  /// The screen, with [start] typed already.
  const new({this.start, super.key});

  /// What was received, or typed, before.
  final SubscriptionEntry? start;

  @override
  ConsumerState<RemoteEntryPage> createState() => _RemoteEntryPageState();
}

class _RemoteEntryPageState extends ConsumerState<RemoteEntryPage> {
  /// One for each field of the tab with the most.
  final List<FocusNode> _fields = List.generate(3, (_) => FocusNode());
  final _firstKey = FocusNode();
  final _keyboardArea = FocusNode(canRequestFocus: false, skipTraversal: true);

  String? _message;
  var _messageShown = false;
  Timer? _hideMessage;

  RemoteEntryProvider get _entry => remoteEntryProvider(widget.start);

  /// The keyboard of addresses, row after row.
  static const _letters = ['1234567890', 'abcdefghij', 'klmnopqrst', 'uvwxyz'];

  @override
  void initState() {
    super.initState();
    for (final (index, node) in _fields.indexed) {
      node.addListener(() {
        if (node.hasFocus) ref.read(_entry.notifier).select(index);
      });
    }
    FocusManager.instance.addListener(_selectionMoved);
  }

  /// The caret shows while the selection is on the fields or the keyboard.
  void _selectionMoved() {
    if (mounted) setState(() {});
  }

  bool get _typing =>
      _fields.any((node) => node.hasFocus) || _keyboardArea.hasFocus;

  @override
  void dispose() {
    FocusManager.instance.removeListener(_selectionMoved);
    for (final node in [..._fields, _firstKey, _keyboardArea]) {
      node.dispose();
    }
    _hideMessage?.cancel();
    super.dispose();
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

  void _verify(AppLocalizations text) {
    final entry = ref.read(_entry).entry;
    switch (readEntry(entry)) {
      case EntryProblem(:final field, :final missing):
        // Said, and the selection goes to the field in cause.
        _say(switch ((field, missing)) {
          (EntryField.server, true) => text.entryMissingServer,
          (EntryField.username, true) => text.entryMissingUsername,
          (EntryField.password, true) => text.entryMissingPassword,
          (_, true) => text.entryMissingPlaylist,
          (EntryField.guide, false) => text.entryGuideNotAnAddress,
          (_, false) => text.entryNotAnAddress,
        });
        ref.read(_entry.notifier).selectField(field);
        _fields[ref.read(_entry).field].requestFocus();
      case CheckPlan():
        context.pushReplacement(typedCheckPath, extra: entry);
    }
  }

  void _backToQrCode() => context.pushReplacement(addSubscriptionPath);

  /// A keyboard plugged in types too, wherever the selection is.
  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final notifier = ref.read(_entry.notifier);
    if (event.logicalKey == LogicalKeyboardKey.backspace) {
      notifier.erase();
      return KeyEventResult.handled;
    }
    final character = event.character;
    if (character == null ||
        character.trim().isEmpty ||
        character.runes.any((rune) => rune < 0x20 || rune == 0x7F)) {
      return KeyEventResult.ignored;
    }
    notifier.type(character);
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    final typing = ref.watch(_entry);
    final notifier = ref.read(_entry.notifier);
    final message = _message;
    return Focus(
      onKeyEvent: _onKey,
      child: FirstLaunchFrame(
        logo: ScreenOneLogo.small(text.appTitle),
        child: EntryLayout(
          title: text.entryTitle,
          tabs: [
            for (final tab in EntryTab.values)
              ChoiceTab(
                label: switch (tab) {
                  EntryTab.credentials => text.phoneCredentialsTab,
                  EntryTab.link => text.phoneLinkTab,
                },
                current: tab == typing.tab,
                onPressed: () {
                  notifier.showTab(tab);
                  _fields.first.requestFocus();
                },
              ),
          ],
          fields: [
            for (final (index, field) in typing.fields.indexed)
              TypedField(
                label: switch (field) {
                  EntryField.server => text.phoneServer,
                  EntryField.username => text.phoneUsername,
                  EntryField.password => text.phonePassword,
                  EntryField.playlist => text.phonePlaylist,
                  EntryField.guide => text.phoneGuide,
                },
                value: field == EntryField.password
                    ? '•' * typing.values[index].characters.length
                    : typing.values[index],
                placeholder: field == EntryField.guide
                    ? text.phoneOptional
                    : null,
                active: _typing && index == typing.field,
                autofocus: index == typing.field,
                focusNode: _fields[index],
                // To the keyboard, typing in this field: pressed with the
                // remote, or touched.
                onPressed: () {
                  notifier.select(index);
                  _firstKey.requestFocus();
                },
              ),
          ],
          keyboard: Focus(
            focusNode: _keyboardArea,
            child: _keyboard(text, typing, notifier),
          ),
          actions: ButtonRow(
            children: [
              PrimaryButton(
                label: text.entryVerify,
                icon: null,
                onPressed: () => _verify(text),
              ),
              GlassButton(label: text.entryBackToQr, onPressed: _backToQrCode),
            ],
          ),
          notification: message == null
              ? null
              : NotificationToast(message, visible: _messageShown),
        ),
      ),
    );
  }

  Widget _keyboard(AppLocalizations text, Typing typing, RemoteEntry notifier) {
    TypingKey key(String character) {
      final shown = typing.capitals ? character.toUpperCase() : character;
      return TypingKey(
        shown,
        focusNode: character == '1' ? _firstKey : null,
        onPressed: () => notifier.type(shown),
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
            onPressed: notifier.erase,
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
            '@',
          ])
            key(character),
          TypingKey.icon(
            ScreenOneIcons.shift,
            label: text.entryCapitals,
            on: typing.capitals,
            onPressed: notifier.toggleCapitals,
          ),
        ],
        [
          for (final shortcut in const ['http://', '.com', '.net'])
            TypingKey(
              shortcut,
              width: wide,
              onPressed: () => notifier.type(shortcut),
            ),
          TypingKey(text.entryClearAll, width: wide, onPressed: notifier.clear),
        ],
      ],
    );
  }
}
