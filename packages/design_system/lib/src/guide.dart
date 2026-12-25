import 'dart:async';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:screen_one_design_system/src/badges.dart';
import 'package:screen_one_design_system/src/buttons.dart';
import 'package:screen_one_design_system/src/colors.dart';
import 'package:screen_one_design_system/src/design_canvas.dart';
import 'package:screen_one_design_system/src/effects.dart';
import 'package:screen_one_design_system/src/icons/icons.dart';
import 'package:screen_one_design_system/src/live.dart';
import 'package:screen_one_design_system/src/pictures.dart';
import 'package:screen_one_design_system/src/pointer.dart';
import 'package:screen_one_design_system/src/progress.dart';
import 'package:screen_one_design_system/src/selectable.dart';
import 'package:screen_one_design_system/src/shapes.dart';
import 'package:screen_one_design_system/src/text.dart';

/// The measures of the TV guide (`GuideTV.dc.html`).
abstract final class GuideMetrics {
  /// Board units for a minute of programmes.
  static const perMinute = 9.6;

  /// The minutes in sight, from the start of the window.
  static const windowMinutes = 150;

  /// The window moves by this many minutes.
  static const step = 30;

  /// From the top of a row to the top of the next.
  static const rowExtent = 88.0;

  /// The height of a row.
  static const rowHeight = 80.0;

  /// The rows in sight.
  static const rowsShown = 5;

  /// Where the programmes start, from the left of the screen.
  static const programsLeft = 416.0;

  /// The width of the programmes in sight.
  static const double programsWidth = windowMinutes * perMinute;

  /// The width of the programmes in sight around [context]: more on a
  /// screen wider than 16:9.
  static double programsWidthOf(BuildContext context) =>
      programsWidth +
      max(0, MediaQuery.sizeOf(context).width - DesignCanvas.width);

  /// The width of a minute around [context].
  static double perMinuteOf(BuildContext context) =>
      programsWidthOf(context) / windowMinutes;

  /// The rows in sight, on a canvas [height] tall.
  static int rowsIn(double height) =>
      rowsShown + max(0, (height - DesignCanvas.height) ~/ rowExtent);
}

/// What the guide says of the programme selected, at the top (`h` of
/// `GuideTV.dc.html`): when it is on, its channel, its title, what it is,
/// and how far it went.
class GuideHero extends StatelessWidget {
  /// The programme [title] on [channel].
  const new({
    required this.state,
    required this.channel,
    required this.title,
    this.live = false,
    this.stateMuted = false,
    this.time = '',
    this.channelInfo = '',
    this.titleMuted = false,
    this.meta = '',
    this.badges = const [],
    this.overview = '',
    this.progress,
    this.remaining = '',
    super.key,
  });

  /// « En direct », « À 22:45 », « Terminé », « Pas de guide »; nothing
  /// while the guide is read.
  final String state;

  /// The programme is on: [state] shows on red, with a breathing dot.
  final bool live;

  /// [state] is fainter: the programme is over, or not known.
  final bool stateMuted;

  /// « 21:10 – 22:45 · 1 h 35 »; nothing when not known.
  final String time;

  /// The name of the channel.
  final String channel;

  /// « n° 2 · International ».
  final String channelInfo;

  /// The programme, or the channel when the guide has none.
  final String title;

  /// [title] is fainter: the guide has no programme.
  final bool titleMuted;

  /// The episode, or the genre and the year.
  final String meta;

  /// After [meta]: the rating, « Inédit ».
  final List<String> badges;

  /// What the programme is about, in two lines at most.
  final String overview;

  /// How much of the programme went by, while it is on.
  final double? progress;

  /// « Il reste 42 min ».
  final String remaining;

  /// Its width on the board.
  static const width = 980.0;

  static const _lineHeight = 34.0;
  static const _gap = 16.0;
  static const _titleTop = 16.0;
  static const _titleHeight = 72.0;
  static const _metaTop = 6.0;
  static const _metaHeight = 32.0;
  static const _metaGap = 14.0;
  static const _overviewTop = 16.0;
  static const _overviewWidth = 860.0;
  static const _overviewHeight = 72.0;
  static const _progressTop = 18.0;
  static const _progressHeight = 26.0;
  static const _progressWidth = 300.0;
  static const _dot = 5.0;
  static const _liveDot = 9.0;
  static const _chipPadding = EdgeInsets.symmetric(horizontal: 14, vertical: 4);
  static const _chipRadius = 18.0;
  static const _chipGap = 8.0;
  static const _liveChip = Color(0x29FF453A);
  static const _chip = Color(0x1AFFFFFF);
  static const _dotColor = Color(0x66F5F5F7);
  static const _titleShadow = [
    Shadow(color: Color(0x66000000), offset: Offset(0, 4), blurRadius: 30),
  ];
  static const _overviewShadow = [
    Shadow(color: Color(0x8C000000), offset: Offset(0, 2), blurRadius: 14),
  ];

  @override
  Widget build(BuildContext context) {
    final full = Effects.of(context) == EffectsLevel.full;
    final progress = this.progress;
    return SizedBox(
      width: width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: _lineHeight,
            child: Row(
              spacing: _gap,
              children: [
                if (state.isNotEmpty)
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: live ? _liveChip : _chip,
                      borderRadius: BorderRadius.circular(_chipRadius),
                    ),
                    child: Padding(
                      padding: _chipPadding,
                      child: Row(
                        spacing: _chipGap,
                        children: [
                          if (live) const LiveDot(size: _liveDot),
                          Text(
                            state,
                            style: stateMuted
                                ? ScreenOneGuideText.stateMuted
                                : ScreenOneGuideText.state,
                          ),
                        ],
                      ),
                    ),
                  ),
                if (time.isNotEmpty) ...[
                  Text(time, style: ScreenOneGuideText.time),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      color: _dotColor,
                      shape: BoxShape.circle,
                    ),
                    child: SizedBox.square(dimension: _dot),
                  ),
                ],
                Flexible(
                  child: Text(
                    channel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: ScreenOneGuideText.channel,
                  ),
                ),
                if (channelInfo.isNotEmpty)
                  Text(channelInfo, style: ScreenOneGuideText.channelInfo),
              ],
            ),
          ),
          const SizedBox(height: _titleTop),
          SizedBox(
            height: _titleHeight,
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style:
                  (titleMuted
                          ? ScreenOneGuideText.titleMuted
                          : ScreenOneGuideText.title)
                      .copyWith(shadows: full ? _titleShadow : null),
            ),
          ),
          const SizedBox(height: _metaTop),
          SizedBox(
            height: _metaHeight,
            child: Row(
              spacing: _metaGap,
              children: [
                Flexible(
                  child: Text(
                    meta,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: ScreenOneGuideText.meta,
                  ),
                ),
                if (badges.isNotEmpty) VersionBadges(badges),
              ],
            ),
          ),
          const SizedBox(height: _overviewTop),
          SizedBox(
            width: _overviewWidth,
            height: _overviewHeight,
            child: Text(
              overview,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: ScreenOneGuideText.overview.copyWith(
                shadows: full ? _overviewShadow : null,
              ),
            ),
          ),
          const SizedBox(height: _progressTop),
          SizedBox(
            height: _progressHeight,
            child: AnimatedOpacity(
              opacity: progress == null ? 0 : 1,
              duration: ScreenOneMotion.bar,
              curve: ScreenOneMotion.ease,
              child: Row(
                spacing: _gap,
                children: [
                  SizedBox(
                    width: _progressWidth,
                    child: ProgressLine(progress ?? 0),
                  ),
                  Text(remaining, style: ScreenOneGuideText.remaining),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// What the guide shows behind the selected programme when it has no
/// picture (see [GuidePicture]): the [logo] of the channel, large, or its
/// [name], on a soft glow; it fades from one channel to the next.
class GuideBackdrop extends StatelessWidget {
  /// The channel [name], showing [logo] if any.
  const new({required this.name, this.logo, super.key});

  /// The name of the channel.
  final String name;

  /// Its logo.
  final ImageProvider? logo;

  /// Its size on the board.
  static const size = Size(640, 330);

  static const _logoBounds = Size(380, 140);
  static const _logoArea = 25900.0;
  static const _logoOpacity = 0.92;
  static const _longName = 16;
  static const _glowSpread = 120.0;
  static const _glow = RadialGradient(
    radius: 0.75,
    colors: [Color(0x0FF5F5F7), Color(0x05F5F5F7), Color(0x00050507)],
    stops: [0, 0.38, 0.68],
  );

  @override
  Widget build(BuildContext context) {
    final nameText = ConstrainedBox(
      constraints: BoxConstraints(maxWidth: size.width),
      child: Text(
        name,
        textAlign: TextAlign.center,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: name.length > _longName
            ? ScreenOneGuideText.backdropLongName
            : ScreenOneGuideText.backdropName,
      ),
    );
    return SizedBox.fromSize(
      size: size,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          const Positioned(
            left: -_glowSpread,
            top: -_glowSpread,
            right: -_glowSpread,
            bottom: -_glowSpread,
            child: DecoratedBox(decoration: BoxDecoration(gradient: _glow)),
          ),
          AnimatedSwitcher(
            duration: ScreenOneMotion.backdrop,
            child: KeyedSubtree(
              key: ValueKey((name, logo)),
              child: EvenLogo(
                logo: logo,
                bounds: _logoBounds,
                area: _logoArea,
                opacity: _logoOpacity,
                fallback: nameText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The picture of the selected programme, large behind the guide, over the
/// logo of its channel; it fades from one programme to the next.
///
/// The picture and the veils over it are drawn once into one image
/// (CLAUDE.md, « Fond préparé »), as high as the veils let it show: the
/// lower half of the screen, where the grid moves, is left alone. One fade
/// runs at a time, so two pictures at most lie over each other.
///
/// Without a picture, or when it is too small or too narrow to be shown
/// large, nothing is drawn: the [GuideBackdrop] shows.
class GuidePicture extends StatefulWidget {
  /// The picture [image].
  const new({required this.image, super.key});

  /// The picture of the programme, if any.
  final ImageProvider? image;

  /// Its size on the board: below, the veils hide it.
  static const size = Size(1920, 584);

  /// Where the picture lies on the board, filled.
  static const _frame = Rect.fromLTWH(180, -24, 1780, 1001);

  /// The screen the veils lie on.
  static const _screen = Rect.fromLTWH(0, 0, 1920, 1080);

  /// The smallest picture shown large, in pixels: a thumbnail would blur.
  static const _minWidth = 640;

  /// The narrowest picture shown large, its width over its height: little
  /// would be seen of a poster.
  static const _minRatio = 1.2;

  @override
  State<GuidePicture> createState() => _GuidePictureState();
}

class _GuidePictureState extends State<GuidePicture>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fade;

  /// The picture shown, prepared, and the one it covers while it fades in.
  ui.Image? _front;
  ui.Image? _back;

  /// The picture to show once the fade under way ends, if [_waiting]; none
  /// to show the logo.
  ui.Image? _next;
  var _waiting = false;

  ImageStream? _stream;
  ImageStreamListener? _listener;

  /// The image asked for, and the pixels in a board unit it was asked at.
  ImageProvider? _asked;
  double? _askedAt;

  /// Fades the last picture out when the next one is late: it would lie
  /// under the text of another programme.
  Timer? _late;

  @override
  void initState() {
    super.initState();
    _fade = AnimationController(vsync: this, duration: ScreenOneMotion.backdrop)
      ..addStatusListener(_onFade);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _load();
  }

  @override
  void didUpdateWidget(GuidePicture oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.image != oldWidget.image) _load();
  }

  @override
  void dispose() {
    _stopListening();
    _fade.dispose();
    _front?.dispose();
    _back?.dispose();
    _next?.dispose();
    super.dispose();
  }

  void _load() {
    final image = widget.image;
    final density = MediaQuery.devicePixelRatioOf(context);
    if (image == _asked && density == _askedAt) return;
    _asked = image;
    _askedAt = density;
    _stopListening();
    // The picture that waits is of another programme.
    _next?.dispose();
    _next = null;
    if (image == null) {
      _show(null);
      return;
    }
    // Never decoded larger than it is shown, nor larger than it is.
    final width = (GuidePicture._frame.width * density).ceil();
    final stream = ResizeImage(
      image,
      width: width,
      height: (GuidePicture._frame.height * density).ceil(),
      policy: ResizeImagePolicy.fit,
    ).resolve(createLocalImageConfiguration(context));
    var arrived = false;
    final listener = ImageStreamListener(
      (info, _) {
        arrived = true;
        _late?.cancel();
        final picture = info.image;
        final large =
            picture.width >= min(GuidePicture._minWidth, width) &&
            picture.width >= picture.height * GuidePicture._minRatio;
        _show(large ? _prepare(picture, density) : null);
        info.dispose();
      },
      onError: (_, _) {
        // Common: the addresses of a guide often point to nothing, and the
        // cache of the pictures says so in the log. The logo shows.
        arrived = true;
        _late?.cancel();
        _show(null);
      },
    );
    _stream = stream..addListener(listener);
    _listener = listener;
    if (!arrived) {
      _late = Timer(ScreenOneMotion.backdropWait, () => _show(null));
    }
  }

  void _stopListening() {
    _late?.cancel();
    _late = null;
    if (_listener case final listener?) _stream?.removeListener(listener);
    _stream = null;
    _listener = null;
  }

  /// [picture] in its place under the veils, in one image: no larger than
  /// the picture needs, at [density] pixels in a board unit at most.
  static ui.Image _prepare(ui.Image picture, double density) {
    final scale = min(density, picture.width / GuidePicture._frame.width);
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)
      ..scale(scale)
      ..drawRect(
        GuidePicture._screen,
        Paint()..color = ScreenOneColors.background,
      );
    paintImage(
      canvas: canvas,
      rect: GuidePicture._frame,
      image: picture,
      fit: BoxFit.cover,
    );
    // A little beyond the screen: the last pixels of the image may be a part
    // of a board unit, and would show without their veils.
    for (final veil in GuideVeils._veils) {
      canvas.drawRect(
        GuidePicture._screen.inflate(4),
        Paint()..shader = veil.createShader(GuidePicture._screen),
      );
    }
    final drawing = recorder.endRecording();
    final image = drawing.toImageSync(
      (GuidePicture.size.width * scale).ceil(),
      (GuidePicture.size.height * scale).ceil(),
    );
    drawing.dispose();
    return image;
  }

  /// Fades to [image], or to the logo without one: at once, or when the
  /// fade under way ends.
  void _show(ui.Image? image) {
    if (_fade.isAnimating) {
      _next?.dispose();
      _next = image;
      _waiting = true;
      return;
    }
    if (image == null) {
      if (_front != null) _fade.reverse();
      return;
    }
    setState(() {
      _back = _front;
      _front = image;
    });
    _fade.forward(from: 0);
  }

  void _onFade(AnimationStatus status) {
    // `forward(from: 0)` first says it is dismissed: nothing ended.
    if (status.isAnimating || (status.isDismissed && _back != null)) return;
    setState(() {
      _back?.dispose();
      _back = null;
      if (status.isDismissed) {
        _front?.dispose();
        _front = null;
      }
    });
    if (!_waiting) return;
    final next = _next;
    _next = null;
    _waiting = false;
    _show(next);
  }

  @override
  Widget build(BuildContext context) => SizedBox.fromSize(
    size: GuidePicture.size,
    child: Stack(
      fit: StackFit.expand,
      children: [
        if (_back case final back?) RawImage(image: back, fit: BoxFit.fill),
        if (_front case final front?)
          FadeTransition(
            opacity: _fade,
            child: RawImage(image: front, fit: BoxFit.fill),
          ),
      ],
    ),
  );
}

/// The veils over what lies behind the guide, that keep its text
/// readable: drawn once.
class GuideVeils extends StatelessWidget {
  /// The veils.
  const new({super.key});

  static const _left = LinearGradient(
    colors: [
      Color(0xF5050507),
      Color(0xD1050507),
      Color(0x4D050507),
      Color(0x00050507),
    ],
    stops: [0, 0.3, 0.56, 0.72],
  );
  static const _bottom = LinearGradient(
    begin: Alignment.bottomCenter,
    end: Alignment.topCenter,
    colors: [
      ScreenOneColors.background,
      ScreenOneColors.background,
      Color(0xD1050507),
      Color(0x40050507),
      Color(0x00050507),
    ],
    stops: [0, 0.46, 0.55, 0.72, 0.84],
  );
  static const _top = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0x9E050507), Color(0x00050507)],
    stops: [0, 0.16],
  );

  /// The veils, one over the other.
  static const List<Gradient> _veils = [_left, _bottom, _top];

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: Stack(
      fit: StackFit.expand,
      children: [
        for (final veil in _veils)
          DecoratedBox(decoration: BoxDecoration(gradient: veil)),
      ],
    ),
  );
}

/// How a pill of the guide looks, when not selected.
enum GuidePillLook {
  /// A list among others.
  rest,

  /// The list shown.
  chosen,

  /// Back to the genres.
  back,
}

/// A pill of the row above the guide: a list of channels, a genre, back to
/// the genres, or an icon alone.
class GuidePill extends StatelessWidget {
  /// The pill [name].
  const new(
    this.name, {
    this.value = '',
    this.count,
    this.look = GuidePillLook.rest,
    this.selected = false,
    this.drill = false,
    this.close = false,
    this.semanticsLabel,
    super.key,
  }) : icon = null;

  /// The pill of an [icon] alone, read out as [label]: the search.
  const new icon(
    IconShape this.icon, {
    required String label,
    this.selected = false,
    super.key,
  }) : name = '',
       value = '',
       count = null,
       look = GuidePillLook.rest,
       drill = false,
       close = false,
       semanticsLabel = label;

  /// « Mes chaînes », « Sport »; empty for an [icon].
  final String name;

  /// What it shows in place of a name, if anything.
  final IconShape? icon;

  /// After [name], fainter: what is chosen in it.
  final String value;

  /// The channels it holds.
  final String? count;

  /// How it looks, when not [selected].
  final GuidePillLook look;

  /// Whether the remote is on it.
  final bool selected;

  /// It opens subgroups: a chevron after it.
  final bool drill;

  /// It ends something, the visit of a country: a cross after it.
  final bool close;

  /// What it is read out as, when its text does not say what it does.
  final String? semanticsLabel;

  static const _height = 50.0;
  static const _padding = EdgeInsets.symmetric(horizontal: 22);
  static const _iconPadding = EdgeInsets.symmetric(horizontal: 16);
  static const _iconAlone = 26.0;
  static const _gap = 10.0;
  static const _backIcon = 20.0;
  static const _drillIcon = 16.0;
  static const _drillOpacity = 0.7;
  static const _closeIcon = 16.0;
  static const _chosen = Color(0x24E3C07E);
  static const _back = Color(0x14E3C07E);
  static const _rest = Color(0x0FFFFFFF);
  static const _restText = Color(0xD1F5F5F7);
  static const _chosenSub = Color(0xBFE3C07E);
  static const _restSub = Color(0x73F5F5F7);

  @override
  Widget build(BuildContext context) {
    final (background, color, sub) = selected
        ? (
            ScreenOneColors.selection,
            ScreenOneColors.onSelection,
            ScreenOneColors.settingValueOnSelection,
          )
        : switch (look) {
            GuidePillLook.chosen => (
              _chosen,
              ScreenOneColors.champagne,
              _chosenSub,
            ),
            GuidePillLook.back => (_back, ScreenOneColors.champagne, _restSub),
            GuidePillLook.rest => (_rest, _restText, _restSub),
          };
    final count = this.count;
    final icon = this.icon;
    final pill = SmoothScale(
      scale: selected ? ScreenOneScale.pill : 1,
      duration: ScreenOneMotion.bar,
      curve: ScreenOneMotion.curve,
      child: AnimatedContainer(
        duration: ScreenOneMotion.color,
        curve: ScreenOneMotion.ease,
        height: _height,
        padding: icon == null ? _padding : _iconPadding,
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(_height / 2),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: _gap,
          children: [
            if (look == GuidePillLook.back)
              ScreenOneIcon(
                ScreenOneIcons.chevronBack,
                size: _backIcon,
                color: color,
              ),
            if (icon != null)
              ScreenOneIcon(icon, size: _iconAlone, color: color)
            else
              Text(name, style: ScreenOneGuideText.pill.copyWith(color: color)),
            if (value.isNotEmpty)
              Text(
                value,
                style: ScreenOneGuideText.pillValue.copyWith(color: sub),
              ),
            if (count != null)
              Text(
                count,
                style: ScreenOneGuideText.pillCount.copyWith(color: sub),
              ),
            if (drill)
              Opacity(
                opacity: _drillOpacity,
                child: ScreenOneIcon(
                  ScreenOneIcons.chevron,
                  size: _drillIcon,
                  color: color,
                ),
              ),
            if (close)
              ScreenOneIcon(
                ScreenOneIcons.close,
                size: _closeIcon,
                color: color,
              ),
          ],
        ),
      ),
    );
    return switch (semanticsLabel) {
      null => pill,
      final label => Semantics(
        label: label,
        button: true,
        excludeSemantics: true,
        child: pill,
      ),
    };
  }
}

/// The row of pills above the guide: it slides to keep the [selected] one
/// in sight, and fades at the edges where more pills lie.
class GuidePillRow extends StatefulWidget {
  /// The [pills], with [selected] in sight.
  const new({required this.pills, required this.selected, super.key});

  /// [GuidePill]s.
  final List<Widget> pills;

  /// The pill to keep in sight.
  final int selected;

  /// Its size on the board.
  static const size = Size(1680, 58);

  @override
  State<GuidePillRow> createState() => _GuidePillRowState();
}

class _GuidePillRowState extends State<GuidePillRow> {
  final _scroll = ScrollController();
  final List<GlobalKey> _keys = [];

  static const _top = 4.0;
  static const _gap = 10.0;
  static const _leftFade = 80.0;
  static const _rightFade = 120.0;

  /// Where the selected pill settles, from the left of the row.
  static const _settle = 0.42;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _reveal(jump: true));
  }

  @override
  void didUpdateWidget(GuidePillRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selected != widget.selected ||
        oldWidget.pills.length != widget.pills.length) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _reveal());
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _reveal({bool jump = false}) {
    if (!mounted || widget.selected >= _keys.length) return;
    // A mouse scrolls it itself: the pills do not slide under it.
    if (!jump && PointerWatch.inUse(context)) return;
    final pill = _keys[widget.selected].currentContext;
    if (pill == null) return;
    // Only when it does not all fit: the pills then lie from the left.
    final position = _scroll.position;
    if (position.maxScrollExtent <= 0) return;
    final box = pill.findRenderObject()! as RenderBox;
    final row = context.findRenderObject()! as RenderBox;
    final left = box.localToGlobal(Offset.zero, ancestor: row).dx;
    final target =
        (position.pixels + left + box.size.width / 2 - row.size.width * _settle)
            .clamp(0.0, position.maxScrollExtent);
    if (jump) {
      _scroll.jumpTo(target);
    } else {
      _scroll.animateTo(
        target,
        duration: ScreenOneMotion.pillRow,
        curve: ScreenOneMotion.curve,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    while (_keys.length < widget.pills.length) {
      _keys.add(GlobalKey());
    }
    return SizedBox(
      width:
          GuidePillRow.size.width +
          max(0, MediaQuery.sizeOf(context).width - DesignCanvas.width),
      height: GuidePillRow.size.height,
      child: Stack(
        children: [
          Positioned.fill(
            top: _top,
            child: StripScroll(
              controller: _scroll,
              child: SingleChildScrollView(
                controller: _scroll,
                scrollDirection: Axis.horizontal,
                physics: const NeverScrollableScrollPhysics(),
                clipBehavior: Clip.none,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: _gap,
                  children: [
                    for (final (index, pill) in widget.pills.indexed)
                      KeyedSubtree(key: _keys[index], child: pill),
                  ],
                ),
              ),
            ),
          ),
          ListenableBuilder(
            listenable: _scroll,
            builder: (context, _) {
              final position = _scroll.hasClients ? _scroll.position : null;
              final before = (position?.pixels ?? 0) > 0;
              final after =
                  position != null &&
                  position.hasContentDimensions &&
                  position.pixels < position.maxScrollExtent;
              return Stack(
                children: [
                  _fade(before, left: true),
                  _fade(after, left: false),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _fade(bool shown, {required bool left}) => Positioned(
    left: left ? 0 : null,
    right: left ? null : 0,
    top: 0,
    bottom: 0,
    width: left ? _leftFade : _rightFade,
    child: IgnorePointer(
      child: AnimatedOpacity(
        opacity: shown ? 1 : 0,
        duration: ScreenOneMotion.fade,
        curve: ScreenOneMotion.ease,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: left ? Alignment.centerLeft : Alignment.centerRight,
              end: left ? Alignment.centerRight : Alignment.centerLeft,
              colors: const [ScreenOneColors.background, Color(0x00050507)],
              stops: [if (left) 0.1 else 0.15, 1],
            ),
          ),
        ),
      ),
    ),
  );
}

/// A programme in a row of the guide: where it lies, in minutes from the
/// start of the grid, and what it says.
typedef GuideSlot = ({
  /// Where it starts, in minutes from the start of the grid.
  double start,

  /// Where it ends, in minutes from the start of the grid.
  double end,

  /// Its title, or « Programme non communiqué ».
  String title,

  /// « 21:10 – 22:45 », or nothing.
  String time,

  /// The guide has no programme here: the title leans, and is faint.
  bool missing,

  /// Whether it is on.
  bool live,

  /// Whether it is over.
  bool past,

  /// How much of it went by, while it is on.
  double progress,
});

/// The ruler of times above the guide: a tick every half hour, and the
/// time now on a champagne pill.
class GuideRuler extends StatelessWidget {
  /// The ruler of the grid, [ticks] every half hour from its start.
  const new({
    required this.ticks,
    required this.now,
    required this.clock,
    required this.window,
    super.key,
  });

  /// « 21:00 », « 21:30 »… from the start of the grid.
  final List<String> ticks;

  /// The time now, in minutes from the start of the grid.
  final double now;

  /// The time now: « 21:47 ».
  final String clock;

  /// The start of the window in sight, in minutes from the start of the
  /// grid.
  final double window;

  /// Its height on the board.
  static const height = 44.0;

  static const _top = 6.0;
  static const _tickHeight = 32.0;
  static const _tickPadding = 12.0;
  static const _tick = Color(0x2EFFFFFF);
  static const _nowPadding = 12.0;
  static const _nowShadow = [
    BoxShadow(color: Color(0x66000000), offset: Offset(0, 4), blurRadius: 16),
  ];

  @override
  Widget build(BuildContext context) {
    final full = Effects.of(context) == EffectsLevel.full;
    return SizedBox(
      width: GuideMetrics.programsWidthOf(context),
      height: height,
      child: ClipRect(
        child: GuideStrip(
          window: window,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              for (final (index, label) in ticks.indexed)
                Positioned(
                  left:
                      index *
                      GuideMetrics.step *
                      GuideMetrics.perMinuteOf(context),
                  top: _top,
                  height: _tickHeight,
                  child: Container(
                    padding: const EdgeInsets.only(left: _tickPadding),
                    alignment: Alignment.centerLeft,
                    decoration: const BoxDecoration(
                      border: Border(left: BorderSide(color: _tick)),
                    ),
                    child: Text(label, style: ScreenOneGuideText.tick),
                  ),
                ),
              Positioned(
                left: now * GuideMetrics.perMinuteOf(context),
                top: _top,
                height: _tickHeight,
                child: FractionalTranslation(
                  translation: const Offset(-0.5, 0),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: _nowPadding,
                    ),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: ScreenOneColors.champagne,
                      borderRadius: BorderRadius.circular(_tickHeight / 2),
                      boxShadow: full ? _nowShadow : null,
                    ),
                    child: Text(clock, style: ScreenOneGuideText.now),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The programmes of the guide, sliding together when the window moves:
/// [child] lies from the start of the grid, and the [window] in sight
/// shows.
class GuideStrip extends StatelessWidget {
  /// [child], showing from [window].
  const new({required this.window, required this.child, super.key});

  /// The start of the window in sight, in minutes from the start of the
  /// grid.
  final double window;

  /// What lies along the grid.
  final Widget child;

  /// The length of the strip, longer than any grid: a click reaches what is
  /// scrolled into view.
  static const _minutes = 2880.0;

  @override
  Widget build(BuildContext context) {
    final perMinute = GuideMetrics.perMinuteOf(context);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: 0,
          top: 0,
          bottom: 0,
          width: _minutes * perMinute,
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: window * perMinute),
            duration: ScreenOneMotion.pillRow,
            curve: ScreenOneMotion.curve,
            builder: (context, shift, strip) =>
                Transform.translate(offset: Offset(-shift, 0), child: strip),
            child: RepaintBoundary(child: child),
          ),
        ),
      ],
    );
  }
}

/// The card of a channel at the start of its row: its logo, or its name,
/// with its [country] when it is foreign.
class GuideChannelCard extends StatelessWidget {
  /// The card of the channel [name].
  const new({
    required this.name,
    this.logo,
    this.country,
    this.selected = false,
    this.rowSelected = false,
    super.key,
  });

  /// The name of the channel.
  final String name;

  /// Its logo.
  final ImageProvider? logo;

  /// The code of its country, when foreign: « BE ».
  final String? country;

  /// Whether the remote is on it: OK adds it to « Mes chaînes ».
  final bool selected;

  /// Whether the remote is on its row.
  final bool rowSelected;

  /// Its size on the board.
  static const size = Size(196, 68);

  static const _radius = 12.0;
  static const _card = Color(0xFF131317);
  static const _rowEdge = Color(0x8CE3C07E);
  static const _logoBounds = Size(150, 42);
  static const _logoArea = 4200.0;
  static const _namePadding = 12.0;
  static const _longName = 22;
  static const _mediumName = 14;
  static const _codeCorner = -8.0;
  static const _codePadding = EdgeInsets.symmetric(horizontal: 7, vertical: 1);
  static const _codeRadius = 7.0;
  static const _codeCard = Color(0xFF1C1C22);
  static const _codeEdge = Color(0x47FFFFFF);
  static const _shadow = [
    BoxShadow(color: ScreenOneColors.selection, spreadRadius: 2),
    BoxShadow(color: Color(0x80000000), offset: Offset(0, 12), blurRadius: 30),
  ];

  @override
  Widget build(BuildContext context) {
    final full = Effects.of(context) == EffectsLevel.full;
    final country = this.country;
    final style = switch (name.length) {
      > _longName => ScreenOneGuideText.cardLongName,
      > _mediumName => ScreenOneGuideText.cardMediumName,
      _ => ScreenOneGuideText.cardName,
    };
    return SmoothScale(
      scale: selected ? ScreenOneScale.pill : 1,
      duration: ScreenOneMotion.bar,
      curve: ScreenOneMotion.curve,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          AnimatedContainer(
            duration: ScreenOneMotion.color,
            curve: ScreenOneMotion.ease,
            width: size.width,
            height: size.height,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: _card,
              borderRadius: BorderRadius.circular(_radius),
              border: Border.all(
                color: selected
                    ? ScreenOneColors.selection
                    : rowSelected
                    ? _rowEdge
                    : ScreenOneColors.clear,
              ),
              boxShadow: selected
                  ? (full ? _shadow : _shadow.take(1).toList())
                  : null,
            ),
            child: EvenLogo(
              logo: logo,
              bounds: _logoBounds,
              area: _logoArea,
              fallback: Padding(
                padding: const EdgeInsets.symmetric(horizontal: _namePadding),
                child: Text(
                  name,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: style,
                ),
              ),
            ),
          ),
          if (country != null)
            Positioned(
              left: _codeCorner,
              top: _codeCorner,
              child: Container(
                padding: _codePadding,
                decoration: BoxDecoration(
                  color: _codeCard,
                  borderRadius: BorderRadius.circular(_codeRadius),
                  border: Border.all(color: _codeEdge),
                ),
                child: Text(country, style: ScreenOneGuideText.countryCode),
              ),
            ),
        ],
      ),
    );
  }
}

/// A row of the guide: the [number] of the channel in « Mes chaînes », its
/// [card], then its programmes, the [selected] one lit.
class GuideRow extends StatelessWidget {
  /// The row of the channel shown by [card].
  const new({
    required this.number,
    required this.card,
    required this.slots,
    required this.window,
    this.rowSelected = false,
    this.selected,
    this.around,
    super.key,
  });

  /// « 2 », or nothing.
  final String number;

  /// A [GuideChannelCard].
  final Widget card;

  /// The programmes, in order.
  final List<GuideSlot> slots;

  /// The start of the window in sight, in minutes from the start of the
  /// grid.
  final double window;

  /// Whether the remote is on this row.
  final bool rowSelected;

  /// The programme the remote is on, if any, in [slots].
  final int? selected;

  /// Wraps the programme at an index of [slots], for the mouse.
  final Widget Function(int index, Widget cell)? around;

  static const _channelLeft = 120.0;
  static const _numberWidth = 44.0;
  static const _numberGap = 12.0;
  static const _numberRest = Color(0x73F5F5F7);

  /// Programmes this far out of the window are not built.
  static const int _margin = GuideMetrics.windowMinutes;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: GuideMetrics.rowHeight,
    child: Stack(
      children: [
        Positioned(
          left: _channelLeft,
          top: 0,
          bottom: 0,
          child: Row(
            spacing: _numberGap,
            children: [
              SizedBox(
                width: _numberWidth,
                child: AnimatedDefaultTextStyle(
                  duration: ScreenOneMotion.color,
                  style: ScreenOneGuideText.number.copyWith(
                    color: rowSelected ? ScreenOneColors.text : _numberRest,
                  ),
                  child: Text(number, textAlign: TextAlign.right),
                ),
              ),
              card,
            ],
          ),
        ),
        Positioned(
          left: GuideMetrics.programsLeft,
          top: 0,
          width: GuideMetrics.programsWidthOf(context),
          height: GuideMetrics.rowHeight,
          child: ClipRect(
            child: GuideStrip(
              window: window,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  for (final (index, slot) in slots.indexed)
                    if (slot.end > window - _margin &&
                        slot.start < window + 2 * _margin)
                      _GuideCell(
                        key: ValueKey(index),
                        slot: slot,
                        window: window,
                        selected: index == selected,
                        around: switch (around) {
                          null => null,
                          final around => (cell) => around(index, cell),
                        },
                      ),
                ],
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

class _GuideCell extends StatelessWidget {
  const new({
    required this.slot,
    required this.window,
    required this.selected,
    this.around,
    super.key,
  });

  final Widget Function(Widget cell)? around;
  final GuideSlot slot;
  final double window;
  final bool selected;

  static const _gap = 3.0;
  static const _radius = 12.0;
  static const _right = 14.0;
  static const _left = 16.0;

  /// The room the title keeps, when the programme started before the
  /// window and its title slides into sight.
  static const _titleRoom = 230.0;
  static const _titleMin = 44.0;
  static const _timeMin = 120.0;
  static const _textGap = 4.0;
  static const _barHeight = 3.0;
  static const _missing = Color(0x06FFFFFF);
  static const _missingText = Color(0x66F5F5F7);
  static const _live = Color(0x21FFFFFF);
  static const _past = Color(0x09FFFFFF);
  static const _pastText = Color(0x6BF5F5F7);
  static const _pastTime = Color(0x4DF5F5F7);
  static const _future = Color(0x12FFFFFF);
  static const _time = Color(0x94F5F5F7);
  static const _barSelected = Color(0xFFB8893A);
  static const _shadow = [
    BoxShadow(color: Color(0x8C000000), offset: Offset(0, 12), blurRadius: 32),
  ];

  @override
  Widget build(BuildContext context) {
    final full = Effects.of(context) == EffectsLevel.full;
    final left = slot.start * GuideMetrics.perMinuteOf(context) + _gap;
    final width =
        (slot.end - slot.start) * GuideMetrics.perMinuteOf(context) - 2 * _gap;
    final (background, color, time) = selected
        ? (
            ScreenOneColors.selection,
            ScreenOneColors.onSelection,
            ScreenOneColors.settingValueOnSelection,
          )
        : slot.missing
        ? (_missing, _missingText, _time)
        : slot.live
        ? (_live, ScreenOneColors.text, _time)
        : slot.past
        ? (_past, _pastText, _pastTime)
        : (_future, ScreenOneColors.text, _time);
    final padding =
        _left +
        ((window - slot.start) * GuideMetrics.perMinuteOf(context)).clamp(
          0.0,
          max(0.0, width - _titleRoom),
        );
    final cell = AnimatedContainer(
      duration: ScreenOneMotion.color,
      curve: ScreenOneMotion.ease,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(_radius),
        boxShadow: selected && full ? _shadow : null,
      ),
      child: Stack(
        children: [
          AnimatedPadding(
            duration: ScreenOneMotion.pillRow,
            curve: ScreenOneMotion.curve,
            padding: EdgeInsets.only(left: padding, right: _right),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: _textGap,
              children: [
                if (width >= _titleMin)
                  Text(
                    slot.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style:
                        (slot.missing
                                ? ScreenOneGuideText.cellMissing
                                : ScreenOneGuideText.cell)
                            .copyWith(color: color),
                  ),
                if (!slot.missing && slot.time.isNotEmpty && width >= _timeMin)
                  Text(
                    slot.time,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: ScreenOneGuideText.cellTime.copyWith(color: time),
                  ),
              ],
            ),
          ),
          if (slot.live && !slot.missing)
            Positioned(
              left: 0,
              bottom: 0,
              height: _barHeight,
              width: max(0, width) * slot.progress.clamp(0, 1),
              child: ColoredBox(
                color: selected ? _barSelected : ScreenOneColors.champagne,
              ),
            ),
        ],
      ),
    );
    return Positioned(
      left: left,
      top: 0,
      width: max(0, width),
      height: GuideMetrics.rowHeight,
      child: around?.call(cell) ?? cell,
    );
  }
}

/// The grid of the guide: [rowCount] rows, from [topRow] in sight, each
/// built by [row] as it comes into sight; the line of now across them, and
/// a scroll bar when they do not all fit.
class GuideGrid extends StatelessWidget {
  /// The grid of [rowCount] rows.
  const new({
    required this.rowCount,
    required this.topRow,
    required this.row,
    required this.now,
    required this.window,
    this.empty = '',
    super.key,
  });

  /// The rows of the list.
  final int rowCount;

  /// The first row in sight.
  final int topRow;

  /// Builds a [GuideRow].
  final Widget Function(BuildContext context, int index) row;

  /// The time now, in minutes from the start of the grid.
  final double now;

  /// The start of the window in sight, in minutes from the start of the
  /// grid.
  final double window;

  /// What the grid says when it has no row.
  final String empty;

  /// Its size on the board.
  static const size = Size(1920, 474);

  /// Rows built beyond those in sight, for the grid to slide onto them.
  static const _spare = 2;
  static const _nowWidth = 2.0;
  static const _nowLine = Color(0xE6E3C07E);
  static const _barRight = 40.0;
  static const _barTop = 6.0;
  static const _barWidth = 4.0;
  static const _barHeight = 430.0;
  static const _barMin = 36.0;
  static const _barTrack = Color(0x1AFFFFFF);
  static const _barThumb = Color(0x99F5F5F7);
  static const _emptyLeft = 120.0;
  static const _emptyTop = 40.0;
  static const _emptyWidth = 980.0;
  static const _fade = 70.0;

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);
    final shown = GuideMetrics.rowsIn(screen.height);
    // Taller and wider than 16:9, the grid fills the screen.
    final taller = max(0, screen.height - DesignCanvas.height);
    final barHeight = _barHeight + taller;
    final first = max(0, topRow - _spare);
    final last = min(rowCount, topRow + shown + _spare);
    final scrolls = rowCount > shown;
    final thumb = scrolls
        ? max(_barMin, (barHeight * shown / rowCount).roundToDouble())
        : barHeight;
    final thumbTop = scrolls
        ? ((barHeight - thumb) * topRow / max(1, rowCount - shown))
              .roundToDouble()
        : 0.0;
    return SizedBox(
      width: max(size.width, screen.width),
      height: size.height + taller,
      child: ClipRect(
        child: Stack(
          children: [
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              // As tall as its rows: a click reaches those scrolled into
              // view.
              height: max(1, rowCount) * GuideMetrics.rowExtent,
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: topRow * GuideMetrics.rowExtent),
                duration: ScreenOneMotion.menuSlide,
                curve: ScreenOneMotion.curve,
                builder: (context, shift, rows) =>
                    Transform.translate(offset: Offset(0, -shift), child: rows),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    for (var index = first; index < last; index++)
                      Positioned(
                        key: ValueKey(index),
                        left: 0,
                        right: 0,
                        top: index * GuideMetrics.rowExtent,
                        child: row(context, index),
                      ),
                  ],
                ),
              ),
            ),
            Positioned(
              left: GuideMetrics.programsLeft,
              top: 0,
              width: GuideMetrics.programsWidthOf(context),
              bottom: 0,
              child: IgnorePointer(
                child: ClipRect(
                  child: GuideStrip(
                    window: window,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Positioned(
                          left:
                              now * GuideMetrics.perMinuteOf(context) -
                              _nowWidth / 2,
                          top: 0,
                          bottom: 0,
                          width: _nowWidth,
                          child: const ColoredBox(color: _nowLine),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              right: _barRight,
              top: _barTop,
              width: _barWidth,
              height: barHeight,
              child: AnimatedOpacity(
                opacity: scrolls ? 1 : 0,
                duration: ScreenOneMotion.fade,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: _barTrack,
                    borderRadius: BorderRadius.circular(_barWidth / 2),
                  ),
                  child: Stack(
                    children: [
                      AnimatedPositioned(
                        duration: ScreenOneMotion.menuSlide,
                        curve: ScreenOneMotion.curve,
                        left: 0,
                        right: 0,
                        top: thumbTop,
                        height: thumb,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: _barThumb,
                            borderRadius: BorderRadius.circular(_barWidth / 2),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (rowCount == 0)
              Positioned(
                left: _emptyLeft,
                top: _emptyTop,
                width: _emptyWidth,
                child: Text(empty, style: ScreenOneGuideText.empty),
              ),
            const Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: _fade,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [ScreenOneColors.background, Color(0x00050507)],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The TV guide (`GuideTV.dc.html`), laid out on the board: what lies
/// behind, the [backdrop] and the [picture] over it, the [logo] of the app
/// and the [clock], the [hero] of the
/// programme selected, the [pills] of the lists, the [counter] and the
/// [ruler], then the [grid]; the [numberEntry] while a number is typed, a
/// [panel], and a [notification].
class GuideLayout extends StatelessWidget {
  /// The guide.
  const new({
    required this.backdrop,
    required this.logo,
    required this.clock,
    required this.day,
    required this.hero,
    required this.pills,
    required this.counter,
    required this.ruler,
    required this.grid,
    this.picture,
    this.numberEntry,
    this.panel,
    this.notification,
    this.onTime,
    super.key,
  });

  /// A [GuideBackdrop].
  final Widget backdrop;

  /// A `ScreenOneLogo.small`.
  final Widget logo;

  /// The time now: « 21:47 ».
  final String clock;

  /// « Lundi 7 décembre ».
  final String day;

  /// A [GuideHero].
  final Widget hero;

  /// A [GuidePillRow].
  final Widget pills;

  /// « Chaîne 3 sur 31 », « 31 chaînes ».
  final String counter;

  /// A [GuideRuler].
  final Widget ruler;

  /// A [GuideGrid].
  final Widget grid;

  /// A [GuidePicture].
  final Widget? picture;

  /// A `LiveNumberCard`, while a number is typed.
  final Widget? numberEntry;

  /// A `SlidingPanel`, of a `PickPanel`.
  final Widget? panel;

  /// A `NotificationToast`.
  final Widget? notification;

  /// Goes through time by half hours, with a mouse: an arrow at each end of
  /// the ruler.
  final ValueChanged<int>? onTime;

  static const _margin = 120.0;
  static const _backdrop = Offset(200, 120);
  static const _clockTop = 46.0;
  static const _clockGap = 2.0;
  static const _heroTop = 140.0;
  static const _pillsTop = 484.0;
  static const _counterTop = 562.0;
  static const _counterSize = Size(290, 32);
  static const _rulerTop = 556.0;
  static const _gridTop = 606.0;
  static const _timeGap = 8.0;
  static const _numberTop = 124.0;
  static const _numberRise = 12.0;
  static const _notificationTop = 60.0;

  @override
  Widget build(BuildContext context) {
    final picture = this.picture;
    final numberEntry = this.numberEntry;
    final panel = this.panel;
    final notification = this.notification;
    return Stack(
      children: [
        Positioned(right: _backdrop.dx, top: _backdrop.dy, child: backdrop),
        const Positioned.fill(child: IgnorePointer(child: GuideVeils())),
        if (picture != null)
          Positioned(
            right: 0,
            top: 0,
            child: IgnorePointer(child: RepaintBoundary(child: picture)),
          ),
        Positioned(left: _margin, top: ScreenOneSpace.logoTop, child: logo),
        Positioned(
          right: _margin,
          top: _clockTop,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            spacing: _clockGap,
            children: [
              Text(clock, style: ScreenOneGuideText.clock),
              Text(day, style: ScreenOneGuideText.day),
            ],
          ),
        ),
        Positioned(left: _margin, top: _heroTop, child: hero),
        Positioned(left: _margin, top: _pillsTop, child: pills),
        Positioned(
          left: _margin,
          top: _counterTop,
          width: _counterSize.width,
          height: _counterSize.height,
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              counter,
              maxLines: 1,
              style: ScreenOneGuideText.counter,
            ),
          ),
        ),
        Positioned(
          left: GuideMetrics.programsLeft,
          top: _rulerTop,
          child: ruler,
        ),
        Positioned(left: 0, top: _gridTop, child: grid),
        if (onTime case final onTime? when PointerWatch.inUse(context))
          for (final step in const [-1, 1])
            Positioned(
              left: step < 0
                  ? GuideMetrics.programsLeft -
                        RoundButtonSize.small.diameter -
                        _timeGap
                  : GuideMetrics.programsLeft +
                        GuideMetrics.programsWidthOf(context) +
                        _timeGap,
              top: _rulerTop,
              child: ExcludeSemantics(
                child: Hovered(
                  builder: (context, hovered) => RoundButton(
                    icon: step < 0
                        ? ScreenOneIcons.chevronBack
                        : ScreenOneIcons.chevron,
                    label: '',
                    size: RoundButtonSize.small,
                    labelShown: false,
                    selected: hovered,
                    onPressed: () => onTime(step),
                  ),
                ),
              ),
            ),
        Positioned(
          right: _margin,
          top: _numberTop,
          child: IgnorePointer(
            child: AnimatedOpacity(
              opacity: numberEntry == null ? 0 : 1,
              duration: ScreenOneMotion.numberEntry,
              curve: ScreenOneMotion.ease,
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: numberEntry == null ? -_numberRise : 0),
                duration: ScreenOneMotion.numberEntrySlide,
                curve: ScreenOneMotion.curve,
                builder: (context, rise, child) =>
                    Transform.translate(offset: Offset(0, rise), child: child),
                child: numberEntry ?? const SizedBox.shrink(),
              ),
            ),
          ),
        ),
        if (panel != null) Positioned.fill(child: panel),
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

/// The type of the TV guide.
abstract final class ScreenOneGuideText {
  static const _package = 'screen_one_design_system';

  /// The time now, at the top right.
  static const clock = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w600,
    fontSize: 32,
    height: 38 / 32,
    color: ScreenOneColors.text,
    fontFeatures: [FontFeature.tabularFigures()],
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// The day, under the time.
  static const day = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w400,
    fontSize: 18,
    height: 24 / 18,
    color: ScreenOneColors.settingValue,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// « En direct », « À 22:45 ».
  static const state = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w600,
    fontSize: 17,
    color: ScreenOneColors.text,
  );

  /// « Terminé », « Pas de guide ».
  static const stateMuted = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w600,
    fontSize: 17,
    color: ScreenOneColors.settingValue,
  );

  /// « 21:10 – 22:45 · 1 h 35 ».
  static const time = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w500,
    fontSize: 22,
    color: Color(0xCCF5F5F7),
    fontFeatures: [FontFeature.tabularFigures()],
  );

  /// The channel of the programme.
  static const channel = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w600,
    fontSize: 22,
    color: ScreenOneColors.champagne,
  );

  /// « n° 2 · International ».
  static const channelInfo = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w500,
    fontSize: 20,
    color: Color(0x8CF5F5F7),
    fontFeatures: [FontFeature.tabularFigures()],
  );

  /// The programme selected.
  static const title = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.titles,
    fontWeight: FontWeight.w600,
    fontSize: 60,
    height: 72 / 60,
    letterSpacing: 60 * -0.025,
    color: ScreenOneColors.text,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// The channel, in place of a programme the guide lacks.
  static const titleMuted = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.titles,
    fontWeight: FontWeight.w600,
    fontSize: 60,
    height: 72 / 60,
    letterSpacing: 60 * -0.025,
    color: Color(0xE6F5F5F7),
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// The episode, or the genre and the year.
  static const meta = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w500,
    fontSize: 23,
    height: 32 / 23,
    color: ScreenOneColors.playbackTime,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// What the programme is about.
  static const overview = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w400,
    fontSize: 23,
    height: 36 / 23,
    color: Color(0xFFD4D4D8),
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// « Il reste 42 min ».
  static const remaining = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w500,
    fontSize: 20,
    color: ScreenOneColors.textMenu,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  /// The name of a channel without a logo, behind the guide.
  static const backdropName = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.titles,
    fontWeight: FontWeight.w600,
    fontSize: 84,
    height: 1.1,
    letterSpacing: 84 * -0.03,
    color: Color(0xEBF5F5F7),
  );

  /// A long name of a channel without a logo, behind the guide.
  static const backdropLongName = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.titles,
    fontWeight: FontWeight.w600,
    fontSize: 64,
    height: 1.1,
    letterSpacing: 64 * -0.03,
    color: Color(0xEBF5F5F7),
  );

  /// The name in a pill; its color follows the pill.
  static const pill = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w600,
    fontSize: 20,
  );

  /// What is chosen in a pill.
  static const pillValue = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w500,
    fontSize: 20,
  );

  /// The channels a pill holds.
  static const pillCount = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w600,
    fontSize: 17,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  /// « Chaîne 3 sur 31 ».
  static const counter = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w600,
    fontSize: 18,
    color: Color(0x8CF5F5F7),
    fontFeatures: [FontFeature.tabularFigures()],
  );

  /// A half hour of the ruler.
  static const tick = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w600,
    fontSize: 19,
    color: Color(0xB3F5F5F7),
    fontFeatures: [FontFeature.tabularFigures()],
  );

  /// The time now, on the ruler.
  static const now = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w700,
    fontSize: 17,
    color: ScreenOneColors.onSelection,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  /// The number of a channel in « Mes chaînes »; its color follows the
  /// row.
  static const number = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w600,
    fontSize: 21,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  /// The name of a channel without a logo, on its card.
  static const cardName = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.titles,
    fontWeight: FontWeight.w600,
    fontSize: 21,
    height: 1.15,
    color: ScreenOneColors.text,
  );

  /// A longer name, on its card.
  static const cardMediumName = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.titles,
    fontWeight: FontWeight.w600,
    fontSize: 18,
    height: 1.15,
    color: ScreenOneColors.text,
  );

  /// A long name, on its card.
  static const cardLongName = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.titles,
    fontWeight: FontWeight.w600,
    fontSize: 16,
    height: 1.15,
    color: ScreenOneColors.text,
  );

  /// The code of a foreign country, at the corner of a card.
  static const countryCode = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w700,
    fontSize: 13,
    height: 19 / 13,
    letterSpacing: 13 * 0.06,
    color: ScreenOneColors.text,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// The title of a programme, in the grid; its color follows the cell.
  static const cell = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w600,
    fontSize: 22,
    height: 28 / 22,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// « Programme non communiqué », in the grid.
  static const cellMissing = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w500,
    fontStyle: FontStyle.italic,
    fontSize: 22,
    height: 28 / 22,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// When a programme of the grid runs.
  static const cellTime = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w400,
    fontSize: 17,
    height: 22 / 17,
    fontFeatures: [FontFeature.tabularFigures()],
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// What the grid says when it has no row.
  static const empty = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w400,
    fontSize: 24,
    height: 36 / 24,
    color: ScreenOneColors.settingValue,
    leadingDistribution: TextLeadingDistribution.even,
  );
}
