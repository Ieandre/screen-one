import 'package:flutter/widgets.dart';
import 'package:screen_one_design_system/src/colors.dart';
import 'package:screen_one_design_system/src/effects.dart';
import 'package:screen_one_design_system/src/glass.dart';
import 'package:screen_one_design_system/src/icons/icons.dart';
import 'package:screen_one_design_system/src/pointer.dart';
import 'package:screen_one_design_system/src/selectable.dart';
import 'package:screen_one_design_system/src/shapes.dart';
import 'package:screen_one_design_system/src/text.dart';

/// The main button, in champagne material: « Lecture », or « Reprendre »
/// with a thin bar of what was seen (`CompBoutons.dc.html`).
///
/// Selected, it grows and casts a golden glow.
class PrimaryButton extends StatelessWidget {
  /// A main button that says [label].
  const new({
    required this.label,
    required this.onPressed,
    this.icon = ScreenOneIcons.play,
    this.focusNode,
    this.autofocus = false,
    this.selected,
    super.key,
  }) : progress = null,
       detail = null;

  /// A main button that resumes: [progress], from 0 to 1, is what was seen,
  /// and [detail] says where it resumes (« S3 · É2 »).
  const new resume({
    required this.label,
    required this.onPressed,
    required double this.progress,
    required String this.detail,
    this.icon = ScreenOneIcons.play,
    this.focusNode,
    this.autofocus = false,
    this.selected,
    super.key,
  });

  /// A main button that says [detail] under its [label], without a bar: the
  /// episode it plays (« S3 · É2 »).
  const new detailed({
    required this.label,
    required this.onPressed,
    required String this.detail,
    this.icon = ScreenOneIcons.play,
    this.focusNode,
    this.autofocus = false,
    this.selected,
    super.key,
  }) : progress = null;

  /// What it says.
  final String label;

  /// What pressing it does.
  final VoidCallback? onPressed;

  /// Before the label, if any: « Commencer » has none.
  final IconShape? icon;

  /// What was seen, from 0 to 1, for « Reprendre ».
  final double? progress;

  /// Under the label: where it resumes, for « Reprendre ».
  final String? detail;

  /// Its focus.
  final FocusNode? focusNode;

  /// Selected as soon as it is shown.
  final bool autofocus;

  /// Selected or not whatever the focus, when given: see
  /// [Selectable.selected].
  final bool? selected;

  static const _height = 80.0;
  static const Color _ink = ScreenOneColors.onSelection;
  static const _detailInk = Color(0xA80B0B0E);
  static const _barTrack = Color(0x2E0B0B0E);
  static const _barFill = Color(0xB80B0B0E);
  static const _lightAtRest = Color(0x6BFFFFFF);
  static const _lightSelected = Color(0x99FFFFFF);
  static const _shadeAtRest = Color(0x24000000);

  @override
  Widget build(BuildContext context) => Selectable(
    onPressed: onPressed,
    focusNode: focusNode,
    autofocus: autofocus,
    selected: selected,
    builder: (context, selected) => Grows(
      selected: selected,
      scale: ScreenOneScale.mainButton,
      child: SelectionColors(
        selected: selected,
        builder: (context, t) {
          final radius = BorderRadius.circular(ScreenOneRadius.button);
          final full = Effects.of(context) == EffectsLevel.full;
          return DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: radius,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color.lerp(
                    ScreenOneColors.champagneTop,
                    ScreenOneColors.champagneSelectedTop,
                    t,
                  )!,
                  Color.lerp(
                    ScreenOneColors.champagneBottom,
                    ScreenOneColors.champagneSelectedBottom,
                    t,
                  )!,
                ],
              ),
              boxShadow: full
                  ? ScreenOneShadows.lerp(
                      ScreenOneShadows.mainButton,
                      ScreenOneShadows.mainButtonSelected,
                      t,
                    )
                  : null,
            ),
            child: CustomPaint(
              foregroundPainter: InsetEdges(
                borderRadius: radius,
                top: Color.lerp(_lightAtRest, _lightSelected, t),
                bottom: Color.lerp(_shadeAtRest, _shadeAtRest.withAlpha(0), t),
              ),
              child: _content(),
            ),
          );
        },
      ),
    ),
  );

  Widget _content() => SizedBox(
    height: _height,
    child: Padding(
      padding: EdgeInsetsDirectional.only(
        start: 38,
        end: icon == null ? 38 : 46,
      ),
      child: DefaultTextStyle(
        style: ScreenOneText.buttonLarge.copyWith(color: _ink),
        maxLines: 1,
        softWrap: false,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon case final icon?) ...[
              ScreenOneIcon(icon),
              const SizedBox(width: 16),
            ],
            if (detail case final detail?)
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label),
                  const SizedBox(height: 5),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (progress case final progress?) ...[
                        _Bar(progress: progress),
                        const SizedBox(width: 10),
                      ],
                      Text(
                        detail,
                        style: ScreenOneText.caption.copyWith(
                          color: _detailInk,
                        ),
                      ),
                    ],
                  ),
                ],
              )
            else
              Text(label),
          ],
        ),
      ),
    ),
  );
}

/// The thin bar of « Reprendre ».
class _Bar extends StatelessWidget {
  const new({required this.progress});

  final double progress;

  static const _width = 64.0;
  static const _height = 4.0;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(_height / 2);
    return Container(
      width: _width,
      height: _height,
      alignment: AlignmentDirectional.centerStart,
      decoration: BoxDecoration(
        color: PrimaryButton._barTrack,
        borderRadius: radius,
      ),
      child: Container(
        width: _width * progress.clamp(0, 1),
        decoration: BoxDecoration(
          color: PrimaryButton._barFill,
          borderRadius: radius,
        ),
      ),
    );
  }
}

/// A secondary button, in glass: « Réessayer ». Selected, it turns white.
class GlassButton extends StatelessWidget {
  /// A button in glass that says [label].
  const new({
    required this.label,
    required this.onPressed,
    this.icon,
    this.focusNode,
    this.autofocus = false,
    this.selected,
    this.overVideo = false,
    super.key,
  }) : _discreet = false;

  /// A discreet button, without glass: « Détails ». Selected, it turns
  /// white too.
  const new discreet({
    required this.label,
    required this.onPressed,
    this.icon,
    this.focusNode,
    this.autofocus = false,
    this.selected,
    super.key,
  }) : _discreet = true,
       overVideo = false;

  /// What it says.
  final String label;

  /// What pressing it does.
  final VoidCallback? onPressed;

  /// Before the label, if any.
  final IconShape? icon;

  /// Its focus.
  final FocusNode? focusNode;

  /// Selected as soon as it is shown.
  final bool autofocus;

  /// Selected or not whatever the focus, when given: see
  /// [Selectable.selected].
  final bool? selected;

  /// Laid over the video, in the player: tinted glass, never blurred.
  final bool overVideo;

  final bool _discreet;

  static const _height = 68.0;
  static const _ring = Color(0x29FFFFFF);

  @override
  Widget build(BuildContext context) => Selectable(
    onPressed: onPressed,
    focusNode: focusNode,
    autofocus: autofocus,
    selected: selected,
    builder: (context, selected) => Grows(
      selected: selected,
      scale: ScreenOneScale.button,
      child: SelectionColors(
        selected: selected,
        builder: (context, t) => _Pill(
          t: t,
          height: _height,
          glass: !_discreet,
          overVideo: overVideo,
          ring: _discreet ? null : _ring,
          ink: Color.lerp(
            _discreet ? ScreenOneColors.textDiscreet : ScreenOneColors.text,
            ScreenOneColors.onSelection,
            t,
          )!,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: DefaultTextStyle.merge(
              style: ScreenOneText.button,
              maxLines: 1,
              softWrap: false,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon case final icon?) ...[
                    ScreenOneIcon(icon),
                    const SizedBox(width: 12),
                  ],
                  Text(label),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// The size of a [RoundButton].
enum RoundButtonSize {
  /// On the page of a title: 80 units.
  page(80),

  /// In the field of the search: 72 units.
  field(72),

  /// In the player: 64 units. Selected, it widens at once to show its label.
  player(64),

  /// Going back with a mouse, in the margin of a screen.
  back(56),

  /// The arrows of the ruler of the TV guide.
  small(44);

  new(this.diameter);

  /// Its width and height, at rest.
  final double diameter;
}

/// A round button in glass, with an icon only: « Ajouter à Ma liste ».
///
/// Selected, it turns white, and its label shows: under it on the page of a
/// title, beside the icon in the player, where the button widens.
class RoundButton extends StatelessWidget {
  /// A round button showing [icon], which [label] names.
  const new({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.size = RoundButtonSize.page,
    this.focusNode,
    this.autofocus = false,
    this.selected,
    this.overVideo = false,
    this.labelShown = true,
    this.spoken,
    super.key,
  });

  /// What it shows.
  final IconShape icon;

  /// What it does, shown when it is selected.
  final String label;

  /// What pressing it does.
  final VoidCallback? onPressed;

  /// On the page of a title, or in the player.
  final RoundButtonSize size;

  /// Its focus.
  final FocusNode? focusNode;

  /// Selected as soon as it is shown.
  final bool autofocus;

  /// Selected or not whatever the focus, when given: on a screen that moves
  /// the selection itself (see [Selectable.selected]).
  final bool? selected;

  /// Laid over the video, in the player: tinted glass, never blurred.
  final bool overVideo;

  /// Shows its label under it once selected, on the page of a title; screen
  /// readers say it anyway.
  final bool labelShown;

  /// What screen readers say, when [label] is too short alone: « Retirer de
  /// Ma liste » for « Retirer ».
  final String? spoken;

  static const _ring = Color(0x2EFFFFFF);
  static const _light = Color(0x1FFFFFFF);
  static const _labelGap = 16.0;
  static const _pointedGap = 8.0;
  static const _iconSize = 30.0;

  @override
  Widget build(BuildContext context) => Selectable(
    onPressed: onPressed,
    focusNode: focusNode,
    autofocus: autofocus,
    label: spoken ?? label,
    selected: selected,
    builder: (context, selected) => switch (size) {
      RoundButtonSize.page ||
      RoundButtonSize.field ||
      RoundButtonSize.back ||
      RoundButtonSize.small => _page(selected),
      // Under a mouse, it does not widen: its neighbours would slide.
      RoundButtonSize.player when PointerWatch.inUse(context) => _page(
        selected,
        labelGap: _pointedGap,
      ),
      RoundButtonSize.player => _player(selected),
    },
  );

  Widget _page(bool selected, {double labelGap = _labelGap}) {
    final diameter = size.diameter;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Grows(
          selected: selected,
          scale: ScreenOneScale.roundButton,
          child: SelectionColors(
            selected: selected,
            builder: (context, t) => _Pill(
              t: t,
              height: diameter,
              glass: true,
              overVideo: overVideo,
              tint: ScreenOneColors.roundButtonRest,
              ring: _ring,
              light: _light,
              shadows: ScreenOneShadows.roundSelection,
              ink: Color.lerp(
                ScreenOneColors.text,
                ScreenOneColors.onSelection,
                t,
              )!,
              child: SizedBox.square(
                dimension: diameter,
                child: Center(child: ScreenOneIcon(icon)),
              ),
            ),
          ),
        ),
        // Under the button, outside its place: the buttons beside it stay
        // where they are.
        if (labelShown)
          Positioned(
            top: diameter + labelGap,
            left: -diameter * 3,
            right: -diameter * 3,
            // The button itself tells screen readers its label.
            child: AnimatedOpacity(
              opacity: selected ? 1 : 0,
              duration: ScreenOneMotion.color,
              curve: ScreenOneMotion.ease,
              child: ExcludeSemantics(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  softWrap: false,
                  style: ScreenOneText.label.copyWith(
                    color: ScreenOneColors.text,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  /// In the player, the button steps forward and widens at once: only its
  /// color changes in [ScreenOneMotion.color].
  ///
  /// While a film plays, the screen follows its pace, 24 frames a second
  /// (DECISIONS.md, point 8): a button that grew and widened over
  /// [ScreenOneMotion.grow] moved by jolts, and pushed its neighbours by
  /// jolts too. A change at once looks crisp at any pace.
  Widget _player(bool selected) {
    final diameter = size.diameter;
    final side = (diameter - _iconSize) / 2;
    // Always a Transform, even at rest: the tree under it keeps its shape,
    // and the color keeps fading when the selection moves.
    return Transform.scale(
      scale: selected ? ScreenOneScale.playerButton : 1,
      child: SelectionColors(
        selected: selected,
        builder: (context, t) => _Pill(
          t: t,
          height: diameter,
          glass: true,
          overVideo: overVideo,
          tint: ScreenOneColors.roundButtonRest,
          ring: _ring,
          light: _light,
          ink: Color.lerp(
            ScreenOneColors.text,
            ScreenOneColors.onSelection,
            t,
          )!,
          child: Padding(
            padding: EdgeInsetsDirectional.only(
              start: side,
              end: selected ? _playerEnd : side,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ScreenOneIcon(icon),
                if (selected)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(start: 12),
                    child: Text(
                      label,
                      maxLines: 1,
                      softWrap: false,
                      style: ScreenOneText.buttonSmall,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Space after the label of a widened player button.
  static const _playerEnd = 26.0;
}

/// A pill (or a circle, as wide as high) in glass or without, white as
/// [t] goes from 0 to 1, its content in [ink].
class _Pill extends StatelessWidget {
  const new({
    required this.t,
    required this.height,
    required this.glass,
    required this.ink,
    required this.child,
    this.tint = ScreenOneColors.buttonRest,
    this.overVideo = false,
    this.ring,
    this.light,
    this.shadows,
  });

  final double t;
  final double height;
  final bool glass;

  /// Over the video: the glass is a tint, never a blur.
  final bool overVideo;
  final Color tint;
  final Color? ring;
  final Color? light;
  final List<BoxShadow>? shadows;
  final Color ink;
  final Widget child;

  static Color? _faded(Color? color, double fade) =>
      color?.withValues(alpha: color.a * fade);

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(height / 2);
    final full = Effects.of(context) == EffectsLevel.full;
    final fade = 1 - t;
    return SizedBox(
      height: height,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Once white, the glass behind is hidden: it is not drawn.
          if (glass && t < 1)
            Positioned.fill(
              child: Glass(
                borderRadius: radius,
                tint: tint,
                overVideo: overVideo,
              ),
            ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: ScreenOneColors.selection.withValues(alpha: t),
                borderRadius: radius,
                boxShadow: full
                    ? ScreenOneShadows.fadeIn(
                        shadows ?? ScreenOneShadows.selection,
                        t,
                      )
                    : null,
              ),
            ),
          ),
          if (glass && t < 1)
            Positioned.fill(
              child: CustomPaint(
                painter: InsetEdges(
                  borderRadius: radius,
                  ring: _faded(ring, fade),
                  top: _faded(light, fade),
                ),
              ),
            ),
          DefaultTextStyle.merge(
            style: TextStyle(color: ink),
            child: child,
          ),
        ],
      ),
    );
  }
}
