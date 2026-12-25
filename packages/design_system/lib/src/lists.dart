import 'package:flutter/widgets.dart';
import 'package:screen_one_design_system/src/colors.dart';
import 'package:screen_one_design_system/src/controls.dart';
import 'package:screen_one_design_system/src/effects.dart';
import 'package:screen_one_design_system/src/glass.dart';
import 'package:screen_one_design_system/src/icons/icons.dart';
import 'package:screen_one_design_system/src/pointer.dart';
import 'package:screen_one_design_system/src/selectable.dart';
import 'package:screen_one_design_system/src/shapes.dart';
import 'package:screen_one_design_system/src/text.dart';

/// What ends a setting's row.
enum SettingEnd {
  /// Nothing: an action, such as « Supprimer l'abonnement ».
  none,

  /// A chevron: the row opens a panel.
  chevron,

  /// A padlock: the row is behind the parental code.
  lock,

  /// A switch, off.
  switchOff,

  /// A switch, on.
  switchOn,
}

/// A row of the settings: its [label], its [value], and what ends it.
/// Selected, it turns white.
///
/// A [danger] row, which deletes something, says so in red.
class SettingRow extends StatelessWidget {
  /// The row of the setting [label].
  const new({
    required this.label,
    required this.onPressed,
    this.value,
    this.end = SettingEnd.chevron,
    this.danger = false,
    this.focusNode,
    this.autofocus = false,
    this.selected,
    super.key,
  });

  /// What is set: « Qualité ».
  final String label;

  /// How it is set: « La meilleure possible ».
  final String? value;

  /// What ends the row.
  final SettingEnd end;

  /// It deletes something.
  final bool danger;

  /// What pressing does.
  final VoidCallback? onPressed;

  /// Its focus.
  final FocusNode? focusNode;

  /// Selected as soon as it is shown.
  final bool autofocus;

  /// Selected or not whatever the focus, on a screen that moves the
  /// selection itself (see [Selectable.selected]).
  final bool? selected;

  static const _height = 80.0;
  static const _padding = 28.0;
  static const _gap = 24.0;
  static const _valueWidth = 420.0;
  static const _iconSize = 22.0;

  /// The chevron and the padlock are drawn at 55 %.
  static const _iconOpacity = 0.55;

  @override
  Widget build(BuildContext context) => Selectable(
    onPressed: onPressed,
    focusNode: focusNode,
    autofocus: autofocus,
    selected: selected,
    builder: (context, selected) => SelectionColors(
      selected: selected,
      builder: (context, t) {
        final ink = Color.lerp(
          ScreenOneColors.text,
          ScreenOneColors.onSelection,
          t,
        )!;
        final labelColor = danger
            ? Color.lerp(
                ScreenOneColors.alert,
                ScreenOneColors.alertOnSelection,
                t,
              )!
            : ink;
        final value = this.value;
        return Container(
          height: _height,
          padding: const EdgeInsets.symmetric(horizontal: _padding),
          decoration: BoxDecoration(
            color: ScreenOneColors.selection.withValues(alpha: t),
            borderRadius: BorderRadius.circular(ScreenOneRadius.button),
          ),
          child: Row(
            spacing: _gap,
            children: [
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: ScreenOneListText.settingLabel.copyWith(
                    color: labelColor,
                  ),
                ),
              ),
              if (value != null)
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: _valueWidth),
                  child: Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: ScreenOneListText.settingValue.copyWith(
                      color: Color.lerp(
                        ScreenOneColors.settingValue,
                        ScreenOneColors.settingValueOnSelection,
                        t,
                      ),
                    ),
                  ),
                ),
              ...switch (end) {
                SettingEnd.none => const <Widget>[],
                SettingEnd.chevron => [_end(ScreenOneIcons.chevron, ink)],
                SettingEnd.lock => [_end(ScreenOneIcons.lock, ink)],
                SettingEnd.switchOff || SettingEnd.switchOn => [
                  ToggleSwitch(
                    on: end == SettingEnd.switchOn,
                    onSelection: selected,
                  ),
                ],
              },
            ],
          ),
        );
      },
    ),
  );

  Widget _end(IconShape shape, Color ink) => ScreenOneIcon(
    shape,
    size: _iconSize,
    color: ink.withValues(alpha: ink.a * _iconOpacity),
  );
}

/// A choice in a side panel: « Chaque nuit ». The [current] choice has a
/// champagne check; selected, the row turns white, and the panel scrolls
/// to keep it in sight.
///
/// A [danger] choice, which deletes something, says so in red.
class PanelChoice extends StatefulWidget {
  /// The choice [label].
  const new({
    required this.label,
    required this.onPressed,
    this.current = false,
    this.danger = false,
    this.focusNode,
    this.autofocus = false,
    this.selected,
    super.key,
  });

  /// What it says.
  final String label;

  /// The choice in use.
  final bool current;

  /// It deletes something.
  final bool danger;

  /// What pressing does.
  final VoidCallback? onPressed;

  /// Its focus.
  final FocusNode? focusNode;

  /// Selected as soon as it is shown.
  final bool autofocus;

  /// Selected or not whatever the focus, on a screen that moves the
  /// selection itself (see [Selectable.selected]).
  final bool? selected;

  static const _height = 76.0;
  static const _padding = 24.0;
  static const _gap = 18.0;
  static const _checkRoom = 28.0;
  static const _check = 26.0;

  @override
  State<PanelChoice> createState() => _PanelChoiceState();
}

class _PanelChoiceState extends State<PanelChoice> {
  /// Selected the last time it was built.
  var _selected = false;

  /// Built once already: a choice selected as the panel opens is put in
  /// sight at once, the next ones smoothly.
  var _built = false;

  /// Scrolls the panel to keep the choice in sight, once [selected].
  void _keepInSight({required bool selected}) {
    final now = selected && !_selected;
    final smooth = _built;
    _selected = selected;
    _built = true;
    if (!now) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // A mouse scrolls the panel itself.
      if (!mounted || PointerWatch.inUse(context)) return;
      Scrollable.ensureVisible(
        context,
        alignment: 0.5,
        duration: smooth ? ScreenOneMotion.pickScroll : Duration.zero,
        curve: ScreenOneMotion.curve,
      );
    });
  }

  @override
  Widget build(BuildContext context) => Selectable(
    onPressed: widget.onPressed,
    focusNode: widget.focusNode,
    autofocus: widget.autofocus,
    selected: widget.selected,
    builder: (context, selected) {
      _keepInSight(selected: selected);
      return _row(selected: selected);
    },
  );

  Widget _row({required bool selected}) {
    final PanelChoice(:current, :danger, :label) = widget;
    return Semantics(
      checked: current,
      child: SelectionColors(
        selected: selected,
        builder: (context, t) {
          final ink = Color.lerp(
            ScreenOneColors.text,
            ScreenOneColors.onSelection,
            t,
          )!;
          return Container(
            height: PanelChoice._height,
            padding: const EdgeInsets.symmetric(
              horizontal: PanelChoice._padding,
            ),
            decoration: BoxDecoration(
              color: ScreenOneColors.selection.withValues(alpha: t),
              borderRadius: BorderRadius.circular(ScreenOneRadius.choice),
            ),
            child: Row(
              spacing: PanelChoice._gap,
              children: [
                SizedBox(
                  width: PanelChoice._checkRoom,
                  child: current
                      ? ScreenOneIcon(
                          ScreenOneIcons.check,
                          size: PanelChoice._check,
                          color: Color.lerp(
                            ScreenOneColors.champagne,
                            ScreenOneColors.onSelection,
                            t,
                          ),
                        )
                      : null,
                ),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style:
                        (current || selected
                                ? ScreenOneListText.choiceMade
                                : ScreenOneListText.choice)
                            .copyWith(
                              color: danger
                                  ? Color.lerp(
                                      ScreenOneColors.alert,
                                      ScreenOneColors.alertOnSelection,
                                      t,
                                    )
                                  : ink,
                            ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// A panel that slides in from the right, over a darker screen, with a
/// [title], what it explains ([text]), and its [choices]: « Mise à jour de
/// la liste ».
///
/// Lay it over the whole screen. Closed, it is out of sight, out of reach of
/// the remote and of screen readers.
class SidePanel extends StatelessWidget {
  /// A panel, [open] or not.
  const new({
    required this.open,
    required this.title,
    required this.choices,
    this.text,
    super.key,
  });

  /// In sight.
  final bool open;

  /// Its title: « Mise à jour de la liste ».
  final String title;

  /// What it explains, under the title.
  final String? text;

  /// What can be chosen, one under the other: [PanelChoice]s.
  final List<Widget> choices;

  /// Its width.
  static const width = 680.0;

  /// It slides from a little further than its width, to hide its shadow.
  static const _hidden = 720.0;

  static const _top = 128.0;
  static const _side = 64.0;
  static const _listSide = 40.0;
  static const _titleGap = 16.0;
  static const _listGap = 24.0;
  static const _textListGap = 46.0;
  static const _choiceGap = 6.0;
  static const _listBottom = 64.0;

  @override
  Widget build(BuildContext context) {
    final full = Effects.of(context) == EffectsLevel.full;
    final text = this.text;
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
          width: width,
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
                      child: Padding(
                        padding: const EdgeInsets.only(top: _top),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: _side,
                              ),
                              child: Text(
                                title,
                                style: ScreenOneText.panelTitle,
                              ),
                            ),
                            if (text != null) ...[
                              const SizedBox(height: _titleGap),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: _side,
                                ),
                                child: Text(
                                  text,
                                  style: ScreenOneListText.panelText,
                                ),
                              ),
                            ],
                            SizedBox(
                              height: text == null ? _listGap : _textListGap,
                            ),
                            // The choices scroll when they do not fit.
                            Expanded(
                              child: SingleChildScrollView(
                                padding: const EdgeInsets.fromLTRB(
                                  _listSide,
                                  0,
                                  _listSide,
                                  _listBottom,
                                ),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  spacing: _choiceGap,
                                  children: choices,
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
          ),
        ),
      ],
    );
  }
}
