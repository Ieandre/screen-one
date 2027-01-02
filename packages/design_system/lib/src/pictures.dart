import 'dart:async';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:screen_one_design_system/src/colors.dart';
import 'package:screen_one_design_system/src/effects.dart';
import 'package:screen_one_design_system/src/icons/icons.dart';
import 'package:screen_one_design_system/src/launch_curtain.dart';
import 'package:screen_one_design_system/src/missing_pictures.dart';
import 'package:screen_one_design_system/src/selectable.dart';
import 'package:screen_one_design_system/src/shapes.dart';
import 'package:screen_one_design_system/src/text.dart';

/// The poster of a film or a series: « The Dark Knight ».
///
/// Selected, it steps forward and lights up, a glint crosses it once, and
/// its title, rating and year show under it, out of the layout: the row
/// leaves room for them. In a row that is not the selected one, it is
/// [dimmed]; in a grid, [inGrid], it is a little brighter at rest.
///
/// Its picture is decoded at the size it is shown, selected.
class Poster extends StatelessWidget {
  /// The poster of [title], showing [image].
  const new({
    required this.title,
    required this.image,
    required this.onPressed,
    this.rating,
    this.detail,
    this.dimmed = false,
    this.inGrid = false,
    this.selected,
    this.focusNode,
    this.autofocus = false,
    super.key,
  });

  /// Its width.
  static const width = 186.0;

  /// Its height.
  static const height = 279.0;

  /// From the top of the poster to its title, when it is selected.
  static const double captionTop = height + 25;

  static const _captionWidth = 250.0;

  /// Around the name that stands in for the picture.
  static const _nameInset = 16.0;

  /// The title, under the poster when it is selected.
  final String title;

  /// Its picture; without it, its name over a dark color stands in for it
  /// (`ImagesCas.dc.html`).
  final ImageProvider? image;

  /// Its rating, if shown: « 8,5 ».
  final String? rating;

  /// After the rating: « 2008 ».
  final String? detail;

  /// In a row that is not the selected one.
  final bool dimmed;

  /// In a grid of posters (`Catalogue.dc.html`).
  final bool inGrid;

  /// Selected or not whatever the focus (see [Selectable.selected]).
  final bool? selected;

  /// What pressing does.
  final VoidCallback? onPressed;

  /// Its focus.
  final FocusNode? focusNode;

  /// Selected as soon as it is shown.
  final bool autofocus;

  @override
  Widget build(BuildContext context) => Selectable(
    onPressed: onPressed,
    focusNode: focusNode,
    autofocus: autofocus,
    label: title,
    selected: selected,
    builder: (context, selected) => SizedBox(
      width: width,
      height: height,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: PictureCard(
              image: image,
              size: const Size(width, height),
              radius: ScreenOneRadius.poster,
              selected: selected,
              look: selected
                  ? PictureLook.selectedPoster
                  : dimmed
                  ? PictureLook.dimmedPoster
                  : inGrid
                  ? PictureLook.gridPoster
                  : PictureLook.poster,
              lift: 14,
              scale: ScreenOneScale.poster,
              shadows: ScreenOneShadows.picture,
              selectedShadows: ScreenOneShadows.posterSelected,
              ground: TitleGround.of(title),
              standIn: ExcludeSemantics(
                child: Padding(
                  padding: const EdgeInsets.all(_nameInset),
                  child: Align(
                    alignment: Alignment.bottomLeft,
                    child: TitleName(
                      title,
                      place: TitleNamePlace.poster,
                      room: const Size(
                        width - 2 * _nameInset,
                        height - 2 * _nameInset,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: captionTop,
            left: 0,
            width: _captionWidth,
            child: ExcludeSemantics(
              child: AnimatedOpacity(
                opacity: selected ? 1 : 0,
                duration: ScreenOneMotion.fade,
                curve: ScreenOneMotion.ease,
                child: _Caption(title: title, rating: rating, detail: detail),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _Caption extends StatelessWidget {
  const new({required this.title, required this.rating, required this.detail});

  final String title;
  final String? rating;
  final String? detail;

  static const _gap = 6.0;
  static const _star = 17.0;

  @override
  Widget build(BuildContext context) {
    final rating = this.rating;
    final detail = this.detail;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: _gap,
      children: [
        Text(
          title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: ScreenOnePictureText.posterTitle,
        ),
        if (rating != null || detail != null)
          Row(
            spacing: _gap,
            children: [
              if (rating != null) ...[
                const ScreenOneIcon(
                  ScreenOneIcons.star,
                  size: _star,
                  color: ScreenOneColors.champagne,
                ),
                Text(
                  rating,
                  style: ScreenOnePictureText.posterDetail.copyWith(
                    fontWeight: FontWeight.w600,
                    color: ScreenOneColors.text,
                  ),
                ),
              ],
              if (detail != null)
                Flexible(
                  child: Text(
                    // The dot sets the year apart from the rating.
                    rating == null ? detail : '· $detail',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: ScreenOnePictureText.posterDetail,
                  ),
                ),
            ],
          ),
      ],
    );
  }
}

/// The thumbnail of an episode, 16:9, with its progress, and under it a
/// [label] and its [title]: « Épisode 2 · En cours », « Le Cadeau des
/// Hommes ».
///
/// Selected, it steps forward from its bottom edge and lights up, a glint
/// crosses it once, and its label turns champagne.
class EpisodeThumbnail extends StatelessWidget {
  /// The thumbnail of the episode [title].
  const new({
    required this.label,
    required this.title,
    required this.image,
    required this.onPressed,
    this.progress,
    this.focusNode,
    this.autofocus = false,
    this.selected,
    super.key,
  });

  /// Its width.
  static const width = 384.0;

  /// The height of its picture.
  static const height = 216.0;

  /// Above the title: « Épisode 2 · En cours ».
  final String label;

  /// The title of the episode.
  final String title;

  /// Its picture; without it, the thumbnail stays dark.
  final ImageProvider? image;

  /// How much of it was watched, from 0 to 1, if it was started.
  final double? progress;

  /// What pressing does.
  final VoidCallback? onPressed;

  /// Its focus.
  final FocusNode? focusNode;

  /// Selected as soon as it is shown.
  final bool autofocus;

  /// Selected or not whatever the focus, when given: on a screen that moves
  /// the selection itself (`Selectable.selected`).
  final bool? selected;

  @override
  Widget build(BuildContext context) => Selectable(
    onPressed: onPressed,
    focusNode: focusNode,
    autofocus: autofocus,
    selected: selected,
    builder: (context, selected) => SizedBox(
      width: width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          PictureCard(
            image: image,
            size: const Size(width, height),
            radius: ScreenOneRadius.thumbnail,
            selected: selected,
            look: selected
                ? PictureLook.selectedThumbnail
                : PictureLook.thumbnail,
            lift: 8,
            scale: ScreenOneScale.thumbnail,
            origin: Alignment.bottomCenter,
            shadows: ScreenOneShadows.picture,
            selectedShadows: ScreenOneShadows.thumbnailSelected,
            progress: progress,
          ),
          const SizedBox(height: 16),
          SelectionColors(
            selected: selected,
            builder: (context, t) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: ScreenOnePictureText.thumbnailLabel.copyWith(
                    color: Color.lerp(
                      ScreenOneColors.textHint,
                      ScreenOneColors.champagne,
                      t,
                    ),
                  ),
                ),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: ScreenOnePictureText.thumbnailTitle.copyWith(
                    color: Color.lerp(
                      ScreenOneColors.textBody,
                      ScreenOneColors.text,
                      t,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

/// The logo of a channel, always on the same dark card; without a logo, or
/// if it cannot be loaded, its [name].
class ChannelLogo extends StatelessWidget {
  /// The card of the channel [name], showing [logo].
  const new({required this.name, this.logo, super.key});

  /// Its width.
  static const width = 236.0;

  /// Its height.
  static const height = 132.0;

  /// Room for the logo, inside the card.
  static const _logoArea = Size(160, 72);

  /// Beyond it, a name is long, and smaller.
  static const _longName = 18;

  /// The name of the channel, said by screen readers.
  final String name;

  /// Its logo, as the provider gives it.
  final ImageProvider? logo;

  @override
  Widget build(BuildContext context) {
    final full = Effects.of(context) == EffectsLevel.full;
    final ratio = MediaQuery.devicePixelRatioOf(context);
    final logo = this.logo;
    final nameText = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Text(
        name,
        textAlign: TextAlign.center,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: name.length > _longName
            ? ScreenOnePictureText.channelNameLong
            : ScreenOnePictureText.channelName,
      ),
    );
    return Semantics(
      container: true,
      label: name,
      child: ExcludeSemantics(
        child: Container(
          width: width,
          height: height,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: ScreenOneColors.logoCard,
            borderRadius: BorderRadius.circular(ScreenOneRadius.logoCard),
            boxShadow: full ? ScreenOneShadows.logoCard : null,
          ),
          child: logo == null
              ? nameText
              : LoadedPicture(
                  image: ResizeImage(
                    logo,
                    width: (_logoArea.width * ratio).ceil(),
                    height: (_logoArea.height * ratio).ceil(),
                    policy: ResizeImagePolicy.fit,
                  ),
                  builder: (context, picture, {required failed}) {
                    if (failed) return nameText;
                    if (picture == null) return const SizedBox.shrink();
                    return RawImage(
                      image: picture.image,
                      scale: picture.scale,
                      width: _logoArea.width,
                      height: _logoArea.height,
                      fit: BoxFit.contain,
                    );
                  },
                ),
        ),
      ),
    );
  }
}

/// The logo of a channel, given the same area as every other logo within
/// [bounds], so that a wide logo and a square one weigh the same; without
/// a logo, or if it cannot be loaded, [fallback].
class EvenLogo extends StatelessWidget {
  /// [logo], given [area] within [bounds].
  const new({
    required this.logo,
    required this.bounds,
    required this.area,
    required this.fallback,
    this.meanwhile,
    this.opacity = 1,
    this.overDark = false,
    super.key,
  });

  /// The logo, as the provider gives it.
  final ImageProvider? logo;

  /// It lies over a dark backdrop: a logo drawn in dark colors gives way to
  /// [fallback], as it could not be read (a title's logo).
  final bool overDark;

  /// The most room it takes.
  final Size bounds;

  /// The room it takes, in square board units, unless [bounds] are
  /// narrower.
  final double area;

  /// In place of the logo: the name of the channel.
  final Widget fallback;

  /// In place of the logo while it loads; nothing without it.
  final Widget? meanwhile;

  /// How much the logo shows, from 0 to 1.
  final double opacity;

  /// The size of a logo [ratio] times as wide as it is high: [area] within
  /// [bounds].
  static Size sizeOf(
    double ratio, {
    required Size bounds,
    required double area,
  }) {
    var width = min(sqrt(area * ratio), bounds.width);
    var height = width / ratio;
    if (height > bounds.height) {
      height = bounds.height;
      width = height * ratio;
    }
    return Size(width, height);
  }

  @override
  Widget build(BuildContext context) {
    final logo = this.logo;
    if (logo == null) return fallback;
    final ratio = MediaQuery.devicePixelRatioOf(context);
    return LoadedPicture(
      image: ResizeImage(
        logo,
        width: (bounds.width * ratio).ceil(),
        height: (bounds.height * ratio).ceil(),
        policy: ResizeImagePolicy.fit,
      ),
      builder: (context, picture, {required failed}) {
        if (failed) return fallback;
        if (picture == null) return meanwhile ?? const SizedBox.shrink();
        final shown = sizeOf(
          picture.image.width / picture.image.height,
          bounds: bounds,
          area: area,
        );
        final image = RawImage(
          image: picture.image,
          scale: picture.scale,
          width: shown.width,
          height: shown.height,
          fit: BoxFit.contain,
        );
        final faded = opacity == 1
            ? image
            : Opacity(opacity: opacity, child: image);
        if (!overDark) return faded;
        return _ReadableLogo(
          logo: logo,
          image: picture.image,
          fallback: fallback,
          child: faded,
        );
      },
    );
  }
}

/// [child], the logo [logo] drawn as [image], unless it is too dark to be
/// read over a dark backdrop: then [fallback]. While it is looked at, a
/// few milliseconds the first time, the logo shows: a dark one can hardly
/// be seen anyway.
class _ReadableLogo extends StatefulWidget {
  const new({
    required this.logo,
    required this.image,
    required this.fallback,
    required this.child,
  });

  final ImageProvider logo;
  final ui.Image image;
  final Widget fallback;
  final Widget child;

  /// What was found of each logo: whether it is dark. The logos seen in a
  /// session are few; the oldest are forgotten past [_remembered].
  static final _dark = <ImageProvider, bool>{};
  static const _remembered = 500;

  @override
  State<_ReadableLogo> createState() => _ReadableLogoState();
}

class _ReadableLogoState extends State<_ReadableLogo> {
  @override
  void initState() {
    super.initState();
    _look();
  }

  @override
  void didUpdateWidget(_ReadableLogo oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.logo != oldWidget.logo) _look();
  }

  void _look() {
    final logo = widget.logo;
    if (_ReadableLogo._dark.containsKey(logo)) return;
    unawaited(
      isDarkPicture(widget.image).then((dark) {
        final seen = _ReadableLogo._dark;
        if (seen.length >= _ReadableLogo._remembered) {
          seen.remove(seen.keys.first);
        }
        seen[logo] = dark;
        if (mounted) setState(() {});
      }),
    );
  }

  @override
  Widget build(BuildContext context) =>
      switch (_ReadableLogo._dark[widget.logo]) {
        true => widget.fallback,
        null || false => widget.child,
      };
}

/// Whether [image] draws mostly in dark colors: fewer than a fifth of the
/// pixels it draws are light enough to be read over a near black
/// backdrop, at a contrast of 2.6 at least ([ScreenOneLegibility]).
Future<bool> isDarkPicture(ui.Image image) async {
  final data = await image.toByteData(
    format: ui.ImageByteFormat.rawStraightRgba,
  );
  if (data == null) return false;
  final pixels = data.lengthInBytes ~/ 4;
  // A pixel in four is enough to judge, and four times quicker.
  const step = 4;
  var drawn = 0;
  var light = 0;
  for (var pixel = 0; pixel < pixels; pixel += step) {
    final at = pixel * 4;
    if (data.getUint8(at + 3) < 128) continue;
    drawn++;
    final luminance =
        0.2126 * _linear[data.getUint8(at)] +
        0.7152 * _linear[data.getUint8(at + 1)] +
        0.0722 * _linear[data.getUint8(at + 2)];
    if (luminance >= ScreenOneLegibility.lightLogo) light++;
  }
  return drawn > 0 && light < drawn * ScreenOneLegibility.lightShare;
}

/// Each sRGB level, from 0 to 255, in linear light: the relative luminance
/// of a color adds these up.
final List<double> _linear = [
  for (var level = 0; level < 256; level++) _linearOf(level / 255),
];

double _linearOf(double level) => level <= 0.04045
    ? level / 12.92
    : pow((level + 0.055) / 1.055, 2.4).toDouble();

/// How a picture looks: its brightness and saturation, as CSS filters
/// them, and its edge.
@immutable
class PictureLook {
  /// A picture with [brightness] and [saturation], and an [edge].
  const new({
    required this.brightness,
    required this.saturation,
    required this.edge,
  });

  /// Between [a] and [b], [t] from 0 to 1.
  new lerp(PictureLook a, PictureLook b, double t)
    : brightness = ui.lerpDouble(a.brightness, b.brightness, t)!,
      saturation = ui.lerpDouble(a.saturation, b.saturation, t)!,
      edge = Color.lerp(a.edge, b.edge, t)!;

  /// A poster at rest.
  static const poster = PictureLook(
    brightness: 0.74,
    saturation: 0.9,
    edge: ScreenOneColors.edge,
  );

  /// A poster of a grid at rest.
  static const gridPoster = PictureLook(
    brightness: 0.8,
    saturation: 1,
    edge: ScreenOneColors.edge,
  );

  /// A poster in a row that is not the selected one.
  static const dimmedPoster = PictureLook(
    brightness: 0.6,
    saturation: 1,
    edge: ScreenOneColors.edge,
  );

  /// The selected poster.
  static const selectedPoster = PictureLook(
    brightness: 1.04,
    saturation: 1.05,
    edge: ScreenOneColors.edgeSelected,
  );

  /// A thumbnail at rest.
  static const thumbnail = PictureLook(
    brightness: 0.7,
    saturation: 1,
    edge: ScreenOneColors.edge,
  );

  /// The selected thumbnail.
  static const selectedThumbnail = PictureLook(
    brightness: 1.04,
    saturation: 1,
    edge: ScreenOneColors.edgeSelected,
  );

  /// Its brightness: 1 as it is, less is darker.
  final double brightness;

  /// Its saturation: 1 as it is, less is grayer.
  final double saturation;

  /// The thin edge inside it.
  final Color edge;

  /// The matrix of CSS `brightness() saturate()` (Filter Effects,
  /// `feColorMatrix`): both scale the colors, in either order.
  List<double> get matrix {
    final b = brightness;
    final s = saturation;
    final red = 0.213 * (1 - s);
    final green = 0.715 * (1 - s);
    final blue = 0.072 * (1 - s);
    return [
      b * (red + s), b * green, b * blue, 0, 0, //
      b * red, b * (green + s), b * blue, 0, 0, //
      b * red, b * green, b * (blue + s), 0, 0, //
      0, 0, 0, 1, 0,
    ];
  }

  @override
  bool operator ==(Object other) =>
      other is PictureLook &&
      other.brightness == brightness &&
      other.saturation == saturation &&
      other.edge == edge;

  @override
  int get hashCode => Object.hash(brightness, saturation, edge);
}

class _LookTween extends Tween<PictureLook> {
  new({super.end});

  @override
  PictureLook lerp(double t) => PictureLook.lerp(begin!, end!, t);
}

/// A picture on a card with rounded corners, as posters and thumbnails
/// are: it steps forward and lights up when [selected], and a glint crosses
/// it once.
///
/// Everything is drawn by one painter, without layers: rows show many of
/// them. Its picture is decoded at the size it is shown, selected. With
/// light effects, it casts no shadow, and no glint crosses it.
class PictureCard extends StatefulWidget {
  /// The card of [image], [size] large.
  const new({
    required this.image,
    required this.size,
    required this.radius,
    required this.selected,
    required this.look,
    required this.lift,
    required this.scale,
    required this.shadows,
    required this.selectedShadows,
    this.origin = Alignment.center,
    this.progress,
    this.shaded = false,
    this.foreground,
    this.ground,
    this.standIn,
    super.key,
  });

  /// The picture; without it, or if it cannot be loaded, [ground] and
  /// [standIn] show.
  final ImageProvider? image;

  /// Its size, at rest.
  final Size size;

  /// Its corners.
  final double radius;

  /// Selected now.
  final bool selected;

  /// How the picture looks now.
  final PictureLook look;

  /// How far up it steps when selected.
  final double lift;

  /// Its size, selected, against its size at rest.
  final double scale;

  /// The point that stays still as it grows.
  final Alignment origin;

  /// Its shadows, at rest.
  final List<BoxShadow> shadows;

  /// Its shadows, selected.
  final List<BoxShadow> selectedShadows;

  /// A progress bar along its bottom, from 0 to 1, if any.
  final double? progress;

  /// Darkened at the bottom, for what lies there to be read.
  final bool shaded;

  /// Over the picture, moving with it: the logo of a title.
  final Widget? foreground;

  /// The color in place of a missing picture; without it, the card stays
  /// dark.
  final TitleGround? ground;

  /// Over [ground], in place of a missing picture: the name of a title.
  final Widget? standIn;

  @override
  State<PictureCard> createState() => _PictureCardState();
}

class _PictureCardState extends State<PictureCard>
    with SingleTickerProviderStateMixin {
  late final _glint = AnimationController(
    vsync: this,
    duration: ScreenOneMotion.glintDelay + ScreenOneMotion.glint,
  );

  late final Animation<double> _glintPosition = CurvedAnimation(
    parent: _glint,
    curve: Interval(
      ScreenOneMotion.glintDelay.inMicroseconds /
          _glint.duration!.inMicroseconds,
      1,
      curve: ScreenOneMotion.glintCurve,
    ),
  );

  bool get _full => Effects.of(context) == EffectsLevel.full;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.selected && _full && _glint.isDismissed) {
      _glint.forward().ignore();
    }
  }

  @override
  void didUpdateWidget(PictureCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selected == oldWidget.selected) return;
    if (widget.selected && _full) {
      _glint.forward(from: 0).ignore();
    } else {
      _glint.reset();
    }
  }

  @override
  void dispose() {
    _glint.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final full = _full;
    final ratio = MediaQuery.devicePixelRatioOf(context);
    final image = widget.image;
    final radius = BorderRadius.circular(widget.radius);
    final card = LoadedPicture(
      image: image == null
          ? null
          : ResizeImage.resizeIfNeeded(
              (widget.size.width * widget.scale * ratio).ceil(),
              null,
              image,
            ),
      builder: (context, picture, {required failed}) {
        final missing = image == null || failed;
        final painted = TweenAnimationBuilder<PictureLook>(
          tween: _LookTween(end: widget.look),
          duration: ScreenOneMotion.lift,
          curve: ScreenOneMotion.ease,
          builder: (context, look, _) => CustomPaint(
            size: widget.size,
            painter: _CardPainter(
              picture: picture,
              ground: missing ? widget.ground : null,
              look: look,
              radius: widget.radius,
              progress: widget.progress,
              shaded: widget.shaded,
              glint: full ? _glintPosition : null,
            ),
          ),
        );
        final standIn = widget.standIn;
        if (!missing || standIn == null) return painted;
        return Stack(
          children: [
            painted,
            Positioned.fill(child: standIn),
          ],
        );
      },
    );
    final foreground = widget.foreground;
    final shown = foreground == null
        ? card
        : Stack(
            children: [
              card,
              Positioned.fill(child: foreground),
            ],
          );
    return TweenAnimationBuilder<double>(
      tween: Tween(end: widget.selected ? 1 : 0),
      duration: ScreenOneMotion.lift,
      curve: ScreenOneMotion.curve,
      child: shown,
      builder: (context, t, card) {
        final scale = 1 + (widget.scale - 1) * t;
        return Transform(
          alignment: widget.origin,
          transform: Matrix4.translationValues(0, -widget.lift * t, 0)
            ..multiply(Matrix4.diagonal3Values(scale, scale, 1)),
          filterQuality: whileGrowing(t),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: radius,
              boxShadow: full
                  ? ScreenOneShadows.lerp(
                      widget.shadows,
                      widget.selectedShadows,
                      t,
                    )
                  : null,
            ),
            child: card,
          ),
        );
      },
    );
  }
}

class _CardPainter extends CustomPainter {
  new({
    required this.picture,
    required this.ground,
    required this.look,
    required this.radius,
    required this.progress,
    required this.shaded,
    required this.glint,
  }) : super(repaint: glint);

  final ImageInfo? picture;
  final TitleGround? ground;
  final PictureLook look;
  final double radius;
  final double? progress;
  final bool shaded;
  final Animation<double>? glint;

  /// The shade at the bottom, as CSS draws it: from the bottom, dark, to
  /// clear at 55 % of the height.
  static const _shadeTop = 0.55;

  /// The progress bar: its inset from the sides and the bottom, its height.
  static const _barSide = 14.0;
  static const _barBottom = 12.0;
  static const _barHeight = 5.0;

  /// The glint, as CSS draws it: a band of light across a gradient three
  /// times as wide as the picture, at 115°, from 38 % to 62 % of it, swept
  /// from far left to far right.
  static const double _glintAngle = 115 * pi / 180;
  static const _glintStops = [0.38, 0.5, 0.62];
  static const _glintFrom = -1.1;
  static const _glintTo = 2.1;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final shape = RRect.fromRectAndRadius(rect, Radius.circular(radius));
    canvas
      ..save()
      ..clipRRect(shape)
      ..drawRect(rect, Paint()..color = ScreenOneColors.missingImage);
    final picture = this.picture;
    if (picture != null) {
      paintImage(
        canvas: canvas,
        rect: rect,
        image: picture.image,
        scale: picture.scale,
        fit: BoxFit.cover,
        colorFilter: ColorFilter.matrix(look.matrix),
      );
    }
    final ground = this.ground;
    ground?.paintCard(canvas, rect, look);
    // A name reads on the ground as it is: no shade.
    if (shaded && ground == null) {
      canvas.drawRect(
        rect,
        Paint()
          ..shader = ui.Gradient.linear(
            rect.bottomLeft,
            Offset(0, size.height * (1 - _shadeTop)),
            [ScreenOneColors.cardShade, ScreenOneColors.cardShade.withAlpha(0)],
          ),
      );
    }
    final progress = this.progress;
    if (progress != null) _paintBar(canvas, size, progress.clamp(0, 1));
    final glint = this.glint;
    if (glint != null && glint.status == AnimationStatus.forward) {
      _paintGlint(canvas, size, glint.value);
    }
    canvas
      ..restore()
      ..drawRRect(
        shape.deflate(0.5),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = look.edge,
      );
  }

  void _paintBar(Canvas canvas, Size size, double progress) {
    final track = Rect.fromLTRB(
      _barSide,
      size.height - _barBottom - _barHeight,
      size.width - _barSide,
      size.height - _barBottom,
    );
    const round = Radius.circular(_barHeight / 2);
    canvas.drawRRect(
      RRect.fromRectAndRadius(track, round),
      Paint()..color = ScreenOneColors.progressTrack,
    );
    if (progress <= 0) return;
    final done = Rect.fromLTWH(
      track.left,
      track.top,
      track.width * progress,
      track.height,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        done,
        Radius.circular(min(_barHeight / 2, done.width / 2)),
      ),
      Paint()..color = ScreenOneColors.champagne,
    );
  }

  void _paintGlint(Canvas canvas, Size size, double position) {
    final width = size.width;
    final direction = Offset(sin(_glintAngle), -cos(_glintAngle));
    final length =
        3 * width * sin(_glintAngle).abs() +
        size.height * cos(_glintAngle).abs();
    final center = Offset(
      width * ui.lerpDouble(_glintFrom, _glintTo, position)!,
      size.height / 2,
    );
    final clear = ScreenOneColors.glint.withAlpha(0);
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = ui.Gradient.linear(
          center - direction * (length / 2),
          center + direction * (length / 2),
          [clear, ScreenOneColors.glint, clear],
          _glintStops,
        ),
    );
  }

  @override
  bool shouldRepaint(_CardPainter oldDelegate) =>
      picture != oldDelegate.picture ||
      ground != oldDelegate.ground ||
      look != oldDelegate.look ||
      radius != oldDelegate.radius ||
      progress != oldDelegate.progress ||
      shaded != oldDelegate.shaded ||
      glint != oldDelegate.glint;
}

/// Loads [image] and builds what [builder] gives: the picture once loaded,
/// or that it `failed`. A failure is reported to Flutter's error handler,
/// which the app logs.
class LoadedPicture extends StatefulWidget {
  /// Loads [image], if any.
  const new({required this.image, required this.builder, super.key});

  /// The picture to load.
  final ImageProvider? image;

  /// Builds the look, with the picture once loaded.
  final Widget Function(
    BuildContext context,
    ImageInfo? picture, {
    required bool failed,
  })
  builder;

  @override
  State<LoadedPicture> createState() => _LoadedPictureState();
}

class _LoadedPictureState extends State<LoadedPicture> {
  ImageStream? _stream;
  ImageInfo? _picture;
  var _failed = false;

  /// Keeps the opening of the app until the picture shows.
  CurtainHold? _opening;

  late final _listener = ImageStreamListener(_loaded, onError: _failedWith);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _resolve();
  }

  @override
  void didUpdateWidget(LoadedPicture oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.image != oldWidget.image) _resolve();
  }

  void _resolve() {
    final stream = widget.image?.resolve(
      createLocalImageConfiguration(context),
    );
    if (_stream != null && stream != null && _stream!.key == stream.key) {
      return;
    }
    _stream?.removeListener(_listener);
    _picture?.dispose();
    _picture = null;
    _failed = false;
    // Held before listening: a picture already in memory comes at once.
    _opening?.release();
    _opening = stream == null
        ? null
        : LaunchCurtain.hold(context, picture: true);
    _stream = stream?..addListener(_listener);
  }

  void _loaded(ImageInfo picture, bool synchronousCall) {
    _opening?.release();
    _opening = null;
    setState(() {
      _picture?.dispose();
      _picture = picture;
    });
  }

  void _failedWith(Object error, StackTrace? stack) {
    _opening?.release();
    _opening = null;
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stack,
        library: 'screen_one_design_system',
        context: ErrorDescription('while loading a picture'),
      ),
    );
    setState(() => _failed = true);
  }

  @override
  void dispose() {
    _opening?.release();
    _stream?.removeListener(_listener);
    _picture?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, _picture, failed: _failed);
}
