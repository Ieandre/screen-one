import 'dart:async';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:screen_one_design_system/src/badges.dart';
import 'package:screen_one_design_system/src/colors.dart';
import 'package:screen_one_design_system/src/effects.dart';
import 'package:screen_one_design_system/src/icons/icons.dart';
import 'package:screen_one_design_system/src/launch_curtain.dart';
import 'package:screen_one_design_system/src/missing_pictures.dart';
import 'package:screen_one_design_system/src/pictures.dart';
import 'package:screen_one_design_system/src/pointer.dart';
import 'package:screen_one_design_system/src/selectable.dart';
import 'package:screen_one_design_system/src/shapes.dart';
import 'package:screen_one_design_system/src/skeleton.dart';
import 'package:screen_one_design_system/src/text.dart';

/// The screens that show a title at a time on its backdrop, above rows of
/// cards: the home, Films and Séries (`DirectionB.dc.html`,
/// `Catalogue.dc.html`).
///
/// Its parts, from back to front: [TitleBackdrop], the [ShowcaseHero] of
/// the title selected, the [ShowcaseRows].
abstract final class ShowcaseMetrics {
  /// From the top of the screen to the banner.
  static const heroTop = 170.0;

  /// The width of the banner.
  static const heroWidth = 900.0;

  /// The room of the logo of a title, in the banner.
  static const heroLogo = Size(720, 220);

  /// The area of the logo of a title in the banner, so that a wide logo
  /// and a square one weigh the same.
  static const heroLogoArea = 140000.0;

  /// Between the parts of the banner.
  static const heroGap = 22.0;

  /// The widest the summary of the banner goes.
  static const overviewWidth = 820.0;

  /// The width of the progress bar of the banner.
  static const progressWidth = 240.0;

  /// The height of the progress bar of the banner.
  static const progressHeight = 5.0;

  /// Between the progress bar of the banner and its text.
  static const progressGap = 18.0;

  /// Between the rating and the rest of the line of the banner.
  static const infoGap = 14.0;

  /// After the rating, in the line of the banner.
  static const ratingAfter = 8.0;

  /// From the top of the screen to the title of the row selected.
  static const rowsTop = 660.0;

  /// From one row to the next.
  static const rowStep = 380.0;

  /// A card of the rows.
  static const card = Size(448, 252);

  /// Between two cards.
  static const cardGap = 28.0;

  /// From one card to the next.
  static const cardStep = 476.0;

  /// How far up a selected card steps.
  static const cardLift = 14.0;

  /// The room of the logo of a title on its card.
  static const cardLogo = Size(300, 82);

  /// The area of the logo of a title on its card.
  static const cardLogoArea = 13000.0;

  /// From the left of a card to its logo.
  static const cardLogoLeft = 22.0;

  /// The room of the name of a title on its card; [cardNameByPoster] when
  /// its poster is on the right.
  static const cardName = Size(404, 172);

  /// See [cardName].
  static const cardNameByPoster = Size(320, 172);

  /// From the bottom of a card to its logo; [cardLogoAboveBar] when it has
  /// a progress bar.
  static const cardLogoBottom = 24.0;

  /// See [cardLogoBottom].
  static const cardLogoAboveBar = 40.0;

  /// How much the next row shows, and the row selected while the menu is
  /// in use.
  static const nextRowShown = 0.42;

  /// See [nextRowShown].
  static const rowUnderMenuShown = 0.55;

  /// How far, above its place, a banner going away ends.
  static const heroRise = 12.0;
}

/// The backdrop of a title, on the whole screen: its picture under veils
/// that keep the text readable, slowly zooming in and out, and fading from
/// one title to the next.
///
/// The picture and its veils are drawn once into one image, at the size
/// the picture was decoded (CLAUDE.md, « Fond préparé »): the zoom then
/// moves that image alone. With light effects, it does not zoom.
///
/// Until the first picture is ready, the background is plain; without one,
/// or if it cannot be loaded, it is the [ground], if any.
class TitleBackdrop extends StatefulWidget {
  /// The backdrop showing [image].
  const new({required this.image, this.ground, super.key});

  /// The backdrop of the title, or a [PosterScene]; null for none.
  final ImageProvider? image;

  /// The color of a title without any picture; null for a plain background.
  final TitleGround? ground;

  @override
  State<TitleBackdrop> createState() => _TitleBackdropState();
}

class _TitleBackdropState extends State<TitleBackdrop>
    with TickerProviderStateMixin {
  late final _zoom = AnimationController(
    vsync: this,
    duration: ScreenOneMotion.titleBackdropZoom,
  );

  late final Animation<double> _zoomCurve = CurvedAnimation(
    parent: _zoom,
    curve: ScreenOneMotion.easeInOut,
  );

  /// The prepared images, the last one in front, fading in.
  final _layers = <_BackdropLayer>[];

  ImageStream? _stream;
  ImageStreamListener? _listener;

  /// The image asked for, and the size it was asked at.
  ImageProvider? _asked;
  Size? _askedAt;

  /// The ground shown in place of the image, if any.
  TitleGround? _grounded;

  /// Fades the last backdrop out when the next picture is late: it would
  /// lie under the text of another title.
  Timer? _late;

  /// Keeps the opening of the app until the first picture shows.
  CurtainHold? _opening;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _zoomFollowsEffects();
    _load();
  }

  @override
  void didUpdateWidget(TitleBackdrop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.image != oldWidget.image || widget.ground != oldWidget.ground) {
      _load();
    }
  }

  @override
  void dispose() {
    _opening?.release();
    _stopListening();
    for (final layer in _layers) {
      layer.dispose();
    }
    _zoom.dispose();
    super.dispose();
  }

  /// Zooms while a picture is shown, with full effects only: without one,
  /// nothing moves, and no frame is drawn for it.
  void _zoomFollowsEffects() {
    final pictured = _layers.any((layer) => layer.moves);
    if (pictured && Effects.of(context) == EffectsLevel.full) {
      if (!_zoom.isAnimating) _zoom.repeat(reverse: true);
    } else {
      _zoom
        ..stop()
        ..value = 0;
    }
  }

  void _load() {
    final image = widget.image;
    final screen =
        MediaQuery.sizeOf(context) * MediaQuery.devicePixelRatioOf(context);
    if (image == _asked &&
        screen == _askedAt &&
        (image != null || widget.ground == _grounded)) {
      return;
    }
    _asked = image;
    _askedAt = screen;
    _stopListening();
    if (image == null) {
      _showGround();
      return;
    }
    _grounded = null;
    // Never decoded larger than the screen, nor larger than it is.
    final resized = ResizeImage(
      image,
      width: screen.width.ceil(),
      height: screen.height.ceil(),
      policy: ResizeImagePolicy.fit,
    );
    final stream = resized.resolve(createLocalImageConfiguration(context));
    var arrived = false;
    final listener = ImageStreamListener(
      (info, _) {
        if (_asked != image) return;
        arrived = true;
        _late?.cancel();
        final picture = info.image.clone();
        info.dispose();
        _show(
          _prepare(
            picture,
            side: image is PosterScene ? PosterScene.sideVeil : 1,
          ),
        );
        picture.dispose();
      },
      onError: (error, stack) {
        FlutterError.reportError(
          FlutterErrorDetails(
            exception: error,
            stack: stack,
            library: 'screen_one_design_system',
            context: ErrorDescription('while loading the backdrop of a title'),
          ),
        );
        arrived = true;
        _late?.cancel();
        if (_asked == image) _showGround();
      },
    );
    _stream = stream..addListener(listener);
    _listener = listener;
    if (!arrived && _layers.every((layer) => layer.image == null)) {
      _opening ??= LaunchCurtain.hold(context, picture: true);
    }
    if (!arrived && (_layers.lastOrNull?.image != null)) {
      _late = Timer(ScreenOneMotion.backdropWait, () {
        if (_asked == image) _show(null);
      });
    }
  }

  void _stopListening() {
    _late?.cancel();
    _late = null;
    final listener = _listener;
    if (listener != null) _stream?.removeListener(listener);
    _stream = null;
    _listener = null;
  }

  /// Shows the ground of the title, still, in place of its picture; the
  /// plain background without one.
  void _showGround() {
    final ground = _grounded = widget.ground;
    _show(
      ground == null ? null : _veiled(_groundSize, ground.paintScreen, side: 0),
      moves: false,
    );
  }

  /// The size a ground is drawn at: the one of a backdrop.
  static const _groundSize = Size(1280, 720);

  /// [picture] under the veils, the one on the left at [side] of its
  /// strength, in one image of its size.
  static ui.Image _prepare(ui.Image picture, {required double side}) => _veiled(
    Size(picture.width.toDouble(), picture.height.toDouble()),
    (canvas, _) => canvas.drawImage(picture, Offset.zero, Paint()),
    side: side,
  );

  /// What [draw] draws, [size] large, under the veils. Each veil is drawn
  /// only where it shows.
  static ui.Image _veiled(
    Size size,
    void Function(Canvas canvas, Rect rect) draw, {
    required double side,
  }) {
    final rect = Offset.zero & size;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    draw(canvas, rect);
    for (final veil in [if (side > 0) _sideVeil(side), ..._veils]) {
      canvas.drawRect(
        veil.reach(rect),
        Paint()..shader = veil.gradient.createShader(rect),
      );
    }
    final drawing = recorder.endRecording();
    final image = drawing.toImageSync(size.width.round(), size.height.round());
    drawing.dispose();
    return image;
  }

  /// Puts [image] in front, fading in; the layers it covers go once it is
  /// in.
  void _show(ui.Image? image, {bool moves = true}) {
    _opening?.release();
    _opening = null;
    if (!mounted) {
      image?.dispose();
      return;
    }
    _flatten();
    final fade = AnimationController(
      vsync: this,
      duration: ScreenOneMotion.titleBackdrop,
    );
    final layer = _BackdropLayer(image, fade, moves: moves);
    setState(() => _layers.add(layer));
    _zoomFollowsEffects();
    fade.forward().whenCompleteOrCancel(() {
      if (!mounted || !_layers.contains(layer)) return;
      final covered = _layers.sublist(0, _layers.indexOf(layer));
      if (covered.isEmpty) return;
      setState(() => _layers.removeRange(0, covered.length));
      for (final old in covered) {
        old.dispose();
      }
      _zoomFollowsEffects();
    });
  }

  /// Draws what shows in one picture, when a picture is still fading in:
  /// the next one comes over two pictures at most, not over every one still
  /// fading in, as it does when the titles go by quickly (CLAUDE.md,
  /// « Performance »). The picture, of the shape of the screen, is zoomed as
  /// the others: nothing changes on the screen.
  void _flatten() {
    if (_layers.length < 2) return;
    final screen = _askedAt;
    final widest = _layers.fold(
      0,
      (widest, layer) => max(widest, layer.image?.width ?? 0),
    );
    ui.Image? flat;
    if (screen != null && !screen.isEmpty && widest > 0) {
      final size = Size(
        widest.toDouble(),
        (widest * screen.height / screen.width).roundToDouble(),
      );
      final rect = Offset.zero & size;
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder)
        ..drawRect(rect, Paint()..color = ScreenOneColors.background);
      for (final layer in _layers) {
        final opacity = layer.fade.value;
        final image = layer.image;
        if (opacity == 0) continue;
        if (image == null) {
          canvas.drawRect(
            rect,
            Paint()
              ..color = ScreenOneColors.background.withValues(
                alpha: ScreenOneColors.background.a * opacity,
              ),
          );
        } else {
          paintImage(
            canvas: canvas,
            rect: rect,
            image: image,
            fit: BoxFit.cover,
            opacity: opacity,
          );
        }
      }
      final drawing = recorder.endRecording();
      flat = drawing.toImageSync(size.width.toInt(), size.height.toInt());
      drawing.dispose();
    }
    final covered = List.of(_layers);
    _layers
      ..clear()
      ..add(
        _BackdropLayer(
          flat,
          AnimationController(
            vsync: this,
            duration: ScreenOneMotion.titleBackdrop,
            value: 1,
          ),
        ),
      );
    for (final old in covered) {
      old.dispose();
    }
  }

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: ScreenOneColors.background,
    child: Stack(
      fit: StackFit.expand,
      children: [
        for (final layer in _layers)
          if (layer.image case final image?)
            FadeTransition(
              key: ObjectKey(layer),
              opacity: layer.fade,
              child: layer.moves
                  ? _Zoomed(
                      zoom: _zoomCurve,
                      child: RawImage(image: image, fit: BoxFit.cover),
                    )
                  : RawImage(image: image, fit: BoxFit.cover),
            )
          else
            FadeTransition(
              key: ObjectKey(layer),
              opacity: layer.fade,
              child: const ColoredBox(color: ScreenOneColors.background),
            ),
      ],
    ),
  );

  /// The veil of the mockups from the left, at [strength].
  static _Veil _sideVeil(double strength) => _Veil(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    stops: const [0, 0.26, 0.52, 0.66],
    opacities: [
      for (final opacity in const [0.9, 0.66, 0.18, 0.0]) opacity * strength,
    ],
  );

  /// The other veils of the mockups: from the bottom, from the top.
  static const List<_Veil> _veils = [
    _Veil(
      begin: Alignment.bottomCenter,
      end: Alignment.topCenter,
      stops: [0, 0.26, 0.48, 0.6],
      opacities: [0.97, 0.82, 0.25, 0],
    ),
    _Veil(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      stops: [0, 0.18],
      opacities: [0.6, 0],
    ),
  ];
}

/// A veil of the mockups: from one side to the other, a gradient of the veil
/// color, clear from its last stop on.
@immutable
final class _Veil {
  const new({
    required this.begin,
    required this.end,
    required this.stops,
    required this.opacities,
  });

  /// The side it comes from.
  final Alignment begin;

  /// The opposite side.
  final Alignment end;

  /// Where its opacities are, from [begin] (0) to [end] (1).
  final List<double> stops;

  /// Its opacity at each stop, the last one 0.
  final List<double> opacities;

  Gradient get gradient => LinearGradient(
    begin: begin,
    end: end,
    stops: stops,
    colors: [
      for (final opacity in opacities)
        ScreenOneColors.veil.withValues(alpha: opacity),
    ],
  );

  /// The part of [rect] it darkens: from its side to its last stop.
  Rect reach(Rect rect) {
    assert(opacities.last == 0, 'A veil is clear at its last stop.');
    final from = begin.withinRect(rect);
    final to = Offset.lerp(from, end.withinRect(rect), stops.last)!;
    return from.dy == to.dy
        ? Rect.fromLTRB(
            min(from.dx, to.dx),
            rect.top,
            max(from.dx, to.dx),
            rect.bottom,
          )
        : Rect.fromLTRB(
            rect.left,
            min(from.dy, to.dy),
            rect.right,
            max(from.dy, to.dy),
          );
  }
}

final class _BackdropLayer {
  new(this.image, this.fade, {bool moves = true})
    : moves = moves && image != null;

  final ui.Image? image;
  final AnimationController fade;

  /// Whether it zooms: a picture does, a color does not.
  final bool moves;

  void dispose() {
    fade.dispose();
    image?.dispose();
  }
}

/// [child], slowly zoomed as the mockups do: from its size to 106 %, a
/// little up and to the left.
class _Zoomed extends AnimatedWidget {
  const new({required Animation<double> zoom, required this.child})
    : super(listenable: zoom);

  final Widget child;

  static const _scale = 0.06;
  static const _shift = Offset(-0.01, -0.006);

  @override
  Widget build(BuildContext context) {
    final t = (listenable as Animation<double>).value;
    final size = MediaQuery.sizeOf(context);
    final scale = 1 + _scale * t;
    return Transform(
      alignment: Alignment.center,
      transform: Matrix4.translationValues(
        _shift.dx * size.width * t,
        _shift.dy * size.height * t,
        0,
      )..multiply(Matrix4.diagonal3Values(scale, scale, 1)),
      child: child,
    );
  }
}

/// In place of the banner, when there is no title to show: why, and what
/// to do.
class ShowcaseMessage extends StatelessWidget {
  /// [title], then [text] under it.
  const new({required this.title, required this.text, super.key});

  /// What it says first: « Votre catalogue arrive ».
  final String title;

  /// What comes, or what to do.
  final String text;

  static const _gap = 18.0;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: SizedBox(
      width: ShowcaseMetrics.heroWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        spacing: _gap,
        children: [
          Text(title, style: ScreenOneShowcaseText.messageTitle),
          Text(text, style: ScreenOneShowcaseText.messageText),
        ],
      ),
    ),
  );
}

/// The banner of the title selected: its logo, its rating and its line of
/// details, its summary, and how far it was watched.
class ShowcaseHero extends StatelessWidget {
  /// The banner of [title].
  const new({
    required this.title,
    this.logo,
    this.rating,
    this.info = '',
    this.badges = const [],
    this.overview = '',
    this.progress,
    this.progressLabel = '',
    this.live = false,
    super.key,
  });

  /// The name of the title, in place of its logo when it has none.
  final String title;

  /// The title is a programme on air: its name is written as it is, not
  /// composed as a logo.
  final bool live;

  /// Its logo, if any.
  final ImageProvider? logo;

  /// Its rating, if shown: « 8,0 ».
  final String? rating;

  /// After the rating: « 2026 · Drame, Aventure · 2 h 30 ».
  final String info;

  /// The badges of its version: « 4K », « FR ».
  final List<String> badges;

  /// Its summary, on three lines at most.
  final String overview;

  /// How far it was watched, from 0 to 1, if started.
  final double? progress;

  /// After the progress bar: « S2 · É4 · Il reste 23 min ».
  final String progressLabel;

  @override
  Widget build(BuildContext context) {
    final rating = this.rating;
    final progress = this.progress;
    final name = live
        ? Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: ScreenOneShowcaseText.heroTitle,
          )
        : TitleName(
            title,
            place: TitleNamePlace.hero,
            room: Size(
              ShowcaseMetrics.heroWidth,
              ShowcaseMetrics.heroLogo.height,
            ),
          );
    return SizedBox(
      width: ShowcaseMetrics.heroWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        spacing: ShowcaseMetrics.heroGap,
        children: [
          SizedBox(
            height: ShowcaseMetrics.heroLogo.height,
            child: Align(
              alignment: Alignment.bottomLeft,
              child: EvenLogo(
                logo: logo,
                bounds: ShowcaseMetrics.heroLogo,
                area: ShowcaseMetrics.heroLogoArea,
                overDark: true,
                fallback: name,
              ),
            ),
          ),
          if (rating != null || info.isNotEmpty || badges.isNotEmpty)
            Row(
              spacing: ShowcaseMetrics.infoGap,
              children: [
                if (rating != null)
                  Padding(
                    padding: const EdgeInsets.only(
                      right: ShowcaseMetrics.ratingAfter,
                    ),
                    child: RatingLine(score: rating),
                  ),
                if (info.isNotEmpty)
                  Flexible(
                    child: Text(
                      info,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: ScreenOneShowcaseText.heroInfo,
                    ),
                  ),
                if (badges.isNotEmpty) VersionBadges(badges),
              ],
            ),
          if (overview.isNotEmpty)
            ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: ShowcaseMetrics.overviewWidth,
              ),
              child: Text(
                overview,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: ScreenOneShowcaseText.heroOverview,
              ),
            ),
          if (progress != null)
            Row(
              spacing: ShowcaseMetrics.progressGap,
              children: [
                _ProgressBar(progress.clamp(0, 1)),
                Flexible(
                  child: Text(
                    progressLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: ScreenOneShowcaseText.heroProgress,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _ProgressBar extends StatelessWidget {
  const new(this.progress);

  final double progress;

  static const _radius = BorderRadius.all(
    Radius.circular(ShowcaseMetrics.progressHeight / 2),
  );

  @override
  Widget build(BuildContext context) => Container(
    width: ShowcaseMetrics.progressWidth,
    height: ShowcaseMetrics.progressHeight,
    alignment: Alignment.centerLeft,
    decoration: const BoxDecoration(
      color: ScreenOneColors.heroProgressTrack,
      borderRadius: _radius,
    ),
    child: FractionallySizedBox(
      widthFactor: progress,
      heightFactor: 1,
      child: const DecoratedBox(
        decoration: BoxDecoration(
          color: ScreenOneColors.champagne,
          borderRadius: _radius,
        ),
      ),
    ),
  );
}

/// The banner of the title selected, fading from one title to the next:
/// the old one fades out going up, the new one, after a while, fades in
/// coming down.
///
/// While it comes or leaves, a banner is drawn once into a picture, which
/// fades and moves: fading the banner as it is would draw it apart, then
/// lay it over the screen, at each frame (CLAUDE.md, « Performance »).
class ShowcaseHeroSwitch extends StatelessWidget {
  /// Shows [child], the banner of the title [id].
  const new({required this.id, required this.child, super.key});

  /// The title of the banner: when it changes, the banners switch.
  final Object id;

  /// The banner.
  final Widget child;

  static final Duration _total =
      ScreenOneMotion.heroWait + ScreenOneMotion.heroMove;

  static double _at(Duration time) =>
      time.inMicroseconds / _total.inMicroseconds;

  static final Curve _fade = Interval(
    _at(ScreenOneMotion.heroWait),
    _at(ScreenOneMotion.heroWait + ScreenOneMotion.heroFade),
    curve: ScreenOneMotion.ease,
  );

  static final Curve _move = Interval(
    _at(ScreenOneMotion.heroWait),
    1,
    curve: ScreenOneMotion.curve,
  );

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: _total,
    reverseDuration: ScreenOneMotion.heroLeave,
    layoutBuilder: (current, previous) =>
        Stack(alignment: Alignment.topLeft, children: [...previous, ?current]),
    transitionBuilder: (child, animation) =>
        _SwitchingHero(animation: animation, child: child),
    child: KeyedSubtree(key: ValueKey(id), child: child),
  );
}

/// A banner coming or leaving as [animation] goes, drawn once into a
/// picture meanwhile.
class _SwitchingHero extends StatefulWidget {
  const new({required this.animation, required this.child});

  final Animation<double> animation;
  final Widget child;

  /// How far around the banner the shadows of its text reach: three times
  /// their blur, past which they can no longer be seen. The picture takes
  /// them in.
  static final double _shadowReach = [
    for (final shadow
        in ScreenOneShowcaseText.heroOverview.shadows ?? const <Shadow>[])
      shadow.offset.distance +
          3 * Shadow.convertRadiusToSigma(shadow.blurRadius),
  ].fold(0, max);

  @override
  State<_SwitchingHero> createState() => _SwitchingHeroState();
}

class _SwitchingHeroState extends State<_SwitchingHero> {
  final _picture = SnapshotController();

  @override
  void initState() {
    super.initState();
    widget.animation.addStatusListener(_follow);
    _follow(widget.animation.status);
  }

  @override
  void didUpdateWidget(_SwitchingHero oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animation == oldWidget.animation) return;
    oldWidget.animation.removeStatusListener(_follow);
    widget.animation.addStatusListener(_follow);
    _follow(widget.animation.status);
  }

  @override
  void dispose() {
    widget.animation.removeStatusListener(_follow);
    _picture.dispose();
    super.dispose();
  }

  /// A picture while the banner comes or leaves; the banner itself once it
  /// is in.
  void _follow(AnimationStatus status) =>
      _picture.allowSnapshotting = status.isAnimating;

  @override
  Widget build(BuildContext context) {
    final animation = widget.animation;
    final reach = _SwitchingHero._shadowReach;
    return AnimatedBuilder(
      animation: animation,
      child: Transform.translate(
        offset: Offset(-reach, -reach),
        child: SnapshotWidget(
          controller: _picture,
          mode: SnapshotMode.permissive,
          child: Padding(padding: EdgeInsets.all(reach), child: widget.child),
        ),
      ),
      builder: (context, child) {
        final leaving = animation.status == AnimationStatus.reverse;
        final t = animation.value;
        final shown = leaving ? t : ShowcaseHeroSwitch._fade.transform(t);
        final place = leaving ? t : ShowcaseHeroSwitch._move.transform(t);
        return Opacity(
          opacity: shown,
          child: Transform.translate(
            offset: Offset(0, -ShowcaseMetrics.heroRise * (1 - place)),
            child: child,
          ),
        );
      },
    );
  }
}

/// A row of the showcase: its title, and its cards, built as they come
/// into view.
@immutable
final class ShowcaseRow {
  /// The row [title], of [count] cards, [card] building each one.
  const new({
    required this.title,
    required this.count,
    required this.card,
    this.column = 0,
  });

  /// Its title: « Reprendre la lecture ».
  final String title;

  /// How many cards it holds.
  final int count;

  /// The card selected, or last selected, in it.
  final int column;

  /// How many cards show whole on a canvas [width] wide.
  static int inView(double width) => max(
    1,
    (width - 2 * ScreenOneSpace.screenMargin + ShowcaseMetrics.cardGap) ~/
        ShowcaseMetrics.cardStep,
  );

  /// Builds the card at an index, how it is shown.
  final Widget Function(
    BuildContext context,
    int index,
    ShowcaseCardState state,
  )
  card;
}

/// How a card of the showcase is shown.
enum ShowcaseCardState {
  /// Selected.
  selected,

  /// In the row selected.
  inRow,

  /// In the row selected, while the menu is in use.
  underMenu,

  /// In the next row.
  next,
}

/// The rows of the showcase: the one selected under the banner, the next
/// one dimmed below it, the ones above gone. They move up and down as the
/// selection does, and each slides left and right to keep its card in view.
class ShowcaseRows extends StatelessWidget {
  /// [rows], with the one at [selected] under the banner.
  const new({
    required this.rows,
    required this.selected,
    this.underMenu = false,
    super.key,
  });

  /// The rows.
  final List<ShowcaseRow> rows;

  /// The row selected.
  final int selected;

  /// How many rows show whole under the banner, on a canvas [height] tall.
  static int inView(double height) =>
      max(1, (height - ShowcaseMetrics.rowsTop) ~/ ShowcaseMetrics.rowStep);

  /// The menu is in use: no card is selected, and the row dims.
  final bool underMenu;

  @override
  Widget build(BuildContext context) {
    final inView = ShowcaseRows.inView(MediaQuery.sizeOf(context).height);
    final most = max(0, rows.length - inView);
    return ItemScroll(
      wanted: min(selected, most),
      most: most,
      builder: (context, top) => _rowsFrom(top, inView),
    );
  }

  Widget _rowsFrom(int top, int inView) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          // As tall as its rows: a click reaches those scrolled into view.
          height:
              ShowcaseMetrics.rowsTop +
              (top + inView + 1) * ShowcaseMetrics.rowStep,
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: -top * ShowcaseMetrics.rowStep),
            duration: ScreenOneMotion.showcaseRows,
            curve: ScreenOneMotion.curve,
            // The rows are built once; each frame of the move only shifts
            // them (CLAUDE.md, « Performance »).
            builder: (context, shift, child) =>
                Transform.translate(offset: Offset(0, shift), child: child),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                for (
                  var index = max(0, top - 1);
                  index <= min(rows.length - 1, top + inView + 1);
                  index++
                )
                  Positioned(
                    key: ValueKey(index),
                    left: 0,
                    right: 0,
                    top:
                        ShowcaseMetrics.rowsTop +
                        index * ShowcaseMetrics.rowStep,
                    child: _RowFade(
                      // Rows above are gone; the others show as their cards
                      // say, without a layer of their own (CLAUDE.md,
                      // « Performance »).
                      shown: index >= top && index <= top + inView,
                      row: rows[index],
                      state: index == selected
                          ? (underMenu
                                ? _RowState.underMenu
                                : _RowState.selected)
                          : _RowState.next,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

enum _RowState { selected, underMenu, next }

/// A row of [ShowcaseRows], [shown] or gone, fading from one to the other.
///
/// A row whose cards stay as they are fades as a picture of itself, drawn
/// once: fading it as it is would draw it apart, then lay it over the
/// screen, at each frame (CLAUDE.md, « Performance »). Should its cards
/// change all the same, the picture is drawn again.
class _RowFade extends StatefulWidget {
  const new({required this.shown, required this.row, required this.state});

  final bool shown;
  final ShowcaseRow row;
  final _RowState state;

  /// How far below a row the shadows of its cards reach: three times their
  /// blur, past which they can no longer be seen.
  static final double _shadowReach = ScreenOneShadows.picture
      .map((shadow) => shadow.offset.dy + 3 * shadow.blurSigma)
      .reduce(max);

  @override
  State<_RowFade> createState() => _RowFadeState();
}

class _RowFadeState extends State<_RowFade> {
  final _picture = SnapshotController();

  @override
  void didUpdateWidget(_RowFade oldWidget) {
    super.didUpdateWidget(oldWidget);
    final still =
        widget.state == oldWidget.state &&
        widget.row.column == oldWidget.row.column;
    if (widget.shown != oldWidget.shown) {
      _picture.allowSnapshotting = still;
    } else if (!still) {
      _picture.allowSnapshotting = false;
    }
  }

  @override
  void dispose() {
    _picture.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedOpacity(
    opacity: widget.shown ? 1 : 0,
    duration: ScreenOneMotion.showcaseRowFade,
    curve: ScreenOneMotion.ease,
    onEnd: () => _picture.allowSnapshotting = false,
    child: SnapshotWidget(
      controller: _picture,
      mode: SnapshotMode.permissive,
      child: Padding(
        padding: EdgeInsets.only(bottom: _RowFade._shadowReach),
        child: _Row(row: widget.row, state: widget.state),
      ),
    ),
  );
}

class _Row extends StatelessWidget {
  const new({required this.row, required this.state});

  final ShowcaseRow row;
  final _RowState state;

  /// The cards built on each side of the first one in view: those the row
  /// slides out of view, and those it slides into view.
  static const _before = 2;
  static const _after = 5;

  /// The top of the cards, under the title of the row.
  static final double _cardsTop =
      ScreenOneText.rowTitle.fontSize! * ScreenOneText.rowTitle.height! +
      ScreenOneSpace.rowTitleGap;

  @override
  Widget build(BuildContext context) {
    final inView = ShowcaseRow.inView(MediaQuery.sizeOf(context).width);
    return ItemScroll.row(
      wanted: max(0, row.column - 1),
      most: max(0, row.count - inView),
      page: max(1, inView - 1),
      arrowsTop: _cardsTop,
      arrowsHeight: ShowcaseMetrics.card.height,
      builder: (context, first) => _cardsFrom(context, first, inView),
    );
  }

  Widget _cardsFrom(BuildContext context, int first, int inView) {
    final column = row.column;
    // The cards in view, the one cut at the edge, and one ahead.
    final after = max(_after, inView + 2);
    final shown = switch (state) {
      _RowState.selected => 1.0,
      _RowState.underMenu => ShowcaseMetrics.rowUnderMenuShown,
      _RowState.next => ShowcaseMetrics.nextRowShown,
    };
    final cards = [
      for (
        var index = max(0, first - _before);
        index < min(row.count, first + after);
        index++
      )
        if (index != column) index,
      if (column >= first - _before && column < min(row.count, first + after))
        column,
    ];
    return Padding(
      padding: const EdgeInsets.only(left: ScreenOneSpace.screenMargin),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedDefaultTextStyle(
            style: ScreenOneText.rowTitle.copyWith(
              color: ScreenOneColors.text.withValues(alpha: shown),
            ),
            duration: ScreenOneMotion.showcaseRowFade,
            curve: ScreenOneMotion.ease,
            child: Text(row.title, maxLines: 1),
          ),
          const SizedBox(height: ScreenOneSpace.rowTitleGap),
          SizedBox(
            height: ShowcaseMetrics.card.height,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  left: 0,
                  top: 0,
                  // As wide as its cards: a click reaches those scrolled
                  // into view.
                  width: row.count * ShowcaseMetrics.cardStep,
                  height: ShowcaseMetrics.card.height,
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(end: -first * ShowcaseMetrics.cardStep),
                    duration: ScreenOneMotion.showcaseRow,
                    curve: ScreenOneMotion.curve,
                    // The cards are built once; each frame of the slide only
                    // shifts them (CLAUDE.md, « Performance »).
                    builder: (context, slide, child) => Transform.translate(
                      offset: Offset(slide, 0),
                      child: child,
                    ),
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        for (final index in cards)
                          Positioned(
                            key: ValueKey(index),
                            left: index * ShowcaseMetrics.cardStep,
                            top: 0,
                            width: ShowcaseMetrics.card.width,
                            height: ShowcaseMetrics.card.height,
                            child: row.card(context, index, switch (state) {
                              _RowState.selected when index == column =>
                                ShowcaseCardState.selected,
                              _RowState.selected => ShowcaseCardState.inRow,
                              _RowState.underMenu =>
                                ShowcaseCardState.underMenu,
                              _RowState.next => ShowcaseCardState.next,
                            }),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The banner of the showcase, while its rows are on their way: the name of
/// a title, its line of details and its summary.
class ShowcaseHeroSkeleton extends StatelessWidget {
  /// The skeleton of [ShowcaseHero].
  const new({super.key});

  static const _titleWidth = 560.0;
  static const _infoWidth = 400.0;

  @override
  Widget build(BuildContext context) => Skeleton(
    child: SizedBox(
      width: ShowcaseMetrics.heroWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        spacing: ShowcaseMetrics.heroGap,
        children: [
          SizedBox(
            height: ShowcaseMetrics.heroLogo.height,
            child: const Align(
              alignment: Alignment.bottomLeft,
              child: SkeletonText(
                style: ScreenOneShowcaseText.heroTitle,
                width: _titleWidth,
              ),
            ),
          ),
          const SkeletonText(
            style: ScreenOneShowcaseText.heroInfo,
            width: _infoWidth,
          ),
          const SkeletonText(
            style: ScreenOneShowcaseText.heroOverview,
            width: ShowcaseMetrics.overviewWidth,
            lines: 3,
          ),
        ],
      ),
    ),
  );
}

/// The rows of the showcase, while they are on their way: the row under
/// the banner, and the next one, dimmed, below it.
class ShowcaseRowsSkeleton extends StatelessWidget {
  /// The skeleton of [ShowcaseRows].
  const new({super.key});

  /// The rows in view.
  static const _rows = 2;

  /// The cards that fill the width of the screen.
  static const _cards = 4;
  static const _titleWidth = 300.0;

  @override
  Widget build(BuildContext context) => Skeleton(
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        for (var index = 0; index < _rows; index++)
          Positioned(
            left: ScreenOneSpace.screenMargin,
            top: ShowcaseMetrics.rowsTop + index * ShowcaseMetrics.rowStep,
            child: _rowOf(index == 0 ? 1 : ShowcaseMetrics.nextRowShown),
          ),
      ],
    ),
  );

  /// A row, under its title; [shown] from 0 to 1.
  static Widget _rowOf(double shown) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      SkeletonText(
        style: ScreenOneText.rowTitle,
        width: _titleWidth,
        shown: shown,
      ),
      const SizedBox(height: ScreenOneSpace.rowTitleGap),
      SkeletonRow(
        count: _cards,
        step: ShowcaseMetrics.cardStep,
        itemSize: ShowcaseMetrics.card,
        item: SkeletonBox(
          width: ShowcaseMetrics.card.width,
          height: ShowcaseMetrics.card.height,
          radius: ScreenOneRadius.card,
          shown: shown,
        ),
      ),
    ],
  );
}

/// A screen of the showcase, on the whole screen: the [backdrop] of the
/// title selected, the small [logo] of the app at the top left, the banner
/// [hero] of the title under it, and the [rows] of cards under the banner.
class ShowcaseLayout extends StatelessWidget {
  /// The showcase of [hero] over [backdrop], above [rows].
  const new({
    required this.backdrop,
    required this.logo,
    required this.hero,
    required this.rows,
    super.key,
  });

  /// The backdrop: a [TitleBackdrop].
  final Widget backdrop;

  /// A `ScreenOneLogo.small`.
  final Widget logo;

  /// The banner of the title selected: a [ShowcaseHeroSwitch].
  final Widget hero;

  /// The rows: [ShowcaseRows].
  final Widget rows;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      backdrop,
      Positioned(
        top: ScreenOneSpace.logoTop,
        left: ScreenOneSpace.screenMargin,
        child: ExcludeSemantics(child: logo),
      ),
      Positioned(
        top: ShowcaseMetrics.heroTop,
        left: ScreenOneSpace.screenMargin,
        child: hero,
      ),
      Positioned.fill(child: rows),
    ],
  );
}

/// A card of the showcase: the backdrop of a title in 16:9, with its logo,
/// or its name, at the bottom left, and how far it was watched.
///
/// Selected, it steps forward and lights up, and a glint crosses it once.
class ShowcaseCard extends StatelessWidget {
  /// The card of [title], showing [image].
  const new({
    required this.title,
    required this.image,
    required this.state,
    this.poster,
    this.logo,
    this.nameUntilLogo = false,
    this.progress,
    this.live = false,
    super.key,
  });

  /// The name of the title, in place of its logo when it has none.
  final String title;

  /// Its backdrop; without it, its [poster] makes one.
  final ImageProvider? image;

  /// Its poster, for a title without a backdrop; without either, a dark
  /// color stands in for them.
  final ImageProvider? poster;

  /// The card is a channel's: without a picture it stays dark, and its name
  /// is written as it is, not composed as a logo.
  final bool live;

  /// How it is shown.
  final ShowcaseCardState state;

  /// The logo of the title, if any.
  final ImageProvider? logo;

  /// The name stays while the [logo] loads: for a logo that comes once the
  /// card is in view.
  final bool nameUntilLogo;

  /// How far it was watched, from 0 to 1, if started.
  final double? progress;

  static PictureLook _dimmed(PictureLook look, double shown) => PictureLook(
    brightness: look.brightness * shown,
    saturation: look.saturation,
    edge: look.edge.withValues(alpha: look.edge.a * shown),
  );

  static final PictureLook _underMenu = _dimmed(
    PictureLook.poster,
    ShowcaseMetrics.rowUnderMenuShown,
  );

  static final PictureLook _next = _dimmed(
    PictureLook.dimmedPoster,
    ShowcaseMetrics.nextRowShown,
  );

  @override
  Widget build(BuildContext context) {
    final selected = state == ShowcaseCardState.selected;
    // Dimmed without a layer of its own: its picture is, by the look.
    final shown = switch (state) {
      ShowcaseCardState.selected || ShowcaseCardState.inRow => 1.0,
      ShowcaseCardState.underMenu => ShowcaseMetrics.rowUnderMenuShown,
      ShowcaseCardState.next => ShowcaseMetrics.nextRowShown,
    };
    final poster = this.poster;
    final scene = image == null && poster != null
        ? PosterScene.card(poster)
        : null;
    final name = live
        ? Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: ScreenOneShowcaseText.cardTitle.copyWith(
              color: ScreenOneColors.text.withValues(alpha: shown),
            ),
          )
        : TitleName(
            title,
            place: TitleNamePlace.card,
            room: scene == null
                ? ShowcaseMetrics.cardName
                : ShowcaseMetrics.cardNameByPoster,
            opacity: shown,
          );
    return PictureCard(
      image: image ?? scene,
      ground: live ? null : TitleGround.of(title),
      size: ShowcaseMetrics.card,
      radius: ScreenOneRadius.card,
      selected: selected,
      look: switch (state) {
        ShowcaseCardState.selected => PictureLook.selectedPoster,
        ShowcaseCardState.inRow => PictureLook.poster,
        ShowcaseCardState.underMenu => _underMenu,
        ShowcaseCardState.next => _next,
      },
      lift: ShowcaseMetrics.cardLift,
      scale: ScreenOneScale.card,
      shadows: ScreenOneShadows.picture,
      selectedShadows: ScreenOneShadows.posterSelected,
      progress: progress,
      shaded: true,
      foreground: Padding(
        padding: EdgeInsets.only(
          left: ShowcaseMetrics.cardLogoLeft,
          right: ShowcaseMetrics.cardLogoLeft,
          bottom: progress == null
              ? ShowcaseMetrics.cardLogoBottom
              : ShowcaseMetrics.cardLogoAboveBar,
        ),
        child: Align(
          alignment: Alignment.bottomLeft,
          child: EvenLogo(
            logo: logo,
            bounds: ShowcaseMetrics.cardLogo,
            area: ShowcaseMetrics.cardLogoArea,
            overDark: true,
            opacity: shown,
            fallback: name,
            meanwhile: nameUntilLogo ? name : null,
          ),
        ),
      ),
    );
  }
}

/// The card at the end of a row of a genre, « Tout voir »: three of its
/// posters fanned out, and what it says. It opens every title of the genre.
///
/// Selected, it steps forward and turns white, as the cards beside it do.
class SeeAllCard extends StatelessWidget {
  /// The card saying [label], fanning out [posters]: the one in front
  /// first, then the ones at its left and at its right.
  const new({
    required this.label,
    required this.posters,
    required this.state,
    super.key,
  });

  /// What it says: « Tout voir ».
  final String label;

  /// Up to three posters; without them, their places stay dark.
  final List<ImageProvider?> posters;

  /// How it is shown.
  final ShowcaseCardState state;

  /// A poster of the fan.
  static const poster = Size(104, 156);

  /// Where the poster in front lies, on the card.
  static const front = Offset(278, 40);

  /// Where the posters at its sides lie, on the card.
  static const left = Offset(226, 52);

  /// See [left].
  static const right = Offset(330, 52);

  /// How far the posters at the sides turn, in radians (8°).
  static const double turn = 8 * pi / 180;

  /// From the bottom left of the card to what it says.
  static const labelInset = 30.0;

  /// Between what it says and its arrow.
  static const labelGap = 10.0;

  /// The size of its arrow.
  static const arrowSize = 26.0;

  @override
  Widget build(BuildContext context) {
    final selected = state == ShowcaseCardState.selected;
    final shown = switch (state) {
      ShowcaseCardState.selected || ShowcaseCardState.inRow => 1.0,
      ShowcaseCardState.underMenu => ShowcaseMetrics.rowUnderMenuShown,
      ShowcaseCardState.next => ShowcaseMetrics.nextRowShown,
    };
    ImageProvider? at(int index) =>
        index < posters.length ? posters[index] : null;
    Widget fanned(int index, Offset place, {double angle = 0}) => Positioned(
      left: place.dx,
      top: place.dy,
      width: poster.width,
      height: poster.height,
      child: Transform.rotate(
        angle: angle,
        child: PictureCard(
          image: at(index),
          size: poster,
          radius: ScreenOneRadius.fanPoster,
          selected: false,
          look: PictureLook.poster,
          lift: 0,
          scale: 1,
          shadows: index == 0
              ? ScreenOneShadows.fanPosterFront
              : ScreenOneShadows.fanPoster,
          selectedShadows: const [],
        ),
      ),
    );
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: AnimatedSlide(
        offset: Offset(
          0,
          selected
              ? -ShowcaseMetrics.cardLift / ShowcaseMetrics.card.height
              : 0,
        ),
        duration: ScreenOneMotion.grow,
        curve: ScreenOneMotion.curve,
        child: Grows(
          selected: selected,
          scale: ScreenOneScale.card,
          child: Opacity(
            opacity: shown,
            child: SelectionColors(
              selected: selected,
              builder: (context, t) => DecoratedBox(
                decoration: BoxDecoration(
                  color: Color.lerp(
                    ScreenOneColors.seeAllRest,
                    ScreenOneColors.selection,
                    t,
                  ),
                  borderRadius: BorderRadius.circular(ScreenOneRadius.card),
                  boxShadow: selected
                      ? ScreenOneShadows.posterSelected
                      : ScreenOneShadows.picture,
                ),
                child: SizedBox.fromSize(
                  size: ShowcaseMetrics.card,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      fanned(1, left, angle: -turn),
                      fanned(2, right, angle: turn),
                      fanned(0, front),
                      Positioned(
                        left: labelInset,
                        bottom: labelInset,
                        child: ExcludeSemantics(
                          child: DefaultTextStyle(
                            style: ScreenOneShowcaseText.cardTitle.copyWith(
                              color: Color.lerp(
                                ScreenOneColors.text,
                                ScreenOneColors.onSelection,
                                t,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(label, maxLines: 1),
                                const SizedBox(width: labelGap),
                                const ScreenOneIcon(
                                  ScreenOneIcons.chevron,
                                  size: arrowSize,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
