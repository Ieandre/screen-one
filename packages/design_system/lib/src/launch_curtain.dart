import 'dart:async';

import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:screen_one_design_system/src/brand.dart';
import 'package:screen_one_design_system/src/colors.dart';
import 'package:screen_one_design_system/src/design_canvas.dart';
import 'package:screen_one_design_system/src/effects.dart';
import 'package:screen_one_design_system/src/logo_art.dart';
import 'package:screen_one_design_system/src/shapes.dart';
import 'package:screen_one_design_system/src/text.dart';
import 'package:screen_one_design_system/src/welcome.dart';

/// Where the logo of the [LaunchCurtain] goes once the first screen is
/// ready: where that screen shows its own.
enum CurtainLanding {
  /// The small logo at the top left of the main screens.
  top,

  /// The large logo of « Bienvenue » (`WelcomeLayout`).
  welcome,

  /// The first screen shows no logo: the logo of the curtain fades away.
  none;

  /// Where the logo lands on the board, the whole drawing of S¹ and the
  /// name; null for [none].
  Rect? get rect => switch (this) {
    CurtainLanding.top => _logoAt(
      ScreenOneSpace.logoTop,
      ScreenOneLogo.smallHeight,
    ),
    CurtainLanding.welcome => _logoAt(
      WelcomeLayout.logoTop,
      ScreenOneLogo.largeHeight,
    ),
    CurtainLanding.none => null,
  };

  static Rect _logoAt(double top, double height) => Rect.fromLTWH(
    ScreenOneSpace.screenMargin,
    top,
    height * LogoArt.width / LogoArt.height,
    height,
  );
}

/// What the [LaunchCurtain] says when the first screen takes long: why, and
/// how much is done.
@immutable
final class CurtainWait {
  /// [label], with [progress] from 0 to 1.
  const new({required this.label, required this.progress});

  /// Why it takes long: « Mise à jour de Screen One ».
  final String label;

  /// How much is done, from 0 to 1.
  final double progress;
}

/// What keeps the [LaunchCurtain] down: something the first screen shows is
/// not ready yet. Released once it is, or once it is gone.
abstract interface class CurtainHold {
  /// What was waited for is ready, or gone: the curtain no longer waits
  /// for it. Releasing twice does nothing.
  void release();
}

/// Sizes of the opening (`Ouverture.dc.html`), in board units unless told.
abstract final class CurtainMetrics {
  /// How tall Android draws the S of its own launch screen, in logical
  /// pixels: the curtain takes over from it with the same drawing, at the
  /// same place. Repeated in `app/android/.../drawable/splash_*.xml`.
  static const markDp = 60.5;

  /// How much larger the first screen is under the curtain: it settles
  /// into place as the curtain goes up.
  static const settle = 1.04;

  /// From the bottom of the logo to the line that fills when the opening
  /// takes long.
  static const lateGap = 75.0;

  /// The line that fills when the opening takes long.
  static const line = Size(240, 2);

  /// From the line to what it says.
  static const labelGap = 22.0;
}

/// The movements of the opening.
enum CurtainMove {
  /// The name comes out from behind the 1.
  name,

  /// The curtain goes up: the logo leaves for its place.
  lift,
}

/// The opening of the app (`Ouverture.dc.html`): the logo, alone on the
/// background, until the first screen [child] is ready; then the logo
/// glides to the place of that screen's own, [landing], while the screen
/// lights up under it.
///
/// It takes over from the launch screen of Android: S¹ alone in the
/// middle, [markHeight] tall. The name then comes out from behind the 1,
/// and the logo waits there. The name comes out once the first screen is
/// built and drawn under the curtain, or once the opening takes long:
/// built and drawn while the name moves, it would make it jerk.
///
/// The curtain goes up once:
/// - [ready] says the app has built the first screen;
/// - nothing under it holds it any longer (see [hold]): the rows being
///   read, the pictures being loaded. Pictures are waited for
///   [ScreenOneMotion.curtainPictureWait] at most.
///
/// When the opening takes long and the app knows why, the curtain says so,
/// with how much is done: [wait].
///
/// The opening may be heard: [onMove] is told each movement about to start.
///
/// While the curtain is down, the remote does nothing: the screen is not
/// seen yet. As it goes up, the screen answers, and a press ends the
/// movement at once. Without animations (accessibility), the logo and the
/// curtain fade away; with light effects, the screen does not settle.
class LaunchCurtain extends StatefulWidget {
  /// The opening of [child], whose logo lies at [landing].
  const new({
    required this.name,
    required this.landing,
    required this.ready,
    required this.child,
    this.markHeight = ScreenOneLogo.largeHeight,
    this.wait,
    this.onMove,
    super.key,
  });

  /// The name of the app, read out in place of the logo.
  final String name;

  /// Where the first screen shows its logo.
  final CurtainLanding landing;

  /// The app has built the first screen.
  final bool ready;

  /// The screens of the app.
  final Widget child;

  /// How tall the S of the logo is at first: as Android drew it on its
  /// launch screen (see [markHeightFor]).
  final double markHeight;

  /// Why the opening takes long, if the app knows.
  final CurtainWait? wait;

  /// Called as a movement is about to start; it starts after the time
  /// returned, for a sound to be heard with it. Never called without
  /// animations.
  final Duration Function(CurtainMove move)? onMove;

  /// The logo of the curtain, for the tests.
  @visibleForTesting
  static const logoKey = Key('launch-curtain-logo');

  /// [markHeight] on a screen [screenWidth] logical pixels wide: as tall as
  /// the S of Android's launch screen, [CurtainMetrics.markDp].
  static double markHeightFor(double screenWidth) =>
      CurtainMetrics.markDp * DesignCanvas.width / screenWidth;

  /// Keeps the curtain above [context] down until the hold is released;
  /// [picture] for a picture being loaded, waited for a moment only.
  ///
  /// Null without a curtain, or once it goes up: nothing to hold.
  static CurtainHold? hold(BuildContext context, {bool picture = false}) =>
      context.getInheritedWidgetOfExactType<_CurtainScope>()?.curtain._hold(
        picture: picture,
      );

  /// Whether a logo at [context] is covered by the logo of the curtain,
  /// that has not reached its place yet: it is not drawn until then.
  static bool coversLogo(BuildContext context) => isOpening(context);

  /// Whether the opening above [context] is not over: the screen is
  /// covered, or its logo has not reached its place yet. What moves for
  /// nothing waits until then (a skeleton breathing under the curtain).
  static bool isOpening(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<_CurtainScope>();
    return scope != null && !scope.landed;
  }

  @override
  State<LaunchCurtain> createState() => _LaunchCurtainState();
}

final class _Hold implements CurtainHold {
  new(this._curtain, {required this.picture});

  final _LaunchCurtainState _curtain;

  /// A picture: waited for a moment only.
  final bool picture;

  @override
  void release() => _curtain._released(this);
}

class _CurtainScope extends InheritedWidget {
  const new({
    required this.curtain,
    required this.landed,
    required super.child,
  });

  final _LaunchCurtainState curtain;

  /// The logo of the curtain is in place: the screen's own shows.
  final bool landed;

  @override
  bool updateShouldNotify(_CurtainScope oldWidget) =>
      landed != oldWidget.landed;
}

class _LaunchCurtainState extends State<LaunchCurtain>
    with TickerProviderStateMixin {
  /// The name coming out from behind the 1.
  late final _name = AnimationController(
    vsync: this,
    duration: ScreenOneMotion.curtainName,
  );

  /// The curtain going up.
  late final _lift = AnimationController(
    vsync: this,
    duration: ScreenOneMotion.curtainLift,
  );

  /// What the curtain says when the opening takes long, fading in.
  late final _late = AnimationController(
    vsync: this,
    duration: ScreenOneMotion.curtainLateFade,
  );

  /// How much the line under the logo shows done.
  late final _progress = AnimationController(
    vsync: this,
    duration: ScreenOneMotion.curtainProgress,
  );

  late final Listenable _moving = Listenable.merge([
    _name,
    _lift,
    _late,
    _progress,
  ]);

  final _holds = <_Hold>{};

  /// Ends the wait for the pictures.
  Timer? _pictureWait;

  /// Tells the opening takes long.
  Timer? _lateTimer;
  var _isLate = false;

  var _lifting = false;
  var _landed = false;
  var _checking = false;
  var _nameStarted = false;
  var _goingUp = false;

  /// The curtain is about to go up: nothing holds it any longer.
  var _leaving = false;

  /// The frames waited for the screen just built to be drawn, and for the
  /// graphics chip to catch up and speed up: see [_onceDrawn]. What is
  /// just built is often drawn the frame after (it fades in from nothing),
  /// and the chip, idle while the curtain was still, is slow at first.
  static const _framesToDraw = 4;

  /// Animations are turned off on the device.
  var _still = false;

  static final _nameCurve = CurveTween(curve: ScreenOneMotion.curve);
  static final _nameFade = CurveTween(
    curve: Interval(
      0,
      _share(ScreenOneMotion.curtainNameFade, ScreenOneMotion.curtainName),
      curve: ScreenOneMotion.ease,
    ),
  );
  static final _glide = CurveTween(
    curve: Interval(
      0,
      _share(ScreenOneMotion.curtainGlide, ScreenOneMotion.curtainLift),
      curve: ScreenOneMotion.curtainGlideCurve,
    ),
  );
  static final _veil = CurveTween(
    curve: Interval(
      0,
      _share(ScreenOneMotion.curtainVeil, ScreenOneMotion.curtainLift),
      curve: ScreenOneMotion.ease,
    ),
  );
  static final _lateGone = CurveTween(
    curve: Interval(
      0,
      _share(ScreenOneMotion.fade, ScreenOneMotion.curtainLift),
      curve: ScreenOneMotion.ease,
    ),
  );
  static final _settle = CurveTween(curve: ScreenOneMotion.curve);

  static double _share(Duration part, Duration whole) =>
      part.inMicroseconds / whole.inMicroseconds;

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addEarlyKeyEventHandler(_onKey);
    _name.addStatusListener((status) {
      if (status.isCompleted) _scheduleCheck();
    });
    _lift.addStatusListener((status) {
      if (status.isCompleted) _land();
    });
    _lateTimer = Timer(ScreenOneMotion.curtainLate, () {
      _isLate = true;
      _nameComesOut();
      _followWait();
    });
    // The first frame shows S¹ alone, as Android did: the name comes out
    // once the first screen is ready.
    _scheduleCheck();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _still = MediaQuery.disableAnimationsOf(context);
  }

  @override
  void didUpdateWidget(LaunchCurtain oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.ready != oldWidget.ready) _scheduleCheck();
    if (widget.wait != oldWidget.wait) _followWait();
  }

  @override
  void dispose() {
    FocusManager.instance.removeEarlyKeyEventHandler(_onKey);
    _pictureWait?.cancel();
    _lateTimer?.cancel();
    _name.dispose();
    _lift.dispose();
    _late.dispose();
    _progress.dispose();
    super.dispose();
  }

  CurtainHold? _hold({required bool picture}) {
    if (_leaving) return null;
    final hold = _Hold(this, picture: picture);
    _holds.add(hold);
    return hold;
  }

  void _released(_Hold hold) {
    if (_holds.remove(hold)) _scheduleCheck();
  }

  /// Looks again at the end of the frame: what is built in it may hold the
  /// curtain.
  void _scheduleCheck() {
    if (_checking || _leaving) return;
    _checking = true;
    SchedulerBinding.instance
      ..addPostFrameCallback((_) {
        _checking = false;
        _check();
      })
      ..ensureVisualUpdate();
  }

  void _check() {
    if (!mounted || _leaving) return;
    final waiting = !widget.ready || _holds.any((hold) => !hold.picture);
    if (!waiting) _nameComesOut();
    if (waiting || !_name.isCompleted) {
      _pictureWait?.cancel();
      _pictureWait = null;
      return;
    }
    if (_holds.isEmpty) {
      _goUpOnceDrawn();
    } else {
      _pictureWait ??= Timer(ScreenOneMotion.curtainPictureWait, _goUp);
    }
  }

  /// The name comes out from behind the 1, once, a few frames later: once
  /// the screen as it is is drawn. The first drawing of a screen is long
  /// (its letters, its pictures): the name does not wait behind it.
  void _nameComesOut() {
    if (!mounted || _nameStarted) return;
    _nameStarted = true;
    if (_still) {
      _name.value = 1;
      return;
    }
    _onceDrawn(() {
      _move(CurtainMove.name, () => _name.forward().ignore());
    });
  }

  /// The curtain goes up once the screen, as just built, is drawn. What
  /// comes in last (the rows, the pictures) is drawn for the first time,
  /// which is long: the logo does not glide behind that drawing.
  void _goUpOnceDrawn() {
    if (_goingUp) return;
    _goingUp = true;
    _onceDrawn(() {
      _goingUp = false;
      if (_holds.isEmpty) {
        _goUp();
      } else {
        _scheduleCheck();
      }
    });
  }

  /// Calls [then] once the frame just built is drawn: a frame is drawn
  /// while the next one is built, and the one after waits for that drawing
  /// to end.
  void _onceDrawn(VoidCallback then) {
    var frames = _framesToDraw;
    void next(Duration _) {
      if (!mounted || _leaving) return;
      if (--frames > 0) {
        SchedulerBinding.instance
          ..addPostFrameCallback(next)
          ..scheduleFrame();
      } else {
        then();
      }
    }

    SchedulerBinding.instance
      ..addPostFrameCallback(next)
      ..scheduleFrame();
  }

  void _goUp() {
    if (!mounted || _leaving) return;
    _leaving = true;
    _pictureWait?.cancel();
    _lateTimer?.cancel();
    _holds.clear();
    _lift.duration = _still
        ? ScreenOneMotion.fade
        : ScreenOneMotion.curtainLift;
    _move(CurtainMove.lift, () {
      setState(() => _lifting = true);
      _lift.forward();
    });
  }

  /// Starts [move] with [start], after the time its sound asks for. Frames
  /// go on meanwhile: the graphics chip, left idle, would be slow again
  /// (see [_onceDrawn]).
  void _move(CurtainMove move, VoidCallback start) {
    final lead = _still
        ? Duration.zero
        : widget.onMove?.call(move) ?? Duration.zero;
    if (lead <= Duration.zero) return start();
    Duration? since;
    void next(Duration now) {
      if (!mounted) return;
      if (now - (since ??= now) >= lead) return start();
      SchedulerBinding.instance.scheduleFrameCallback(next);
    }

    SchedulerBinding.instance.scheduleFrameCallback(next);
  }

  void _land() {
    if (_landed) return;
    FocusManager.instance.removeEarlyKeyEventHandler(_onKey);
    setState(() => _landed = true);
  }

  /// Shows what the curtain says when the opening takes long, and how much
  /// is done.
  void _followWait() {
    if (!mounted) return;
    final wait = widget.wait;
    if (wait == null || !_isLate || _lifting) {
      if (wait == null) _late.reverse();
      return;
    }
    _late.forward();
    _progress.animateTo(wait.progress.clamp(0, 1));
  }

  /// Down, the curtain keeps the keys: the screen is not seen yet. Going
  /// up, a press ends the movement, and goes on to the screen.
  KeyEventResult _onKey(KeyEvent event) {
    if (!_lifting) return KeyEventResult.handled;
    if (event is KeyDownEvent && !_landed) _lift.value = 1;
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    // The screen settles as the curtain goes up; down, it is hidden, and
    // drawn as it is.
    final settles =
        !_still &&
        _lifting &&
        !_landed &&
        Effects.of(context) == EffectsLevel.full;
    return _CurtainScope(
      curtain: this,
      landed: _landed,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ExcludeSemantics(
            excluding: !_lifting,
            child: AnimatedBuilder(
              animation: _lift,
              builder: (context, screens) => Transform.scale(
                scale: settles
                    ? 1 +
                          (CurtainMetrics.settle - 1) *
                              (1 - _settle.evaluate(_lift))
                    : 1,
                // Drawn once at its own size, then scaled as a picture: drawn
                // at a new scale on each frame, its letters would be drawn
                // again each time (see `whileGrowing`).
                filterQuality: settles ? FilterQuality.medium : null,
                child: screens,
              ),
              child: RepaintBoundary(child: widget.child),
            ),
          ),
          if (!_landed)
            IgnorePointer(
              ignoring: _lifting,
              child: ExcludeSemantics(
                excluding: _lifting,
                child: Semantics(
                  container: true,
                  label: widget.name,
                  child: LayoutBuilder(
                    builder: (context, constraints) => AnimatedBuilder(
                      animation: _moving,
                      builder: (context, _) => _curtain(constraints.biggest),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// The curtain on a screen of [size]: the background, the logo, and what
  /// it says when the opening takes long.
  Widget _curtain(Size size) {
    final center = size.center(Offset.zero);
    Rect inMiddle(double height, double shown) {
      final scale = height / LogoArt.height;
      return Rect.fromLTWH(
        center.dx - shown * scale / 2,
        center.dy - height / 2,
        LogoArt.width * scale,
        height,
      );
    }

    final mark = inMiddle(widget.markHeight, LogoArt.symbolWidth);
    final lockup = inMiddle(ScreenOneLogo.largeHeight, LogoArt.width);
    final landing = _still ? null : widget.landing.rect;
    final lift = _lift.view;
    var logo = Rect.lerp(mark, lockup, _nameCurve.evaluate(_name))!;
    if (landing != null) {
      logo = Rect.lerp(logo, landing, _glide.evaluate(lift))!;
    }
    final veil = _still ? lift.value : _veil.evaluate(lift);
    final wait = widget.wait;
    final late = _late.value * (1 - _lateGone.evaluate(lift));
    return Stack(
      children: [
        Positioned.fill(
          child: ColoredBox(
            color: ScreenOneColors.background.withValues(alpha: 1 - veil),
          ),
        ),
        Positioned.fromRect(
          rect: logo,
          child: CustomPaint(
            key: LaunchCurtain.logoKey,
            painter: _CurtainLogo(
              nameOut: _nameCurve.evaluate(_name),
              nameOpacity: _nameFade.evaluate(_name),
              opacity: landing == null ? 1 - veil : 1,
            ),
          ),
        ),
        if (wait != null && late > 0) ...[
          Positioned(
            left: center.dx - CurtainMetrics.line.width / 2,
            top: lockup.bottom + CurtainMetrics.lateGap,
            child: Opacity(
              opacity: late,
              child: _Line(done: _progress.value),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            top:
                lockup.bottom +
                CurtainMetrics.lateGap +
                CurtainMetrics.line.height +
                CurtainMetrics.labelGap,
            child: Opacity(
              opacity: late,
              child: Text(
                wait.label,
                textAlign: TextAlign.center,
                style: ScreenOneText.secondary,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// The logo of the curtain, the name out as far as [nameOut] says.
class _CurtainLogo extends CustomPainter {
  const new({
    required this.nameOut,
    required this.nameOpacity,
    required this.opacity,
  });

  final double nameOut;
  final double nameOpacity;
  final double opacity;

  @override
  void paint(Canvas canvas, Size size) => paintLogo(
    canvas,
    size.height,
    material: size.height >= ScreenOneLogo.materialMinHeight,
    nameOut: nameOut,
    nameOpacity: nameOpacity,
    opacity: opacity,
  );

  @override
  bool shouldRepaint(_CurtainLogo oldDelegate) =>
      nameOut != oldDelegate.nameOut ||
      nameOpacity != oldDelegate.nameOpacity ||
      opacity != oldDelegate.opacity;
}

/// The thin line under the logo, filled as far as [done] says.
class _Line extends StatelessWidget {
  const new({required this.done});

  final double done;

  static const _radius = BorderRadius.all(Radius.circular(1));

  @override
  Widget build(BuildContext context) => SizedBox.fromSize(
    size: CurtainMetrics.line,
    child: DecoratedBox(
      decoration: const BoxDecoration(
        color: ScreenOneColors.thinTrack,
        borderRadius: _radius,
      ),
      child: Align(
        alignment: Alignment.centerLeft,
        widthFactor: 1,
        child: FractionallySizedBox(
          widthFactor: done,
          heightFactor: 1,
          child: const DecoratedBox(
            decoration: BoxDecoration(
              color: ScreenOneColors.champagne,
              borderRadius: _radius,
            ),
          ),
        ),
      ),
    ),
  );
}
