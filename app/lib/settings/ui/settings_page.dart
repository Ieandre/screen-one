import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:screen_one/account/data/account_project.dart';
import 'package:screen_one/account/state/account_access.dart';
import 'package:screen_one/account/state/account_exchange.dart';
import 'package:screen_one/account/state/device_account.dart';
import 'package:screen_one/account/ui/account_text.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/device/computer.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/live/state/live_channels.dart';
import 'package:screen_one/live/state/live_trouble.dart';
import 'package:screen_one/live/ui/guide_text.dart';
import 'package:screen_one/navigation/go_back.dart';
import 'package:screen_one/navigation/paths.dart';
import 'package:screen_one/profiles/state/profile_list.dart';
import 'package:screen_one/profiles/ui/parental_code_panel.dart';
import 'package:screen_one/profiles/ui/profile_looks.dart';
import 'package:screen_one/settings/data/app_version.dart';
import 'package:screen_one/settings/data/privacy_policy.dart';
import 'package:screen_one/settings/state/app_language.dart';
import 'package:screen_one/settings/state/app_settings.dart';
import 'package:screen_one/settings/state/own_api_key.dart';
import 'package:screen_one/settings/state/settings_facts.dart';
import 'package:screen_one/settings/state/subscription_admin.dart';
import 'package:screen_one/settings/ui/settings_entry_page.dart';
import 'package:screen_one/settings/ui/settings_text.dart';
import 'package:screen_one/subscriptions/state/active_subscription.dart';
import 'package:screen_one/subscriptions/state/catalog_import.dart';
import 'package:screen_one/subscriptions/state/subscription_editing.dart';
import 'package:screen_one/titles/state/title_source.dart';
import 'package:screen_one/update/data/app_release.dart';
import 'package:screen_one/update/data/update_installer.dart';
import 'package:screen_one/update/state/app_update.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

/// The keys that press what is selected.
final Set<LogicalKeyboardKey> _okKeys = {
  LogicalKeyboardKey.enter,
  LogicalKeyboardKey.numpadEnter,
  LogicalKeyboardKey.select,
  LogicalKeyboardKey.gameButtonA,
};

/// The sections of the settings, in order.
enum SettingsSection {
  /// « Abonnements ».
  subscriptions,

  /// « Compte ».
  account,

  /// « Profils ».
  profiles,

  /// « Lecture ».
  playback,

  /// « Direct et guide TV ».
  live,

  /// « Langue · Language ».
  language,

  /// « Avancé ».
  advanced,

  /// « À propos ».
  about,
}

/// What the side panel of the settings shows: a [title], what it explains
/// ([text]), and the [choices], the one in use [current], the one that
/// deletes [danger]; or [info], when there is nothing to choose.
@immutable
final class _Sheet {
  const new({
    required this.title,
    this.text,
    this.choices = const [],
    this.current,
    this.danger,
    this.start,
    this.onChoose,
    this.info = const [],
    this.link,
  });

  final String title;
  final String? text;
  final List<String> choices;
  final int? current;
  final int? danger;

  /// The choice selected first: [current] by default.
  final int? start;

  final void Function(int index)? onChoose;
  final List<InfoLine> info;

  /// A page to read on the phone, under the text.
  final PanelQrLink? link;
}

/// A line of a section: a row that can be selected, or what is only shown.
sealed class _Line {
  const new();
}

/// A line that can be selected, and pressed.
sealed class _Pressable extends _Line {
  const new();

  VoidCallback get onPressed;
}

final class _Row extends _Pressable {
  const new(
    this.label, {
    required this.onPressed,
    this.value,
    this.end = SettingEnd.chevron,
    this.danger = false,
  });

  final String label;
  final String? value;
  final SettingEnd end;
  final bool danger;

  @override
  final VoidCallback onPressed;
}

final class _Shown extends _Line {
  const new(this.item);

  final SettingsItem item;
}

/// The avatars of the [profiles], then the one that adds a profile while
/// there is room: ← and → go from one to the other, OK presses the one
/// selected.
final class _Faces extends _Pressable {
  const new(this.profiles, {required this.onPressed});

  final List<Profile> profiles;

  @override
  final VoidCallback onPressed;

  /// The avatars, the one that adds a profile included.
  int get count =>
      profiles.length < maxProfiles ? profiles.length + 1 : profiles.length;
}

/// What a parental code typed in the settings leads to.
enum _Locked {
  /// A profile edited, from a child's profile.
  face,

  /// « Contenus pour adultes ».
  adults,

  /// « Changer le code parental ».
  code,
}

/// « Paramètres » (`Parametres.dc.html`): the sections on the left, the
/// settings of the one shown on the right; a choice opens a side panel,
/// with a champagne tick on the one in use; a switch turns at once.
///
/// All with the remote: ↑ and ↓ go through the sections, → or OK goes to
/// their settings, ← and Back come back; ↑ from the top goes to the menu.
class SettingsPage extends ConsumerStatefulWidget {
  /// The settings.
  const new({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  final _focus = FocusNode(debugLabel: 'Settings');
  SettingsSection _section = SettingsSection.subscriptions;
  var _inRows = false;
  var _row = 0;

  /// The avatar selected in « Profils ».
  var _face = 0;
  _Sheet? _sheet;

  /// The parental code asked, and what it leads to.
  CodeTask? _codeTask;
  _Locked? _locked;

  /// The code was typed, from a child's profile: its profiles are edited.
  var _unlocked = false;

  /// The last panel opened: it stays while it slides away.
  _Sheet? _shownSheet;
  var _choice = 0;

  /// The rows of the section shown, as last built.
  List<_Pressable> _rows = const <_Pressable>[];

  String _message = '';
  var _messageShown = false;
  Timer? _hideMessage;

  @override
  void dispose() {
    _hideMessage?.cancel();
    _focus.dispose();
    super.dispose();
  }

  AppLocalizations get _text => AppLocalizations.of(context);

  AppSettings get _settings => ref.read(appSettingsProvider.notifier);

  SubscriptionAdmin get _admin => ref.read(subscriptionAdminProvider.notifier);

  void _change(DeviceSettings Function(DeviceSettings settings) edit) =>
      unawaited(_settings.change(edit));

  void _say(String message) {
    if (!mounted) return;
    setState(() {
      _message = message;
      _messageShown = true;
    });
    _hideMessage?.cancel();
    _hideMessage = Timer(ScreenOneMotion.notification, () {
      if (mounted) setState(() => _messageShown = false);
    });
  }

  void _open(_Sheet sheet) => setState(() {
    _sheet = sheet;
    _shownSheet = sheet;
    _choice = sheet.start ?? sheet.current ?? 0;
  });

  void _close() => setState(() => _sheet = null);

  void _choose(int index) {
    final sheet = _sheet;
    if (sheet == null || index >= sheet.choices.length) return;
    _close();
    sheet.onChoose?.call(index);
  }

  /// Does what a change that could not be kept, or a deletion, asks.
  Future<void> _kept(Future<void> Function() change) async {
    try {
      await change();
    } on VaultFailure {
      _say(_text.settingsNotKept);
    }
  }

  /// Types a setting with the remote; null when nothing was kept.
  Future<String?> _type(String title, SettingsEntryKind kind, String start) =>
      context.push<String>(
        settingsEntryPath,
        extra: (title: title, kind: kind, start: start),
      );

  // ---------- The remote

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    final action = _sheet != null
        ? _onSheet(key)
        : _inRows
        ? _onRows(key)
        : _onSections(key);
    if (action == null) return KeyEventResult.ignored;
    // OK waits for each press; the arrows go on while held.
    if (event is KeyDownEvent || !_okKeys.contains(key)) action();
    return KeyEventResult.handled;
  }

  VoidCallback? _onSections(LogicalKeyboardKey key) {
    const sections = SettingsSection.values;
    return switch (key) {
      // From the first one, up goes to the menu.
      LogicalKeyboardKey.arrowUp when _section.index == 0 => null,
      LogicalKeyboardKey.arrowUp => () => _showSection(
        sections[_section.index - 1],
      ),
      LogicalKeyboardKey.arrowDown => () => _showSection(
        sections[(_section.index + 1).clamp(0, sections.length - 1)],
      ),
      LogicalKeyboardKey.arrowRight => _toRows,
      _ when _okKeys.contains(key) => _toRows,
      _ => null,
    };
  }

  VoidCallback? _onRows(LogicalKeyboardKey key) {
    if (_row < _rows.length) {
      if (_rows[_row] case _Faces(:final count)) {
        switch (key) {
          case LogicalKeyboardKey.arrowLeft when _face > 0:
            return () => setState(() => _face--);
          case LogicalKeyboardKey.arrowRight:
            return () => setState(() => _face = min(_face + 1, count - 1));
        }
      }
    }
    return _onLines(key);
  }

  VoidCallback? _onLines(LogicalKeyboardKey key) => switch (key) {
    LogicalKeyboardKey.arrowUp when _row == 0 => null,
    LogicalKeyboardKey.arrowUp => () => setState(() => _row--),
    LogicalKeyboardKey.arrowDown => () => setState(
      () => _row = (_row + 1).clamp(0, _rows.length - 1),
    ),
    LogicalKeyboardKey.arrowLeft => () => setState(() => _inRows = false),
    _ when _okKeys.contains(key) && _row < _rows.length =>
      _rows[_row].onPressed,
    _ => null,
  };

  VoidCallback? _onSheet(LogicalKeyboardKey key) {
    final count = _sheet!.choices.length;
    // A panel that only tells something: OK closes it, as ←.
    if (count == 0) {
      return switch (key) {
        LogicalKeyboardKey.arrowLeft => _close,
        _ when _okKeys.contains(key) => _close,
        LogicalKeyboardKey.arrowUp ||
        LogicalKeyboardKey.arrowDown ||
        LogicalKeyboardKey.arrowRight => () {},
        _ => null,
      };
    }
    return switch (key) {
      LogicalKeyboardKey.arrowUp => () => setState(
        () => _choice = (_choice - 1).clamp(0, count - 1),
      ),
      LogicalKeyboardKey.arrowDown => () => setState(
        () => _choice = (_choice + 1).clamp(0, count - 1),
      ),
      LogicalKeyboardKey.arrowLeft => _close,
      _ when _okKeys.contains(key) => () => _choose(_choice),
      LogicalKeyboardKey.arrowRight => () {},
      _ => null,
    };
  }

  void _showSection(SettingsSection section) => setState(() {
    _section = section;
    _row = 0;
    _face = 0;
  });

  void _toRows() {
    if (_rows.isEmpty) return;
    setState(() {
      _inRows = true;
      _row = 0;
    });
  }

  /// Back closes the panel, then leaves the settings of the section, then
  /// goes to the menu.
  bool _back() {
    if (_codeTask != null) {
      _closeCode();
      return true;
    }
    if (_sheet != null) {
      _close();
      return true;
    }
    if (_inRows) {
      setState(() => _inRows = false);
      return true;
    }
    return false;
  }

  // ---------- The screen

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    final lines = switch (_section) {
      SettingsSection.subscriptions => _subscriptions(text),
      SettingsSection.account => _account(text),
      SettingsSection.profiles => _profiles(text),
      SettingsSection.playback => _playback(text),
      SettingsSection.live => _live(text),
      SettingsSection.language => _languages(text),
      SettingsSection.advanced => _advanced(text),
      SettingsSection.about => _about(text),
    };
    _rows = lines.whereType<_Pressable>().toList();
    if (_row >= _rows.length) _row = _rows.isEmpty ? 0 : _rows.length - 1;
    if (_rows.isEmpty) _inRows = false;
    final items = <SettingsItem>[];
    int? selected;
    var index = 0;
    for (final line in lines) {
      switch (line) {
        case _Shown(:final item):
          items.add(item);
        case _Faces(:final profiles):
          final row = index++;
          final on = _inRows && row == _row;
          if (on) selected = items.length;
          void press(int face) {
            setState(() {
              _inRows = true;
              _row = row;
              _face = face;
            });
            line.onPressed();
          }

          items.add(
            SettingsItems.profiles(
              SettingsProfiles([
                for (final (face, profile) in profiles.indexed)
                  Avatar(
                    name: profile.name,
                    color: avatarColorOf(profile),
                    detail: kidDetailOf(text, profile.kid),
                    selected: on && face == _face,
                    onPressed: () => press(face),
                  ),
                if (profiles.length < maxProfiles)
                  Avatar.add(
                    label: text.profileAdd,
                    selected: on && _face == profiles.length,
                    onPressed: () => press(profiles.length),
                  ),
              ]),
            ),
          );
        case _Row():
          final row = index++;
          final on = _inRows && row == _row;
          if (on) selected = items.length;
          items.add(
            SettingsItems.row(
              SettingRow(
                label: line.label,
                value: line.value,
                end: line.end,
                danger: line.danger,
                selected: on,
                onPressed: () {
                  setState(() {
                    _inRows = true;
                    _row = row;
                  });
                  line.onPressed();
                },
              ),
            ),
          );
      }
    }
    final sheet = _shownSheet;
    final coded = _codeTask != null;
    return Actions(
      actions: {
        GoBackIntent: CallbackAction<GoBackIntent>(
          onInvoke: (_) {
            if (!_back()) {
              Actions.maybeInvoke(this.context, const GoBackIntent());
            }
            return null;
          },
        ),
      },
      child: Stack(
        children: [
          Positioned.fill(
            child: ExcludeFocus(
              excluding: coded,
              child: _screen(text, items, selected, sheet, coded: coded),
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
    );
  }

  Widget _screen(
    AppLocalizations text,
    List<SettingsItem> items,
    int? selected,
    _Sheet? sheet, {
    required bool coded,
  }) => Focus(
    focusNode: _focus,
    autofocus: true,
    onKeyEvent: _onKey,
    child: PageTop(
      atTop:
          !coded &&
          _sheet == null &&
          (_inRows ? _row == 0 : _section.index == 0),
      child: SettingsLayout(
        logo: ScreenOneLogo.small(text.appTitle),
        title: text.menuSettings,
        sections: [
          for (final section in SettingsSection.values)
            SettingsSectionTab(
              _sectionName(text, section),
              current: section == _section,
              selected:
                  !_inRows && _sheet == null && !coded && section == _section,
              onPressed: () {
                if (section == _section && !_inRows) {
                  _toRows();
                } else {
                  setState(() {
                    _section = section;
                    _inRows = false;
                    _row = 0;
                    _face = 0;
                  });
                }
              },
            ),
        ],
        panel: SettingsList(
          key: ValueKey(_section),
          items: items,
          selected: selected,
        ),
        sheet: sheet == null
            ? null
            : SidePanel(
                open: _sheet != null,
                title: sheet.title,
                text: sheet.text,
                choices: [
                  if (sheet.info.isNotEmpty) InfoLines(sheet.info),
                  ?sheet.link,
                  for (final (index, choice) in sheet.choices.indexed)
                    PanelChoice(
                      label: choice,
                      current: index == sheet.current,
                      danger: index == sheet.danger,
                      selected: _sheet != null && index == _choice,
                      onPressed: () {
                        if (_choice == index) {
                          _choose(index);
                        } else {
                          setState(() => _choice = index);
                        }
                      },
                    ),
                ],
              ),
        notification: NotificationToast(_message, visible: _messageShown),
      ),
    ),
  );

  static String _sectionName(AppLocalizations text, SettingsSection section) =>
      switch (section) {
        SettingsSection.subscriptions => text.settingsSectionSubscriptions,
        SettingsSection.account => text.settingsSectionAccount,
        SettingsSection.profiles => text.settingsSectionProfiles,
        SettingsSection.playback => text.settingsSectionPlayback,
        SettingsSection.live => text.settingsSectionLive,
        SettingsSection.language => text.settingsSectionLanguage,
        SettingsSection.advanced => text.settingsSectionAdvanced,
        SettingsSection.about => text.settingsSectionAbout,
      };

  DeviceSettings get _values =>
      ref.watch(appSettingsProvider).value ?? const DeviceSettings();

  /// The language of the viewer: the sound and the subtitles are in it,
  /// unless chosen.
  String get _language => ref.watch(viewerLanguageProvider);

  // ---------- Profils

  List<_Line> _profiles(AppLocalizations text) {
    final profiles = ref.watch(profileListProvider).value ?? const <Profile>[];
    final adults = ref.watch(adultContentProvider).value ?? false;
    return [
      _Faces(profiles, onPressed: () => unawaited(_editFace())),
      const _Shown(SettingsItems.gap),
      _Row(
        text.profileAdultContent,
        value: adults ? text.profileAdultShown : text.profileAdultHidden,
        end: SettingEnd.lock,
        onPressed: () => unawaited(_unlock(_Locked.adults)),
      ),
      _Row(
        text.profileChangeCode,
        end: SettingEnd.lock,
        onPressed: () => unawaited(_unlock(_Locked.code)),
      ),
    ];
  }

  /// Edits the profile selected, or adds one; from a child's profile, once
  /// the parental code is typed.
  Future<void> _editFace() async {
    if (!_unlocked) {
      final kid = await ref.read(currentKidLimitProvider.future);
      final hasCode = await ref.read(parentalCodeProvider.future);
      if (!mounted) return;
      if (kid.isKid && hasCode) {
        _ask(_Locked.face, CodeTask.check);
        return;
      }
    }
    final profiles = ref.read(profileListProvider).value ?? const <Profile>[];
    final id = _face < profiles.length ? profiles[_face].id : null;
    final message = await context.push<String>(profileEditorLocation(id));
    if (!mounted) return;
    if (message != null) _say(message);
    final count = ref.read(profileListProvider).value?.length ?? 0;
    // Back on the profile, or on « Ajouter » after one is made.
    setState(
      () => _face = _face.clamp(0, count < maxProfiles ? count : count - 1),
    );
    selectOnceBuilt(_focus);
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

  void _ask(_Locked locked, CodeTask task) => setState(() {
    _locked = locked;
    _codeTask = task;
  });

  void _codeDone() {
    final locked = _locked;
    _endCode();
    switch (locked) {
      case _Locked.face:
        // The settings are selected again once the profile is edited.
        _unlocked = true;
        unawaited(_editFace());
      case _Locked.adults:
        selectOnceBuilt(_focus);
        _openAdults();
      case _Locked.code:
        selectOnceBuilt(_focus);
        _say(_text.profileCodeChanged);
      case null:
        selectOnceBuilt(_focus);
    }
  }

  void _closeCode() {
    _endCode();
    selectOnceBuilt(_focus);
  }

  void _endCode() => setState(() {
    _codeTask = null;
    _locked = null;
  });

  /// « Contenus pour adultes »: hidden, or shown but on the children's
  /// profiles.
  void _openAdults() {
    final text = _text;
    final shown = ref.read(adultContentProvider).value ?? false;
    _open(
      _Sheet(
        title: text.profileAdultContent,
        choices: [text.profileAdultHidden, text.profileAdultShown],
        current: shown ? 1 : 0,
        onChoose: (index) => unawaited(
          ref.read(adultContentProvider.notifier).show(shown: index == 1),
        ),
      ),
    );
  }

  // ---------- Abonnements

  List<_Line> _subscriptions(AppLocalizations text) {
    final kept = ref.watch(keptSubscriptionsProvider).value ?? const [];
    final active = ref.watch(activeSubscriptionProvider).value;
    if (active == null) return const [];
    final settings = _values;
    final id = active.id;
    final (servers, guides) = switch (active) {
      XtreamSubscription(:final source) => (source.servers, source.guides),
      PlaylistSubscription(:final source) => (source.playlists, source.guides),
    };
    final update = settings.updateOf(id);
    return [
      _Shown(
        SettingsItems.subscription(
          SubscriptionHeader(
            title: kept.length > 1
                ? text.settingsSubscriptionInUse
                : text.settingsSubscriptionYours,
            address: _hostOf(servers.first),
            facts: _factsOf(text, active),
          ),
        ),
      ),
      _Row(
        text.settingsUpdateNow,
        end: SettingEnd.none,
        onPressed: () => unawaited(_updateNow()),
      ),
      _Row(
        text.settingsAutoUpdate,
        value: text.updateName(update),
        onPressed: () => _open(
          _Sheet(
            title: text.settingsAutoUpdateTitle,
            choices: [
              for (final mode in CatalogUpdate.values) text.updateName(mode),
            ],
            current: update.index,
            onChoose: (index) => _change(
              (settings) => settings.copyWith(
                updates: {...settings.updates, id: CatalogUpdate.values[index]},
              ),
            ),
          ),
        ),
      ),
      _Row(
        text.settingsGuide,
        value: guides.isEmpty
            ? text.settingsGuideProvided
            : _hostOf(guides.first),
        onPressed: () => _open(
          _Sheet(
            title: text.settingsGuide,
            text: text.settingsGuideText,
            choices: [text.settingsGuideProvided, text.settingsGuideOther],
            current: guides.isEmpty ? 0 : 1,
            onChoose: (index) =>
                unawaited(_chooseGuide(id, own: index == 1, before: guides)),
          ),
        ),
      ),
      _Row(
        text.settingsBackups,
        value: text.settingsBackupsCount(servers.length - 1),
        onPressed: () => _openBackups(active, servers),
      ),
      _Row(
        text.settingsEdit,
        end: SettingEnd.none,
        onPressed: () {
          ref.read(subscriptionEditingProvider.notifier).edit(id);
          unawaited(context.push<void>(newSubscriptionPath));
        },
      ),
      _Row(
        text.settingsDelete,
        end: SettingEnd.none,
        danger: true,
        onPressed: () => _open(
          _Sheet(
            title: text.settingsDeleteTitle,
            text: ref.read(deviceAccountProvider).value == null
                ? text.settingsDeleteText
                : text.settingsDeleteSharedText,
            choices: [text.settingsDeleteConfirm, text.settingsCancel],
            danger: 0,
            // The selection starts on « Annuler ».
            start: 1,
            onChoose: (index) {
              if (index == 0) unawaited(_delete(id));
            },
          ),
        ),
      ),
      const _Shown(SettingsItems.gap),
      if (kept.length > 1)
        _Row(
          text.settingsSwitch,
          onPressed: () => _open(
            _Sheet(
              title: text.settingsSwitch,
              choices: _namesOf(kept),
              current: kept.indexWhere((it) => it.id == id),
              onChoose: (index) =>
                  unawaited(_kept(() => _admin.use(kept[index].id))),
            ),
          ),
        ),
      _Row(
        text.settingsAdd,
        end: SettingEnd.none,
        onPressed: () {
          ref.read(subscriptionEditingProvider.notifier).add();
          unawaited(context.push<void>(newSubscriptionPath));
        },
      ),
    ];
  }

  /// The name of the server of [address], with its port when it has one.
  static String _hostOf(Uri address) =>
      address.hasPort ? '${address.host}:${address.port}' : address.host;

  /// The names of the subscriptions [kept]: their servers, numbered when
  /// two share one.
  static List<String> _namesOf(List<Subscription> kept) {
    final names = [
      for (final subscription in kept)
        switch (subscription) {
          XtreamSubscription(:final source) => _hostOf(source.servers.first),
          PlaylistSubscription(:final source) => _hostOf(
            source.playlists.first,
          ),
        },
    ];
    String numbered(int index, String name) {
      final rank = names.take(index + 1).where((it) => it == name).length;
      return '$name · $rank';
    }

    return [
      for (final (index, name) in names.indexed)
        if (names.where((it) => it == name).length > 1)
          numbered(index, name)
        else
          name,
    ];
  }

  /// What is known of [active]: its end, its screens, its last update.
  String _factsOf(AppLocalizations text, Subscription active) {
    final facts = <String>[];
    // A playlist says neither its end nor its screens.
    if (active is XtreamSubscription) {
      if (ref.watch(liveAccountProvider(active)).value case final account?) {
        facts.add(switch (account.expiresAt) {
          null => text.checkNoEnd,
          final end => text.checkActiveUntil(end),
        });
        if (account.maxConnections case final screens? when screens > 0) {
          facts.add(
            screens == 1 ? text.checkOneScreen : text.checkManyScreens(screens),
          );
        }
      }
    }
    final importing = ref.watch(catalogImportProvider);
    facts.add(
      importing != null && !importing.ended
          ? text.settingsUpdating
          : text.updatedOf(
              ref.watch(lastUpdateProvider(active.id)).value,
              ref.read(clockProvider).now(),
            ),
    );
    return facts.join(' · ');
  }

  Future<void> _updateNow() async {
    final text = _text;
    final import = ref.read(catalogImportProvider.notifier);
    if (ref.read(catalogImportProvider) case final running?
        when !running.ended) {
      _say(text.settingsUpdateBusy);
      return;
    }
    _say(text.settingsUpdateStarted);
    final ran = await import.updateNow();
    if (!ran || !mounted) return;
    final failed =
        ref
            .read(catalogImportProvider)
            ?.parts
            .containsValue(PartState.failed) ??
        false;
    _say(failed ? text.settingsUpdateFailed : text.settingsUpdateDone);
  }

  Future<void> _chooseGuide(
    SourceId id, {
    required bool own,
    required List<Uri> before,
  }) async {
    final text = _text;
    final List<Uri> guides;
    if (own) {
      final typed = await _type(
        text.settingsGuideEntry,
        SettingsEntryKind.link,
        before.isEmpty ? '' : before.first.toString(),
      );
      if (typed == null) return;
      guides = [Uri.parse(typed)];
    } else {
      guides = const [];
    }
    if (listEquals(guides, before)) return;
    await _kept(() => _admin.setGuides(id, guides));
    // The guide comes with the list.
    unawaited(_updateNow());
  }

  void _openBackups(Subscription active, List<Uri> servers) {
    final text = _text;
    final backups = servers.skip(1).toList();
    _open(
      _Sheet(
        title: text.settingsBackups,
        text: text.settingsBackupsText,
        choices: [
          for (final backup in backups) _hostOf(backup),
          text.settingsBackupAdd,
        ],
        onChoose: (index) {
          if (index < backups.length) {
            _confirmRemoval(active.id, backups[index]);
          } else {
            unawaited(_addBackup(active));
          }
        },
      ),
    );
  }

  void _confirmRemoval(SourceId id, Uri backup) {
    final text = _text;
    _open(
      _Sheet(
        title: text.settingsBackupRemoveTitle(_hostOf(backup)),
        choices: [text.settingsBackupRemove, text.settingsCancel],
        danger: 0,
        start: 1,
        onChoose: (index) {
          if (index != 0) return;
          unawaited(
            _kept(() async {
              await _admin.removeBackup(id, backup);
              _say(text.settingsBackupRemoved);
            }),
          );
        },
      ),
    );
  }

  Future<void> _addBackup(Subscription active) async {
    final text = _text;
    final typed = await _type(
      text.settingsBackupEntry,
      active is XtreamSubscription
          ? SettingsEntryKind.server
          : SettingsEntryKind.link,
      '',
    );
    if (typed == null) return;
    await _kept(() async {
      await _admin.addBackup(active.id, Uri.parse(typed));
      _say(text.settingsBackupAdded);
    });
  }

  Future<void> _delete(SourceId id) async {
    final text = _text;
    await _kept(() async {
      final left = await _admin.delete(id);
      if (!mounted) return;
      if (left == 0) {
        context.go(welcomePath);
        return;
      }
      setState(() => _row = 0);
      _say(text.settingsDeleted);
    });
  }

  // ---------- Compte

  List<_Line> _account(AppLocalizations text) {
    final session = ref.watch(deviceAccountProvider).value;
    if (session == null) {
      return [
        _Row(
          text.accountCreateTab,
          onPressed: () => unawaited(
            _openAccount(accountLocation(AccountFrom.settings, create: true)),
          ),
        ),
        _Row(
          text.accountSignInTab,
          onPressed: () =>
              unawaited(_openAccount(accountLocation(AccountFrom.settings))),
        ),
        _Shown(SettingsItems.note(SettingsNote(text.settingsAccountNone))),
      ];
    }
    return [
      _Shown(
        SettingsItems.subscription(
          SubscriptionHeader(
            title: text.settingsAccountYours,
            address: session.email,
            facts: ref.watch(accountExchangeProvider) == null
                ? text.settingsAccountShared
                : text.settingsAccountWaiting,
          ),
        ),
      ),
      _Row(
        text.settingsAccountPassword,
        onPressed: onComputer
            ? () => unawaited(_openAccount(accountPasswordPath))
            : () => _openAccountPage(
                text.settingsAccountPassword,
                text.settingsAccountPasswordText,
              ),
      ),
      _Row(
        text.settingsAccountSignOut,
        end: SettingEnd.none,
        onPressed: () => _open(
          _Sheet(
            title: text.settingsAccountSignOutTitle,
            text: text.settingsAccountSignOutText,
            choices: [text.settingsAccountSignOut, text.settingsCancel],
            start: 1,
            onChoose: (index) {
              if (index == 0) unawaited(_signOut());
            },
          ),
        ),
      ),
      _Row(
        text.settingsAccountDelete,
        end: SettingEnd.none,
        danger: true,
        onPressed: onComputer
            ? () => _open(
                _Sheet(
                  title: text.settingsAccountDelete,
                  text: text.settingsAccountDeleteText,
                  choices: [text.settingsAccountContinue, text.settingsCancel],
                  danger: 0,
                  start: 1,
                  onChoose: (index) {
                    if (index == 0) unawaited(_openAccount(accountDeletePath));
                  },
                ),
              )
            : () => _openAccountPage(
                text.settingsAccountDelete,
                text.settingsAccountDeletePhone,
              ),
      ),
    ];
  }

  /// Goes to a screen of the account, then says what it did.
  Future<void> _openAccount(String location) async {
    final done = await context.push<String>(location);
    if (done != null) _say(done);
  }

  /// On a TV, what takes a password is done on the phone.
  void _openAccountPage(String title, String explained) => _open(
    _Sheet(
      title: title,
      text: explained,
      link: PanelQrLink(
        link: accountPageLink(_text.localeName).toString(),
        address: accountPageAddress,
        semanticLabel: _text.settingsAccountQr,
      ),
    ),
  );

  Future<void> _signOut() async {
    final text = _text;
    try {
      // The app then goes to « Bienvenue » on its own.
      await ref.read(accountAccessProvider.notifier).signOut();
    } on AccountFailure catch (failure) {
      _say(text.accountFailureOf(failure));
    } on VaultFailure {
      _say(text.settingsNotKept);
    }
  }

  // ---------- Lecture

  List<_Line> _playback(AppLocalizations text) {
    final settings = _values;
    final language = _language;
    final sound = settings.audioLanguage ?? language;
    final reading = settings.subtitlesLanguage ?? language;
    return [
      _Row(
        text.settingsAudio,
        value: text.soundName(sound),
        onPressed: () => _open(
          _Sheet(
            title: text.settingsAudio,
            choices: [for (final code in audioChoices) text.soundName(code)],
            current: audioChoices.indexOf(sound),
            onChoose: (index) => _change(
              (settings) =>
                  settings.copyWith(audioLanguage: audioChoices[index]),
            ),
          ),
        ),
      ),
      _Row(
        text.settingsSubtitles,
        value: text.subtitlesName(settings.subtitles, reading),
        onPressed: () => _open(
          _Sheet(
            title: text.settingsSubtitles,
            choices: [
              for (final mode in SubtitlesMode.values)
                text.subtitlesName(mode, reading),
            ],
            current: settings.subtitles.index,
            onChoose: (index) => _change(
              (settings) =>
                  settings.copyWith(subtitles: SubtitlesMode.values[index]),
            ),
          ),
        ),
      ),
      _Row(
        text.settingsSubtitlesLanguage,
        value: text.settingsLanguageName(reading),
        onPressed: () => _open(
          _Sheet(
            title: text.settingsSubtitlesLanguage,
            choices: [
              for (final code in trackLanguages)
                text.settingsLanguageName(code),
            ],
            current: trackLanguages.indexOf(reading),
            onChoose: (index) => _change(
              (settings) =>
                  settings.copyWith(subtitlesLanguage: trackLanguages[index]),
            ),
          ),
        ),
      ),
      _Row(
        text.settingsSubtitlesSize,
        value: text.sizeName(settings.subtitlesSize),
        onPressed: () => _open(
          _Sheet(
            title: text.settingsSubtitlesSize,
            choices: [
              for (final size in SubtitlesSize.values) text.sizeName(size),
            ],
            current: settings.subtitlesSize.index,
            onChoose: (index) => _change(
              (settings) =>
                  settings.copyWith(subtitlesSize: SubtitlesSize.values[index]),
            ),
          ),
        ),
      ),
      _Row(
        text.settingsQuality,
        value: text.qualityName(settings.quality),
        onPressed: () => _open(
          _Sheet(
            title: text.settingsQuality,
            choices: [
              for (final cap in QualityCap.values) text.qualityName(cap),
            ],
            current: settings.quality.index,
            onChoose: (index) => _change(
              (settings) =>
                  settings.copyWith(quality: QualityCap.values[index]),
            ),
          ),
        ),
      ),
      _Row(
        text.settingsAutoNext,
        end: settings.autoNextEpisode
            ? SettingEnd.switchOn
            : SettingEnd.switchOff,
        onPressed: () => _change(
          (settings) =>
              settings.copyWith(autoNextEpisode: !settings.autoNextEpisode),
        ),
      ),
      _Row(
        text.settingsEnding,
        value: text.endingName(settings.ending),
        onPressed: () => _open(
          _Sheet(
            title: text.settingsEnding,
            choices: [
              for (final ending in EndingScreen.values) text.endingName(ending),
            ],
            current: settings.ending.index,
            onChoose: (index) => _change(
              (settings) =>
                  settings.copyWith(ending: EndingScreen.values[index]),
            ),
          ),
        ),
      ),
      _Row(
        text.settingsSkip,
        value: text.skipName(settings.skipping),
        onPressed: () => _open(
          _Sheet(
            title: text.settingsSkip,
            text: text.settingsSkipText,
            choices: [for (final mode in SkipMode.values) text.skipName(mode)],
            current: settings.skipping.index,
            onChoose: (index) => _change(
              (settings) => settings.copyWith(skipping: SkipMode.values[index]),
            ),
          ),
        ),
      ),
      // Only Android changes the frame rate of the screen.
      if (defaultTargetPlatform == TargetPlatform.android)
        _Row(
          text.settingsFrameRate,
          end: settings.frameRateMatching
              ? SettingEnd.switchOn
              : SettingEnd.switchOff,
          onPressed: () => _change(
            (settings) => settings.copyWith(
              frameRateMatching: !settings.frameRateMatching,
            ),
          ),
        ),
    ];
  }

  // ---------- Direct et guide TV

  List<_Line> _live(AppLocalizations text) {
    final settings = _values;
    final subscribed = ref.watch(activeSubscriptionProvider).value != null;
    return [
      if (subscribed) ...[
        _Row(
          text.settingsMyChannels,
          value: switch (ref.watch(myNumbersProvider).value) {
            final numbers? => text.settingsChannels(numbers.length),
            null => null,
          },
          onPressed: () => unawaited(_edit(myChannelsPath)),
        ),
        _Row(
          text.settingsCountries,
          value: switch (ref.watch(shownCountriesProvider).value) {
            final countries? => text.countriesValueOf(countries),
            null => null,
          },
          onPressed: () => unawaited(_edit(countriesPath)),
        ),
      ],
      _Row(
        text.settingsZapping,
        value: text.zapName(settings.zapping),
        onPressed: () => _open(
          _Sheet(
            title: text.settingsZapping,
            choices: [
              for (final direction in ZapDirection.values)
                text.zapName(direction),
            ],
            current: settings.zapping.index,
            onChoose: (index) => _change(
              (settings) =>
                  settings.copyWith(zapping: ZapDirection.values[index]),
            ),
          ),
        ),
      ),
      _Row(
        text.settingsOpenOn,
        value: text.openName(settings.openOn),
        onPressed: () => _open(
          _Sheet(
            title: text.settingsOpenOn,
            choices: [
              for (final screen in OpeningScreen.values) text.openName(screen),
            ],
            current: settings.openOn.index,
            onChoose: (index) => _change(
              (settings) =>
                  settings.copyWith(openOn: OpeningScreen.values[index]),
            ),
          ),
        ),
      ),
      _Row(
        text.settingsOpeningSound,
        end: settings.openingSound ? SettingEnd.switchOn : SettingEnd.switchOff,
        onPressed: () => _change(
          (settings) => settings.copyWith(openingSound: !settings.openingSound),
        ),
      ),
      if (subscribed)
        _Row(
          text.settingsRedoSorting,
          end: SettingEnd.none,
          onPressed: () => unawaited(context.push<void>(sortedPath)),
        ),
    ];
  }

  /// Edits « Mes chaînes » or the countries shown, on their screen of the
  /// first sorting; the guide reads them again. Before the channels are
  /// there, there is nothing to choose from: it says so.
  Future<void> _edit(String path) async {
    if (ref.read(liveCountryCountsProvider).value?.isEmpty ?? false) {
      _say(_text.settingsChannelsComing);
      return;
    }
    await context.push<void>('$path$fromSettings');
    if (!mounted) return;
    ref
      ..invalidate(myNumbersProvider)
      ..invalidate(liveCountriesProvider)
      ..invalidate(liveChannelsProvider);
  }

  // ---------- Langue · Language

  List<_Line> _languages(AppLocalizations text) {
    final language = _language;
    const languages = AppLocalizations.supportedLocales;
    String nameOf(Locale locale) => locale.languageCode == 'fr'
        ? text.settingsLanguageFrench
        : text.settingsLanguageEnglish;
    final current = languages.indexWhere((it) => it.languageCode == language);
    return [
      _Row(
        text.settingsInterfaceLanguage,
        value: current < 0 ? null : nameOf(languages[current]),
        onPressed: () => _open(
          _Sheet(
            title: text.settingsInterfaceLanguage,
            choices: [for (final locale in languages) nameOf(locale)],
            current: current < 0 ? null : current,
            onChoose: (index) =>
                ref.read(appLanguageProvider.notifier).choose(languages[index]),
          ),
        ),
      ),
    ];
  }

  // ---------- Avancé

  List<_Line> _advanced(AppLocalizations text) {
    final settings = _values;
    final active = ref.watch(activeSubscriptionProvider).value;
    final userAgent = switch (active) {
      XtreamSubscription(:final source) => source.userAgent,
      PlaylistSubscription(:final source) => source.userAgent,
      null => null,
    };
    final ownKey = ref.watch(ownApiKeyProvider).value;
    final pictures = ref.watch(storageSizesProvider).value?.pictures;
    return [
      _Row(
        text.settingsHardwareDecoding,
        end: settings.hardwareDecoding
            ? SettingEnd.switchOn
            : SettingEnd.switchOff,
        onPressed: () => _change(
          (settings) =>
              settings.copyWith(hardwareDecoding: !settings.hardwareDecoding),
        ),
      ),
      _Row(
        text.settingsReserve,
        value: text.reserveName(settings.reserve),
        onPressed: () => _open(
          _Sheet(
            title: text.settingsReserve,
            choices: [
              for (final reserve in PlaybackReserve.values)
                text.reserveChoice(reserve),
            ],
            current: settings.reserve.index,
            onChoose: (index) => _change(
              (settings) =>
                  settings.copyWith(reserve: PlaybackReserve.values[index]),
            ),
          ),
        ),
      ),
      if (active != null)
        _Row(
          text.settingsUserAgent,
          value: userAgent ?? text.settingsUserAgentDefault,
          onPressed: () => _open(
            _Sheet(
              title: text.settingsUserAgent,
              text: text.settingsUserAgentText,
              choices: [
                text.settingsUserAgentDefault,
                text.settingsUserAgentCustom,
              ],
              current: userAgent == null ? 0 : 1,
              onChoose: (index) => unawaited(
                _chooseUserAgent(
                  active.id,
                  custom: index == 1,
                  before: userAgent,
                ),
              ),
            ),
          ),
        ),
      _Row(
        text.settingsTmdbKey,
        value: ownKey == null
            ? text.settingsTmdbKeyUnused
            : text.settingsTmdbKeyUsed,
        onPressed: () => _open(
          _Sheet(
            title: text.settingsTmdbKey,
            text: text.settingsTmdbKeyText,
            choices: [
              if (tmdbApiKey.isEmpty)
                text.settingsTmdbKeyNone
              else
                text.settingsTmdbKeyApp,
              text.settingsTmdbKeyMine,
            ],
            current: ownKey == null ? 0 : 1,
            onChoose: (index) => unawaited(_chooseApiKey(own: index == 1)),
          ),
        ),
      ),
      _Row(
        text.settingsClearCache,
        value: pictures == null
            ? null
            : text.sizeOf(pictures, empty: text.settingsCacheEmpty),
        end: SettingEnd.none,
        onPressed: () => unawaited(_clearCache()),
      ),
      _Row(
        text.settingsTechnical,
        onPressed: () => _open(
          _Sheet(title: text.settingsTechnical, info: _technical(text)),
        ),
      ),
    ];
  }

  Future<void> _chooseUserAgent(
    SourceId id, {
    required bool custom,
    required String? before,
  }) async {
    final text = _text;
    String? userAgent;
    if (custom) {
      final typed = await _type(
        text.settingsUserAgentEntry,
        SettingsEntryKind.text,
        before ?? '',
      );
      if (typed == null) return;
      userAgent = typed.isEmpty ? null : typed;
    }
    if (userAgent == before) return;
    await _kept(() => _admin.setUserAgent(id, userAgent));
  }

  Future<void> _chooseApiKey({required bool own}) async {
    final text = _text;
    String? key;
    if (own) {
      // The key kept is a secret: it is typed again, never shown.
      key = await _type(
        text.settingsTmdbKeyEntry,
        SettingsEntryKind.apiKey,
        '',
      );
      if (key == null) return;
    }
    await _kept(() => ref.read(ownApiKeyProvider.notifier).keep(key));
  }

  Future<void> _clearCache() async {
    final text = _text;
    try {
      final cache = await ref.read(pictureCacheProvider.future);
      await cache.clear();
      // The pictures decoded in memory go too.
      PaintingBinding.instance.imageCache.clear();
      ref.invalidate(storageSizesProvider);
      _say(text.settingsCacheCleared);
    } on Exception {
      // The cache could not be opened: there is nothing kept to delete.
      _say(text.settingsCacheCleared);
    }
  }

  List<InfoLine> _technical(AppLocalizations text) {
    final sizes = ref.read(storageSizesProvider).value;
    final android = defaultTargetPlatform == TargetPlatform.android;
    return [
      (label: text.settingsTechVersion, value: appVersion),
      (
        label: text.settingsTechSystem,
        value: text.settingsSystemName(defaultTargetPlatform.name),
      ),
      (
        label: text.settingsTechPlayer,
        value: text.settingsPlayerName(android ? 'exo' : 'mpv'),
      ),
      (
        label: text.settingsTechEffects,
        value: text.settingsEffects(Effects.of(context).name),
      ),
      if (sizes?.database case final database?)
        (label: text.settingsTechDatabase, value: text.sizeOf(database)),
      if (sizes?.pictures case final pictures?)
        (
          label: text.settingsTechCache,
          value: text.sizeOf(pictures, empty: text.settingsCacheEmpty),
        ),
    ];
  }

  // ---------- À propos

  List<_Line> _about(AppLocalizations text) => [
    _Shown(
      SettingsItems.about(
        AboutHeader(
          logo: ScreenOneLogo.about(text.appTitle),
          version: text.settingsVersion(appVersion),
          legal: text.settingsLegal,
        ),
      ),
    ),
    if (updatesItself) _updateRow(text),
    _Row(
      text.settingsLicense,
      value: text.settingsLicenseName,
      onPressed: () => _open(
        _Sheet(title: text.settingsLicense, text: text.settingsLicenseText),
      ),
    ),
    _Row(
      text.settingsSoftware,
      onPressed: () => unawaited(context.push<void>(licensesPath)),
    ),
    _Row(
      text.settingsPrivacy,
      value: text.settingsPrivacyValue,
      onPressed: () => _open(
        _Sheet(
          title: text.settingsPrivacy,
          text: text.settingsPrivacyText,
          link: PanelQrLink(
            link: privacyPolicyLink(text.localeName).toString(),
            address: privacyPolicyAddress,
            semanticLabel: text.settingsPrivacyQr,
          ),
        ),
      ),
    ),
    _Shown(SettingsItems.note(SettingsNote(text.settingsTmdbNotice))),
    _Shown(SettingsItems.note(SettingsNote(text.settingsRatingsNotice))),
    _Shown(SettingsItems.note(SettingsNote(text.settingsSubtitlesNotice))),
    _Shown(SettingsItems.note(SettingsNote(text.settingsSegmentsNotice))),
  ];

  /// « Rechercher une mise à jour », or « Installer la mise à jour » once a
  /// newer version is known, with how far it went.
  _Row _updateRow(AppLocalizations text) =>
      switch (ref.watch(appUpdateProvider)) {
        UpdateUnknown() || UpdateUpToDate() => _Row(
          text.updateCheck,
          end: SettingEnd.none,
          onPressed: () => unawaited(_checkUpdate()),
        ),
        UpdateChecking() => _Row(
          text.updateCheck,
          value: text.updateChecking,
          end: SettingEnd.none,
          onPressed: () {},
        ),
        UpdateReady(:final release, :final failure) => _Row(
          text.updateInstall,
          value: text.settingsVersion(release.version),
          onPressed: () => _openUpdate(release, failure),
        ),
        UpdateDownloading(:final done) => _Row(
          text.updateInstall,
          value: text.updateDownloading((done * 100).floor()),
          end: SettingEnd.none,
          onPressed: () => _say(text.updateBusy),
        ),
        UpdateInstalling() => _Row(
          text.updateInstall,
          value: text.updateInstalling,
          end: SettingEnd.none,
          onPressed: () => _say(text.updateBusy),
        ),
      };

  Future<void> _checkUpdate() async {
    final text = _text;
    final update = ref.read(appUpdateProvider.notifier);
    try {
      final found = await update.check();
      if (found == null) {
        _say(text.updateUpToDate);
      } else {
        // Said here: it is not said again at the top of the pages.
        update.announced(found);
        _say(text.updateFound(found.version));
      }
    } on UpdateFailure catch (failure) {
      _say(text.updateFailureOf(failure));
    }
  }

  /// The newer version [release]: what it is, or what failed when it was
  /// last tried, and the choice to install it. A copy that cannot update
  /// itself, or that the system refused to update, is shown the website.
  void _openUpdate(AppRelease release, UpdateFailure? failure) {
    final text = _text;
    final unofficial = failure is UpdateUnofficial;
    _open(
      _Sheet(
        title: text.updateTitle(release.version),
        text: failure == null
            ? text.updateText(text.sizeOf(release.size))
            : text.updateFailureTextOf(failure, code: downloaderCode),
        choices: [
          if (failure == null)
            text.updateDownloadAndInstall
          else if (!unofficial)
            text.updateTryAgain,
        ],
        onChoose: (_) => unawaited(_installUpdate()),
        link: unofficial || failure is UpdateRefused
            ? PanelQrLink(
                link: websiteLink(text.localeName).toString(),
                address: websiteAddress,
                semanticLabel: text.updateWebsiteQr,
              )
            : null,
      ),
    );
  }

  Future<void> _installUpdate() async {
    final text = _text;
    try {
      final outcome = await ref.read(appUpdateProvider.notifier).install();
      if (outcome == InstallOutcome.cancelled) _say(text.updateCancelled);
    } on UpdateFailure catch (failure) {
      _say(text.updateFailureOf(failure));
    }
  }
}
