import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:screen_one/first_launch/data/phone_form.dart';
import 'package:screen_one/first_launch/state/phone_pairing.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

/// « Ajoutez votre abonnement » (`PremierLancement.dc.html`): the QR code
/// the phone scans, the address and the code for a phone without a camera,
/// and what the TV received.
class AddSubscriptionPage extends ConsumerWidget {
  /// The screen, with the form open for the phone while it shows.
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = AppLocalizations.of(context);
    final pairing = ref.watch(
      phonePairingProvider(Localizations.localeOf(context)),
    );
    final open = pairing.value;
    return FirstLaunchFrame(
      logo: ScreenOneLogo.small(text.appTitle),
      child: Focus(
        autofocus: true,
        child: open != null
            ? _open(text, open)
            : PairingLayout(
                title: text.addTitle,
                // No home network, or it could not be read (it is read again
                // a few times, a little later each time): the phone cannot
                // reach the TV.
                lead: pairing.isLoading && !pairing.hasError
                    ? text.addLead
                    : text.addNoNetwork,
              ),
      ),
    );
  }

  Widget _open(AppLocalizations text, Pairing pairing) => PairingLayout(
    title: text.addTitle,
    lead: text.addLead,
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
      title: text.addReceivedTitle,
      lines: switch (pairing.entry) {
        PhoneLink(:final playlist, :final guide) => [
          ReceivedLine(text.phonePlaylist, value: playlist),
          ReceivedLine(text.phoneGuide, value: guide),
        ],
        PhoneCredentials(:final server, :final username, :final password) => [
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
