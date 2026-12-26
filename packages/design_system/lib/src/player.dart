import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:screen_one_design_system/src/colors.dart';
import 'package:screen_one_design_system/src/design_canvas.dart';
import 'package:screen_one_design_system/src/effects.dart';
import 'package:screen_one_design_system/src/icons/icons.dart';
import 'package:screen_one_design_system/src/pictures.dart';
import 'package:screen_one_design_system/src/pointer.dart';
import 'package:screen_one_design_system/src/selectable.dart';
import 'package:screen_one_design_system/src/shapes.dart';
import 'package:screen_one_design_system/src/text.dart';

/// Where the parts of the player lie, on the 1920 × 1080 board
/// (`Lecteur.dc.html`): over the video, which has its own plane on Android,
/// nothing is blurred.
abstract final class PlayerLayout {
  /// The margin around the controls.
  static const double margin = ScreenOneSpace.playerMargin;

  /// The top of the logo of the title.
  static const titleTop = 64.0;

  /// The top of the time, at the right.
  static const clockTop = 60.0;

  /// The top of the notifications, centred.
  static const toastTop = 60.0;

  /// The top of the technical information.
  static const techTop = 196.0;

  /// The top of the playback bar (`PlaybackBar`), its line at 900.
  static const barTop = 825.0;

  /// The top of the button that skips the intro, at the right: above the
  /// bar, so that it does not move when the controls show.
  static const skipTop = 717.0;

  /// The top of the round buttons under the bar.
  static const buttonsTop = 974.0;

  /// Between two round buttons.
  static const buttonGap = 16.0;

  /// The bottom of the subtitles, alone on the video.
  static const subtitlesBottom = 96.0;

  /// The bottom of the subtitles above the controls.
  static const subtitlesAboveControls = 236.0;

  /// The bottom of the subtitles above their synchronisation.
  static const subtitlesAboveSync = 404.0;

  /// The width of the panel « Audio et sous-titres ».
  static const trackPanelWidth = 1000.0;
}

/// The veils of the player: darker at the top and the bottom while the
/// [controls] show, and over the whole video while it is [paused].
class PlayerShade extends StatelessWidget {
  /// The veils, as the player is.
  const new({required this.controls, required this.paused, super.key});

  /// The controls show: the top and the bottom darken.
  final bool controls;

  /// The video is paused: it darkens slightly.
  final bool paused;

  static const _pause = Color(0x52000000);
  static const _top = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xB8000000), Color(0x00000000)],
    stops: [0, 0.26],
  );
  static const _bottom = LinearGradient(
    begin: Alignment.bottomCenter,
    end: Alignment.topCenter,
    colors: [Color(0xE0000000), Color(0x8C000000), Color(0x00000000)],
    stops: [0, 0.2, 0.4],
  );

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: Stack(
      fit: StackFit.expand,
      children: [
        AnimatedOpacity(
          opacity: paused ? 1 : 0,
          duration: ScreenOneMotion.fade,
          curve: ScreenOneMotion.ease,
          child: const ColoredBox(color: _pause),
        ),
        AnimatedOpacity(
          opacity: controls ? 1 : 0,
          duration: ScreenOneMotion.fade,
          curve: ScreenOneMotion.ease,
          child: const DecoratedBox(
            decoration: BoxDecoration(gradient: _top),
            child: DecoratedBox(decoration: BoxDecoration(gradient: _bottom)),
          ),
        ),
      ],
    ),
  );
}

/// The veil of the end of an episode: the video darkens towards the right,
/// where the next episode is shown. Over the video, which nothing can blur
/// nor shrink on Android, the veil takes the place of the smaller video of
/// the board.
class EndingShade extends StatelessWidget {
  /// The veil, [shown] or not.
  const new({required this.shown, super.key});

  /// The end of the episode is shown.
  final bool shown;

  static const _veil = LinearGradient(
    colors: [
      Color(0x4D000000),
      Color(0x8C000000),
      Color(0xE0000000),
      Color(0xEB000000),
    ],
    stops: [0, 0.45, 0.66, 1],
  );
  static const _bottom = LinearGradient(
    begin: Alignment.bottomCenter,
    end: Alignment.topCenter,
    colors: [Color(0xB3000000), Color(0x00000000)],
    stops: [0, 0.4],
  );

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: AnimatedOpacity(
      opacity: shown ? 1 : 0,
      duration: ScreenOneMotion.backdrop,
      curve: ScreenOneMotion.ease,
      child: const DecoratedBox(
        decoration: BoxDecoration(gradient: _veil),
        child: DecoratedBox(decoration: BoxDecoration(gradient: _bottom)),
      ),
    ),
  );
}

/// What is watched, at the top left of the player: the [logo] of the title,
/// or its [title] without one, and the [line] of the episode: « S3 · É2 ·
/// Le Pacte ».
class PlayerTitle extends StatelessWidget {
  /// The title being watched.
  const new({required this.title, this.logo, this.line, super.key});

  /// The name of the title, in place of its logo.
  final String title;

  /// The logo of the title, if it has one.
  final ImageProvider? logo;

  /// The episode: « S3 · É2 · Le Pacte ».
  final String? line;

  static const _logo = Size(320, 40);
  static const _gap = 16.0;

  @override
  Widget build(BuildContext context) {
    final line = this.line;
    final name = Text(
      title,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: ScreenOnePlayerText.title,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: _gap,
      children: [
        if (logo case final logo?)
          SizedBox.fromSize(
            size: _logo,
            child: Semantics(
              label: title,
              child: _Logo(logo: logo, size: _logo, fallback: name),
            ),
          )
        else
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: _logo.width * 2),
            child: name,
          ),
        if (line != null)
          Text(
            line,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: ScreenOnePlayerText.line,
          ),
      ],
    );
  }
}

/// A logo within [size], at its left, decoded at the size it is shown.
class _Logo extends StatelessWidget {
  const new({required this.logo, required this.size, required this.fallback});

  final ImageProvider logo;
  final Size size;
  final Widget fallback;

  @override
  Widget build(BuildContext context) {
    final ratio = MediaQuery.devicePixelRatioOf(context);
    return LoadedPicture(
      image: ResizeImage(
        logo,
        width: (size.width * ratio).ceil(),
        height: (size.height * ratio).ceil(),
        policy: ResizeImagePolicy.fit,
      ),
      builder: (context, picture, {required failed}) {
        if (failed) {
          return Align(alignment: Alignment.centerLeft, child: fallback);
        }
        if (picture == null) return const SizedBox.shrink();
        return ExcludeSemantics(
          child: RawImage(
            image: picture.image,
            scale: picture.scale,
            width: size.width,
            height: size.height,
            fit: BoxFit.contain,
            alignment: Alignment.centerLeft,
          ),
        );
      },
    );
  }
}

/// The time, at the top right of the player, and when the title ends: « Fin
/// à 22:27 ».
class PlayerClock extends StatelessWidget {
  /// The [time], and the [end] if known.
  const new({required this.time, this.end, super.key});

  /// « 21:34 ».
  final String time;

  /// « Fin à 22:27 ».
  final String? end;

  static const _gap = 4.0;

  @override
  Widget build(BuildContext context) {
    final end = this.end;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      spacing: _gap,
      children: [
        Text(time, style: ScreenOnePlayerText.clock),
        if (end != null) Text(end, style: ScreenOnePlayerText.clockEnd),
      ],
    );
  }
}

/// The panel « Audio et sous-titres »: its [title], then two columns, the
/// [audio] and the [subtitles], each under its heading. Over the video: a
/// tint, never a blur. It goes in a `SlidingPanel`,
/// [PlayerLayout.trackPanelWidth] wide.
class TrackPanel extends StatelessWidget {
  /// The panel, its rows given.
  const new({
    required this.title,
    required this.audioTitle,
    required this.audio,
    required this.subtitlesTitle,
    required this.subtitles,
    this.selectedAudio,
    this.selectedSubtitles,
    this.sync,
    super.key,
  });

  /// « Audio et sous-titres ».
  final String title;

  /// « Audio ».
  final String audioTitle;

  /// [TrackRow]s, one a sound.
  final List<Widget> audio;

  /// « Sous-titres ».
  final String subtitlesTitle;

  /// [TrackRow]s, one a subtitle track, « Désactivés » first.
  final List<Widget> subtitles;

  /// The row of [audio] selected, kept in sight.
  final int? selectedAudio;

  /// The row of [subtitles] selected, kept in sight; their number for the
  /// [sync] row.
  final int? selectedSubtitles;

  /// The row « Synchroniser », under the [subtitles], while they show.
  final Widget? sync;

  static const _padding = EdgeInsets.fromLTRB(80, 120, 80, 72);
  static const _titleGap = 44.0;
  static const _columnGap = 40.0;
  static const _tint = Color(0xD6101014);
  static final List<BoxShadow> _shadow = [
    ScreenOneShadows.css(const Color(0x73000000), x: -40, blur: 80),
  ];

  @override
  Widget build(BuildContext context) {
    final sync = this.sync;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: _tint,
        boxShadow: Effects.of(context) == EffectsLevel.full ? _shadow : null,
      ),
      child: Padding(
        padding: _padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: ScreenOnePlayerText.panelTitle,
            ),
            const SizedBox(height: _titleGap),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: _columnGap,
                children: [
                  Expanded(
                    child: _TrackColumn(
                      title: audioTitle,
                      rows: audio,
                      selected: selectedAudio,
                    ),
                  ),
                  Expanded(
                    child: _TrackColumn(
                      title: subtitlesTitle,
                      rows: [
                        ...subtitles,
                        if (sync != null)
                          Padding(
                            padding: const EdgeInsets.only(top: _syncGap),
                            child: sync,
                          ),
                      ],
                      selected: selectedSubtitles,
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

  static const double _syncGap = 14.0 - _TrackColumn._gap;
}

/// A column of the panel « Audio et sous-titres »: its [title], then its
/// [rows], the [selected] one kept in sight.
class _TrackColumn extends StatefulWidget {
  const new({required this.title, required this.rows, this.selected});

  final String title;
  final List<Widget> rows;
  final int? selected;

  static const _gap = 10.0;
  static const _titleGap = 8.0;

  @override
  State<_TrackColumn> createState() => _TrackColumnState();
}

class _TrackColumnState extends State<_TrackColumn> {
  final _scroll = ScrollController();
  var _keys = <GlobalKey>[];

  @override
  void didUpdateWidget(_TrackColumn oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selected != oldWidget.selected) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _keepInSight());
    }
  }

  void _keepInSight() {
    final selected = widget.selected;
    if (!mounted || selected == null || selected >= _keys.length) return;
    final row = _keys[selected].currentContext;
    if (row == null || !row.mounted) return;
    // A mouse scrolls it itself: the rows do not slide under it.
    if (PointerWatch.inUse(context)) return;
    Scrollable.ensureVisible(
      row,
      alignment: 0.5,
      duration: ScreenOneMotion.pickScroll,
      curve: ScreenOneMotion.curve,
    );
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rows = widget.rows;
    if (_keys.length != rows.length) {
      _keys = [for (final _ in rows) GlobalKey()];
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          widget.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: ScreenOnePlayerText.columnTitle,
        ),
        const SizedBox(height: _TrackColumn._titleGap),
        Expanded(
          child: WheelScroll(
            controller: _scroll,
            child: SingleChildScrollView(
              controller: _scroll,
              physics: const NeverScrollableScrollPhysics(),
              clipBehavior: Clip.none,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: _TrackColumn._gap,
                children: [
                  for (final (i, row) in rows.indexed)
                    KeyedSubtree(key: _keys[i], child: row),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Starts a part of a column of the panel « Audio et sous-titres », between
/// two rows: its [title], and a [note] when it has no row to show.
class TrackHeading extends StatelessWidget {
  /// The heading [title].
  const new(this.title, {this.note, super.key});

  /// « En ligne ».
  final String title;

  /// « Recherche… ».
  final String? note;

  static const _padding = EdgeInsets.only(top: 14, bottom: 8);
  static const _gap = 8.0;

  @override
  Widget build(BuildContext context) => Padding(
    padding: _padding,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: _gap,
      children: [
        Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: ScreenOnePlayerText.columnTitle,
        ),
        if (note case final note?)
          Text(
            note,
            style: ScreenOnePlayerText.trackSub.copyWith(
              color: TrackRow._subRest,
            ),
          ),
      ],
    ),
  );
}

/// A choice of the panel « Audio et sous-titres »: its [label], what it is
/// ([sub]), and a check when it is the [chosen] one. Selected, it turns
/// white and grows a little. [opens] another panel, it has a chevron.
class TrackRow extends StatelessWidget {
  /// The choice [label].
  const new({
    required this.label,
    this.sub,
    this.chosen = false,
    this.selected = false,
    this.subOn = false,
    this.opens = false,
    this.onPressed,
    super.key,
  });

  /// « Français ».
  final String label;

  /// « Dolby Digital 5.1 ».
  final String? sub;

  /// The choice made: a check.
  final bool chosen;

  /// Selected with the remote.
  final bool selected;

  /// The [sub] is in gold: a setting other than usual.
  final bool subOn;

  /// It opens another panel: a chevron.
  final bool opens;

  /// What a tap does.
  final VoidCallback? onPressed;

  static const _padding = EdgeInsets.symmetric(horizontal: 22, vertical: 18);
  static const _gap = 16.0;
  static const _subGap = 4.0;
  static const _check = 28.0;
  static const _chevron = 24.0;
  static const _rest = Color(0x0FFFFFFF);
  static const _subRest = Color(0x8CF5F5F7);
  static const _subOnSelection = Color(0x990B0B0E);
  static const _checkOnSelection = Color(0xFF9A7433);
  static const _chevronColor = Color(0x99F5F5F7);
  static const _chevronOnSelection = Color(0x990B0B0E);

  @override
  Widget build(BuildContext context) {
    final sub = this.sub;
    final ink = selected ? ScreenOneColors.onSelection : ScreenOneColors.text;
    return Pointed(
      onPressed: onPressed,
      child: Semantics(
        button: true,
        selected: chosen,
        child: SmoothScale(
          scale: selected ? ScreenOneScale.option : 1,
          duration: ScreenOneMotion.grow,
          curve: ScreenOneMotion.curve,
          child: AnimatedContainer(
            duration: ScreenOneMotion.color,
            curve: ScreenOneMotion.ease,
            padding: _padding,
            decoration: BoxDecoration(
              color: selected ? ScreenOneColors.selection : _rest,
              borderRadius: BorderRadius.circular(ScreenOneRadius.choice),
            ),
            child: Row(
              spacing: _gap,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: _subGap,
                    children: [
                      Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: ScreenOnePlayerText.trackLabel.copyWith(
                          color: ink,
                        ),
                      ),
                      if (sub != null && sub.isNotEmpty)
                        Text(
                          sub,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: ScreenOnePlayerText.trackSub.copyWith(
                            color: selected
                                ? _subOnSelection
                                : subOn
                                ? ScreenOneColors.champagne
                                : _subRest,
                          ),
                        ),
                    ],
                  ),
                ),
                if (chosen)
                  ScreenOneIcon(
                    ScreenOneIcons.check,
                    size: _check,
                    color: selected
                        ? _checkOnSelection
                        : ScreenOneColors.champagne,
                  ),
                if (opens)
                  ScreenOneIcon(
                    ScreenOneIcons.chevron,
                    size: _chevron,
                    color: selected ? _chevronOnSelection : _chevronColor,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Which side of the synchronisation of the subtitles is set.
enum SyncSide {
  /// Shown earlier: the text came after the voice.
  earlier,

  /// As the stream says.
  none,

  /// Shown later: the text came before the voice.
  later,
}

/// The synchronisation of the subtitles, at the bottom of the player: its
/// [title] and [hint], a bar from [earlier] to [later] with its knob at
/// [position], the delay in words ([value]), and its [buttons] under it.
class SubtitleSync extends StatelessWidget {
  /// The synchronisation, the knob at [position], from −1 to 1.
  const new({
    required this.title,
    required this.hint,
    required this.earlier,
    required this.later,
    required this.position,
    required this.value,
    required this.buttons,
    this.barSelected = true,
    this.onStep,
    super.key,
  });

  /// « Synchroniser les sous-titres ».
  final String title;

  /// « Entrée pour valider · Retour pour annuler ».
  final String hint;

  /// At the left: « Le texte arrive après la voix ».
  final String earlier;

  /// At the right: « Le texte arrive avant la voix ».
  final String later;

  /// Where the knob is: −1 at the left end, 0 in the middle, 1 at the right
  /// end.
  final double position;

  /// « Affichés 0,4 s plus tard ».
  final String value;

  /// « Réécouter », « Remettre à zéro ».
  final List<Widget> buttons;

  /// The bar has the remote's attention: it thickens, its arrows light up.
  final bool barSelected;

  /// Its height, at the bottom of the screen.
  static const height = 380.0;

  /// A click on an arrow: earlier (−1) or later (1).
  final ValueChanged<int>? onStep;

  /// How much « Remettre à zéro » shows while there is nothing to reset.
  static const idleButtonOpacity = 0.45;

  /// The knob at [tenths] of a second, out of [most]: it moves faster near
  /// the middle, where the small delays are.
  static double positionOf(int tenths, int most) {
    if (tenths == 0 || most <= 0) return 0;
    return tenths.sign * sqrt(min(tenths.abs(), most) / most);
  }

  static const _background = LinearGradient(
    begin: Alignment.bottomCenter,
    end: Alignment.topCenter,
    colors: [Color(0xF2060608), Color(0xE0060608), Color(0x00060608)],
    stops: [0, 0.62, 1],
  );
  static const _titleTop = 92.0;
  static const _hintTop = 98.0;
  static const _sideTop = 158.0;
  static const _sideWidth = 250.0;
  static const _arrowTop = 170.0;
  static const _earlierArrow = 362.0;
  static const _laterArrow = 1526.0;
  static const _laterLeft = 1574.0;
  static const _arrow = 32.0;
  static const _arrowIcon = 18.0;
  static const _arrowRing = 1.5;
  static const _barLeft = 410.0;
  static const _barTop = 166.0;
  static const _barWidth = 1100.0;
  static const _barHeight = 40.0;
  static const _line = 5.0;
  static const _lineSelected = 8.0;
  static const _tick = Size(2, 26);
  static const _knob = 30.0;
  static const _valueTop = 222.0;
  static const _buttonsTop = 282.0;
  static const _buttonGap = 16.0;
  static const _track = Color(0x38FFFFFF);
  static const _tickColor = Color(0x8CF5F5F7);
  static const _sideRest = Color(0xB3F5F5F7);
  static const _sideOff = Color(0x6BF5F5F7);
  static const _arrowRest = 0.4;

  SyncSide get _side => position < 0
      ? SyncSide.earlier
      : position > 0
      ? SyncSide.later
      : SyncSide.none;

  Color _sideColor(SyncSide side) => switch (_side) {
    SyncSide.none => _sideRest,
    final set when set == side => ScreenOneColors.text,
    _ => _sideOff,
  };

  @override
  Widget build(BuildContext context) {
    final full = Effects.of(context) == EffectsLevel.full;
    const half = _barWidth / 2;
    final knobX = half + position.clamp(-1.0, 1.0) * half;
    final line = barSelected ? _lineSelected : _line;
    Widget arrow(IconShape icon, SyncSide side) => Pointed(
      onPressed: switch (onStep) {
        null => null,
        final onStep => () => onStep(side == SyncSide.earlier ? -1 : 1),
      },
      child: AnimatedOpacity(
        opacity: barSelected ? 1 : _arrowRest,
        duration: ScreenOneMotion.color,
        child: Container(
          width: _arrow,
          height: _arrow,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: _sideColor(side), width: _arrowRing),
          ),
          alignment: Alignment.center,
          child: ScreenOneIcon(icon, size: _arrowIcon, color: _sideColor(side)),
        ),
      ),
    );
    return SizedBox(
      height: height,
      child: DecoratedBox(
        decoration: const BoxDecoration(gradient: _background),
        // Its parts are laid out for 16:9: in the middle of a wider screen.
        child: Center(
          child: SizedBox(
            width: DesignCanvas.width,
            child: Stack(
              children: [
                Positioned(
                  left: PlayerLayout.margin,
                  top: _titleTop,
                  child: Text(title, style: ScreenOnePlayerText.syncTitle),
                ),
                Positioned(
                  right: PlayerLayout.margin,
                  top: _hintTop,
                  child: Text(hint, style: ScreenOnePlayerText.syncHint),
                ),
                Positioned(
                  left: PlayerLayout.margin,
                  top: _sideTop,
                  width: _sideWidth,
                  child: Text(
                    earlier,
                    textAlign: TextAlign.right,
                    maxLines: 2,
                    style: ScreenOnePlayerText.syncSide.copyWith(
                      color: _sideColor(SyncSide.earlier),
                    ),
                  ),
                ),
                Positioned(
                  left: _earlierArrow,
                  top: _arrowTop,
                  child: arrow(ScreenOneIcons.arrowBack, SyncSide.earlier),
                ),
                Positioned(
                  left: _barLeft,
                  top: _barTop,
                  width: _barWidth,
                  height: _barHeight,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned(
                        left: 0,
                        right: 0,
                        top: (_barHeight - _lineSelected) / 2,
                        height: _lineSelected,
                        child: Center(
                          child: AnimatedContainer(
                            duration: ScreenOneMotion.bar,
                            height: line,
                            decoration: BoxDecoration(
                              color: _track,
                              borderRadius: BorderRadius.circular(
                                _lineSelected,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        left: half - _tick.width / 2,
                        top: (_barHeight - _tick.height) / 2,
                        child: Container(
                          width: _tick.width,
                          height: _tick.height,
                          decoration: BoxDecoration(
                            color: _tickColor,
                            borderRadius: BorderRadius.circular(
                              _tick.width / 2,
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        left: min(half, knobX),
                        width: (knobX - half).abs(),
                        top: (_barHeight - line) / 2,
                        height: line,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: ScreenOneColors.champagne,
                            borderRadius: BorderRadius.circular(_lineSelected),
                          ),
                        ),
                      ),
                      Positioned(
                        left: knobX - _knob / 2,
                        top: (_barHeight - _knob) / 2,
                        child: AnimatedScale(
                          scale: barSelected ? 1.15 : 0.85,
                          duration: ScreenOneMotion.grow,
                          curve: ScreenOneMotion.curve,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: ScreenOneColors.selection,
                              shape: BoxShape.circle,
                              boxShadow: full
                                  ? ScreenOneShadows.playbackKnob
                                  : null,
                            ),
                            child: const SizedBox.square(dimension: _knob),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  left: _laterArrow,
                  top: _arrowTop,
                  child: arrow(ScreenOneIcons.arrowForward, SyncSide.later),
                ),
                Positioned(
                  left: _laterLeft,
                  top: _sideTop,
                  width: _sideWidth,
                  child: Text(
                    later,
                    maxLines: 2,
                    style: ScreenOnePlayerText.syncSide.copyWith(
                      color: _sideColor(SyncSide.later),
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  top: _valueTop,
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      value,
                      textAlign: TextAlign.center,
                      style: ScreenOnePlayerText.syncValue.copyWith(
                        color: position == 0
                            ? ScreenOneColors.text
                            : ScreenOneColors.champagne,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  top: _buttonsTop,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    spacing: _buttonGap,
                    children: buttons,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The drawer of the episodes of a season, at the bottom of the player: its
/// [title] and [count], then its [episodes] in a row, the [selected] one in
/// sight. Only the thumbnails in sight are built.
class EpisodeDrawer extends StatelessWidget {
  /// The drawer of [episodes], each built when in sight.
  const new({
    required this.title,
    required this.count,
    required this.episodes,
    required this.episode,
    required this.selected,
    super.key,
  });

  /// « Saison 3 ».
  final String title;

  /// « 8 épisodes ».
  final String count;

  /// How many episodes there are.
  final int episodes;

  /// Builds the thumbnail of an episode: an `EpisodeThumbnail`.
  final Widget Function(BuildContext context, int index) episode;

  /// The episode selected.
  final int selected;

  /// Its height, at the bottom of the screen.
  static const height = 520.0;

  static const _background = LinearGradient(
    begin: Alignment.bottomCenter,
    end: Alignment.topCenter,
    colors: [Color(0xF7060608), Color(0xEB060608), Color(0x00060608)],
    stops: [0, 0.72, 1],
  );
  static const _top = 70.0;
  static const _countGap = 18.0;
  static const _rowGap = 28.0;
  static const _cardGap = 24.0;
  static const double _step = EpisodeThumbnail.width + _cardGap;
  static const _kept = 2;
  static const _inSight = 5;
  static const _pictureHeight = 180.0;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width - PlayerLayout.margin;
    final inView = max(1, width ~/ _step);
    // A screen wider than 16:9 shows more.
    final shown = max(_inSight, (width / _step).ceil());
    return SizedBox(
      height: height,
      child: DecoratedBox(
        decoration: const BoxDecoration(gradient: _background),
        child: Padding(
          padding: const EdgeInsets.only(top: _top, left: PlayerLayout.margin),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                spacing: _countGap,
                children: [
                  Text(title, style: ScreenOnePlayerText.drawerTitle),
                  Text(count, style: ScreenOnePlayerText.drawerCount),
                ],
              ),
              const SizedBox(height: _rowGap),
              Expanded(
                child: ItemScroll.row(
                  wanted: max(0, selected - _kept),
                  most: max(0, episodes - inView),
                  page: max(1, inView - 1),
                  arrowsHeight: _pictureHeight,
                  builder: (context, first) => TweenAnimationBuilder<double>(
                    tween: Tween(end: first * _step),
                    duration: ScreenOneMotion.pickScroll,
                    curve: ScreenOneMotion.curve,
                    builder: (context, offset, _) {
                      final from = max(0, (offset / _step).floor() - 1);
                      final to = min(
                        episodes,
                        (offset / _step).ceil() + shown + 1,
                      );
                      return Stack(
                        clipBehavior: Clip.none,
                        children: [
                          for (var i = from; i < to; i++)
                            Positioned(
                              left: i * _step - offset,
                              top: 0,
                              child: episode(context, i),
                            ),
                        ],
                      );
                    },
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

/// What rises from the bottom of the player: the [child] given slides up,
/// and down when it is no longer given, then is no longer built.
class RisingPanel extends StatefulWidget {
  /// The panel, open while [child] is given.
  const new({this.child, this.height = EpisodeDrawer.height, super.key});

  /// An [EpisodeDrawer] or a [SubtitleSync]; none to close it.
  final Widget? child;

  /// The height of [child].
  final double height;

  @override
  State<RisingPanel> createState() => _RisingPanelState();
}

class _RisingPanelState extends State<RisingPanel>
    with SingleTickerProviderStateMixin {
  late final _shown = AnimationController(
    vsync: this,
    duration: ScreenOneMotion.livePanelSlide,
    value: widget.child == null ? 0 : 1,
  );
  late Widget? _last = widget.child;

  /// It rises from a little lower than its height.
  static const _beyond = 20.0;

  @override
  void didUpdateWidget(RisingPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    final child = widget.child;
    if (child != null) {
      _last = child;
      _shown.forward();
    } else {
      _shown.reverse();
    }
  }

  @override
  void dispose() {
    _shown.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _shown,
    builder: (context, _) {
      final last = _last;
      if (_shown.isDismissed || last == null) return const SizedBox.shrink();
      final rise = ScreenOneMotion.curve.transform(_shown.value);
      return IgnorePointer(
        ignoring: widget.child == null,
        child: Align(
          alignment: Alignment.bottomCenter,
          child: SizedBox(
            height: widget.height,
            child: Transform.translate(
              offset: Offset(0, (widget.height + _beyond) * (1 - rise)),
              child: last,
            ),
          ),
        ),
      );
    },
  );
}

/// The next episode, at the end of one: its [heading], [image], [meta],
/// [title] and [overview], then « Lire maintenant », which fills as the
/// [countdown] runs, and « Regarder le générique ».
class NextEpisodeCard extends StatelessWidget {
  /// The next episode, [selected] 0 for « Lire maintenant », 1 for the
  /// other button.
  const new({
    required this.heading,
    required this.image,
    required this.meta,
    required this.title,
    required this.overview,
    required this.playLabel,
    required this.count,
    required this.countdown,
    required this.creditsLabel,
    required this.selected,
    this.onPlay,
    this.onCredits,
    super.key,
  });

  /// « Épisode suivant ».
  final String heading;

  /// Its still.
  final ImageProvider? image;

  /// « S3 · É3 · 59 min ».
  final String meta;

  /// Its title.
  final String title;

  /// Its summary: three lines at most.
  final String overview;

  /// « Lire maintenant ».
  final String playLabel;

  /// « 8 s »; none when the next episode does not start by itself.
  final String? count;

  /// How far the countdown went, from 0 to 1: the button fills.
  final double countdown;

  /// « Regarder le générique ».
  final String creditsLabel;

  /// The button selected: 0 or 1.
  final int selected;

  /// What a tap on « Lire maintenant » does.
  final VoidCallback? onPlay;

  /// What a tap on « Regarder le générique » does.
  final VoidCallback? onCredits;

  /// Its width.
  static const width = 514.0;

  /// Its place on the board: its left.
  static const left = 1310.0;

  /// Its place on the board: its top.
  static const top = 120.0;

  static const _still = Size(width, 289);
  static const _look = PictureLook(
    brightness: 1,
    saturation: 1,
    edge: Color(0x14FFFFFF),
  );
  static const _stillRadius = 14.0;
  static const _headingGap = 16.0;
  static const _metaGap = 22.0;
  static const _titleGap = 6.0;
  static const _overviewGap = 10.0;
  static const _buttonsGap = 30.0;
  static const _buttonGap = 14.0;
  static const _play = 72.0;
  static const _credits = 64.0;
  static const _radius = 16.0;
  static const _icon = 28.0;
  static const _iconGap = 14.0;
  static const _padding = EdgeInsets.symmetric(horizontal: 28);
  static const _fill = Color(0x52FFFFFF);
  static const _creditsRest = Color(0x1AFFFFFF);
  static const _creditsRing = Color(0x29FFFFFF);

  @override
  Widget build(BuildContext context) {
    final full = Effects.of(context) == EffectsLevel.full;
    final playSelected = selected == 0;
    final creditsSelected = selected == 1;
    return SizedBox(
      width: width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(heading, style: ScreenOnePlayerText.nextHeading),
          const SizedBox(height: _headingGap),
          PictureCard(
            image: image,
            size: _still,
            radius: _stillRadius,
            selected: false,
            look: _look,
            lift: 0,
            scale: 1,
            shadows: full ? ScreenOneShadows.picture : const [],
            selectedShadows: const [],
          ),
          const SizedBox(height: _metaGap),
          Text(meta, maxLines: 1, style: ScreenOnePlayerText.nextMeta),
          const SizedBox(height: _titleGap),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: ScreenOnePlayerText.nextTitle,
          ),
          const SizedBox(height: _overviewGap),
          Text(
            overview,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: ScreenOnePlayerText.nextOverview,
          ),
          const SizedBox(height: _buttonsGap),
          Pointed(
            onPressed: onPlay,
            child: Semantics(
              button: true,
              selected: playSelected,
              child: Grows(
                selected: playSelected,
                scale: ScreenOneScale.pickAction,
                child: AnimatedContainer(
                  duration: ScreenOneMotion.color,
                  height: _play,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(_radius),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: playSelected
                          ? const [
                              ScreenOneColors.champagneSelectedTop,
                              ScreenOneColors.champagneSelectedBottom,
                            ]
                          : const [
                              ScreenOneColors.champagneTop,
                              ScreenOneColors.champagneBottom,
                            ],
                    ),
                    boxShadow: full
                        ? playSelected
                              ? ScreenOneShadows.mainButtonSelected
                              : ScreenOneShadows.mainButton
                        : null,
                  ),
                  child: Stack(
                    alignment: AlignmentDirectional.centerStart,
                    children: [
                      Positioned.fill(
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: _Fill(countdown: countdown, color: _fill),
                        ),
                      ),
                      Padding(
                        padding: _padding,
                        child: Row(
                          spacing: _iconGap,
                          children: [
                            const ScreenOneIcon(
                              ScreenOneIcons.play,
                              size: _icon,
                              color: ScreenOneColors.onSelection,
                            ),
                            Expanded(
                              child: Text(
                                playLabel,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: ScreenOnePlayerText.nextPlay,
                              ),
                            ),
                            if (count case final count?)
                              Text(count, style: ScreenOnePlayerText.nextCount),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: _buttonGap),
          Pointed(
            onPressed: onCredits,
            child: Semantics(
              button: true,
              selected: creditsSelected,
              child: Grows(
                selected: creditsSelected,
                scale: ScreenOneScale.pickAction,
                child: SelectionColors(
                  selected: creditsSelected,
                  builder: (context, t) => Container(
                    height: _credits,
                    alignment: Alignment.center,
                    padding: _padding,
                    decoration: BoxDecoration(
                      color: Color.lerp(
                        _creditsRest,
                        ScreenOneColors.selection,
                        t,
                      ),
                      borderRadius: BorderRadius.circular(_radius),
                      border: Border.all(
                        color: Color.lerp(
                          _creditsRing,
                          ScreenOneColors.clear,
                          t,
                        )!,
                      ),
                      boxShadow: full && creditsSelected
                          ? ScreenOneShadows.selection
                          : null,
                    ),
                    child: Text(
                      creditsLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: ScreenOnePlayerText.nextCredits.copyWith(
                        color: Color.lerp(
                          ScreenOneColors.text,
                          ScreenOneColors.onSelection,
                          t,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The light filling « Lire maintenant » as the countdown runs: it moves
/// once a second, smoothly in between.
class _Fill extends StatelessWidget {
  const new({required this.countdown, required this.color});

  final double countdown;
  final Color color;

  @override
  Widget build(BuildContext context) => AnimatedFractionallySizedBox(
    duration: ScreenOneMotion.countdownStep,
    widthFactor: countdown.clamp(0.0, 1.0),
    heightFactor: 1,
    child: ColoredBox(color: color),
  );
}

/// At the bottom left, at the end of an episode: « Générique de fin », and
/// the episode.
class EndCredits extends StatelessWidget {
  /// The [label] and the episode [line].
  const new({required this.label, required this.line, super.key});

  /// « Générique de fin ».
  final String label;

  /// « S3 · É2 · Le Pacte ».
  final String line;

  /// Its top, on the board.
  static const top = 800.0;

  static const _gap = 8.0;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    spacing: _gap,
    children: [
      Text(label, style: ScreenOnePlayerText.endLabel),
      Text(line, maxLines: 1, style: ScreenOnePlayerText.line),
    ],
  );
}

/// The text of the player (`Lecteur.dc.html`).
abstract final class ScreenOnePlayerText {
  static const _package = 'screen_one_design_system';
  static const _figures = [FontFeature.tabularFigures()];

  /// The name of the title, when it has no logo.
  static const title = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.titles,
    fontWeight: FontWeight.w600,
    fontSize: 34,
    height: 40 / 34,
    letterSpacing: 34 * -0.01,
    color: ScreenOneColors.text,
  );

  /// « S3 · É2 · Le Pacte ».
  static const line = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w500,
    fontSize: 26,
    height: 32 / 26,
    color: ScreenOneColors.playbackTime,
  );

  /// « 21:34 ».
  static const clock = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w600,
    fontSize: 34,
    height: 40 / 34,
    color: ScreenOneColors.text,
    fontFeatures: _figures,
  );

  /// « Fin à 22:27 ».
  static const clockEnd = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w400,
    fontSize: 20,
    height: 26 / 20,
    color: ScreenOneColors.textSecondary,
    fontFeatures: _figures,
  );

  /// « Audio et sous-titres ».
  static const panelTitle = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.titles,
    fontWeight: FontWeight.w600,
    fontSize: 42,
    height: 1.2,
    letterSpacing: 42 * -0.02,
    color: ScreenOneColors.text,
  );

  /// « Audio », « Sous-titres ».
  static const columnTitle = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w600,
    fontSize: 18,
    height: 24 / 18,
    color: ScreenOneColors.textHint,
  );

  /// « Français ».
  static const trackLabel = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w600,
    fontSize: 24,
    height: 30 / 24,
  );

  /// « Dolby Digital 5.1 ».
  static const trackSub = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w400,
    fontSize: 18,
    height: 24 / 18,
    fontFeatures: _figures,
  );

  /// « Synchroniser les sous-titres ».
  static const syncTitle = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.titles,
    fontWeight: FontWeight.w600,
    fontSize: 30,
    height: 36 / 30,
    letterSpacing: 30 * -0.01,
    color: ScreenOneColors.text,
  );

  /// « Entrée pour valider · Retour pour annuler ».
  static const syncHint = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w400,
    fontSize: 20,
    height: 26 / 20,
    color: Color(0x8CF5F5F7),
  );

  /// « Le texte arrive après la voix ».
  static const syncSide = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w600,
    fontSize: 22,
    height: 28 / 22,
  );

  /// « Affichés 0,4 s plus tard ».
  static const syncValue = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w600,
    fontSize: 26,
    height: 32 / 26,
    fontFeatures: _figures,
  );

  /// « Saison 3 ».
  static const drawerTitle = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.titles,
    fontWeight: FontWeight.w600,
    fontSize: 34,
    height: 40 / 34,
    letterSpacing: 34 * -0.01,
    color: ScreenOneColors.text,
  );

  /// « 8 épisodes ».
  static const drawerCount = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w400,
    fontSize: 20,
    height: 26 / 20,
    color: Color(0x94F5F5F7),
  );

  /// « Épisode suivant », over the card.
  static const nextHeading = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w600,
    fontSize: 18,
    height: 22 / 18,
    color: ScreenOneColors.champagne,
  );

  /// « S3 · É3 · 59 min ».
  static const nextMeta = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w500,
    fontSize: 20,
    height: 26 / 20,
    color: ScreenOneColors.textSecondary,
    fontFeatures: _figures,
  );

  /// The title of the next episode.
  static const nextTitle = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.titles,
    fontWeight: FontWeight.w600,
    fontSize: 36,
    height: 44 / 36,
    letterSpacing: 36 * -0.01,
    color: ScreenOneColors.text,
  );

  /// Its summary.
  static const nextOverview = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w400,
    fontSize: 20,
    height: 30 / 20,
    color: Color(0xA8F5F5F7),
  );

  /// « Lire maintenant ».
  static const nextPlay = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w600,
    fontSize: 24,
    height: 30 / 24,
    color: ScreenOneColors.onSelection,
  );

  /// « 8 s ».
  static const nextCount = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w600,
    fontSize: 20,
    height: 26 / 20,
    color: Color(0x9E0B0B0E),
    fontFeatures: _figures,
  );

  /// « Regarder le générique ».
  static const nextCredits = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w600,
    fontSize: 22,
    height: 28 / 22,
  );

  /// « Générique de fin ».
  static const endLabel = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w600,
    fontSize: 18,
    height: 22 / 18,
    color: Color(0x8CF5F5F7),
  );
}
