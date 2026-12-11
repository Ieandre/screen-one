import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/navigation/go_back.dart';
import 'package:screen_one/navigation/menu_page.dart';
import 'package:screen_one/navigation/opening_page.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

/// The main screens: a page of the menu, with the menu at the top.
///
/// With the remote:
/// - up, from the top of the page, selects the current page in the menu,
///   which shows;
/// - in the menu, left and right move, down goes back to the page, and OK
///   opens the page selected;
/// - Back goes from the page to the menu, then from the menu to the page the
///   app opens on, then from there out of the app.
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

  var _inMenu = false;

  /// A page opened from the menu takes the selection once it is shown.
  var _toPageOnceShown = false;

  /// What went down in a page, and the page of the menu it is in: the hint
  /// « ⌃ Menu » hides meanwhile, as it would lie over it.
  (int, BuildContext)? _away;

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
    if (_toPageOnceShown && _current != oldWidget.shell.currentIndex) {
      _toPageOnceShown = false;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _toPage();
      });
    }
  }

  @override
  void dispose() {
    _menu.dispose();
    _page.dispose();
    for (final item in _items) {
      item.dispose();
    }
    super.dispose();
  }

  void _toMenu() => _items[_current].requestFocus();

  void _toPage() => _page.requestFocus();

  void _open(int index) {
    if (index == _current) {
      _toPage();
      return;
    }
    _toPageOnceShown = true;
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
      unawaited(SystemNavigator.pop());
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

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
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
            menuShown: _inMenu,
            hintShown: !_inMenu && _atTop,
            hint: UpHint(text.menuHint),
            menu: Actions(
              actions: {DirectionalFocusIntent: _MenuMoves(onDown: _toPage)},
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
                  child: widget.shell,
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
/// ends; down goes back to the page; up does nothing.
class _MenuMoves extends Action<DirectionalFocusIntent> {
  new({required this.onDown});

  final VoidCallback onDown;

  @override
  void invoke(DirectionalFocusIntent intent) {
    switch (intent.direction) {
      case TraversalDirection.left:
      case TraversalDirection.right:
        primaryFocus?.focusInDirection(intent.direction);
      case TraversalDirection.down:
        onDown();
      case TraversalDirection.up:
        break;
    }
  }
}
