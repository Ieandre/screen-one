import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:screen_one/account/data/account_project.dart';
import 'package:screen_one/account/state/account_access.dart';
import 'package:screen_one/account/state/account_phone.dart';
import 'package:screen_one/account/ui/account_arrival.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/navigation/paths.dart';
import 'package:screen_one/profiles/ui/profile_looks.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

/// The account on a TV: the QR code the phone scans to sign it in, laid out
/// as « Ajoutez votre abonnement ». Nothing is typed with the remote.
class AccountPairingPage extends ConsumerStatefulWidget {
  /// The screen, opened from [from], to [create] an account or to sign in.
  const new({required this.from, this.create = false, super.key});

  /// Where it was opened from.
  final AccountFrom from;

  /// Whether the phone starts on « Créer un compte ».
  final bool create;

  @override
  ConsumerState<AccountPairingPage> createState() => _AccountPairingPageState();
}

class _AccountPairingPageState extends ConsumerState<AccountPairingPage>
    with AccountArrival {
  /// The session the phone left.
  AccountSession? _session;

  /// What the account holds did not come.
  var _failed = false;

  /// « Afficher un nouveau code », or « Réessayer ».
  final _again = FocusNode(debugLabel: 'Again');

  @override
  void dispose() {
    _again.dispose();
    super.dispose();
  }

  @override
  AccountFrom get from => widget.from;

  bool get _offers => switch (from) {
    AccountFrom.setup || AccountFrom.closed => true,
    AccountFrom.welcome || AccountFrom.settings => false,
  };

  Future<void> _enter(AccountSession session) async {
    setState(() {
      _session = session;
      _failed = false;
    });
    final arrived = await arrive(
      () => ref.read(accountAccessProvider.notifier).enter(session),
    );
    if (arrived || !mounted) return;
    setState(() => _failed = true);
    selectOnceBuilt(_again);
  }

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    ref.listen(accountPhoneProvider, (_, next) {
      if (_session != null) return;
      if (next.value case final wait?) {
        if (wait.session case final session?) unawaited(_enter(session));
        if (wait.expired) selectOnceBuilt(_again);
      }
    });
    final wait = ref.watch(accountPhoneProvider).value;
    final arrived = _session != null;
    final expired = wait?.expired ?? false;
    return FirstLaunchFrame(
      logo: ScreenOneLogo.small(text.appTitle),
      child: PairingLayout(
        title: switch (from) {
          AccountFrom.setup => text.accountOfferTitle,
          AccountFrom.closed => text.accountAgainTitle,
          _ when widget.create => text.accountCreateTitle,
          _ => text.accountSignInTitle,
        },
        lead: switch (from) {
          AccountFrom.closed => text.accountAgainLead,
          AccountFrom.setup => text.accountOfferLead,
          _ when widget.create => text.accountOfferLead,
          _ => text.accountSignInLead,
        },
        qrCode: wait == null || expired
            ? null
            : QrPlate(
                accountPairingLink(
                  wait.pairing,
                  language: text.localeName,
                  create: widget.create || from == AccountFrom.setup,
                ).toString(),
                semanticLabel: text.accountQrCode,
              ),
        phone: wait == null
            ? null
            : PhoneDetails.same(
                status: PhoneStatus(
                  switch (wait) {
                    _ when _failed => text.accountConnected,
                    _ when arrived => text.accountArriving,
                    PhoneWait(expired: true) => text.accountExpired,
                    PhoneWait(offline: true) => text.accountOffline,
                    _ => text.accountWaiting,
                  },
                  connected: arrived,
                  done: expired || _failed,
                ),
                codeHint: text.accountCodeHint,
                code: expired ? null : wait.pairing.code,
              ),
        received: PrivacyNote(text.accountPrivacy),
        actions: ButtonRow(
          children: [
            if (expired)
              PrimaryButton(
                label: text.accountNewCode,
                icon: null,
                focusNode: _again,
                onPressed: ref.read(accountPhoneProvider.notifier).again,
              )
            else if (_failed)
              PrimaryButton(
                label: text.checkRetry,
                icon: null,
                focusNode: _again,
                onPressed: () => unawaited(_enter(_session!)),
              ),
            GlassButton(
              label: _offers ? text.accountLater : text.accountBack,
              autofocus: true,
              onPressed: _offers ? () => unawaited(later()) : context.pop,
            ),
          ],
        ),
        notification: notification,
      ),
    );
  }
}
