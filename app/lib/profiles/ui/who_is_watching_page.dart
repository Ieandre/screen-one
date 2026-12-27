import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/home/state/home_rows.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/navigation/go_back.dart';
import 'package:screen_one/navigation/opening_page.dart';
import 'package:screen_one/navigation/paths.dart';
import 'package:screen_one/pictures/data/network_picture.dart';
import 'package:screen_one/profiles/state/profile_list.dart';
import 'package:screen_one/profiles/ui/parental_code_panel.dart';
import 'package:screen_one/profiles/ui/profile_looks.dart';
import 'package:screen_one/settings/state/opening_channel.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

/// « Qui regarde ? » (`PremierLancement.dc.html`): the app opens on it from
/// two profiles up, and the avatar of the menu opens it. Pressing a
/// profile opens the page the app opens on, as that profile, or at the
/// opening the last channel it watched, when the settings say so; leaving a
/// child's profile takes the parental code.
///
/// Behind the profiles, the first title of « À la une ce soir », blurred
/// once.
class WhoIsWatchingPage extends ConsumerStatefulWidget {
  /// The screen where the profile watching is chosen.
  const new({super.key});

  @override
  ConsumerState<WhoIsWatchingPage> createState() => _WhoIsWatchingPageState();
}

class _WhoIsWatchingPageState extends ConsumerState<WhoIsWatchingPage> {
  final List<FocusNode> _avatars = [];
  final _manage = FocusNode(debugLabel: 'Manage');

  /// The profile chosen, while the code is typed to leave a child's.
  ProfileId? _leaving;
  var _focused = false;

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
    for (final node in [..._avatars, _manage]) {
      node.dispose();
    }
    super.dispose();
  }

  /// From a child's profile, any other profile takes the code.
  Future<bool> _needsCode(ProfileId? to) async {
    final watching = await ref.read(currentProfileProvider.future);
    if (watching == null || !watching.kid.isKid || watching.id == to) {
      return false;
    }
    return await ref.read(parentalCodeProvider.future);
  }

  Future<void> _choose(ProfileId id) async {
    if (await _needsCode(id)) {
      if (mounted) setState(() => _leaving = id);
      return;
    }
    await _watchAs(id);
  }

  Future<void> _watchAs(ProfileId id) async {
    await ref.read(profileListProvider.notifier).choose(id);
    if (!mounted) return;
    // At the opening, nothing is under it: the app opens on the last channel
    // the profile watched, when the settings say so.
    final channel = context.canPop() ? null : await _openingChannel();
    if (mounted) context.go(channel ?? ref.read(openingPageProvider).path);
  }

  /// The last channel watched by the profile chosen, to open on, if any:
  /// see [openingChannel].
  Future<String?> _openingChannel() async {
    // Kept alive until it comes: nothing else listens to it.
    final reading = ref.listenManual(openingChannelProvider, (_, _) {});
    try {
      return await ref.read(openingChannelProvider.future);
    } finally {
      reading.close();
    }
  }

  void _codeDone() {
    final leaving = _leaving;
    setState(() => _leaving = null);
    if (leaving != null) unawaited(_watchAs(leaving));
  }

  void _closeCode() {
    final leaving = _leaving;
    setState(() => _leaving = null);
    // Back on the profile it was to open.
    final profiles = ref.read(profileListProvider).value ?? const [];
    final index = profiles.indexWhere((it) => it.id == leaving);
    if (index < 0) return;
    selectOnceBuilt(_avatar(index));
  }

  void _back() {
    if (_leaving != null) {
      _closeCode();
      return;
    }
    final router = GoRouter.of(context);
    if (router.canPop()) {
      router.pop();
    } else {
      // The first screen of the app: Back leaves it.
      leaveApp();
    }
  }

  /// The selection on the profile watching.
  void _focusWatching() {
    final profiles = ref.read(profileListProvider).value ?? const [];
    final watching = watchingOf(profiles);
    final index = profiles.indexWhere((it) => it.id == watching?.id);
    _avatar(index < 0 ? 0 : index).requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    final profiles = ref.watch(profileListProvider).value;
    if (profiles == null) return const SizedBox.expand();
    if (!_focused) {
      _focused = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _focusWatching();
      });
    }
    final backdrop = ref
        .watch(homeRowProvider(HomeRow.tonight))
        .value
        ?.firstOrNull
        ?.backdrop;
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
            onBack: _leaving != null || GoRouter.of(context).canPop()
                ? _back
                : null,
            child: Stack(
              children: [
                Positioned.fill(
                  child: ExcludeFocus(
                    excluding: _leaving != null,
                    child: WhoIsWatchingLayout(
                      title: text.profileWhoIsWatching,
                      background: BlurredPicture(
                        image: backdrop == null
                            ? null
                            : NetworkPicture(
                                backdrop,
                                cache: ref.watch(pictureCacheProvider.future),
                              ),
                      ),
                      avatars: [
                        for (final (index, profile) in profiles.indexed)
                          Avatar(
                            name: profile.name,
                            color: avatarColorOf(profile),
                            detail: kidDetailOf(text, profile.kid),
                            diameter: WhoIsWatchingLayout.avatarDiameter,
                            focusNode: _avatar(index),
                            onPressed: () => unawaited(_choose(profile.id)),
                          ),
                      ],
                      manage: GlassButton(
                        label: text.profileManage,
                        focusNode: _manage,
                        // That screen asks for the code itself.
                        onPressed: () =>
                            unawaited(context.push(manageProfilesPath)),
                      ),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: ParentalCodePanel(
                    task: _leaving == null ? null : CodeTask.check,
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
}
