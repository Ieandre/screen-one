import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:screen_one_design_system/src/avatars.dart';
import 'package:screen_one_design_system/src/colors.dart';
import 'package:screen_one_design_system/src/effects.dart';
import 'package:screen_one_design_system/src/glass.dart';
import 'package:screen_one_design_system/src/keys.dart';
import 'package:screen_one_design_system/src/lists.dart';
import 'package:screen_one_design_system/src/pairing.dart';
import 'package:screen_one_design_system/src/shapes.dart';
import 'package:screen_one_design_system/src/text.dart';

/// Text of the screens of the profiles (`PremierLancement.dc.html`,
/// `Parametres.dc.html`).
abstract final class ScreenOneProfileText {
  static const _package = 'screen_one_design_system';

  /// « Qui regarde ? ».
  static const whoTitle = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.titles,
    fontWeight: FontWeight.w600,
    fontSize: 76,
    height: 84 / 76,
    letterSpacing: 76 * -0.03,
    color: ScreenOneColors.text,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// Above the colors of the editor: « Couleur ».
  static const label = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w500,
    fontSize: 18,
    height: 24 / 18,
    color: Color(0x8CF5F5F7),
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// What a child's profile shows, under its limit.
  static const kidText = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w400,
    fontSize: 19,
    height: 29 / 19,
    color: Color(0x9EF5F5F7),
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// « Code incorrect ».
  static const pinError = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w600,
    fontSize: 21,
    height: 28 / 21,
    color: ScreenOneColors.alert,
    leadingDistribution: TextLeadingDistribution.even,
  );
}

/// The keys of the parental code (`CompBoutons.dc.html`): 1 to 9, then 0
/// and the key that erases, three in a row. The selection starts on 5,
/// [start].
class PinPad extends StatelessWidget {
  /// The keys, typing with [onDigit] and erasing with [onErase].
  const new({
    required this.onDigit,
    required this.onErase,
    required this.eraseLabel,
    this.start,
    super.key,
  });

  /// A digit was typed.
  final ValueChanged<int> onDigit;

  /// The last digit typed was erased.
  final VoidCallback onErase;

  /// What the key that erases does, for screen readers: « Effacer ».
  final String eraseLabel;

  /// The focus of the 5, where the selection starts.
  final FocusNode? start;

  static const _across = 112.0;
  static const _down = 94.0;

  /// Its width and height.
  static final Size size = Size(
    _across * 2 + PinKey.size.width,
    _down * 3 + PinKey.size.height,
  );

  @override
  Widget build(BuildContext context) {
    Widget at(int index, Widget key) => Positioned(
      left: index % 3 * _across,
      top: index ~/ 3 * _down,
      child: key,
    );
    return SizedBox.fromSize(
      size: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (var digit = 1; digit <= 9; digit++)
            at(
              digit - 1,
              PinKey(
                digit,
                focusNode: digit == 5 ? start : null,
                onPressed: () => onDigit(digit),
              ),
            ),
          at(10, PinKey(0, onPressed: () => onDigit(0))),
          at(11, PinKey.erase(label: eraseLabel, onPressed: onErase)),
        ],
      ),
    );
  }
}

/// The panel of the parental code (`Parametres.dc.html`): it slides in
/// from the right over a darker screen, with its [title], what it explains
/// ([text]), the dots of the digits typed, and the [pad].
///
/// At a wrong code, the dots shake and [error] shows: each new [attempt]
/// shakes them again. Lay it over the whole screen; closed, it is out of
/// sight and out of reach.
class PinPanel extends StatelessWidget {
  /// The panel, [open] or not.
  const new({
    required this.open,
    required this.title,
    required this.filled,
    required this.pad,
    this.text,
    this.error,
    this.attempt = 0,
    super.key,
  });

  /// In sight.
  final bool open;

  /// « Code parental ».
  final String title;

  /// What it explains, under the title.
  final String? text;

  /// How many digits are typed, from 0 to 4.
  final int filled;

  /// The `PinPad`.
  final Widget pad;

  /// « Code incorrect », after a wrong code; null before.
  final String? error;

  /// How many wrong codes were typed: the dots shake at each.
  final int attempt;

  static const _hidden = 720.0;
  static const _side = 64.0;
  static const _titleTop = 128.0;
  static const _textTop = 192.0;
  static const _dotsTop = 268.0;
  static const _errorTop = 318.0;
  static const _padTop = 380.0;

  @override
  Widget build(BuildContext context) {
    final full = Effects.of(context) == EffectsLevel.full;
    final text = this.text;
    final error = this.error;
    return Stack(
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: AnimatedOpacity(
              opacity: open ? 1 : 0,
              duration: ScreenOneMotion.fade,
              curve: ScreenOneMotion.ease,
              child: const ColoredBox(color: ScreenOneColors.scrim),
            ),
          ),
        ),
        Positioned(
          top: 0,
          bottom: 0,
          right: 0,
          width: SidePanel.width,
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: open ? 0 : _hidden),
            duration: ScreenOneMotion.panel,
            curve: ScreenOneMotion.curve,
            builder: (context, x, panel) => x >= _hidden
                ? const SizedBox.shrink()
                : Transform.translate(offset: Offset(x, 0), child: panel),
            child: ExcludeFocus(
              excluding: !open,
              child: ExcludeSemantics(
                excluding: !open,
                child: IgnorePointer(
                  ignoring: !open,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      boxShadow: full ? ScreenOneShadows.panel : null,
                    ),
                    child: Glass(
                      borderRadius: BorderRadius.zero,
                      tint: ScreenOneColors.panel,
                      veil: ScreenOneColors.scrim,
                      child: Stack(
                        children: [
                          Positioned(
                            left: _side,
                            right: _side,
                            top: _titleTop,
                            child: Semantics(
                              header: true,
                              child: Text(
                                title,
                                style: ScreenOneText.panelTitle,
                              ),
                            ),
                          ),
                          if (text != null)
                            Positioned(
                              left: _side,
                              right: _side,
                              top: _textTop,
                              child: Text(
                                text,
                                style: ScreenOneListText.panelText,
                              ),
                            ),
                          Positioned(
                            left: _side,
                            top: _dotsTop,
                            child: _Shake(
                              attempt: attempt,
                              child: PinDots(filled: filled),
                            ),
                          ),
                          Positioned(
                            left: _side,
                            right: _side,
                            top: _errorTop,
                            child: Semantics(
                              liveRegion: true,
                              child: AnimatedOpacity(
                                opacity: error == null ? 0 : 1,
                                duration: ScreenOneMotion.color,
                                curve: ScreenOneMotion.ease,
                                child: Text(
                                  error ?? '',
                                  style: ScreenOneProfileText.pinError,
                                ),
                              ),
                            ),
                          ),
                          Positioned(left: _side, top: _padTop, child: pad),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// [child], shaken from side to side at each new [attempt].
class _Shake extends StatefulWidget {
  const new({required this.attempt, required this.child});

  final int attempt;
  final Widget child;

  @override
  State<_Shake> createState() => _ShakeState();
}

class _ShakeState extends State<_Shake> with SingleTickerProviderStateMixin {
  late final _shake = AnimationController(
    vsync: this,
    duration: ScreenOneMotion.pinShake,
  );

  /// How far it goes, at first.
  static const _reach = 12.0;

  /// How many times it goes and comes back.
  static const _times = 3;

  @override
  void didUpdateWidget(_Shake oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.attempt > oldWidget.attempt) _shake.forward(from: 0);
  }

  @override
  void dispose() {
    _shake.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _shake,
    builder: (context, child) {
      final t = _shake.value;
      final x = t == 0 || t == 1
          ? 0.0
          : sin(t * pi * 2 * _times) * _reach * (1 - t);
      return Transform.translate(offset: Offset(x, 0), child: child);
    },
    child: widget.child,
  );
}

/// The profiles of the device, laid out on the board
/// (`PremierLancement.dc.html`): the [title], the [avatars] in a row, the
/// [rows] of settings under them, the [actions] at the bottom and a
/// [notification] at the top.
class ProfilesLayout extends StatelessWidget {
  /// The screen of the profiles.
  const new({
    required this.title,
    required this.avatars,
    this.rows = const [],
    this.actions,
    this.notification,
    super.key,
  });

  /// « Un profil par personne ».
  final String title;

  /// An `Avatar` [avatarDiameter] units wide for each profile, then the one
  /// that adds a profile.
  final List<Widget> avatars;

  /// `SettingRow`s under the avatars: « Contenus pour adultes ».
  final List<Widget> rows;

  /// The buttons: a `ButtonRow`.
  final Widget? actions;

  /// A `NotificationToast`, centered at the top.
  final Widget? notification;

  /// The width of the avatars.
  static const avatarDiameter = 200.0;

  static const _titleTop = 196.0;
  static const _avatarsTop = 360.0;
  static const _avatarGap = 60.0;
  static const _rowsLeft = 102.0;
  static const _rowsTop = 720.0;
  static const _rowsWidth = 816.0;
  static const _rowGap = 8.0;
  static const _actionsTop = 930.0;
  static const _notificationTop = 56.0;

  @override
  Widget build(BuildContext context) {
    const left = ScreenOneSpace.screenMargin;
    final column = Avatar.widthFor(avatarDiameter);
    final actions = this.actions;
    final notification = this.notification;
    return Stack(
      children: [
        Positioned(
          left: left,
          top: _titleTop,
          right: left,
          child: Semantics(
            container: true,
            header: true,
            child: Text(title, style: ScreenOneFirstLaunchText.title),
          ),
        ),
        Positioned(
          // The avatars line up with the title; their names may be wider.
          left: left - (column - avatarDiameter) / 2,
          top: _avatarsTop,
          right: left - (column - avatarDiameter) / 2,
          // Two devices of an account may bring more than one makes.
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.topLeft,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: _avatarGap - (column - avatarDiameter),
              children: avatars,
            ),
          ),
        ),
        if (rows.isNotEmpty)
          Positioned(
            left: _rowsLeft,
            top: _rowsTop,
            width: _rowsWidth,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: _rowGap,
              children: rows,
            ),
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

/// The editor of a profile, laid out on the board
/// (`PremierLancement.dc.html`): the [title], the [face] of the profile and
/// its [name], the [colors] under their [colorLabel], whether it is a
/// child's ([kid], then [kidText]), the [keyboard] on the right, the
/// [actions] at the bottom and a [notification] at the top.
class ProfileEditorLayout extends StatelessWidget {
  /// The editor of a profile.
  const new({
    required this.title,
    required this.face,
    required this.name,
    required this.colorLabel,
    required this.colors,
    required this.kid,
    required this.actions,
    this.keyboard,
    this.kidText,
    this.notification,
    super.key,
  });

  /// « Nouveau profil », « Modifier le profil ».
  final String title;

  /// The `AvatarFace` of the profile, [faceDiameter] units wide.
  final Widget face;

  /// The `TypedField.name` of its name.
  final Widget name;

  /// « Couleur ».
  final String colorLabel;

  /// An `AvatarSwatch` for each color.
  final List<Widget> colors;

  /// The `SettingRow` « Profil enfant ».
  final Widget kid;

  /// What a child's profile shows, under [kid].
  final String? kidText;

  /// The `TypingKeyboard`.
  final Widget? keyboard;

  /// The buttons: a `ButtonRow`.
  final Widget actions;

  /// A `NotificationToast`, centered at the top.
  final Widget? notification;

  /// The width of the face.
  static const faceDiameter = 168.0;

  static const _titleTop = 196.0;
  static const _faceTop = 312.0;
  static const _nameLeft = 318.0;
  static const _nameTop = 322.0;
  static const _nameWidth = 600.0;
  static const _colorLabelTop = 534.0;
  static const _colorsTop = 574.0;
  static const _colorGap = 22.0;
  static const _kidLeft = 102.0;
  static const _kidTop = 700.0;
  static const _kidWidth = 816.0;
  static const _kidTextTop = 806.0;
  static const _kidTextWidth = 760.0;
  static const _keyboardLeft = 1000.0;
  static const _keyboardTop = 312.0;
  static const _actionsTop = 940.0;
  static const _notificationTop = 56.0;

  @override
  Widget build(BuildContext context) {
    const left = ScreenOneSpace.screenMargin;
    final kidText = this.kidText;
    final notification = this.notification;
    return Stack(
      children: [
        Positioned(
          left: left,
          top: _titleTop,
          right: left,
          child: Semantics(
            container: true,
            header: true,
            child: Text(title, style: ScreenOneFirstLaunchText.entryTitle),
          ),
        ),
        Positioned(left: left, top: _faceTop, child: face),
        Positioned(
          left: _nameLeft,
          top: _nameTop,
          width: _nameWidth,
          child: name,
        ),
        Positioned(
          left: left,
          top: _colorLabelTop,
          child: Text(colorLabel, style: ScreenOneProfileText.label),
        ),
        Positioned(
          left: left,
          top: _colorsTop,
          child: Row(spacing: _colorGap, children: colors),
        ),
        Positioned(left: _kidLeft, top: _kidTop, width: _kidWidth, child: kid),
        if (kidText != null)
          Positioned(
            left: left,
            top: _kidTextTop,
            width: _kidTextWidth,
            child: Text(kidText, style: ScreenOneProfileText.kidText),
          ),
        if (keyboard case final keyboard?)
          Positioned(left: _keyboardLeft, top: _keyboardTop, child: keyboard),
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

/// « Qui regarde ? » (`PremierLancement.dc.html`): the [title], the
/// [avatars] enlarged in a row, and [manage] under them, all centered over
/// the [background], a title's picture very blurred.
class WhoIsWatchingLayout extends StatelessWidget {
  /// The screen that asks who watches.
  const new({
    required this.title,
    required this.avatars,
    required this.manage,
    this.background,
    this.notification,
    super.key,
  });

  /// « Qui regarde ? ».
  final String title;

  /// An `Avatar` [avatarDiameter] units wide for each profile.
  final List<Widget> avatars;

  /// The button « Gérer les profils ».
  final Widget manage;

  /// Behind everything: a `BlurredPicture`.
  final Widget? background;

  /// A `NotificationToast`, centered at the top.
  final Widget? notification;

  /// The width of the avatars.
  static const avatarDiameter = 220.0;

  static const _titleTop = 240.0;
  static const _avatarsTop = 420.0;
  static const _avatarGap = 72.0;
  static const _manageTop = 880.0;
  static const _notificationTop = 56.0;

  @override
  Widget build(BuildContext context) {
    final column = Avatar.widthFor(avatarDiameter);
    final background = this.background;
    final notification = this.notification;
    return Stack(
      children: [
        if (background != null) Positioned.fill(child: background),
        Positioned(
          left: 0,
          right: 0,
          top: _titleTop,
          child: Semantics(
            container: true,
            header: true,
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: ScreenOneProfileText.whoTitle,
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          top: _avatarsTop,
          // Two devices of an account may bring more than one makes.
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: _avatarGap - (column - avatarDiameter),
              children: avatars,
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          top: _manageTop,
          child: Center(child: manage),
        ),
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

/// A picture very blurred, dimmed under a dark veil: the background of
/// « Qui regarde ? » (`PremierLancement.dc.html`).
///
/// The picture is read small, blurred once, and drawn enlarged: the blur
/// costs nothing as the remote moves (CLAUDE.md, « Fond préparé »), at
/// every level of effects. It fades in once ready.
class BlurredPicture extends StatefulWidget {
  /// The picture [image], blurred; the dark background alone without one.
  const new({required this.image, super.key});

  /// The picture.
  final ImageProvider? image;

  /// How wide the picture is read: a tenth of the board, which the blur
  /// leaves unseen.
  static const readWidth = 192;

  /// CSS `blur(30px)` on the board, at the size the picture is read.
  static const double _blur = 30.0 * readWidth / 1920;

  static const _opacity = 0.32;

  @override
  State<BlurredPicture> createState() => _BlurredPictureState();
}

class _BlurredPictureState extends State<BlurredPicture> {
  ui.Image? _blurred;
  ImageStream? _stream;
  ImageStreamListener? _listener;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _read();
  }

  @override
  void didUpdateWidget(BlurredPicture oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.image != oldWidget.image) _read();
  }

  @override
  void dispose() {
    _stopReading();
    _blurred?.dispose();
    super.dispose();
  }

  void _stopReading() {
    final listener = _listener;
    if (listener != null) _stream?.removeListener(listener);
    _stream = null;
    _listener = null;
  }

  void _read() {
    final image = widget.image;
    if (image == null) {
      _stopReading();
      return;
    }
    final stream = ResizeImage(
      image,
      width: BlurredPicture.readWidth,
      policy: ResizeImagePolicy.fit,
    ).resolve(createLocalImageConfiguration(context));
    if (stream.key == _stream?.key) return;
    _stopReading();
    final listener = ImageStreamListener(
      (info, _) {
        final blurred = _blur(info.image);
        info.dispose();
        if (!mounted) {
          blurred.dispose();
          return;
        }
        final old = _blurred;
        setState(() => _blurred = blurred);
        old?.dispose();
      },
      // No picture: the dark background alone, as without one.
      onError: (error, stack) {},
    );
    _stream = stream..addListener(listener);
    _listener = listener;
  }

  /// [picture] blurred, once.
  static ui.Image _blur(ui.Image picture) {
    final recorder = ui.PictureRecorder();
    Canvas(recorder).drawImage(
      picture,
      Offset.zero,
      Paint()
        ..imageFilter = ui.ImageFilter.blur(
          sigmaX: BlurredPicture._blur,
          sigmaY: BlurredPicture._blur,
          tileMode: TileMode.clamp,
        ),
    );
    final drawing = recorder.endRecording();
    final blurred = drawing.toImageSync(picture.width, picture.height);
    drawing.dispose();
    return blurred;
  }

  @override
  Widget build(BuildContext context) {
    final blurred = _blurred;
    return ExcludeSemantics(
      child: Stack(
        fit: StackFit.expand,
        children: [
          const ColoredBox(color: ScreenOneColors.background),
          AnimatedOpacity(
            opacity: blurred == null ? 0 : BlurredPicture._opacity,
            duration: ScreenOneMotion.backdrop,
            curve: ScreenOneMotion.ease,
            child: blurred == null
                ? const SizedBox.expand()
                : RawImage(image: blurred, fit: BoxFit.cover),
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                radius: 0.9,
                colors: [ScreenOneColors.clear, ScreenOneColors.background],
                stops: [0.2, 1],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
