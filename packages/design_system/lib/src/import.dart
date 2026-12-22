import 'package:flutter/widgets.dart';
import 'package:screen_one_design_system/src/colors.dart';
import 'package:screen_one_design_system/src/effects.dart';
import 'package:screen_one_design_system/src/icons/icons.dart';
import 'package:screen_one_design_system/src/pairing.dart';
import 'package:screen_one_design_system/src/shapes.dart';

/// Where a part of the catalog stands, while it is imported.
enum ImportLineState {
  /// Not started yet: « Ensuite », faint.
  next,

  /// Being imported: « En cours », a light sweeps the rule under it.
  running,

  /// Imported: « Prêt », or how many there are, in champagne.
  ready,

  /// Not received this time.
  failed,
}

/// A line of the import (`PremierLancement.dc.html`): a part of the catalog,
/// and on its right where it stands. No counter while it arrives.
class ImportLine extends StatelessWidget {
  /// The line [title], at [state], with its [status] on the right.
  const new(this.title, {required this.state, required this.status, super.key});

  /// The part of the catalog: « Chaînes ».
  final String title;

  /// Where it stands.
  final ImportLineState state;

  /// Where it stands, said: « Ensuite », « En cours », « Prêt », or how
  /// many channels there are.
  final String status;

  static const _height = 76.0;
  static const _gap = 16.0;
  static const _rule = Color(0x1AF5F5F7);
  static const _fadedTitle = Color(0x73F5F5F7);
  static const _fadedStatus = Color(0x66F5F5F7);

  @override
  Widget build(BuildContext context) {
    final next = state == ImportLineState.next;
    return SizedBox(
      height: _height,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: _rule)),
              ),
              child: Row(
                spacing: _gap,
                children: [
                  Expanded(
                    child: AnimatedDefaultTextStyle(
                      style: ScreenOneFirstLaunchText.importLine.copyWith(
                        color: next ? _fadedTitle : ScreenOneColors.text,
                      ),
                      duration: ScreenOneMotion.checkLine,
                      curve: ScreenOneMotion.ease,
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  AnimatedDefaultTextStyle(
                    style: ScreenOneFirstLaunchText.importStatus.copyWith(
                      color: switch (state) {
                        ImportLineState.next => _fadedStatus,
                        ImportLineState.running => ScreenOneColors.text,
                        ImportLineState.ready => ScreenOneColors.champagne,
                        ImportLineState.failed => ScreenOneColors.alert,
                      },
                    ),
                    duration: ScreenOneMotion.checkLine,
                    curve: ScreenOneMotion.ease,
                    child: Text(status, maxLines: 1),
                  ),
                ],
              ),
            ),
          ),
          if (state == ImportLineState.running)
            const Positioned(
              left: 0,
              right: 0,
              bottom: -1,
              height: _Sweep.thickness,
              child: _Sweep(),
            ),
        ],
      ),
    );
  }
}

/// The light that sweeps the rule of the line being imported, from left to
/// right, again and again. Still with light effects.
class _Sweep extends StatefulWidget {
  const new();

  static const thickness = 2.0;

  /// The share of the line the light covers.
  static const _length = 0.4;

  /// Where the light ends, past the right edge, as a share of the line.
  static const _end = 1.04;

  static const _light = DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        colors: [
          Color(0x00E3C07E),
          ScreenOneColors.champagne,
          Color(0x00E3C07E),
        ],
      ),
    ),
  );

  @override
  State<_Sweep> createState() => _SweepState();
}

class _SweepState extends State<_Sweep> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: ScreenOneMotion.importSweep,
  );
  late final _position = CurvedAnimation(
    parent: _controller,
    curve: ScreenOneMotion.easeInOut,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (Effects.of(context) == EffectsLevel.full) {
      if (!_controller.isAnimating) _controller.repeat();
    } else {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _position.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final still = Effects.of(context) != EffectsLevel.full;
    return ClipRect(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final length = width * _Sweep._length;
          final light = SizedBox(width: length, child: _Sweep._light);
          if (still) {
            // In the middle of the line, without moving.
            return Align(child: light);
          }
          return AnimatedBuilder(
            animation: _position,
            builder: (context, child) => Transform.translate(
              offset: Offset(
                -length + (width * _Sweep._end) * _position.value,
                0,
              ),
              child: child,
            ),
            child: Align(alignment: Alignment.centerLeft, child: light),
          );
        },
      ),
    );
  }
}

/// The import that goes on behind the screens of the setup, at their top
/// right (`PremierLancement.dc.html`): what is being imported, over a fine
/// line that fills up.
class ImportFollower extends StatelessWidget {
  /// The import, [progress] from 0 to 1, saying [label].
  const new(this.label, {required this.progress, this.done = false, super.key});

  /// What it says: « Import des films », « Catalogue complet ».
  final String label;

  /// How much is there, from 0 to 1.
  final double progress;

  /// Whether the whole catalog is there: ticked.
  final bool done;

  static const _gap = 10.0;
  static const _icon = 16.0;
  static const _line = Size(220, 2);
  static const _track = Color(0x24F5F5F7);

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.end,
    mainAxisSize: MainAxisSize.min,
    spacing: _gap,
    children: [
      Row(
        mainAxisSize: MainAxisSize.min,
        spacing: _gap,
        children: [
          if (done)
            const ScreenOneIcon(
              ScreenOneIcons.check,
              size: _icon,
              color: ScreenOneColors.champagne,
            ),
          Text(
            label,
            maxLines: 1,
            style: ScreenOneFirstLaunchText.importFollower,
          ),
        ],
      ),
      ClipRRect(
        borderRadius: BorderRadius.circular(_line.height / 2),
        child: SizedBox.fromSize(
          size: _line,
          child: ColoredBox(
            color: _track,
            child: AnimatedFractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: progress.clamp(0, 1),
              duration: ScreenOneMotion.checkLine,
              curve: ScreenOneMotion.ease,
              child: const ColoredBox(
                color: ScreenOneColors.champagne,
                child: SizedBox.expand(),
              ),
            ),
          ),
        ),
      ),
    ],
  );
}

/// The import, laid out on the board: the [title], the [lines] under it,
/// the [actions], and a [notification] at the top.
class ImportLayout extends StatelessWidget {
  /// The screen of the import.
  const new({
    required this.title,
    required this.lines,
    this.actions,
    this.notification,
    super.key,
  });

  /// « Votre catalogue arrive », then « Votre catalogue est là ».
  final String title;

  /// An [ImportLine] for each part of the catalog.
  final List<Widget> lines;

  /// The buttons: a `ButtonRow`.
  final Widget? actions;

  /// A `NotificationToast`, centered at the top.
  final Widget? notification;

  static const _titleTop = 176.0;
  static const _titleWidth = 640.0;
  static const _linesTop = 400.0;
  static const _linesWidth = 600.0;
  static const _actionsTop = 920.0;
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
          width: _titleWidth,
          child: Semantics(
            container: true,
            header: true,
            liveRegion: true,
            child: Text(title, style: ScreenOneFirstLaunchText.title),
          ),
        ),
        Positioned(
          left: left,
          top: _linesTop,
          width: _linesWidth,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: lines,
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
