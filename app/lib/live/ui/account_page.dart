import 'dart:async';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/live/state/account_check.dart';
import 'package:screen_one/live/ui/trouble_text.dart';
import 'package:screen_one/navigation/go_back.dart';
import 'package:screen_one/navigation/menu_page.dart';
import 'package:screen_one/navigation/opening_page.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

/// The keys that press a button.
final Set<LogicalKeyboardKey> _okKeys = {
  LogicalKeyboardKey.enter,
  LogicalKeyboardKey.numpadEnter,
  LogicalKeyboardKey.select,
  LogicalKeyboardKey.gameButtonA,
};

typedef _Action = ({String label, VoidCallback onPressed});

/// The subscription stopped, found at the opening (`ErreurExpire.dc.html`):
/// what happened, and « Vérifier à nouveau », « Changer d'abonnement »,
/// « Détails ».
///
/// The app checks again each hour, and goes on to the page it opens on
/// once the subscription can be used. Back goes there at once: the
/// catalogs can be browsed, a channel cannot be watched.
///
/// ← and → move from button to button, OK presses; a click selects a
/// button, a second one presses it.
class AccountPage extends ConsumerStatefulWidget {
  /// The screen of the subscription stopped.
  const new({super.key});

  @override
  ConsumerState<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends ConsumerState<AccountPage> {
  var _button = 0;
  var _details = false;
  var _message = '';
  var _messageShown = false;
  Timer? _hideMessage;

  @override
  void initState() {
    super.initState();
    // Renewed: on to the app.
    ref.listenManual(accountCheckProvider.select((it) => it.trouble), (
      _,
      trouble,
    ) {
      if (trouble == null) _leave();
    });
  }

  @override
  void dispose() {
    _hideMessage?.cancel();
    super.dispose();
  }

  void _leave() {
    if (mounted) context.go(ref.read(openingPageProvider).path);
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

  Future<void> _checkAgain() async {
    final trouble = await ref.read(accountCheckProvider.notifier).check();
    if (trouble != null && mounted) {
      _say(
        AppLocalizations.of(context).troubleStillAccount(trouble.problem.name),
      );
    }
  }

  List<_Action> _actions(AppLocalizations text) => [
    (label: text.troubleCheckAgain, onPressed: () => unawaited(_checkAgain())),
    (
      label: text.troubleChangeSubscription,
      onPressed: () => context.go(MenuPage.settings.path),
    ),
    (label: text.troubleDetails, onPressed: _openDetails),
  ];

  void _openDetails() => setState(() => _details = true);

  void _closeDetails() => setState(() => _details = false);

  void _back() => _details ? _closeDetails() : _leave();

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    if (_details) {
      if (key == LogicalKeyboardKey.arrowLeft ||
          key == LogicalKeyboardKey.arrowRight ||
          _okKeys.contains(key)) {
        if (event is KeyDownEvent) _closeDetails();
        return KeyEventResult.handled;
      }
      return KeyEventResult.ignored;
    }
    final actions = _actions(AppLocalizations.of(context));
    final selected = min(_button, actions.length - 1);
    if (key == LogicalKeyboardKey.arrowLeft) {
      setState(() => _button = max(0, selected - 1));
    } else if (key == LogicalKeyboardKey.arrowRight) {
      setState(() => _button = min(actions.length - 1, selected + 1));
    } else if (_okKeys.contains(key)) {
      if (event is KeyDownEvent) actions[selected].onPressed();
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  /// A tap on the button [index]: it is selected, and pressed when it
  /// already was.
  void _tap(int index, _Action action) {
    if (index == _button) {
      action.onPressed();
    } else {
      setState(() => _button = index);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    final trouble = ref.watch(accountCheckProvider.select((it) => it.trouble));
    // Renewed: the page goes away.
    if (trouble == null) return const SizedBox.shrink();
    final says = text.accountTextOf(trouble);
    final actions = _actions(text);
    final selected = min(_button, actions.length - 1);
    final note = says.note;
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
              autofocus: true,
              onKeyEvent: _onKey,
              child: TroublePage(
                trouble: TroubleScreen(
                  key: ObjectKey(trouble),
                  watched: TroubleWatched(title: text.accountWatched),
                  title: says.title,
                  text: says.text,
                  buttons: [
                    for (final (index, action) in actions.indexed)
                      if (index == actions.length - 1)
                        GlassButton.discreet(
                          label: action.label,
                          selected: index == selected,
                          onPressed: () => _tap(index, action),
                        )
                      else
                        GlassButton(
                          label: action.label,
                          selected: index == selected,
                          onPressed: () => _tap(index, action),
                        ),
                  ],
                  footer: note == null ? null : TroubleNote(note),
                ),
                details: SlidingPanel(
                  onDismiss: _closeDetails,
                  child: _details
                      ? TroubleDetails(
                          title: text.troubleDetails,
                          text: text.troubleDetailsText,
                          lines: says.details,
                          hint: text.troubleDetailsHint,
                        )
                      : null,
                ),
                notification: NotificationToast(
                  _message,
                  visible: _messageShown,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
