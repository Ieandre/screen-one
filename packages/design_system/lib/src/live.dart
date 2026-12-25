import 'package:flutter/widgets.dart';
import 'package:screen_one_design_system/src/badges.dart';
import 'package:screen_one_design_system/src/breathing.dart';
import 'package:screen_one_design_system/src/colors.dart';
import 'package:screen_one_design_system/src/effects.dart';
import 'package:screen_one_design_system/src/live_options.dart';
import 'package:screen_one_design_system/src/pictures.dart';
import 'package:screen_one_design_system/src/progress.dart';
import 'package:screen_one_design_system/src/shapes.dart';
import 'package:screen_one_design_system/src/text.dart';

/// A programme to come, in the banner of a live channel: its start `time`
/// and its `title`.
typedef LiveNextProgram = ({String time, String title});

/// The banner of a live channel (`Direct.dc.html`): the [logo] of the
/// channel and its [numberLabel], then « En direct » and the programme on
/// air, then the programmes to come.
class LiveBanner extends StatelessWidget {
  /// The banner of the channel shown by [logo].
  const new({
    required this.logo,
    required this.numberLabel,
    required this.liveLabel,
    required this.time,
    required this.title,
    this.titleMuted = false,
    this.meta = '',
    this.badges = const [],
    this.progress,
    this.remaining = '',
    this.nextLabel = '',
    this.next = const [],
    super.key,
  });

  /// A `ChannelLogo`.
  final Widget logo;

  /// Under the logo: « n° 2 », or « Sport › beIN SPORTS · BE ».
  final String numberLabel;

  /// « En direct ».
  final String liveLabel;

  /// « 21:00 – 22:35 », or « Guide des programmes absent ».
  final String time;

  /// The programme on air, or « Programme non communiqué ».
  final String title;

  /// The [title] says there is no programme: it is fainter.
  final bool titleMuted;

  /// The episode, or the genre and the year.
  final String meta;

  /// After [meta]: the rating, « Inédit ».
  final List<String> badges;

  /// How much of the programme went by, from 0 to 1; no line when null.
  final double? progress;

  /// After the line: « Il reste 42 min ».
  final String remaining;

  /// « À suivre », over [next].
  final String nextLabel;

  /// The programmes to come, two at most.
  final List<LiveNextProgram> next;

  /// Its size on the board.
  static const size = Size(1728, 240);

  static const _gap = 44.0;
  static const _logoGap = 12.0;
  static const _liveGap = 14.0;
  static const _dotGap = 8.0;
  static const _titleTop = 10.0;
  static const _metaTop = 8.0;
  static const _progressTop = 22.0;
  static const _progressWidth = 520.0;
  static const _progressGap = 18.0;
  static const _nextWidth = 500.0;
  static const _nextTop = 12.0;
  static const _nextTimeWidth = 70.0;
  static const _nextGap = 18.0;
  static const _lineHeight = 26.0;
  static const _metaHeight = 30.0;

  @override
  Widget build(BuildContext context) {
    final progress = this.progress;
    return SizedBox.fromSize(
      size: size,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: _gap,
        children: [
          SizedBox(
            width: ChannelLogo.width,
            child: Column(
              spacing: _logoGap,
              children: [
                logo,
                Text(
                  numberLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: ScreenOneLiveText.numberLabel,
                ),
              ],
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: _lineHeight,
                  child: Row(
                    spacing: _liveGap,
                    children: [
                      Row(
                        spacing: _dotGap,
                        children: [
                          const LiveDot(),
                          Text(liveLabel, style: ScreenOneLiveText.live),
                        ],
                      ),
                      Flexible(
                        child: Text(
                          time,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: ScreenOneLiveText.time,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: _titleTop),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: titleMuted
                      ? ScreenOneLiveText.titleMuted
                      : ScreenOneLiveText.title,
                ),
                const SizedBox(height: _metaTop),
                SizedBox(
                  height: _metaHeight,
                  child: Row(
                    spacing: _liveGap,
                    children: [
                      Flexible(
                        child: Text(
                          meta,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: ScreenOneLiveText.meta,
                        ),
                      ),
                      if (badges.isNotEmpty) VersionBadges(badges),
                    ],
                  ),
                ),
                if (progress != null) ...[
                  const SizedBox(height: _progressTop),
                  Row(
                    spacing: _progressGap,
                    children: [
                      SizedBox(
                        width: _progressWidth,
                        child: ProgressLine(progress),
                      ),
                      Text(remaining, style: ScreenOneLiveText.remaining),
                    ],
                  ),
                ],
              ],
            ),
          ),
          SizedBox(
            width: _nextWidth,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: _lineHeight,
                  child: Text(nextLabel, style: ScreenOneLiveText.nextLabel),
                ),
                for (final program in next.take(2)) ...[
                  const SizedBox(height: _nextTop),
                  Row(
                    spacing: _nextGap,
                    children: [
                      SizedBox(
                        width: _nextTimeWidth,
                        child: Text(
                          program.time,
                          style: ScreenOneLiveText.nextTime,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          program.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: ScreenOneLiveText.nextTitle,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The red dot of « En direct », breathing; still with light effects.
class LiveDot extends StatelessWidget {
  /// The dot, [size] wide.
  const new({this.size = 10, super.key});

  /// Its width and height.
  final double size;

  static const _red = Color(0xFFFF453A);

  @override
  Widget build(BuildContext context) {
    final dot = DecoratedBox(
      decoration: const BoxDecoration(color: _red, shape: BoxShape.circle),
      child: SizedBox.square(dimension: size),
    );
    return Effects.of(context) == EffectsLevel.full
        ? Breathing(breath: ScreenOneMotion.liveDot, child: dot)
        : dot;
  }
}

/// What lies at the top of a live channel: the [list] being zapped
/// through and the [position] in it on the left, the [clock] on the right.
class LiveHeader extends StatelessWidget {
  /// The header of the list [list].
  const new({
    required this.list,
    required this.position,
    required this.clock,
    super.key,
  });

  /// « Mes chaînes ».
  final String list;

  /// « Chaîne 2 sur 31 ».
  final String position;

  /// « 21:47 ».
  final String clock;

  static const _top = 60.0;
  static const _clockTop = 58.0;
  static const _gap = 6.0;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Positioned(
        left: ScreenOneSpace.playerMargin,
        top: _top,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: _gap,
          children: [
            Text(list, style: ScreenOneLiveText.list),
            Text(position, style: ScreenOneLiveText.position),
          ],
        ),
      ),
      Positioned(
        right: ScreenOneSpace.playerMargin,
        top: _clockTop,
        child: Text(clock, style: ScreenOneLiveText.clock),
      ),
    ],
  );
}

/// The card of a number of « Mes chaînes » being typed: its [label], the
/// [number] so far, and the [name] of the channel it reaches, faint when it
/// reaches none.
class LiveNumberCard extends StatelessWidget {
  /// The card of [number].
  const new({
    required this.label,
    required this.number,
    required this.name,
    required this.found,
    super.key,
  });

  /// « Mes chaînes · n° ».
  final String label;

  /// « 1 3 _ »: the figures typed, then room for the next.
  final String number;

  /// « BFMTV », or « Aucune chaîne à ce numéro ».
  final String name;

  /// Whether [number] reaches a channel.
  final bool found;

  static const _minWidth = 260.0;
  static const _maxNameWidth = 340.0;
  static const _radius = 22.0;
  static const _gap = 2.0;
  static const _padding = EdgeInsets.fromLTRB(28, 18, 28, 20);
  static const _tint = Color(0xDB16161A);
  static const _edge = Color(0x73E3C07E);
  static const _shadow = [
    BoxShadow(color: Color(0x80000000), offset: Offset(0, 24), blurRadius: 60),
  ];

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minWidth: _minWidth),
    padding: _padding,
    decoration: BoxDecoration(
      color: _tint,
      borderRadius: BorderRadius.circular(_radius),
      border: Border.all(color: _edge),
      boxShadow: Effects.of(context) == EffectsLevel.full ? _shadow : null,
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      spacing: _gap,
      children: [
        Text(label, style: ScreenOneLiveText.numberCardLabel),
        Text(number, style: ScreenOneLiveText.numberCardNumber),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxNameWidth),
          child: Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: found
                ? ScreenOneLiveText.numberCardName
                : ScreenOneLiveText.numberCardNoName,
          ),
        ),
      ],
    ),
  );
}

/// What a live channel shows until its picture comes: its [logo], large, or
/// its [name], in a dark room.
class LiveFallback extends StatelessWidget {
  /// The channel [name], showing [logo] if any.
  const new({required this.name, this.logo, super.key});

  /// The name of the channel.
  final String name;

  /// Its logo, as the provider gives it.
  final ImageProvider? logo;

  static const _logoArea = Size(520, 240);
  static const _maxNameWidth = 1100.0;
  static const _rise = 90.0;
  static const _logoOpacity = 0.9;
  static const _room = RadialGradient(
    center: Alignment(0, -0.08),
    radius: 1.2,
    colors: [Color(0xFF17150F), Color(0xFF0A0A0C), Color(0xFF000000)],
    stops: [0, 0.55, 1],
  );

  @override
  Widget build(BuildContext context) {
    final ratio = MediaQuery.devicePixelRatioOf(context);
    final logo = this.logo;
    final nameText = ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: _maxNameWidth),
      child: Text(
        name,
        textAlign: TextAlign.center,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: ScreenOneLiveText.fallbackName,
      ),
    );
    return DecoratedBox(
      decoration: const BoxDecoration(gradient: _room),
      child: Center(
        child: Transform.translate(
          offset: const Offset(0, -_rise),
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
                    return Opacity(
                      opacity: _logoOpacity,
                      child: RawImage(
                        image: picture.image,
                        scale: picture.scale,
                        width: _logoArea.width,
                        height: _logoArea.height,
                        fit: BoxFit.contain,
                      ),
                    );
                  },
                ),
        ),
      ),
    );
  }
}

/// A live channel, laid out on the board over its picture: the [header]
/// and the [banner] while [bannerShown], over veils that keep them
/// readable; the [fallback] until the picture comes, the [loading] ring
/// while the stream connects, the [subtitles] at the bottom, above the
/// banner while it is shown, the [technical] information, the [panel] and
/// the [options] over them all, the [numberEntry] while a number is typed,
/// and a [notification] at the top.
class LiveLayout extends StatelessWidget {
  /// A live channel.
  const new({
    required this.bannerShown,
    required this.header,
    required this.banner,
    this.fallback,
    this.loading,
    this.subtitles = const [],
    this.subtitleSize = SubtitleSize.medium,
    this.technical,
    this.panel,
    this.options,
    this.trouble,
    this.numberEntry,
    this.notification,
    this.buttons,
    super.key,
  });

  /// Whether the [header] and the [banner] are in sight.
  final bool bannerShown;

  /// A [LiveHeader].
  final Widget header;

  /// A [LiveBanner].
  final Widget banner;

  /// A [LiveFallback], in place of the picture; none when it has come.
  final Widget? fallback;

  /// A `LoadingRing`, while the stream connects.
  final Widget? loading;

  /// The lines of the subtitles on screen; none when nothing is said.
  final List<String> subtitles;

  /// How large the [subtitles] are drawn.
  final SubtitleSize subtitleSize;

  /// A `LiveTechCard`, while it is asked for.
  final Widget? technical;

  /// A `MiniGuidePanel`, over the channel and its banner.
  final Widget? panel;

  /// A `SlidingPanel`, over the channel and its banner.
  final Widget? options;

  /// A `TroubleScreen`, over the channel, under the panels: it fades in,
  /// rising a little, and out.
  final Widget? trouble;

  /// A [LiveNumberCard], while a number is typed.
  final Widget? numberEntry;

  /// A `NotificationToast`.
  final Widget? notification;

  /// What a mouse presses, with the banner.
  final Widget? buttons;

  static const _bannerTop = 770.0;
  static const _bannerSink = 24.0;
  static const _buttonsTop = 916.0;
  static const _numberTop = 124.0;
  static const _techTop = 196.0;
  static const _subtitlesBottom = 96.0;

  /// Above the banner: subtitles are never hidden.
  static const _subtitlesOverBanner = 334.0;
  static const _numberRise = 12.0;
  static const _troubleRise = 16.0;
  static const _notificationTop = 60.0;
  static const _topVeil = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xA8000000), Color(0x00000000)],
    stops: [0, 0.22],
  );
  static const _bottomVeil = LinearGradient(
    begin: Alignment.bottomCenter,
    end: Alignment.topCenter,
    colors: [
      Color(0xF0000000),
      Color(0xB3000000),
      Color(0x33000000),
      Color(0x00000000),
    ],
    stops: [0, 0.22, 0.4, 0.5],
  );

  @override
  Widget build(BuildContext context) {
    final fallback = this.fallback;
    final loading = this.loading;
    final panel = this.panel;
    final options = this.options;
    final numberEntry = this.numberEntry;
    final notification = this.notification;
    Widget fading(
      Widget child, {
      Duration duration = ScreenOneMotion.liveBanner,
    }) => AnimatedOpacity(
      opacity: bannerShown ? 1 : 0,
      duration: duration,
      curve: ScreenOneMotion.ease,
      child: child,
    );
    return Stack(
      children: [
        Positioned.fill(
          child: AnimatedSwitcher(
            duration: ScreenOneMotion.liveBanner,
            child: fallback ?? const SizedBox.expand(),
          ),
        ),
        if (loading != null) Center(child: loading),
        Positioned.fill(
          child: IgnorePointer(
            child: fading(
              const Column(
                children: [
                  Expanded(
                    child: DecoratedBox(
                      decoration: BoxDecoration(gradient: _topVeil),
                      child: SizedBox.expand(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: fading(
              const DecoratedBox(
                decoration: BoxDecoration(gradient: _bottomVeil),
                child: SizedBox.expand(),
              ),
            ),
          ),
        ),
        Positioned.fill(child: IgnorePointer(child: fading(header))),
        Positioned(
          left: ScreenOneSpace.playerMargin,
          top: _bannerTop,
          child: IgnorePointer(
            ignoring: !bannerShown,
            child: fading(
              TweenAnimationBuilder<double>(
                tween: Tween(end: bannerShown ? 0 : _bannerSink),
                duration: ScreenOneMotion.liveBannerSlide,
                curve: ScreenOneMotion.curve,
                builder: (context, sink, child) =>
                    Transform.translate(offset: Offset(0, sink), child: child),
                child: banner,
              ),
            ),
          ),
        ),
        if (buttons case final buttons?)
          Positioned(
            right: ScreenOneSpace.playerMargin,
            top: _buttonsTop,
            child: IgnorePointer(
              ignoring: !bannerShown,
              child: fading(buttons),
            ),
          ),
        AnimatedPositioned(
          left: 0,
          right: 0,
          bottom: bannerShown ? _subtitlesOverBanner : _subtitlesBottom,
          duration: ScreenOneMotion.subtitlesMove,
          curve: ScreenOneMotion.curve,
          child: IgnorePointer(
            child: Center(
              child: subtitles.isEmpty
                  ? const SizedBox.shrink()
                  : SubtitleLines(subtitles, size: subtitleSize),
            ),
          ),
        ),
        Positioned(
          left: ScreenOneSpace.playerMargin,
          top: _techTop,
          child: IgnorePointer(
            child: _FadeAway(
              duration: ScreenOneMotion.techFade,
              child: technical,
            ),
          ),
        ),
        Positioned.fill(
          child: _FadeAway(
            duration: ScreenOneMotion.troubleFade,
            rise: _troubleRise,
            child: trouble,
          ),
        ),
        if (panel != null) Positioned.fill(child: panel),
        if (options != null) Positioned.fill(child: options),
        Positioned(
          right: ScreenOneSpace.playerMargin,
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

/// [child] fading in when it is given, and out when it is taken away, then
/// no longer built.
class _FadeAway extends StatefulWidget {
  const new({required this.child, required this.duration, this.rise = 0});

  final Widget? child;
  final Duration duration;

  /// How far below its place it fades in from, rising.
  final double rise;

  @override
  State<_FadeAway> createState() => _FadeAwayState();
}

class _FadeAwayState extends State<_FadeAway> {
  late Widget? _last = widget.child;

  @override
  void didUpdateWidget(_FadeAway oldWidget) {
    super.didUpdateWidget(oldWidget);
    final child = widget.child;
    if (child != null) _last = child;
  }

  @override
  Widget build(BuildContext context) {
    final shown = widget.child != null;
    final last = _last ?? const SizedBox.shrink();
    return IgnorePointer(
      ignoring: !shown,
      child: AnimatedOpacity(
        opacity: shown ? 1 : 0,
        duration: widget.duration,
        curve: ScreenOneMotion.ease,
        onEnd: () {
          if (widget.child == null) setState(() => _last = null);
        },
        child: widget.rise == 0
            ? last
            : TweenAnimationBuilder<double>(
                tween: Tween(end: shown ? 0 : widget.rise),
                duration: ScreenOneMotion.troubleRise,
                curve: ScreenOneMotion.curve,
                builder: (context, rise, child) =>
                    Transform.translate(offset: Offset(0, rise), child: child),
                child: last,
              ),
      ),
    );
  }
}

/// The type of a live channel.
abstract final class ScreenOneLiveText {
  static const _package = 'screen_one_design_system';

  /// The list being zapped through: « Mes chaînes ».
  static const list = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w600,
    fontSize: 17,
    color: ScreenOneColors.champagne,
  );

  /// « Chaîne 2 sur 31 ».
  static const position = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w500,
    fontSize: 22,
    height: 28 / 22,
    color: ScreenOneColors.textDiscreet,
    fontFeatures: [FontFeature.tabularFigures()],
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// The time of day: « 21:47 ».
  static const clock = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w600,
    fontSize: 34,
    height: 40 / 34,
    color: ScreenOneColors.text,
    fontFeatures: [FontFeature.tabularFigures()],
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// Under the logo: « n° 2 ».
  static const numberLabel = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w500,
    fontSize: 19,
    color: ScreenOneColors.textSecondary,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  /// « En direct ».
  static const live = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w600,
    fontSize: 17,
    color: ScreenOneColors.text,
  );

  /// The time of the programme: « 21:00 – 22:35 ».
  static const time = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w500,
    fontSize: 20,
    color: ScreenOneColors.textDiscreet,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  /// The programme on air.
  static const title = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.titles,
    fontWeight: FontWeight.w600,
    fontSize: 52,
    height: 62 / 52,
    letterSpacing: 52 * -0.02,
    color: ScreenOneColors.text,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// « Programme non communiqué ».
  static const titleMuted = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.titles,
    fontWeight: FontWeight.w600,
    fontSize: 52,
    height: 62 / 52,
    letterSpacing: 52 * -0.02,
    color: Color(0xD1F5F5F7),
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// The episode, or the genre and the year.
  static const meta = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w500,
    fontSize: 22,
    height: 30 / 22,
    color: ScreenOneColors.playbackTime,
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

  /// « À suivre ».
  static const nextLabel = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w600,
    fontSize: 17,
    height: 26 / 17,
    color: ScreenOneColors.textHint,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// The start of a programme to come: « 22:35 ».
  static const nextTime = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w400,
    fontSize: 23,
    height: 30 / 23,
    color: Color(0x99F5F5F7),
    fontFeatures: [FontFeature.tabularFigures()],
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// The title of a programme to come.
  static const nextTitle = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w600,
    fontSize: 23,
    height: 30 / 23,
    color: ScreenOneColors.playbackTime,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// « Mes chaînes · n° », over a number being typed.
  static const numberCardLabel = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w600,
    fontSize: 17,
    color: ScreenOneColors.champagne,
  );

  /// A number being typed: « 13_ ».
  static const numberCardNumber = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.titles,
    fontWeight: FontWeight.w600,
    fontSize: 68,
    height: 76 / 68,
    letterSpacing: 68 * 0.04,
    color: ScreenOneColors.text,
    fontFeatures: [FontFeature.tabularFigures()],
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// The channel a number reaches.
  static const numberCardName = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w400,
    fontSize: 20,
    height: 26 / 20,
    color: Color(0xD9F5F5F7),
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// « Aucune chaîne à ce numéro ».
  static const numberCardNoName = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w400,
    fontSize: 20,
    height: 26 / 20,
    color: Color(0x73F5F5F7),
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// The name of a channel without a logo, until its picture comes.
  static const fallbackName = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.titles,
    fontWeight: FontWeight.w600,
    fontSize: 92,
    letterSpacing: 92 * -0.03,
    color: Color(0xE0F5F5F7),
  );
}
