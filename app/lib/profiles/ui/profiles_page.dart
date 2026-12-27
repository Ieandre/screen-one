import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:screen_one/first_launch/ui/import_follow.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/navigation/go_back.dart';
import 'package:screen_one/navigation/opening_page.dart';
import 'package:screen_one/navigation/paths.dart';
import 'package:screen_one/profiles/state/profile_list.dart';
import 'package:screen_one/profiles/ui/adult_content_panel.dart';
import 'package:screen_one/profiles/ui/parental_code_panel.dart';
import 'package:screen_one/profiles/ui/profile_editor_page.dart';
import 'package:screen_one/profiles/ui/profile_looks.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

/// The profiles of the device (`PremierLancement.dc.html`): pressing an
/// avatar edits its profile, the last one adds a profile.
///
/// At the [firstLaunch], « Un profil par personne », then « Continuer » to
/// the first sorting; the first profile is made first, in the editor.
/// Otherwise « Gérer les profils », with the contents for adults and the
/// parental code, both behind the code (`Parametres.dc.html`); from a
/// child's profile, the whole screen is.
class ProfilesPage extends ConsumerStatefulWidget {
  /// The profiles, at the [firstLaunch] or not.
  const new({required this.firstLaunch, super.key});

  /// At the first launch, before the first sorting.
  final bool firstLaunch;

  @override
  ConsumerState<ProfilesPage> createState() => _ProfilesPageState();
}

/// What a code typed on this screen leads to.
enum _Locked {
  /// The screen, from a child's profile.
  screen,

  /// « Contenus pour adultes ».
  adults,

  /// « Changer le code parental ».
  code,
}

class _ProfilesPageState extends ConsumerState<ProfilesPage> with ShownMessage {
  final List<FocusNode> _avatars = [];
  final _adultsRow = FocusNode(debugLabel: 'Adults');
  final _codeRow = FocusNode(debugLabel: 'Code');

  /// Whether the screen asked for the code, from a child's profile.
  var _unlocked = false;
  _Locked? _locked;
  CodeTask? _codeTask;
  var _adultsOpen = false;

  bool get _panelOpen => _codeTask != null || _adultsOpen;

  @override
  void initState() {
    super.initState();
    if (widget.firstLaunch) {
      _unlocked = true;
    } else {
      unawaited(_unlockFromChild());
    }
  }

  /// The focus of the avatar [index]. As many as there are profiles: two
  /// devices of an account may bring more than one makes.
  FocusNode _avatar(int index) {
    while (_avatars.length <= index) {
      _avatars.add(FocusNode(debugLabel: 'Profile ${_avatars.length}'));
    }
    return _avatars[index];
  }

  @override
  void dispose() {
    for (final node in [..._avatars, _adultsRow, _codeRow]) {
      node.dispose();
    }
    super.dispose();
  }

  /// From a child's profile, the profiles are managed with the code.
  Future<void> _unlockFromChild() async {
    final kid = await ref.read(currentKidLimitProvider.future);
    if (!mounted) return;
    if (!kid.isKid || !await ref.read(parentalCodeProvider.future)) {
      setState(() => _unlocked = true);
      selectOnceBuilt(_avatar(0));
      return;
    }
    if (mounted) _ask(_Locked.screen, CodeTask.check);
  }

  void _ask(_Locked locked, CodeTask task) => setState(() {
    _locked = locked;
    _codeTask = task;
  });

  void _codeDone() {
    final locked = _locked;
    setState(() {
      _codeTask = null;
      _locked = null;
    });
    switch (locked) {
      case _Locked.screen:
        setState(() => _unlocked = true);
        selectOnceBuilt(_avatar(0));
      case _Locked.adults:
        setState(() => _adultsOpen = true);
      case _Locked.code:
        showMessage(AppLocalizations.of(context).profileCodeChanged);
        selectOnceBuilt(_codeRow);
      case null:
        break;
    }
  }

  void _closeCode() {
    final locked = _locked;
    setState(() {
      _codeTask = null;
      _locked = null;
    });
    switch (locked) {
      case _Locked.screen:
        _leave();
      case _Locked.adults:
        selectOnceBuilt(_adultsRow);
      case _Locked.code:
        selectOnceBuilt(_codeRow);
      case null:
        break;
    }
  }

  void _closeAdults() {
    setState(() => _adultsOpen = false);
    selectOnceBuilt(_adultsRow);
  }

  /// Behind the padlock: the code, or made first when there is none.
  Future<void> _unlock(_Locked locked) async {
    final hasCode = await ref.read(parentalCodeProvider.future);
    if (!mounted) return;
    _ask(locked, switch ((locked, hasCode)) {
      (_, false) => CodeTask.create,
      (_Locked.code, true) => CodeTask.change,
      (_, true) => CodeTask.check,
    });
  }

  Future<void> _edit(int index, List<Profile> profiles) async {
    final id = index < profiles.length ? profiles[index].id : null;
    final message = await context.push<String>(profileEditorLocation(id));
    if (!mounted) return;
    if (message != null) showMessage(message);
    final count = ref.read(profileListProvider).value?.length ?? 0;
    // Back on the profile, or on « Ajouter » after one is made.
    _avatar(index.clamp(0, count < maxProfiles ? count : count - 1))
        .requestFocus();
  }

  void _leave() {
    final router = GoRouter.of(context);
    if (widget.firstLaunch) {
      router.go(importPath);
    } else if (router.canPop()) {
      router.pop();
    } else {
      router.go(ref.read(openingPageProvider).path);
    }
  }

  void _back() {
    if (_codeTask != null) {
      _closeCode();
    } else if (_adultsOpen) {
      _closeAdults();
    } else {
      _leave();
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    final profiles = ref.watch(profileListProvider).value;
    if (profiles == null) return const SizedBox.expand();
    // The first profile is made in the editor; back to the import without.
    if (widget.firstLaunch && profiles.isEmpty) {
      return ProfileEditor(
        onDone: (message) {
          if (message == null) {
            context.go(importPath);
          } else {
            showMessage(message);
            _avatar(profiles.length < maxProfiles ? 1 : 0).requestFocus();
          }
        },
      );
    }
    final screen = _unlocked
        ? _profiles(text, profiles)
        : const SizedBox.expand();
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
            child: Stack(
              children: [
                Positioned.fill(
                  child: ExcludeFocus(excluding: _panelOpen, child: screen),
                ),
                if (!widget.firstLaunch)
                  Positioned.fill(
                    child: AdultContentPanel(
                      open: _adultsOpen,
                      onClose: _closeAdults,
                    ),
                  ),
                Positioned.fill(
                  child: ParentalCodePanel(
                    task: _codeTask,
                    onDone: _codeDone,
                    onClose: _closeCode,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _profiles(AppLocalizations text, List<Profile> profiles) {
    final adults = ref.watch(adultContentProvider).value ?? false;
    final layout = ProfilesLayout(
      title: widget.firstLaunch ? text.profileListTitle : text.profileManage,
      avatars: [
        for (final (index, profile) in profiles.indexed)
          Avatar(
            name: profile.name,
            color: avatarColorOf(profile),
            detail: kidDetailOf(text, profile.kid),
            diameter: ProfilesLayout.avatarDiameter,
            focusNode: _avatar(index),
            autofocus: index == 0,
            onPressed: () => unawaited(_edit(index, profiles)),
          ),
        if (profiles.length < maxProfiles)
          Avatar.add(
            label: text.profileAdd,
            diameter: ProfilesLayout.avatarDiameter,
            focusNode: _avatar(profiles.length),
            onPressed: () => unawaited(_edit(profiles.length, profiles)),
          ),
      ],
      rows: [
        if (!widget.firstLaunch) ...[
          SettingRow(
            label: text.profileAdultContent,
            value: adults ? text.profileAdultShown : text.profileAdultHidden,
            end: SettingEnd.lock,
            focusNode: _adultsRow,
            onPressed: () => unawaited(_unlock(_Locked.adults)),
          ),
          SettingRow(
            label: text.profileChangeCode,
            end: SettingEnd.lock,
            focusNode: _codeRow,
            onPressed: () => unawaited(_unlock(_Locked.code)),
          ),
        ],
      ],
      actions: widget.firstLaunch
          ? ButtonRow(
              children: [
                PrimaryButton(
                  label: text.profileContinue,
                  icon: null,
                  onPressed: () => context.go(lastStepPath),
                ),
              ],
            )
          : null,
      notification: messageToast,
    );
    if (!widget.firstLaunch) return layout;
    return FirstLaunchFrame(
      logo: ScreenOneLogo.small(text.appTitle),
      corner: const ImportFollow(),
      child: layout,
    );
  }
}
