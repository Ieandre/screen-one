import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/navigation/go_back.dart';
import 'package:screen_one/navigation/menu_page.dart';
import 'package:screen_one/navigation/opening_page.dart';
import 'package:screen_one/navigation/paths.dart';
import 'package:screen_one/profiles/state/profile_list.dart';
import 'package:screen_one/profiles/ui/profile_looks.dart';
import 'package:screen_one/search/state/search_session.dart';
import 'package:screen_one/update/state/app_update.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

/// The main screens: a page of the menu, with the menu at the top.
///
/// With the remote:
/// - up, from the top of the page, selects the current page in the menu,
///   which shows;
/// - in the menu, left and right move, down goes back to the page, and OK
///   opens the page selected; right from its last page selects the avatar
///   of the profile watching, which opens « Qui regarde ? »;
/// - Back goes from the page to the menu, then from the menu to the page the
///   app opens on, then from there out of the app.
///
/// At the bottom, it says once that a newer version of the app is known.
class MenuShell extends ConsumerStatefulWidget {
  /// The main screens, showing the page of [shell].
  const new({required this.shell, super.key});

  /// The pages, and the one shown.
  final StatefulNavigationShell shell;

  @override
  ConsumerState<MenuShell> createState() => _MenuShellState();
}

class _MenuShellState extends ConsumerState<MenuShell> {
  final _menu = FocusScopeNode(debugLabel: 'Menu');
  final _page = FocusScopeNode(debugLabel: 'Page');
  final List<FocusNode> _items = [
    for (final page in MenuPage.values) FocusNode(debugLabel: page.name),
  ];

  /// The avatar of the profile watching, at the top right, after the menu.
  final _avatar = FocusNode(debugLabel: 'Avatar');

  var _inMenu = false;
  var _onAvatar = false;

  /// The menu shows while it, or the avatar, is selected.
  bool get _menuShown => _inMenu || _onAvatar;

  /// A page opened from the menu takes the selection once it is shown.
  var _toPageOnceShown = false;

  /// What went down in a page, and the page of the menu it is in: the hint
  /// « ⌃ Menu » hides meanwhile, as it would lie over it.
  (int, BuildContext)? _away;

  /// What is said at the bottom of the pages.
  String _message = '';
  var _messageShown = false;
  Timer? _hideMessage;

  bool get _atTop => switch (_away) {
    (final page, final away) => page != _current || !away.mounted,
    null => true,
  };

  bool _onPageTop(PageTopNotification notification) {
    final away = _away;
    if (!notification.atTop) {
      setState(() => _away = (_current, notification.page));
    } else if (away != null && away.$2 == notification.page) {
      setState(() => _away = null);
    }
    return true;
  }

  int get _current => widget.shell.currentIndex;

  @override
  void didUpdateWidget(MenuShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_current == oldWidget.shell.currentIndex) return;
    if (_toPageOnceShown) {
      _toPageOnceShown = false;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _toPage();
      });
    } else {
      // From a page to another without the menu, as from the TV guide to the
      // search: the page left loses the remote once the focus settles, and
      // one shown before does not take it by itself.
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => scheduleMicrotask(() {
          if (mounted && _page.hasPrimaryFocus) _page.nextFocus();
        }),
      );
    }
  }

  @override
  void dispose() {
    _hideMessage?.cancel();
    _menu.dispose();
    _page.dispose();
    _avatar.dispose();
    for (final item in _items) {
      item.dispose();
    }
    super.dispose();
  }

  void _toMenu() => _items[_current].requestFocus();

  /// Says, once, that a newer version of the app is known: not over a
  /// screen above the pages, nor over the settings, whose « À propos »
  /// says it.
  void _announceUpdate() {
    if (!mounted ||
        _current == MenuPage.settings.index ||
        !(ModalRoute.isCurrentOf(context) ?? true)) {
      return;
    }
    final update = ref.read(appUpdateProvider.notifier);
    final release = update.toAnnounce();
    if (release == null) return;
    update.announced(release);
    setState(() {
      _message = AppLocalizations.of(context).updateAnnounced(release.version);
      _messageShown = true;
    });
    _hideMessage?.cancel();
    _hideMessage = Timer(ScreenOneMotion.notification, () {
      if (mounted) setState(() => _messageShown = false);
    });
  }

  void _toPage() => _page.requestFocus();

  void _open(int index) {
    if (index == _current) {
      _toPage();
      return;
    }
    _toPageOnceShown = true;
    if (index == MenuPage.search.index) {
      ref.read(searchOpeningProvider.notifier).fromMenu();
    }
    widget.shell.goBranch(index);
  }

  void _back() {
    if (!_menu.hasFocus) {
      _toMenu();
    } else if (ref.read(openingPageProvider).index case final opening
        when _current != opening) {
      _items[opening].requestFocus();
      widget.shell.goBranch(opening);
    } else {
      leaveApp();
    }
  }

  /// The remote's Back key, through the system.
  Future<bool> _systemBack() async {
    // A screen above the main screens goes back on its own.
    if (!(ModalRoute.isCurrentOf(context) ?? true)) return false;
    final focused = primaryFocus?.context;
    if (focused != null && (_menu.hasFocus || _page.hasFocus)) {
      // As Escape does: the closest to the selection answers first.
      Actions.invoke(focused, const GoBackIntent());
    } else {
      _back();
    }
    return true;
  }

  /// The avatar of the profile watching, once there is one.
  Widget? _corner(AppLocalizations text) {
    final profile = ref.watch(currentProfileProvider).value;
    if (profile == null) return null;
    return Actions(
      actions: {
        DirectionalFocusIntent: _AvatarMoves(
          onLeft: _items.last.requestFocus,
          onDown: _toPage,
        ),
      },
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onFocusChange: (onAvatar) => setState(() => _onAvatar = onAvatar),
        child: MenuAvatar(
          name: profile.name,
          color: avatarColorOf(profile),
          label: text.profileSwitch,
          focusNode: _avatar,
          onPressed: () => unawaited(context.push(whoIsWatchingPath)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    // Built again when a newer version is known, when the page changes and
    // when a screen above the pages goes: it may be said then.
    ref.watch(
      appUpdateProvider.select(
        (update) => update is UpdateReady && update.failure == null
            ? update.release.version
            : null,
      ),
    );
    if ((ModalRoute.isCurrentOf(context) ?? true) &&
        ref.read(appUpdateProvider.notifier).toAnnounce() != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _announceUpdate());
    }
    // A mouse has no key that opens the menu: it stays, at the top of a page.
    final menuShown = _menuShown || (_atTop && PointerWatch.inUse(context));
    return BackButtonListener(
      onBackButtonPressed: _systemBack,
      child: Shortcuts(
        shortcuts: goBackKeys,
        child: Actions(
          actions: {
            GoBackIntent: CallbackAction<GoBackIntent>(
              onInvoke: (_) => _back(),
            ),
          },
          child: MenuLayout(
            menuShown: menuShown,
            hintShown: !menuShown && _atTop,
            onTopEdge: _toMenu,
            hint: UpHint(text.menuHint),
            corner: _corner(text),
            notification: NotificationToast(_message, visible: _messageShown),
            menu: Actions(
              actions: {
                DirectionalFocusIntent: _MenuMoves(
                  onDown: _toPage,
                  onRightEnd: _avatar.requestFocus,
                ),
              },
              child: FocusScope(
                node: _menu,
                onFocusChange: (inMenu) => setState(() => _inMenu = inMenu),
                child: TopMenu(
                  items: [for (final page in MenuPage.values) page.item(text)],
                  current: _current,
                  focusNodes: _items,
                  onPressed: _open,
                ),
              ),
            ),
            page: NotificationListener<PageTopNotification>(
              onNotification: _onPageTop,
              child: Actions(
                actions: {DirectionalFocusIntent: _PageMoves(onTop: _toMenu)},
                child: FocusScope(
                  node: _page,
                  autofocus: true,
                  child: Pointed(
                    onPoint: _menuShown ? _toPage : null,
                    child: widget.shell,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The pages of the menu, one shown at a time. The others keep their place,
/// out of reach of the remote and of screen readers, and their animations
/// stop.
class MenuPages extends StatelessWidget {
  /// The [pages], showing the one at [current].
  const new({required this.current, required this.pages, super.key});

  /// The index of the page shown.
  final int current;

  /// The pages, in the order of the menu.
  final List<Widget> pages;

  @override
  Widget build(BuildContext context) => IndexedStack(
    index: current,
    children: [
      for (final (index, page) in pages.indexed)
        ExcludeFocus(
          excluding: index != current,
          child: Offstage(
            offstage: index != current,
            child: TickerMode(enabled: index == current, child: page),
          ),
        ),
    ],
  );
}

/// The arrows in a page: they move within it, and up from its top goes to
/// the menu.
class _PageMoves extends Action<DirectionalFocusIntent> {
  new({required this.onTop});

  final VoidCallback onTop;

  @override
  void invoke(DirectionalFocusIntent intent) {
    final focus = primaryFocus;
    if (focus == null) return;
    if (intent.ignoreTextFields && focus.context?.widget is EditableText) {
      return;
    }
    final moved = focus.focusInDirection(intent.direction);
    if (!moved && intent.direction == TraversalDirection.up) onTop();
  }
}

/// The arrows in the menu: left and right move along it, stopping at its
/// start, and going on to the avatar at its end; down goes back to the
/// page; up does nothing.
class _MenuMoves extends Action<DirectionalFocusIntent> {
  new({required this.onDown, required this.onRightEnd});

  final VoidCallback onDown;
  final VoidCallback onRightEnd;

  @override
  void invoke(DirectionalFocusIntent intent) {
    switch (intent.direction) {
      case TraversalDirection.left:
        primaryFocus?.focusInDirection(intent.direction);
      case TraversalDirection.right:
        if (!(primaryFocus?.focusInDirection(intent.direction) ?? false)) {
          onRightEnd();
        }
      case TraversalDirection.down:
        onDown();
      case TraversalDirection.up:
        break;
    }
  }
}

/// The arrows on the avatar: left goes back to the menu, down to the page.
class _AvatarMoves extends Action<DirectionalFocusIntent> {
  new({required this.onLeft, required this.onDown});

  final VoidCallback onLeft;
  final VoidCallback onDown;

  @override
  void invoke(DirectionalFocusIntent intent) {
    switch (intent.direction) {
      case TraversalDirection.left:
        onLeft();
      case TraversalDirection.down:
        onDown();
      case TraversalDirection.right:
      case TraversalDirection.up:
        break;
    }
  }
}
