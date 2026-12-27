import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:screen_one/account/state/account_exchange.dart';
import 'package:screen_one/account/state/device_account.dart';
import 'package:screen_one/account/ui/account_text.dart';
import 'package:screen_one/first_launch/state/setup.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/navigation/opening_page.dart';
import 'package:screen_one/navigation/paths.dart';
import 'package:screen_one/settings/state/app_settings.dart';
import 'package:screen_one/subscriptions/state/active_subscription.dart';
import 'package:screen_one/subscriptions/state/catalog_import.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

/// Signing in, for the screens that do: what is said, then where the app
/// goes once what the account holds is on the device.
mixin AccountArrival<W extends ConsumerStatefulWidget> on ConsumerState<W> {
  /// Where the screen was opened from.
  AccountFrom get from;

  /// The account is asked, or on its way.
  bool busy = false;

  String? _message;
  var _messageShown = false;
  Timer? _hideMessage;

  /// What was said last, if anything.
  Widget? get notification => switch (_message) {
    null => null,
    final message => NotificationToast(message, visible: _messageShown),
  };

  @override
  void dispose() {
    _hideMessage?.cancel();
    super.dispose();
  }

  /// Shows [message] for a moment.
  void say(String message) {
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

  /// Does [action], and says why it failed, with [wrong] for a password that
  /// is not the one; whether it did not.
  Future<bool> ask(Future<void> Function() action, {String? wrong}) async {
    final text = AppLocalizations.of(context);
    if (busy) {
      say(text.accountWait);
      return false;
    }
    setState(() => busy = true);
    try {
      await action();
      return true;
    } on AccountWrongCredentials catch (failure) {
      say(wrong ?? text.accountFailureOf(failure));
    } on AccountFailure catch (failure) {
      say(text.accountFailureOf(failure));
    } on VaultFailure {
      say(text.accountNotKept);
    } finally {
      if (mounted) setState(() => busy = false);
    }
    return false;
  }

  /// Signs in with [signIn], then goes on. Asked again after an exchange
  /// that failed, it only exchanges again. Whether it went on.
  Future<bool> arrive(Future<void> Function() signIn) async {
    final done = await ask(() async {
      if (await ref.read(deviceAccountProvider.future) == null) {
        await signIn();
      } else {
        await ref.read(accountExchangeProvider.notifier).exchange();
      }
    });
    if (done && mounted) await _goOn();
    return done;
  }

  /// « Plus tard »: the app goes on without an account, and does not offer
  /// one again.
  Future<void> later() async {
    await _offered();
    if (!mounted) return;
    switch (from) {
      case AccountFrom.setup:
        context.go(goodShowPath);
      case AccountFrom.closed:
        await _openApp();
      case AccountFrom.welcome || AccountFrom.settings:
        context.pop();
    }
  }

  Future<void> _openApp() async {
    final path = await ref.read(openedPathProvider.future);
    if (mounted) context.go(path);
  }

  Future<void> _offered() => ref
      .read(appSettingsProvider.notifier)
      .change((settings) => settings.copyWith(accountOffered: true));

  Future<void> _goOn() async {
    await _offered();
    if (!mounted) return;
    switch (from) {
      case AccountFrom.setup:
        context.go(goodShowPath);
      case AccountFrom.closed:
        await _openApp();
      case AccountFrom.settings:
        context.pop(AppLocalizations.of(context).accountConnected);
      case AccountFrom.welcome:
        final active = await ref.read(activeSubscriptionProvider.future);
        if (!mounted) return;
        if (active == null) {
          context.pushReplacement(newSubscriptionPath);
          return;
        }
        await ref.read(setupProvider.notifier).begin(active.id, another: false);
        if (!mounted) return;
        unawaited(ref.read(catalogImportProvider.notifier).start(active));
        context.go(importPath);
    }
  }
}
