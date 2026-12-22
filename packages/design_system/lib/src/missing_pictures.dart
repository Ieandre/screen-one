import 'dart:async';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:screen_one_design_system/src/colors.dart';
import 'package:screen_one_design_system/src/pictures.dart';
import 'package:screen_one_design_system/src/shapes.dart';
import 'package:screen_one_design_system/src/text.dart';

/// What stands in for a backdrop: a scene made of the poster of a title,
/// the poster itself, sharp, on the right, melting into its own colors,
/// blurred, on the left (`ImagesProposition.dc.html`).
///
/// It is drawn once into one picture, kept as any other in the memory cache
/// of Flutter (CLAUDE.md, « Fond préparé »): shown, it costs what a
/// backdrop does. The blur is worked out on a tiny copy.
@immutable
final class PosterScene extends ImageProvider<PosterSceneKey> {
  /// The scene of [poster] on the whole screen, behind a banner or a page.
  const new backdrop(this.poster) : _layout = _SceneLayout.backdrop;

  /// The scene of [poster] on a card of a row.
  const new card(this.poster) : _layout = _SceneLayout.card;

  /// The poster of the title.
  final ImageProvider poster;

  final _SceneLayout _layout;

  /// How much of the veil on the left of the screen goes over it: it is
  /// dark there already.
  static const sideVeil = 0.7;

  @override
  Future<PosterSceneKey> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture(
        PosterSceneKey._(
          this,
          _layout.pixelsPerUnit(configuration.devicePixelRatio ?? 1),
        ),
      );

  @override
  ImageStreamCompleter loadImage(
    PosterSceneKey key,
    ImageDecoderCallback decode,
  ) => OneFrameImageStreamCompleter(_make(key._scale));

  Future<ImageInfo> _make(double scale) async {
    // Never decoded larger than it is shown.
    final info = await _load(
      ResizeImage(poster, width: (_layout.sharp.width * scale).ceil()),
    );
    try {
      return ImageInfo(image: _layout.draw(info.image, scale));
    } finally {
      info.dispose();
    }
  }

  static Future<ImageInfo> _load(ImageProvider image) {
    final loaded = Completer<ImageInfo>();
    final stream = image.resolve(ImageConfiguration.empty);
    late final ImageStreamListener listener;
    listener = ImageStreamListener(
      (info, _) {
        stream.removeListener(listener);
        loaded.complete(info);
      },
      onError: (error, stack) {
        stream.removeListener(listener);
        loaded.completeError(error, stack);
      },
    );
    stream.addListener(listener);
    return loaded.future;
  }

  @override
  bool operator ==(Object other) =>
      other is PosterScene &&
      other.poster == poster &&
      other._layout == _layout;

  @override
  int get hashCode => Object.hash(poster, _layout);

  @override
  String toString() => 'PosterScene($poster)';
}

/// What tells a [PosterScene] from another in the memory cache: the scene,
/// and the size it is drawn at.
@immutable
final class PosterSceneKey {
  const new _(this._scene, this._scale);

  final PosterScene _scene;
  final double _scale;

  @override
  bool operator ==(Object other) =>
      other is PosterSceneKey &&
      other._scene == _scene &&
      other._scale == _scale;

  @override
  int get hashCode => Object.hash(_scene, _scale);
}

/// Where the parts of a [PosterScene] lie, in board units.
enum _SceneLayout {
  backdrop(
    size: Size(1920, 1080),
    blurred: Rect.fromLTWH(-160, -120, 2240, 1320),
    blur: 80,
    look: PictureLook(
      brightness: 0.55,
      saturation: 1.25,
      edge: ScreenOneColors.edge,
    ),
    sharp: Rect.fromLTWH(880, -56, 1040, 1560),
  ),
  card(
    size: Size(448, 252),
    blurred: Rect.fromLTWH(-40, -40, 528, 332),
    blur: 24,
    look: PictureLook(
      brightness: 0.62,
      saturation: 1.25,
      edge: ScreenOneColors.edge,
    ),
    sharp: Rect.fromLTWH(148, -14, 300, 450),
  );

  new({
    required this.size,
    required this.blurred,
    required this.blur,
    required this.look,
    required this.sharp,
  });

  /// The whole scene.
  final Size size;

  /// The blurred copy, past the edges of the scene.
  final Rect blurred;

  /// How blurred it is (the standard deviation, as CSS says it).
  final double blur;

  /// How dark and vivid the blurred copy is.
  final PictureLook look;

  /// The sharp poster: its top shows; its bottom, where its title most
  /// often is, goes past the scene.
  final Rect sharp;

  /// The width of a backdrop in pixels: the one the metadata source gives
  /// them in. Larger, a scene would only weigh more in memory.
  static const _backdropPixels = 1280.0;

  /// How far, from the left of the sharp poster, it is fully shown.
  static const _melted = 0.58;

  /// The blur of the tiny copy, in its own pixels: enough for it to be
  /// smooth once enlarged.
  static const _tinyBlur = 4.0;

  double pixelsPerUnit(double ratio) => switch (this) {
    backdrop => min(ratio, _backdropPixels / size.width),
    // Selected, a card grows.
    card => ratio * ScreenOneScale.card,
  };

  ui.Image draw(ui.Image poster, double scale) {
    final rect = Offset.zero & size;
    final tiny = _blurredCopy(poster);
    final side = sharp.intersect(rect);
    final image = _drawn(scale, (canvas) {
      // The blurred copy is a little fainter at its edges.
      canvas.drawColor(ScreenOneColors.background, BlendMode.src);
      paintImage(
        canvas: canvas,
        rect: rect,
        image: tiny,
        fit: BoxFit.fill,
        colorFilter: ColorFilter.matrix(look.matrix),
      );
      canvas
        ..saveLayer(side, Paint())
        ..clipRect(side, doAntiAlias: false);
      paintImage(canvas: canvas, rect: sharp, image: poster, fit: BoxFit.cover);
      canvas
        ..drawRect(
          // Past the poster: its first column of pixels melts whole.
          side.inflate(2),
          Paint()
            ..blendMode = BlendMode.dstIn
            ..shader = ui.Gradient.linear(
              side.topLeft,
              Offset(side.left + side.width * _melted, side.top),
              const [Color(0x00000000), Color(0xFF000000)],
            ),
        )
        ..restore();
    });
    tiny.dispose();
    return image;
  }

  /// The scene filled with [poster], blurred, on a tiny copy.
  ui.Image _blurredCopy(ui.Image poster) => _drawn(_tinyBlur / blur, (canvas) {
    canvas.saveLayer(
      null,
      Paint()
        ..imageFilter = ui.ImageFilter.blur(
          sigmaX: blur,
          sigmaY: blur,
          tileMode: TileMode.clamp,
        ),
    );
    paintImage(canvas: canvas, rect: blurred, image: poster, fit: BoxFit.cover);
    canvas.restore();
  });

  /// What [draw] draws in board units, in one image, at [scale] rounded to
  /// whole pixels: it fills the image to its edges.
  ui.Image _drawn(double scale, void Function(Canvas canvas) draw) {
    final width = (size.width * scale).round();
    final height = (size.height * scale).round();
    final recorder = ui.PictureRecorder();
    draw(Canvas(recorder)..scale(width / size.width, height / size.height));
    final drawing = recorder.endRecording();
    final image = drawing.toImageSync(width, height);
    drawing.dispose();
    return image;
  }
}

/// What stands in for a title without any picture: a dark color, lit from
/// the top right, always the same for a title (`ImagesCas.dc.html`).
@immutable
final class TitleGround {
  /// The ground of the title [name].
  factory of(String name) {
    // Not `hashCode`, which may change from one version of Dart to the next.
    var sum = 0;
    for (final unit in name.codeUnits) {
      sum = (sum * 31 + unit) & 0x3FFFFFF;
    }
    const grounds = ScreenOneColors.titleGrounds;
    final (light, dark) = grounds[sum % grounds.length];
    return TitleGround._(light, dark);
  }

  const new _(this.light, this.dark);

  /// The color its light has.
  final Color light;

  /// Everywhere else.
  final Color dark;

  /// Fills [rect] behind a banner or a page.
  void paintScreen(Canvas canvas, Rect rect) =>
      _paint(canvas, rect, _GroundLight.screen, null);

  /// Fills [rect], a card or a poster, with the [look] of a picture there.
  void paintCard(Canvas canvas, Rect rect, PictureLook look) => _paint(
    canvas,
    rect,
    rect.width > rect.height ? _GroundLight.card : _GroundLight.poster,
    look,
  );

  void _paint(Canvas canvas, Rect rect, _GroundLight shape, PictureLook? look) {
    // Round in its own space, then widened into an ellipse.
    final ellipse = Matrix4.identity()
      ..translateByDouble(
        rect.left + rect.width * shape.at.dx,
        rect.top + rect.height * shape.at.dy,
        0,
        1,
      )
      ..scaleByDouble(
        rect.width * shape.reach.width,
        rect.height * shape.reach.height,
        1,
        1,
      );
    canvas.drawRect(
      rect,
      Paint()
        ..colorFilter = look == null ? null : ColorFilter.matrix(look.matrix)
        ..shader = ui.Gradient.radial(
          Offset.zero,
          1,
          [light, dark],
          [0, shape.end],
          TileMode.clamp,
          ellipse.storage,
        ),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is TitleGround && other.light == light && other.dark == dark;

  @override
  int get hashCode => Object.hash(light, dark);
}

/// The light of a [TitleGround]: where it is, how far it reaches, against
/// the size of what it lights, and where it ends on the way.
enum _GroundLight {
  screen(at: Offset(0.82, 0.08), reach: Size(0.78, 0.926), end: 0.78),
  card(at: Offset(0.82, 0), reach: Size(0.9375, 1.19), end: 0.9),
  poster(at: Offset(0.82, 0), reach: Size(1.29, 0.932), end: 0.9);

  new({required this.at, required this.reach, required this.end});

  final Offset at;
  final Size reach;
  final double end;
}

/// Where the name of a title is composed, in place of a logo or a picture.
enum TitleNamePlace {
  /// In the banner and on the page of the title.
  hero(
    sizes: [112, 92, 72, 58],
    lengths: [10, 18, 34],
    lines: 2,
    lineHeight: 1.06,
    gap: 12,
    subtitle: ScreenOneShowcaseText.heroSubtitle,
    subtitleLines: 1,
  ),

  /// On a card of a row.
  card(
    sizes: [44, 34, 27],
    lengths: [10, 18],
    lines: 2,
    lineHeight: 1.1,
    gap: 4,
    subtitle: ScreenOneShowcaseText.cardSubtitle,
    subtitleLines: 1,
  ),

  /// On a poster.
  poster(
    sizes: [30, 25, 21],
    lengths: [10, 24],
    lines: 3,
    lineHeight: 1.12,
    gap: 6,
    subtitle: ScreenOneShowcaseText.posterSubtitle,
    subtitleLines: 2,
  );

  new({
    required this.sizes,
    required this.lengths,
    required this.lines,
    required this.lineHeight,
    required this.gap,
    required this.subtitle,
    required this.subtitleLines,
  });

  /// The sizes a name takes, the largest first.
  final List<double> sizes;

  /// The longest name, in characters, of each size but the last.
  final List<int> lengths;

  /// The most lines of a name.
  final int lines;

  /// The height of a line, against its size.
  final double lineHeight;

  /// Between the name and what follows it.
  final double gap;

  /// What follows the name.
  final TextStyle subtitle;

  /// The most lines of what follows the name.
  final int subtitleLines;
}

/// The name of a title, composed as a logo would be: as large as its length
/// allows, and what follows « : » or a dash under it, smaller
/// (`ImagesProposition.dc.html`).
class TitleName extends StatelessWidget {
  /// The name [title] at [place], within [room].
  const new(
    this.title, {
    required this.place,
    required this.room,
    this.opacity = 1,
    super.key,
  });

  /// The whole name: « Noir comme neige : Chute libre ».
  final String title;

  /// Where it is.
  final TitleNamePlace place;

  /// The most room it takes.
  final Size room;

  /// How much it shows, from 0 to 1.
  final double opacity;

  static final _colon = RegExp(r'\s+:\s+');
  static final _dash = RegExp(r'\s+[-–—]\s+');

  /// [title] in two: the name, and what follows « : », or else a dash, with
  /// spaces around it; empty when nothing does.
  static (String, String) split(String title) {
    final whole = title.trim();
    final mark = _colon.firstMatch(whole) ?? _dash.firstMatch(whole);
    return mark == null
        ? (whole, '')
        : (whole.substring(0, mark.start), whole.substring(mark.end));
  }

  /// The sizes already worked out, the oldest first: the rows are built at
  /// each press of the remote.
  static final _known = <(String, TitleNamePlace, Size, TextScaler), double>{};
  static const _knownMost = 256;

  double _sizeOf(String name, String after, TextScaler scaler) {
    final key = (title, place, room, scaler);
    if (_known[key] case final known?) return known;
    final sizes = place.sizes;
    var index = place.lengths.indexWhere((most) => name.length <= most);
    if (index < 0) index = sizes.length - 1;
    // A size too large for the longest word, or for the room, gives way to
    // the next one.
    while (index < sizes.length - 1 &&
        !_fits(name, after, sizes[index], scaler)) {
      index++;
    }
    if (_known.length >= _knownMost) _known.remove(_known.keys.first);
    return _known[key] = sizes[index];
  }

  bool _fits(String name, String after, double size, TextScaler scaler) {
    final painter = TextPainter(
      text: TextSpan(text: name, style: _style(size)),
      maxLines: place.lines,
      textDirection: TextDirection.ltr,
      textScaler: scaler,
    )..layout(maxWidth: room.width);
    final subtitle = place.subtitle;
    final under = after.isEmpty
        ? 0.0
        : place.gap + scaler.scale(subtitle.fontSize!) * subtitle.height!;
    final fits =
        painter.minIntrinsicWidth <= room.width &&
        !painter.didExceedMaxLines &&
        painter.height + under <= room.height;
    painter.dispose();
    return fits;
  }

  TextStyle _style(double size) =>
      ScreenOneShowcaseText.titleName(size, height: place.lineHeight);

  TextStyle _shown(TextStyle style) {
    final color = style.color!;
    return opacity == 1
        ? style
        : style.copyWith(color: color.withValues(alpha: color.a * opacity));
  }

  @override
  Widget build(BuildContext context) {
    final (name, after) = split(title);
    final size = _sizeOf(name, after, MediaQuery.textScalerOf(context));
    return Semantics(
      label: title,
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: room.width),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          spacing: place.gap,
          children: [
            Text(
              name,
              maxLines: place.lines,
              overflow: TextOverflow.ellipsis,
              style: _shown(_style(size)),
            ),
            if (after.isNotEmpty)
              Text(
                after,
                maxLines: place.subtitleLines,
                overflow: TextOverflow.ellipsis,
                style: _shown(place.subtitle),
              ),
          ],
        ),
      ),
    );
  }
}
