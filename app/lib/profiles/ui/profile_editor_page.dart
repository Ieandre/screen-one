import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:screen_one/device/computer.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/navigation/go_back.dart';
import 'package:screen_one/navigation/paths.dart';
import 'package:screen_one/profiles/state/profile_list.dart';
import 'package:screen_one/profiles/ui/parental_code_panel.dart';
import 'package:screen_one/profiles/ui/profile_looks.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

/// The editor of a profile on a screen of its own: once done, back to the
/// screen before, given the message it shows.
class ProfileEditorPage extends StatelessWidget {
  /// The editor of the profile [id]; of a new one without.
  const new({this.id, super.key});

  /// The profile edited; null for a new one.
  final ProfileId? id;

  @override
  Widget build(BuildContext context) => ProfileEditor(
    id: id,
    onDone: (message) {
      final router = GoRouter.of(context);
      if (router.canPop()) {
        router.pop(message);
      } else {
        router.go(manageProfilesPath);
      }
    },
  );
}

/// The editor of a profile (`PremierLancement.dc.html`): its name, typed
/// with the keyboard on screen, the color of its avatar, and whether it is
/// a child's.
///
/// [onDone] once it is saved, deleted, or left as it was, given the
/// message to show then: « Profil « Léo » créé ».
class ProfileEditor extends ConsumerStatefulWidget {
  /// The editor of the profile [id]; of a new one without.
  const new({required this.onDone, this.id, super.key});

  /// The profile edited; null for a new one.
  final ProfileId? id;

  /// The editing is over, with the message to show; null for none.
  final ValueChanged<String?> onDone;

  @override
  ConsumerState<ProfileEditor> createState() => _ProfileEditorState();
}

class _ProfileEditorState extends ConsumerState<ProfileEditor>
    with ShownMessage {
  final _nameField = FocusNode(debugLabel: 'Name');
  final _firstKey = FocusNode(debugLabel: 'First key');
  final _keyboardArea = FocusNode(canRequestFocus: false, skipTraversal: true);
  final _kidRow = FocusNode(debugLabel: 'Kid');
  final _saveButton = FocusNode(debugLabel: 'Save');
  final _deleteButton = FocusNode(debugLabel: 'Delete');
  final _cancelDelete = FocusNode(debugLabel: 'Cancel delete');

  /// The profile as it was; null for a new one, or before it is read.
  /// The name, as a computer types it.
  final _typedName = TextEditingController();

  Profile? _profile;
  var _read = false;
  var _name = '';
  var _color = 0;
  KidLimit _kid = KidLimit.none;
  var _capitals = false;
  var _typing = false;
  var _deleting = false;
  CodeTask? _codeTask;

  bool get _panelOpen => _deleting || _codeTask != null;

  @override
  void initState() {
    super.initState();
    (onComputer ? _nameField : _firstKey).requestFocus();
  }

  @override
  void dispose() {
    for (final node in [
      _nameField,
      _firstKey,
      _keyboardArea,
      _kidRow,
      _saveButton,
      _deleteButton,
      _cancelDelete,
    ]) {
      node.dispose();
    }
    _typedName.dispose();
    super.dispose();
  }

  /// What the editor starts from, once the profiles are read.
  void _readFrom(List<Profile> profiles) {
    _read = true;
    final profile = profiles.where((it) => it.id == widget.id).firstOrNull;
    _profile = profile;
    if (profile == null) {
      _color = newProfileColor(profiles);
    } else {
      _name = profile.name;
      _typedName.text = profile.name;
      _color = profile.color;
      _kid = profile.kid;
    }
  }

  void _insert(String typed) {
    if (_name.characters.length >= profileNameMaxLength) {
      showMessage(
        AppLocalizations.of(context).profileNameTooLong(profileNameMaxLength),
      );
      return;
    }
    setState(
      () => _name = profileNameOf(
        '$_name${_capitals ? typed.toUpperCase() : typed}',
      ),
    );
  }

  /// The keyboard of a computer typed [typed].
  void _write(String typed) {
    setState(() => _name = profileNameOf(typed));
    if (_name == typed) return;
    _typedName.value = TextEditingValue(
      text: _name,
      selection: TextSelection.collapsed(
        offset: _typedName.selection.baseOffset.clamp(0, _name.length),
      ),
    );
  }

  void _erase() {
    if (_name.isEmpty) return;
    setState(() => _name = _name.characters.skipLast(1).string);
  }

  void _clear() => setState(() => _name = '');

  void _nextKid() => setState(
    () => _kid = KidLimit.values[(_kid.index + 1) % KidLimit.values.length],
  );

  Future<void> _save() async {
    final text = AppLocalizations.of(context);
    final profiles = ref.read(profileListProvider).value ?? const <Profile>[];
    final name = _name.trim();
    switch (profileNameProblem(name, profiles, id: widget.id)) {
      case ProfileNameProblem.empty:
        showMessage(text.profileNameMissing);
        _nameField.requestFocus();
        return;
      case ProfileNameProblem.tooLong:
        showMessage(text.profileNameTooLong(profileNameMaxLength));
        return;
      case ProfileNameProblem.taken:
        showMessage(text.profileNameTaken(name));
        return;
      case null:
        break;
    }
    // A child's profile is left with the parental code: made first.
    if (_kid.isKid && !await ref.read(parentalCodeProvider.future)) {
      if (mounted) setState(() => _codeTask = CodeTask.create);
      return;
    }
    await _keep();
  }

  Future<void> _keep() async {
    final text = AppLocalizations.of(context);
    final profiles = ref.read(profileListProvider.notifier);
    final name = _name.trim();
    final profile = _profile;
    if (profile == null) {
      await profiles.add(name: name, color: _color, kid: _kid);
    } else {
      await profiles.edit(profile, name: name, color: _color, kid: _kid);
    }
    if (!mounted) return;
    widget.onDone(
      profile == null ? text.profileCreated(name) : text.profileEdited(name),
    );
  }

  Future<void> _delete() async {
    final profile = _profile;
    if (profile == null) return;
    await ref.read(profileListProvider.notifier).delete(profile.id);
    if (!mounted) return;
    widget.onDone(AppLocalizations.of(context).profileDeleted(profile.name));
  }

  void _askDelete() {
    setState(() => _deleting = true);
    // The confirmation lies on « Annuler ».
    selectOnceBuilt(_cancelDelete);
  }

  void _closeDelete() {
    setState(() => _deleting = false);
    selectOnceBuilt(_deleteButton);
  }

  void _closeCode() {
    setState(() => _codeTask = null);
    selectOnceBuilt(_saveButton);
  }

  void _back() {
    if (_codeTask != null) {
      _closeCode();
    } else if (_deleting) {
      _closeDelete();
    } else {
      widget.onDone(null);
    }
  }

  /// A keyboard plugged in types the name too, wherever the selection is.
  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent || _panelOpen) return KeyEventResult.ignored;
    if (event.logicalKey == LogicalKeyboardKey.backspace) {
      _erase();
      return KeyEventResult.handled;
    }
    final character = event.character;
    if (character == null ||
        character.isEmpty ||
        character.runes.any((rune) => rune < 0x20 || rune == 0x7F)) {
      return KeyEventResult.ignored;
    }
    _insert(character);
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    final profiles = ref.watch(profileListProvider).value;
    if (profiles == null) return const SizedBox.expand();
    if (!_read) _readFrom(profiles);
    final profile = _profile;
    final color = avatarColorAt(_color);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Shortcuts(
        shortcuts: goBackKeys,
        child: Actions(
          actions: {
            GoBackIntent: CallbackAction<GoBackIntent>(
              onInvoke: (_) => _back(),
            ),
          },
          child: WithBackButton(
            onBack: _back,
            child: Focus(
              canRequestFocus: !onComputer,
              onKeyEvent: onComputer ? null : _onKey,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: ExcludeFocus(
                      excluding: _panelOpen,
                      child: ProfileEditorLayout(
                        title: switch ((profile, profiles.isEmpty)) {
                          (_?, _) => text.profileEditTitle,
                          (null, true) => text.profileFirstTitle,
                          (null, false) => text.profileNewTitle,
                        },
                        face: AvatarFace(
                          name: _name,
                          color: color,
                          diameter: ProfileEditorLayout.faceDiameter,
                        ),
                        name: onComputer
                            ? TypedField.typedName(
                                label: text.profileName,
                                focusNode: _nameField,
                                input: (style, caret) => ScreenOneTextInput(
                                  controller: _typedName,
                                  focusNode: _nameField,
                                  style: style,
                                  caretHeight: caret,
                                  longest: profileNameMaxLength,
                                  onChanged: _write,
                                  onSubmitted: () => unawaited(_save()),
                                  onCancel: _back,
                                ),
                              )
                            : TypedField.name(
                                label: text.profileName,
                                value: _name,
                                active: _typing,
                                focusNode: _nameField,
                                // To the keyboard, typing the name.
                                onPressed: _firstKey.requestFocus,
                              ),
                        colorLabel: text.profileColor,
                        colors: [
                          for (final (index, swatch)
                              in AvatarColor.values.indexed)
                            AvatarSwatch(
                              color: swatch,
                              label: text.profileColorName(swatch.name),
                              chosen: index == _color,
                              onPressed: () => setState(() => _color = index),
                            ),
                        ],
                        kid: SettingRow(
                          label: text.profileKid,
                          value: switch (_kid) {
                            KidLimit.none => text.profileKidNo,
                            KidLimit.upTo10 => text.profileKidUpTo10,
                            KidLimit.upTo12 => text.profileKidUpTo12,
                          },
                          focusNode: _kidRow,
                          onPressed: _nextKid,
                        ),
                        kidText: switch (_kid) {
                          KidLimit.none => null,
                          KidLimit.upTo10 => text.profileKidUpTo10Text,
                          KidLimit.upTo12 => text.profileKidUpTo12Text,
                        },
                        keyboard: onComputer
                            ? null
                            : Focus(
                                focusNode: _keyboardArea,
                                onFocusChange: (typing) =>
                                    setState(() => _typing = typing),
                                child: _keyboard(text),
                              ),
                        actions: ButtonRow(
                          children: [
                            PrimaryButton(
                              label: text.profileSave,
                              icon: null,
                              focusNode: _saveButton,
                              onPressed: () => unawaited(_save()),
                            ),
                            GlassButton(
                              label: text.profileCancel,
                              onPressed: () => widget.onDone(null),
                            ),
                            // A profile is always left.
                            if (profile != null && profiles.length > 1)
                              GlassButton(
                                label: text.profileDelete,
                                focusNode: _deleteButton,
                                onPressed: _askDelete,
                              ),
                          ],
                        ),
                        notification: messageToast,
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: SidePanel(
                      open: _deleting,
                      title: text.profileDeleteTitle(profile?.name ?? ''),
                      text: text.profileDeleteText,
                      choices: [
                        PanelChoice(
                          label: text.profileDelete,
                          danger: true,
                          onPressed: () => unawaited(_delete()),
                        ),
                        PanelChoice(
                          label: text.profileCancel,
                          focusNode: _cancelDelete,
                          onPressed: _closeDelete,
                        ),
                      ],
                    ),
                  ),
                  Positioned.fill(
                    child: ParentalCodePanel(
                      task: _codeTask,
                      onDone: () {
                        setState(() => _codeTask = null);
                        unawaited(_keep());
                      },
                      onClose: _closeCode,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _keyboard(AppLocalizations text) {
    TypingKey key(String character) {
      final shown = _capitals ? character.toUpperCase() : character;
      return TypingKey(
        shown,
        focusNode: character == _letters[0][0] ? _firstKey : null,
        onPressed: () => _insert(character),
      );
    }

    final half = TypingKeyboard.keyWidth(2);
    return TypingKeyboard(
      rows: [
        [
          for (final character in _letters[0].characters) key(character),
          TypingKey.icon(
            ScreenOneIcons.backspace,
            label: text.profileErase,
            onPressed: _erase,
          ),
        ],
        [
          for (final character in _letters[1].characters) key(character),
          TypingKey.icon(
            ScreenOneIcons.shift,
            label: text.profileCapitals,
            on: _capitals,
            onPressed: () => setState(() => _capitals = !_capitals),
          ),
        ],
        [for (final character in _letters[2].characters) key(character)],
        [
          TypingKey(
            text.profileSpace,
            width: half,
            onPressed: () => _insert(' '),
          ),
          TypingKey(text.profileClearAll, width: half, onPressed: _clear),
        ],
      ],
    );
  }

  /// The letters of the keyboard, row by row (`PremierLancement.dc.html`).
  static const _letters = ['abcdefghij', 'klmnopqrst', 'uvwxyzéèëç-'];
}
