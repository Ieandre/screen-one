import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:screen_one_design_system/src/colors.dart';
import 'package:screen_one_design_system/src/effects.dart';
import 'package:screen_one_design_system/src/shapes.dart';
import 'package:screen_one_design_system/src/sliding_panel.dart';
import 'package:screen_one_design_system/src/text.dart';

/// « Quand ça ne va pas » (`ErreurChaine.dc.html` and the other
/// `Erreur*.dc.html`): over what was being watched, darkened, what it was
/// ([watched], top left); on the left, a [title] that says what is
/// happening, a [text] that says why and what to do, then 2 to 4 [buttons],
/// the first one selected at first, and under them what comes next
/// ([footer]): a [TroubleRetry] or a [TroubleNote].
///
/// Lay it over the whole screen.
class TroubleScreen extends StatelessWidget {
  /// The trouble [title]d.
  const new({
    required this.title,
    required this.text,
    required this.buttons,
    this.watched,
    this.footer,
    super.key,
  });

  /// What is happening: « TF1 ne répond pas ».
  final String title;

  /// Why, and what to do.
  final String text;

  /// `GlassButton`s, « Détails » last and discreet.
  final List<Widget> buttons;

  /// A [TroubleWatched].
  final Widget? watched;

  /// A [TroubleRetry] or a [TroubleNote].
  final Widget? footer;

  static const _watchedTop = 64.0;
  static const _width = 1180.0;
  static const _titleWidth = 1120.0;
  static const _textWidth = 900.0;
  static const _textGap = 22.0;
  static const _buttonsGap = 50.0;
  static const _buttonGap = 16.0;
  static const _footerGap = 34.0;
  static const _footerHeight = 40.0;

  /// The picture, at 42 % of its light: on Android it lies on a surface of
  /// its own, that only a veil can darken.
  static const _veil = Color(0x94000000);
  static const _leftVeil = LinearGradient(
    colors: [
      Color(0xE6050507),
      Color(0xB8050507),
      Color(0x2E050507),
      Color(0x00050507),
    ],
    stops: [0, 0.38, 0.78, 1],
  );
  static const _topVeil = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0x99000000), Color(0x00000000)],
    stops: [0, 0.24],
  );

  @override
  Widget build(BuildContext context) {
    final watched = this.watched;
    return Stack(
      fit: StackFit.expand,
      children: [
        const IgnorePointer(child: ColoredBox(color: _veil)),
        const IgnorePointer(
          child: DecoratedBox(decoration: BoxDecoration(gradient: _leftVeil)),
        ),
        const IgnorePointer(
          child: DecoratedBox(decoration: BoxDecoration(gradient: _topVeil)),
        ),
        if (watched != null)
          Positioned(
            left: ScreenOneSpace.screenMargin,
            top: _watchedTop,
            child: watched,
          ),
        Positioned(
          left: ScreenOneSpace.screenMargin,
          top: 0,
          bottom: 0,
          width: _width,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: _titleWidth),
                child: Text(title, style: ScreenOneTroubleText.title),
              ),
              const SizedBox(height: _textGap),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: _textWidth),
                child: Text(text, style: ScreenOneTroubleText.text),
              ),
              const SizedBox(height: _buttonsGap),
              // Long labels go on to a second line rather than out of sight.
              Wrap(
                spacing: _buttonGap,
                runSpacing: _buttonGap,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: buttons,
              ),
              const SizedBox(height: _footerGap),
              // The countdown and its bar run a little lower.
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: _footerHeight),
                child: footer ?? const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// A [trouble] with nothing watched under it, as a subscription stopped at
/// the opening (`ErreurExpire.dc.html`): over the background of the app,
/// with its [details] (a `SlidingPanel` holding [TroubleDetails]) and a
/// [notification] at the top.
class TroublePage extends StatelessWidget {
  /// The page of [trouble].
  const new({
    required this.trouble,
    this.details,
    this.notification,
    super.key,
  });

  /// A [TroubleScreen].
  final Widget trouble;

  /// A `SlidingPanel`, with [TroubleDetails] when they are open.
  final Widget? details;

  /// A `NotificationToast`.
  final Widget? notification;

  static const _notificationTop = 60.0;

  @override
  Widget build(BuildContext context) {
    final details = this.details;
    final notification = this.notification;
    return Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: ScreenOneColors.background),
        trouble,
        ?details,
        if (notification != null)
          Positioned(
            left: 0,
            right: 0,
            top: _notificationTop,
            child: Center(child: notification),
          ),
      ],
    );
  }
}

/// What was being watched, top left of a [TroubleScreen]: the card of the
/// channel ([logo]), then its [title], « 1 · TF1 », and what was on air
/// ([subtitle]).
class TroubleWatched extends StatelessWidget {
  /// What was watched, [title]d.
  const new({required this.title, this.logo, this.subtitle, super.key});

  /// A `ChannelLogo`, made smaller.
  final Widget? logo;

  /// « 1 · TF1 ».
  final String title;

  /// « HPI · 21:10 – 22:05 ».
  final String? subtitle;

  static const _card = Size(200, 112);
  static const _gap = 24.0;
  static const _lineGap = 6.0;

  @override
  Widget build(BuildContext context) {
    final logo = this.logo;
    final subtitle = this.subtitle;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: _gap,
      children: [
        if (logo != null)
          SizedBox.fromSize(
            size: _card,
            child: FittedBox(child: logo),
          ),
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: _lineGap,
          children: [
            Text(title, style: ScreenOneTroubleText.watched),
            if (subtitle != null && subtitle.isNotEmpty)
              Text(subtitle, style: ScreenOneTroubleText.watchedSub),
          ],
        ),
      ],
    );
  }
}

/// « Nouvel essai automatique dans 30 s », over a thin bar that fills in
/// [every]: then [onDone]. Each second, [label] says what is left.
///
/// Give it a new key to start again.
class TroubleRetry extends StatefulWidget {
  /// A new try in [every].
  const new({required this.every, required this.label, this.onDone, super.key});

  /// Until the next try.
  final Duration every;

  /// What is said, for the seconds left.
  final String Function(int seconds) label;

  /// The next try.
  final VoidCallback? onDone;

  @override
  State<TroubleRetry> createState() => _TroubleRetryState();
}

class _TroubleRetryState extends State<TroubleRetry> {
  late final int _total = widget.every.inSeconds;
  late int _left = _total;
  Timer? _tick;

  static const _second = Duration(seconds: 1);
  static const _barGap = 10.0;
  static const _bar = Size(260, 3);
  static const _track = Color(0x24FFFFFF);

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(_second, (_) {
      if (_left <= 1) {
        _tick?.cancel();
        widget.onDone?.call();
      }
      if (mounted) setState(() => _left--);
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final full = Effects.of(context) == EffectsLevel.full;
    final radius = BorderRadius.circular(_bar.height);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: _barGap,
      children: [
        Text(
          widget.label(_left.clamp(0, _total)),
          style: ScreenOneTroubleText.footer,
        ),
        ClipRRect(
          borderRadius: radius,
          child: SizedBox.fromSize(
            size: _bar,
            child: ColoredBox(
              color: _track,
              child: Align(
                alignment: Alignment.centerLeft,
                // The bar fills each second; with fewer effects, at once.
                child: AnimatedFractionallySizedBox(
                  duration: full ? _second : Duration.zero,
                  widthFactor: _total == 0
                      ? 1
                      : ((_total - _left) / _total).clamp(0, 1),
                  heightFactor: 1,
                  child: const ColoredBox(color: ScreenOneColors.champagne),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// What comes next, under the buttons of a [TroubleScreen]: « Reprendre ici
/// arrêtera la lecture sur l'autre appareil. »
class TroubleNote extends StatelessWidget {
  /// The [note].
  const new(this.note, {super.key});

  /// What is said.
  final String note;

  @override
  Widget build(BuildContext context) =>
      Text(note, style: ScreenOneTroubleText.footer);
}

/// A line of the details of a trouble: « Chaîne », « TF1 · 5 versions
/// essayées ».
typedef TroubleLine = ({String label, String value});

/// The details of a trouble, in a [SlidingPanel]: under its [title] and
/// what they are for ([text]), one [TroubleLine] under the other, and how to
/// close them ([hint]).
class TroubleDetails extends StatelessWidget {
  /// The details [title]d.
  const new({
    required this.title,
    required this.text,
    required this.lines,
    required this.hint,
    super.key,
  });

  /// « Détails ».
  final String title;

  /// « À transmettre à votre fournisseur si le problème dure. »
  final String text;

  /// What is known of the trouble.
  final List<TroubleLine> lines;

  /// « Retour pour fermer ».
  final String hint;

  static const _padding = EdgeInsets.fromLTRB(72, 128, 72, 72);
  static const _textGap = 14.0;
  static const _linesGap = 40.0;
  static const _lineGap = 18.0;
  static const _labelGap = 4.0;
  static const _hintBottom = 64.0;
  static const _tint = Color(0xEB121216);

  /// Over the picture: a tint, never a blur (`Glass`).
  static final List<BoxShadow> _shadow = [
    ScreenOneShadows.css(const Color(0x80000000), x: -30, blur: 80),
  ];

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: _tint,
      boxShadow: Effects.of(context) == EffectsLevel.full ? _shadow : null,
    ),
    child: Stack(
      fit: StackFit.expand,
      children: [
        Padding(
          padding: _padding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: ScreenOneTroubleText.detailsTitle),
              const SizedBox(height: _textGap),
              Text(text, style: ScreenOneTroubleText.detailsText),
              const SizedBox(height: _linesGap),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: _lineGap,
                children: [
                  for (final line in lines)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: _labelGap,
                      children: [
                        Text(
                          line.label,
                          style: ScreenOneTroubleText.detailsLabel,
                        ),
                        Text(
                          line.value,
                          style: ScreenOneTroubleText.detailsValue,
                        ),
                      ],
                    ),
                ],
              ),
            ],
          ),
        ),
        Positioned(
          left: _padding.left,
          bottom: _hintBottom,
          child: Text(hint, style: ScreenOneTroubleText.detailsHint),
        ),
      ],
    ),
  );
}

/// The type of the screens « Quand ça ne va pas ».
abstract final class ScreenOneTroubleText {
  static const _package = 'screen_one_design_system';
  static const _figures = [FontFeature.tabularFigures()];

  /// What is happening: « TF1 ne répond pas ».
  static const title = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.titles,
    fontWeight: FontWeight.w600,
    fontSize: 60,
    height: 68 / 60,
    letterSpacing: 60 * -0.025,
    color: ScreenOneColors.text,
  );

  /// Why, and what to do.
  static const text = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w400,
    fontSize: 26,
    height: 38 / 26,
    color: Color(0xBDF5F5F7),
  );

  /// Under the buttons: the next try, or what a button does.
  static const footer = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w400,
    fontSize: 21,
    height: 28 / 21,
    color: Color(0x99F5F5F7),
    fontFeatures: _figures,
  );

  /// What was watched: « 1 · TF1 ».
  static const watched = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w600,
    fontSize: 26,
    height: 32 / 26,
    color: ScreenOneColors.text,
  );

  /// What was on air.
  static const watchedSub = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w400,
    fontSize: 20,
    height: 26 / 20,
    color: ScreenOneColors.textSecondary,
    fontFeatures: _figures,
  );

  /// « Détails ».
  static const detailsTitle = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.titles,
    fontWeight: FontWeight.w600,
    fontSize: 40,
    height: 48 / 40,
    letterSpacing: 40 * -0.02,
    color: ScreenOneColors.text,
  );

  /// What the details are for.
  static const detailsText = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w400,
    fontSize: 21,
    height: 30 / 21,
    color: Color(0x8CF5F5F7),
  );

  /// What a line of the details is about.
  static const detailsLabel = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w400,
    fontSize: 18,
    height: 24 / 18,
    color: ScreenOneColors.textHint,
  );

  /// What a line of the details says.
  static const detailsValue = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w400,
    fontSize: 22,
    height: 30 / 22,
    color: ScreenOneColors.text,
    fontFeatures: _figures,
  );

  /// « Retour pour fermer ».
  static const detailsHint = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w400,
    fontSize: 20,
    color: ScreenOneColors.textHint,
  );
}
