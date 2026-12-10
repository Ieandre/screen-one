import 'package:flutter/widgets.dart';
import 'package:screen_one_design_system/src/breathing.dart';
import 'package:screen_one_design_system/src/colors.dart';
import 'package:screen_one_design_system/src/effects.dart';
import 'package:screen_one_design_system/src/icons/icons.dart';
import 'package:screen_one_design_system/src/pairing.dart';
import 'package:screen_one_design_system/src/shapes.dart';

/// Where a line of « Vérification » stands.
enum CheckLineState {
  /// Not reached yet: faint.
  waiting,

  /// Being checked: a dot breathes.
  running,

  /// Checked: a tick.
  done,

  /// Failed: a cross.
  failed,
}

/// A line of « Vérification » (`PremierLancement.dc.html`): what is
/// checked, and on the right what was found.
class CheckLine extends StatelessWidget {
  /// The line [title], at [state], and its [detail] once found.
  const new(this.title, {required this.state, this.detail, super.key});

  /// What is checked: « Le serveur répond ».
  final String title;

  /// Where it stands.
  final CheckLineState state;

  /// What was found: « encore 97 jours ».
  final String? detail;

  static const _height = 88.0;
  static const _gap = 24.0;
  static const _mark = 26.0;
  static const _icon = 24.0;
  static const _dot = 9.0;

  @override
  Widget build(BuildContext context) {
    final detail = this.detail;
    final mark = switch (state) {
      CheckLineState.waiting => null,
      CheckLineState.running => _running(context),
      CheckLineState.done => const ScreenOneIcon(
        ScreenOneIcons.check,
        size: _icon,
        color: ScreenOneColors.champagne,
      ),
      CheckLineState.failed => const ScreenOneIcon(
        ScreenOneIcons.cross,
        size: _icon,
        color: ScreenOneColors.alert,
      ),
    };
    return AnimatedOpacity(
      opacity: switch (state) {
        CheckLineState.waiting => _waiting,
        CheckLineState.running => _halfway,
        CheckLineState.done || CheckLineState.failed => 1,
      },
      duration: ScreenOneMotion.checkLine,
      curve: ScreenOneMotion.ease,
      child: Container(
        height: _height,
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: _rule)),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) => Row(
            spacing: _gap,
            children: [
              SizedBox(
                width: _mark,
                child: Center(child: mark),
              ),
              // The title as long as it is, up to most of the line; what was
              // found takes the rest, against the right edge.
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: (constraints.maxWidth - _mark - 2 * _gap) * _title,
                ),
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: ScreenOneFirstLaunchText.checkTitle,
                ),
              ),
              Expanded(
                child: detail == null
                    ? const SizedBox.shrink()
                    : Text(
                        detail,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.right,
                        style: ScreenOneFirstLaunchText.checkDetail,
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _running(BuildContext context) {
    const dot = SizedBox.square(
      dimension: _dot,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: ScreenOneColors.text,
        ),
      ),
    );
    return Effects.of(context) == EffectsLevel.full
        ? const Breathing(breath: ScreenOneMotion.checkBreathe, child: dot)
        : dot;
  }

  /// The share of the line the title may take at most.
  static const _title = 0.6;
  static const _waiting = 0.2;
  static const _halfway = 0.6;
  static const _rule = Color(0x1AF5F5F7);
}

/// « Vérification », laid out on the board: the [title], the [lines] under
/// it between rules, the [actions], and a [notification] at the top.
class CheckLayout extends StatelessWidget {
  /// The screen of the check.
  const new({
    required this.title,
    required this.lines,
    this.actions,
    this.notification,
    super.key,
  });

  /// « Vérification », then « Abonnement reconnu ».
  final String title;

  /// A [CheckLine] for each thing checked.
  final List<Widget> lines;

  /// The buttons: a `ButtonRow`.
  final Widget? actions;

  /// A `NotificationToast`, centered at the top.
  final Widget? notification;

  static const _titleTop = 196.0;
  static const _linesTop = 330.0;
  static const _linesWidth = 1100.0;
  static const _actionsTop = 930.0;
  static const _notificationTop = 56.0;

  @override
  Widget build(BuildContext context) {
    const left = ScreenOneSpace.screenMargin;
    final actions = this.actions;
    final notification = this.notification;
    return Stack(
      children: [
        Positioned(
          left: left,
          top: _titleTop,
          right: left,
          child: Semantics(
            container: true,
            header: true,
            liveRegion: true,
            child: Text(title, style: ScreenOneFirstLaunchText.title),
          ),
        ),
        if (lines.isNotEmpty)
          Positioned(
            left: left,
            top: _linesTop,
            width: _linesWidth,
            // A Container: the lines start under the rule.
            child: Container(
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: CheckLine._rule)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: lines,
              ),
            ),
          ),
        if (actions != null)
          Positioned(left: left, top: _actionsTop, child: actions),
        if (notification != null)
          Positioned(
            left: 0,
            top: _notificationTop,
            right: 0,
            child: Center(child: notification),
          ),
      ],
    );
  }
}

/// [child], a button that cannot be used yet: faded, until [ready].
///
/// It can still be selected, to say why it waits.
class NotReady extends StatelessWidget {
  /// [child], faded until [ready].
  const new({required this.ready, required this.child, super.key});

  /// Whether it can be used.
  final bool ready;

  /// The button.
  final Widget child;

  static const _faded = 0.45;

  @override
  Widget build(BuildContext context) => AnimatedOpacity(
    opacity: ready ? 1 : _faded,
    duration: ScreenOneMotion.fade,
    curve: ScreenOneMotion.ease,
    child: child,
  );
}
