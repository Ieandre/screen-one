import 'package:flutter/widgets.dart';
import 'package:qr/qr.dart';
import 'package:screen_one_design_system/src/breathing.dart';
import 'package:screen_one_design_system/src/colors.dart';
import 'package:screen_one_design_system/src/effects.dart';
import 'package:screen_one_design_system/src/icons/icons.dart';
import 'package:screen_one_design_system/src/shapes.dart';
import 'package:screen_one_design_system/src/text.dart';

/// The QR code the phone scans to send a subscription to the TV, on a white
/// plate (`PremierLancement.dc.html`, « Ajouter l'abonnement »).
class QrPlate extends StatelessWidget {
  /// The QR code of [data], read aloud as [semanticLabel].
  const new(this.data, {required this.semanticLabel, super.key});

  /// What the QR code holds: the address of the form, with the code of the
  /// TV.
  final String data;

  /// What a screen reader says of it.
  final String semanticLabel;

  static const _size = 340.0;
  static const _padding = 22.0;
  static const _radius = 22.0;

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: semanticLabel,
    child: Container(
      width: _size,
      height: _size,
      padding: const EdgeInsets.all(_padding),
      decoration: BoxDecoration(
        color: ScreenOneColors.selection,
        borderRadius: BorderRadius.circular(_radius),
        boxShadow: Effects.of(context) == EffectsLevel.full
            ? ScreenOneShadows.qrPlate
            : null,
      ),
      child: RepaintBoundary(
        child: CustomPaint(painter: _QrPainter(data), size: Size.infinite),
      ),
    ),
  );
}

/// The dark modules of the QR code of [data], as one shape with sharp edges,
/// as SVG's `crispEdges`: no seam between two modules, no blur around them.
class _QrPainter extends CustomPainter {
  new(this.data);

  final String data;

  @override
  void paint(Canvas canvas, Size size) {
    final image = QrImage(QrCode(payload: QrPayload.fromString(data)));
    final count = image.moduleCount;
    final module = size.shortestSide / count;
    final modules = Path();
    for (var y = 0; y < count; y++) {
      for (var x = 0; x < count; x++) {
        if (image.isDark(y, x)) {
          modules.addRect(
            Rect.fromLTWH(x * module, y * module, module, module),
          );
        }
      }
    }
    canvas.drawPath(
      modules,
      Paint()
        ..color = ScreenOneColors.onSelection
        ..isAntiAlias = false,
    );
  }

  @override
  bool shouldRepaint(_QrPainter oldDelegate) => data != oldDelegate.data;
}

/// Where the phone is: waiting for it, then connected, then done
/// (« En attente du téléphone », « Téléphone connecté », « Reçu »). Its dot
/// breathes until it is done.
class PhoneStatus extends StatelessWidget {
  /// [label], once the phone is [connected], until it is [done].
  const new(
    this.label, {
    required this.connected,
    required this.done,
    super.key,
  });

  /// Where the phone is.
  final String label;

  /// A phone reached the TV: the dot turns champagne.
  final bool connected;

  /// What the phone sent was received: the dot stops breathing.
  final bool done;

  static const _dot = 10.0;
  static const _gap = 12.0;

  @override
  Widget build(BuildContext context) {
    final dot = SizedBox.square(
      dimension: _dot,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: connected ? ScreenOneColors.champagne : _waitingDot,
        ),
      ),
    );
    final breathes = !done && Effects.of(context) == EffectsLevel.full;
    return Semantics(
      liveRegion: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (breathes)
            Breathing(breath: ScreenOneMotion.breathe, child: dot)
          else
            dot,
          const SizedBox(width: _gap),
          // A long label goes on to the next line, rather than out.
          Flexible(
            child: Text(
              label,
              style: ScreenOneFirstLaunchText.status.copyWith(
                color: connected ? ScreenOneColors.text : _waitingText,
              ),
            ),
          ),
        ],
      ),
    );
  }

  static const _waitingDot = Color(0x8CF5F5F7);
  static const _waitingText = Color(0xB8F5F5F7);
}

/// A line of « Reçu par la TV »: what the phone sent in a field, or a dash
/// until it comes.
class ReceivedLine extends StatelessWidget {
  /// The field [label], and its [value] once received, hidden if [secret].
  const new(this.label, {this.value, this.secret = false, super.key});

  /// The field.
  final String label;

  /// What was received, or null.
  final String? value;

  /// A password: dots stand for it, always as many.
  final bool secret;

  static const _height = 86.0;
  static const _gap = 6.0;
  static const _rise = 14.0;
  static const _dash = '—';
  static const _hidden = '•••••••••';

  @override
  Widget build(BuildContext context) {
    final value = this.value;
    return Container(
      height: _height,
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: _rule)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: ScreenOneFirstLaunchText.receivedLabel),
          const SizedBox(height: _gap),
          if (value == null)
            const Text(_dash, style: ScreenOneFirstLaunchText.receivedEmpty)
          else
            TweenAnimationBuilder<double>(
              key: ValueKey(value),
              tween: Tween(begin: 0, end: 1),
              duration: ScreenOneMotion.received,
              curve: ScreenOneMotion.ease,
              builder: (context, shown, text) => Opacity(
                opacity: shown,
                child: Transform.translate(
                  offset: Offset(0, (1 - shown) * _rise),
                  child: text,
                ),
              ),
              child: Text(
                secret ? _hidden : value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: ScreenOneFirstLaunchText.receivedValue,
              ),
            ),
        ],
      ),
    );
  }

  static const _rule = Color(0x1AF5F5F7);
}

/// A padlock, and what it says: « Vos identifiants passent par votre
/// Wi-Fi, jamais par un serveur. »
class PrivacyNote extends StatelessWidget {
  /// The padlock before [text].
  const new(this.text, {super.key});

  /// What it says.
  final String text;

  static const _icon = 22.0;
  static const _gap = 14.0;
  static const _iconTop = 3.0;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Padding(
        padding: EdgeInsets.only(top: _iconTop),
        child: ScreenOneIcon(
          ScreenOneIcons.lock,
          size: _icon,
          color: ScreenOneFirstLaunchText.noteColor,
        ),
      ),
      const SizedBox(width: _gap),
      Expanded(child: Text(text, style: ScreenOneFirstLaunchText.note)),
    ],
  );
}

/// The column under « Ajoutez votre abonnement », by the QR code: where the
/// phone is, then the address and the code for a phone without a camera.
class PhoneDetails extends StatelessWidget {
  /// [status], then « [openHint] [address] [codeHint] [code] ».
  const new({
    required this.status,
    required String this.openHint,
    required String this.address,
    required this.codeHint,
    required String this.code,
    super.key,
  });

  /// [status], then the [code] the phone shows too, while there is one.
  const new same({
    required this.status,
    required this.codeHint,
    required this.code,
    super.key,
  }) : openHint = null,
       address = null;

  /// Where the phone is: a [PhoneStatus].
  final Widget status;

  /// Before the address: « Ou ouvrez ».
  final String? openHint;

  /// The address of the form, without `http://`.
  final String? address;

  /// Before the code: « puis tapez le code ».
  final String codeHint;

  /// The code of the TV.
  final String? code;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      status,
      const SizedBox(height: 64),
      if (openHint case final openHint?) ...[
        Text(openHint, style: ScreenOneFirstLaunchText.hint),
        const SizedBox(height: 6),
      ],
      if (address case final address?) ...[
        Text(address, style: ScreenOneFirstLaunchText.address),
        const SizedBox(height: 20),
      ],
      if (code case final code?) ...[
        Text(codeHint, style: ScreenOneFirstLaunchText.hint),
        const SizedBox(height: 2),
        Text(code, style: ScreenOneFirstLaunchText.code),
      ],
    ],
  );
}

/// « Reçu par la TV »: a [ReceivedLine] for each field, then a
/// [PrivacyNote].
class ReceivedColumn extends StatelessWidget {
  /// [title] over [lines], and the [note] under them.
  const new({
    required this.title,
    required this.lines,
    required this.note,
    super.key,
  });

  /// « Reçu par la TV ».
  final String title;

  /// A [ReceivedLine] for each field.
  final List<Widget> lines;

  /// What the padlock says.
  final String note;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(title, style: ScreenOneFirstLaunchText.receivedTitle),
      const SizedBox(height: 14),
      ...lines,
      const SizedBox(height: 26),
      PrivacyNote(note),
    ],
  );
}

/// « Ajoutez votre abonnement », laid out on the board: the [title] and
/// its [lead], then the [qrCode], the [phone] column, what was [received],
/// and the [actions] under them. What is not given yet is left out.
class PairingLayout extends StatelessWidget {
  /// The screen, with what is ready of it.
  const new({
    required this.title,
    required this.lead,
    this.qrCode,
    this.phone,
    this.received,
    this.actions,
    this.notification,
    super.key,
  });

  /// « Ajoutez votre abonnement ».
  final String title;

  /// « Scannez ce code avec votre téléphone. »
  final String lead;

  /// A [QrPlate].
  final Widget? qrCode;

  /// A [PhoneDetails].
  final Widget? phone;

  /// A [ReceivedColumn].
  final Widget? received;

  /// The buttons.
  final Widget? actions;

  /// A `NotificationToast`, centered at the top.
  final Widget? notification;

  static const _titleTop = 196.0;
  static const _leadTop = 294.0;
  static const _leadWidth = 860.0;
  static const _qrTop = 430.0;
  static const _columnsTop = 436.0;
  static const _phoneLeft = 520.0;
  static const _phoneWidth = 480.0;
  static const _receivedLeft = 1120.0;
  static const _receivedWidth = 680.0;
  static const _actionsTop = 860.0;
  static const _notificationTop = 56.0;

  @override
  Widget build(BuildContext context) {
    const left = ScreenOneSpace.screenMargin;
    final qrCode = this.qrCode;
    final phone = this.phone;
    final received = this.received;
    final actions = this.actions;
    final notification = this.notification;
    return Stack(
      children: [
        Positioned(
          left: left,
          top: _titleTop,
          right: left,
          // Its own node: the lead under it is not part of the title.
          child: Semantics(
            container: true,
            header: true,
            child: Text(title, style: ScreenOneFirstLaunchText.title),
          ),
        ),
        Positioned(
          left: left,
          top: _leadTop,
          width: _leadWidth,
          child: Text(lead, style: ScreenOneFirstLaunchText.lead),
        ),
        if (qrCode != null) Positioned(left: left, top: _qrTop, child: qrCode),
        if (phone != null)
          Positioned(
            left: _phoneLeft,
            top: _columnsTop,
            width: _phoneWidth,
            child: phone,
          ),
        if (received != null)
          Positioned(
            left: _receivedLeft,
            top: _columnsTop,
            width: _receivedWidth,
            child: received,
          ),
        if (actions != null)
          Positioned(left: left, top: _actionsTop, child: actions),
        if (notification != null)
          Positioned(
            left: 0,
            top: _notificationTop,
            right: 0,
            child: Center(child: notification),
          ),
      ],
    );
  }
}

/// Text of the first launch (`PremierLancement.dc.html`).
abstract final class ScreenOneFirstLaunchText {
  static const _package = 'screen_one_design_system';

  /// What is being imported behind the setup: « Import des films ».
  static const importFollower = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w500,
    fontSize: 18,
    height: 24 / 18,
    color: Color(0xB8F5F5F7),
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// Title of a step: « Ajoutez votre abonnement ».
  static const title = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.titles,
    fontWeight: FontWeight.w600,
    fontSize: 68,
    height: 76 / 68,
    letterSpacing: 68 * -0.03,
    color: ScreenOneColors.text,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// Under the title: « Scannez ce code avec votre téléphone. »
  static const lead = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w400,
    fontSize: 28,
    height: 40 / 28,
    color: Color(0xB8F5F5F7),
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// A short hint: « Ou ouvrez », « puis tapez le code ».
  static const hint = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w400,
    fontSize: 20,
    height: 28 / 20,
    color: Color(0x8CF5F5F7),
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// The address of the form, for a phone without a camera.
  static const address = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.code,
    fontWeight: FontWeight.w400,
    fontSize: 28,
    height: 36 / 28,
    color: ScreenOneColors.text,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// The code of the TV, four digits.
  static const code = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.titles,
    fontWeight: FontWeight.w500,
    fontSize: 64,
    height: 72 / 64,
    letterSpacing: 64 * 0.14,
    color: ScreenOneColors.text,
    fontFeatures: [FontFeature.tabularFigures()],
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// Where the phone is (its color follows the state).
  static const status = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w500,
    fontSize: 24,
    height: 30 / 24,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// « Reçu par la TV ».
  static const receivedTitle = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w600,
    fontSize: 24,
    height: 30 / 24,
    color: ScreenOneColors.text,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// The field of a line of « Reçu par la TV ».
  static const receivedLabel = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w400,
    fontSize: 18,
    height: 24 / 18,
    color: ScreenOneColors.textHint,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// What was received in a field.
  static const receivedValue = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.code,
    fontWeight: FontWeight.w400,
    fontSize: 26,
    height: 34 / 26,
    color: ScreenOneColors.text,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// The dash of a field not received yet.
  static const receivedEmpty = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w400,
    fontSize: 26,
    height: 34 / 26,
    color: Color(0x38F5F5F7),
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// The line at the bottom of « Bienvenue »: « Lecteur gratuit et open
  /// source. »
  static const legal = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w400,
    fontSize: 18,
    height: 28 / 18,
    color: ScreenOneColors.textHint,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// The title of « Saisir à la télécommande », smaller than [title]: the
  /// fields need the room.
  static const entryTitle = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.titles,
    fontWeight: FontWeight.w600,
    fontSize: 60,
    height: 68 / 60,
    letterSpacing: 60 * -0.03,
    color: ScreenOneColors.text,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// The label of a field of « Saisir à la télécommande ».
  static const fieldLabel = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w500,
    fontSize: 18,
    height: 22 / 18,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// What was typed in a field: an address, in a font where each character
  /// can be told apart.
  static const fieldValue = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.code,
    fontWeight: FontWeight.w400,
    fontSize: 27,
    height: 34 / 27,
    color: ScreenOneColors.text,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// The name typed in the field of a profile's name: « Camille ».
  static const nameValue = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.titles,
    fontWeight: FontWeight.w600,
    fontSize: 48,
    height: 56 / 48,
    letterSpacing: 48 * -0.02,
    color: ScreenOneColors.text,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// Said in a field while nothing is typed: « Facultatif ».
  static const fieldPlaceholder = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w400,
    fontSize: 22,
    height: 28 / 22,
    color: Color(0x57F5F5F7),
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// A part of the catalog, on a line of the import: « Chaînes ».
  static const importLine = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w600,
    fontSize: 26,
    height: 32 / 26,
    color: ScreenOneColors.text,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// Where a part of the catalog stands, on the right of its line:
  /// « En cours ».
  static const importStatus = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w500,
    fontSize: 19,
    height: 24 / 19,
    color: ScreenOneColors.text,
    fontFeatures: [FontFeature.tabularFigures()],
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// What a line of « Vérification » checks.
  static const checkTitle = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w500,
    fontSize: 26,
    height: 32 / 26,
    color: ScreenOneColors.text,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// What a line of « Vérification » found, on its right.
  static const checkDetail = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w400,
    fontSize: 21,
    height: 28 / 21,
    color: Color(0x8CF5F5F7),
    fontFeatures: [FontFeature.tabularFigures()],
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// The color of [note], and of its padlock.
  static const noteColor = Color(0x94F5F5F7);

  /// What the padlock says.
  static const note = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w400,
    fontSize: 19,
    height: 29 / 19,
    color: noteColor,
    leadingDistribution: TextLeadingDistribution.even,
  );
}
