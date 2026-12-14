import 'package:flutter/widgets.dart';
import 'package:screen_one_design_system/src/colors.dart';
import 'package:screen_one_design_system/src/effects.dart';
import 'package:screen_one_design_system/src/glass.dart';
import 'package:screen_one_design_system/src/selectable.dart';
import 'package:screen_one_design_system/src/shapes.dart';
import 'package:screen_one_design_system/src/text.dart';

/// The eight colors of the avatars: deep and matte, lit softly from the top
/// left. A profile keeps its color by its name.
enum AvatarColor {
  /// Gold, with a dark initial.
  gold(Color(0xFFEED3A0), Color(0xFFA27A3E), Color(0xFF2A1E0C)),

  /// Red.
  red(Color(0xFFE0717C), Color(0xFF7C1F2E), Color(0xFFFFFFFF)),

  /// Violet.
  violet(Color(0xFFB888CC), Color(0xFF4D2864), Color(0xFFFFFFFF)),

  /// Blue.
  blue(Color(0xFF7CA0DE), Color(0xFF1F3A70), Color(0xFFFFFFFF)),

  /// Teal.
  teal(Color(0xFF5FBDB3), Color(0xFF13504E), Color(0xFFFFFFFF)),

  /// Green.
  green(Color(0xFFAFC888), Color(0xFF3F5C33), Color(0xFFFFFFFF)),

  /// Orange.
  orange(Color(0xFFE8956A), Color(0xFF86401F), Color(0xFFFFFFFF)),

  /// Slate.
  slate(Color(0xFFA9B1C0), Color(0xFF3B4150), Color(0xFFFFFFFF));

  new(this.light, this.deep, this.initial);

  /// Where the light falls, at the top left.
  final Color light;

  /// The deep color, towards the edge.
  final Color deep;

  /// The color of the initial.
  final Color initial;
}

/// The round avatar of a profile, with its initial, its [name] under it and,
/// for a child's profile, a [detail]: « Léo », « Enfant, jusqu'à 10 ans ».
///
/// Selected, it grows a little and a white ring surrounds it. [Avatar.add]
/// adds a profile.
class Avatar extends StatelessWidget {
  /// The avatar of the profile [name], in [color].
  const new({
    required this.name,
    required AvatarColor this.color,
    required this.onPressed,
    this.detail,
    this.diameter = 124,
    this.focusNode,
    this.autofocus = false,
    this.selected,
    super.key,
  });

  /// The avatar that adds a profile, with a « + », and [label] under it.
  const new add({
    required String label,
    required this.onPressed,
    this.diameter = 124,
    this.focusNode,
    this.autofocus = false,
    this.selected,
    super.key,
  }) : name = label,
       color = null,
       detail = null;

  /// Under the avatar.
  final String name;

  /// Its color; none for the avatar that adds a profile.
  final AvatarColor? color;

  /// Under the name, for a child's profile.
  final String? detail;

  /// Its width and height, at rest.
  final double diameter;

  /// What pressing does.
  final VoidCallback? onPressed;

  /// Its focus.
  final FocusNode? focusNode;

  /// Selected as soon as it is shown.
  final bool autofocus;

  /// Selected or not whatever the focus, when given: on a screen that moves
  /// the selection itself (`Selectable.selected`).
  final bool? selected;

  /// The column, for an avatar 124 units wide: 150 units.
  static const double _widthRatio = 150 / 124;

  /// The width of the column of an avatar [diameter] units wide: its name
  /// may be a little wider than it.
  static double widthFor(double diameter) => diameter * _widthRatio;

  /// Between the avatar and its name, and the name and its detail.
  static const _gap = 16.0;
  static const _detailGap = 8.0;
  static const _detailHeight = 22.0;

  /// The ring of the selection: a dark gap, then white.
  static const _ringGap = 5.0;
  static const _ringWidth = 4.0;

  /// The light comes from the top left, and fades out by 82 % of the way
  /// to the farthest corner (CSS `radial-gradient(circle at 32% 24%, …)`).
  static const _lightAt = Alignment(0.32 * 2 - 1, 0.24 * 2 - 1);
  static const _lightReach = 1.0198;
  static const _lightStops = [0.0, 0.82];

  @override
  Widget build(BuildContext context) => Selectable(
    onPressed: onPressed,
    focusNode: focusNode,
    autofocus: autofocus,
    selected: selected,
    label: detail == null ? name : '$name, $detail',
    builder: (context, selected) => ExcludeSemantics(
      child: SizedBox(
        width: diameter * _widthRatio,
        child: SelectionColors(
          selected: selected,
          builder: (context, t) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Grows(
                selected: selected,
                scale: ScreenOneScale.avatar,
                child: _circle(context, t),
              ),
              const SizedBox(height: _gap),
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle.lerp(
                  ScreenOnePictureText.profileName,
                  ScreenOnePictureText.profileNameSelected,
                  t,
                ),
              ),
              const SizedBox(height: _detailGap),
              SizedBox(
                height: _detailHeight,
                child: OverflowBox(
                  maxWidth: double.infinity,
                  child: Text(
                    detail ?? '',
                    maxLines: 1,
                    softWrap: false,
                    style: ScreenOnePictureText.profileDetail,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _circle(BuildContext context, double t) {
    final full = Effects.of(context) == EffectsLevel.full;
    final color = this.color;
    final restShadows = color == null
        ? const <BoxShadow>[]
        : ScreenOneShadows.avatar;
    final ring = [
      BoxShadow(
        color: ScreenOneColors.selection.withValues(alpha: t),
        spreadRadius: _ringGap + _ringWidth,
      ),
      BoxShadow(
        color: ScreenOneColors.background.withValues(alpha: t),
        spreadRadius: _ringGap,
      ),
    ];
    return Container(
      width: diameter,
      height: diameter,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color == null
            ? Color.lerp(
                ScreenOneColors.addProfile,
                ScreenOneColors.addProfileSelected,
                t,
              )
            : null,
        gradient: color == null
            ? null
            : RadialGradient(
                center: _lightAt,
                radius: _lightReach,
                colors: [color.light, color.deep],
                stops: _lightStops,
              ),
        border: color == null
            ? Border.all(
                color: Color.lerp(
                  ScreenOneColors.addProfileEdge,
                  ScreenOneColors.addProfileEdgeSelected,
                  t,
                )!,
                width: 2,
              )
            : null,
        boxShadow: [
          if (full)
            ...ScreenOneShadows.lerp(
              restShadows,
              ScreenOneShadows.avatarSelected,
              t,
            ),
          if (t > 0) ...ring,
        ],
      ),
      child: CustomPaint(
        size: Size.square(diameter),
        painter: color == null || t >= 1
            ? null
            : InsetEdges(
                borderRadius: BorderRadius.circular(diameter / 2),
                top: ScreenOneColors.avatarLight.withValues(
                  alpha: ScreenOneColors.avatarLight.a * (1 - t),
                ),
              ),
        child: Center(
          child: Text(
            color == null ? '+' : _initial,
            style: ScreenOnePictureText.initial.copyWith(
              fontSize: ScreenOnePictureText.initial.fontSize! * diameter / 124,
              color: color?.initial ?? ScreenOneColors.addProfileSign,
            ),
          ),
        ),
      ),
    );
  }

  /// The first letter of the name, in capitals.
  String get _initial =>
      name.characters.isEmpty ? '' : name.characters.first.toUpperCase();
}

/// The face of a profile alone, without its name: its color, lit from the
/// top left, and its initial, [diameter] units wide. The profile being
/// edited shows it (`PremierLancement.dc.html`).
class AvatarFace extends StatelessWidget {
  /// The face of the profile [name], in [color].
  const new({
    required this.name,
    required this.color,
    this.diameter = 124,
    super.key,
  });

  /// Its name: the face shows its initial.
  final String name;

  /// Its color.
  final AvatarColor color;

  /// Its width and height.
  final double diameter;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: _Face(
      color: color,
      diameter: diameter,
      initial: _initialOf(name),
      shadows: Effects.of(context) == EffectsLevel.full
          ? ScreenOneShadows.avatar
          : const [],
    ),
  );
}

/// The avatar of the profile watching, at the top right of the main
/// screens (`Parametres.dc.html`): it opens « Qui regarde ? ». Selected, it
/// grows a little in a white ring.
class MenuAvatar extends StatelessWidget {
  /// The avatar of the profile [name], in [color]; [label] says what it
  /// does to screen readers (« Changer de profil »).
  const new({
    required this.name,
    required this.color,
    required this.label,
    required this.onPressed,
    this.focusNode,
    super.key,
  });

  /// The name of the profile watching.
  final String name;

  /// Its color.
  final AvatarColor color;

  /// What it does, for screen readers.
  final String label;

  /// What pressing does.
  final VoidCallback? onPressed;

  /// Its focus.
  final FocusNode? focusNode;

  /// Its width and height.
  static const diameter = 52.0;

  static const _ringGap = 4.0;
  static const _ringWidth = 3.0;

  @override
  Widget build(BuildContext context) => Selectable(
    onPressed: onPressed,
    focusNode: focusNode,
    label: label,
    builder: (context, selected) => Grows(
      selected: selected,
      scale: ScreenOneScale.menuAvatar,
      child: SelectionColors(
        selected: selected,
        // The initial says nothing more than the label.
        builder: (context, t) => ExcludeSemantics(
          child: _Face(
            color: color,
            diameter: diameter,
            initial: _initialOf(name),
            ring: _ring(t, gap: _ringGap, width: _ringWidth),
          ),
        ),
      ),
    ),
  );
}

/// A color the avatar of a profile can take, in the editor of a profile
/// (`PremierLancement.dc.html`): the one [chosen] has a soft ring; the one
/// selected grows in a white ring.
class AvatarSwatch extends StatelessWidget {
  /// The swatch of [color], [chosen] or not; [label] names the color for
  /// screen readers.
  const new({
    required this.color,
    required this.label,
    required this.onPressed,
    this.chosen = false,
    this.focusNode,
    super.key,
  });

  /// Its color.
  final AvatarColor color;

  /// The name of the color, for screen readers.
  final String label;

  /// The color of the profile.
  final bool chosen;

  /// What pressing does: choose it.
  final VoidCallback? onPressed;

  /// Its focus.
  final FocusNode? focusNode;

  /// Its width and height.
  static const diameter = 66.0;

  static const _ringGap = 4.0;
  static const _ringWidth = 3.0;
  static const _chosenWidth = 2.0;
  static const _chosenRing = Color(0xB3F5F5F7);

  @override
  Widget build(BuildContext context) => Selectable(
    onPressed: onPressed,
    focusNode: focusNode,
    label: label,
    builder: (context, selected) => Semantics(
      checked: chosen,
      child: Grows(
        selected: selected,
        scale: ScreenOneScale.swatch,
        child: SelectionColors(
          selected: selected,
          builder: (context, t) => _Face(
            color: color,
            diameter: diameter,
            ring: [
              if (chosen && t < 1)
                ..._ring(
                  1 - t,
                  gap: _ringGap,
                  width: _chosenWidth,
                  color: _chosenRing,
                ),
              ..._ring(t, gap: _ringGap, width: _ringWidth),
            ],
          ),
        ),
      ),
    ),
  );
}

/// The ring of a face, as strong as [t]: a dark [gap], then [width] units
/// of [color].
List<BoxShadow> _ring(
  double t, {
  required double gap,
  required double width,
  Color color = ScreenOneColors.selection,
}) => t <= 0
    ? const []
    : [
        BoxShadow(
          color: color.withValues(alpha: color.a * t),
          spreadRadius: gap + width,
        ),
        BoxShadow(
          color: ScreenOneColors.background.withValues(alpha: t),
          spreadRadius: gap,
        ),
      ];

/// The first letter of [name], in capitals.
String _initialOf(String name) =>
    name.characters.isEmpty ? '' : name.characters.first.toUpperCase();

/// A face: [color] lit from the top left as on [Avatar], [initial] at its
/// center, under [shadows] and a [ring].
class _Face extends StatelessWidget {
  const new({
    required this.color,
    required this.diameter,
    this.initial,
    this.shadows = const [],
    this.ring = const [],
  });

  final AvatarColor color;
  final double diameter;
  final String? initial;
  final List<BoxShadow> shadows;
  final List<BoxShadow> ring;

  @override
  Widget build(BuildContext context) {
    final initial = this.initial;
    return Container(
      width: diameter,
      height: diameter,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          center: Avatar._lightAt,
          radius: Avatar._lightReach,
          colors: [color.light, color.deep],
          stops: Avatar._lightStops,
        ),
        boxShadow: [...shadows, ...ring],
      ),
      child: CustomPaint(
        size: Size.square(diameter),
        painter: InsetEdges(
          borderRadius: BorderRadius.circular(diameter / 2),
          top: ScreenOneColors.avatarLight,
        ),
        child: initial == null
            ? null
            : Center(
                child: Text(
                  initial,
                  style: ScreenOnePictureText.initial.copyWith(
                    fontSize:
                        ScreenOnePictureText.initial.fontSize! * diameter / 124,
                    color: color.initial,
                  ),
                ),
              ),
      ),
    );
  }
}
