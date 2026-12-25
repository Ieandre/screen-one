import 'package:screen_one/device/computer.dart';
import 'package:screen_one/l10n/app_localizations.dart';

/// The texts that name the device or how it is used: a TV with its remote,
/// or a computer.
extension DeviceText on AppLocalizations {
  /// « Saisir à la télécommande », « Saisir au clavier ».
  String get typeIt => onComputer ? addKeyboard : addRemote;

  /// The title of the entry of a subscription.
  String get typedTitle => onComputer ? entryTitleComputer : entryTitle;

  /// From the entry to the QR code.
  String get toPhone => onComputer ? entryWithPhone : entryBackToQr;

  /// The title of what the phone sent.
  String get receivedHere =>
      onComputer ? addReceivedTitleComputer : addReceivedTitle;

  /// Without a home network, a phone sends nothing.
  String get noNetworkHere => onComputer ? addNoNetworkComputer : addNoNetwork;

  /// On the phone: for the device [name].
  String phoneForDevice(String name) =>
      onComputer ? phoneForComputer(name) : phoneForTv(name);

  /// On the phone, the button that sends.
  String get phoneSendHere => onComputer ? phoneSendComputer : phoneSend;

  /// On the phone: sent on the home network only.
  String get phoneLocalOnlyHere =>
      onComputer ? phoneLocalOnlyComputer : phoneLocalOnly;

  /// On the phone, once sent to the device [name], if it has one.
  String phoneNextHere(String? name) => switch (name) {
    null => onComputer ? phoneNextOnTheComputer : phoneNextOnTheTv,
    final name => onComputer ? phoneNextOnComputer(name) : phoneNextOnTv(name),
  };

  /// On the phone, the title of the code.
  String get phoneCodeTitleHere =>
      onComputer ? phoneCodeTitleComputer : phoneCodeTitle;

  /// On the phone, where the code is.
  String get phoneCodeLeadHere =>
      onComputer ? phoneCodeLeadComputer : phoneCodeLead;

  /// On the phone: another code.
  String get phoneCodeWrongHere =>
      onComputer ? phoneCodeWrongComputer : phoneCodeWrong;

  /// On the phone: the device answers no more.
  String get phoneLostHere => onComputer ? phoneComputerLost : phoneTvLost;

  /// The keys that keep or cancel the delay of the subtitles.
  String get syncHintHere =>
      onComputer ? playerSyncHintComputer : playerSyncHint;

  /// The key that closes the details of a trouble.
  String get detailsHintHere =>
      onComputer ? troubleDetailsHintComputer : troubleDetailsHint;
}
