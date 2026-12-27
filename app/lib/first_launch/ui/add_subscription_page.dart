import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:screen_one/account/state/account_exchange.dart';
import 'package:screen_one/device/device_text.dart';
import 'package:screen_one/first_launch/data/phone_form.dart';
import 'package:screen_one/first_launch/state/phone_pairing.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/navigation/paths.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

/// « Ajoutez votre abonnement » (`PremierLancement.dc.html`): the QR code
/// the phone scans, the address and the code for a phone without a camera,
/// and what the TV received.
///
/// Once the subscription is received, and shown for a moment, it is
/// checked: « Vérification » takes the place of this screen.
class AddSubscriptionPage extends ConsumerStatefulWidget {
  /// The screen, with the form open for the phone while it shows.
  const new({super.key});

  @override
  ConsumerState<AddSubscriptionPage> createState() =>
      _AddSubscriptionPageState();
}

class _AddSubscriptionPageState extends ConsumerState<AddSubscriptionPage> {
  /// Towards « Vérification », once the subscription is received.
  Timer? _toCheck;

  @override
  void dispose() {
    _toCheck?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    final provider = phonePairingProvider(Localizations.localeOf(context));
    ref.listen(provider, (previous, next) {
      if (_toCheck != null) return;
      if (next.value case Pairing(
        progress: PhoneProgress.received,
        :final entry?,
      )) {
        _toCheck = Timer(ScreenOneMotion.receivedPause, () {
          if (mounted) context.pushReplacement(checkPath, extra: entry);
        });
      }
    });
    final pairing = ref.watch(provider);
    final open = pairing.value;
    final again = ref.watch(lostSubscriptionProvider).value != null;
    final title = again ? text.accountAddAgainTitle : text.addTitle;
    final lead = again ? text.accountAddAgainLead : text.addLead;
    // Without a phone, or without a home network.
    final remote = GlassButton(
      label: text.typeIt,
      autofocus: true,
      onPressed: () => context.pushReplacement(remoteEntryPath),
    );
    return FirstLaunchFrame(
      logo: ScreenOneLogo.small(text.appTitle),
      child: open != null
          ? _open(text, open, remote, title: title, lead: lead)
          : PairingLayout(
              title: title,
              // No home network, or it could not be read (it is read again a
              // few times, a little later each time): the phone cannot reach
              // the TV.
              lead: pairing.isLoading && !pairing.hasError
                  ? lead
                  : text.noNetworkHere,
              actions: remote,
            ),
    );
  }

  Widget _open(
    AppLocalizations text,
    Pairing pairing,
    Widget remote, {
    required String title,
    required String lead,
  }) => PairingLayout(
    actions: remote,
    title: title,
    lead: lead,
    qrCode: QrPlate(pairing.link.toString(), semanticLabel: text.addQrCode),
    phone: PhoneDetails(
      status: PhoneStatus(
        switch (pairing.progress) {
          PhoneProgress.waiting => text.addWaiting,
          PhoneProgress.connected => text.addConnected,
          PhoneProgress.received => text.addReceived,
        },
        connected: pairing.progress != PhoneProgress.waiting,
        done: pairing.progress == PhoneProgress.received,
      ),
      openHint: text.addOpen,
      address: pairing.address.authority,
      codeHint: text.addTypeCode,
      code: pairing.code,
    ),
    received: ReceivedColumn(
      title: text.receivedHere,
      lines: switch (pairing.entry) {
        EnteredLink(:final playlist, :final guide) => [
          ReceivedLine(text.phonePlaylist, value: playlist),
          ReceivedLine(text.phoneGuide, value: guide),
        ],
        EnteredCredentials(:final server, :final username, :final password) => [
          ReceivedLine(text.phoneServer, value: server),
          ReceivedLine(text.phoneUsername, value: username),
          ReceivedLine(text.phonePassword, value: password, secret: true),
        ],
        null => [
          ReceivedLine(text.phoneServer),
          ReceivedLine(text.phoneUsername),
          ReceivedLine(text.phonePassword),
        ],
      },
      note: text.addPrivacy,
    ),
  );
}
