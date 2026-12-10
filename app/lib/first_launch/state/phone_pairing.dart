import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:screen_one/first_launch/data/phone_form.dart';
import 'package:screen_one/l10n/app_localizations.dart';

part 'phone_pairing.g.dart';

/// Opens the form the phone fills in, in the language of [text]; null when
/// the TV has no address on the home network.
typedef PhoneFormOpener = Future<PhoneForm?> Function(AppLocalizations text);

/// How the form is opened: at the address of the TV on the home network.
/// Tests open it on the loopback instead.
@riverpod
PhoneFormOpener phoneFormOpener(Ref ref) =>
    (text) => PhoneForm.open(text: text);

/// Where the phone is, on its way to sending a subscription.
enum PhoneProgress {
  /// No phone has opened the form yet.
  waiting,

  /// A phone opened the form, with the code of the TV.
  connected,

  /// The phone sent a subscription.
  received,
}

/// The form open for the phone, and what came from it.
@immutable
final class Pairing {
  /// The form at [address], reached by [link] with [code].
  const new({
    required this.address,
    required this.link,
    required this.code,
    this.progress = PhoneProgress.waiting,
    this.entry,
  });

  /// The address a phone without a camera opens.
  final Uri address;

  /// What the QR code holds: the form, with the code of the TV.
  final Uri link;

  /// The code of the TV.
  final String code;

  /// Where the phone is.
  final PhoneProgress progress;

  /// What the phone sent, once [progress] is [PhoneProgress.received].
  final SubscriptionEntry? entry;

  /// The same, with what changed.
  Pairing copyWith({
    Uri? link,
    String? code,
    PhoneProgress? progress,
    SubscriptionEntry? entry,
  }) => Pairing(
    address: address,
    link: link ?? this.link,
    code: code ?? this.code,
    progress: progress ?? this.progress,
    entry: entry ?? this.entry,
  );
}

/// The form the phone fills in, open while a screen watches it, in the
/// language of [locale]. Null when the TV has no address on the home
/// network: the subscription is then typed with the remote.
@riverpod
class PhonePairing extends _$PhonePairing {
  @override
  Future<Pairing?> build(Locale locale) async {
    final open = ref.watch(phoneFormOpenerProvider);
    final form = await open(lookupAppLocalizations(locale));
    if (form == null) return null;
    if (!ref.mounted) {
      // The screen left while the form was opening.
      await form.close();
      return null;
    }
    final events = form.events.listen((event) => _tell(form, event));
    ref.onDispose(() {
      unawaited(events.cancel());
      unawaited(form.close());
    });
    return Pairing(address: form.address, link: form.link, code: form.code);
  }

  void _tell(PhoneForm form, PhoneFormEvent event) {
    final now = state.value;
    if (now == null) return;
    state = AsyncData(switch (event) {
      // A phone that opens the form again does not undo what it sent.
      PhoneConnected() when now.progress == PhoneProgress.waiting =>
        now.copyWith(progress: PhoneProgress.connected),
      PhoneConnected() => now,
      PhoneEntryReceived(:final entry) => now.copyWith(
        progress: PhoneProgress.received,
        entry: entry,
      ),
      PhoneCodeChanged(:final code) => now.copyWith(
        code: code,
        link: form.link,
      ),
    });
  }
}
