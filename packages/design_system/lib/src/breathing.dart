import 'package:flutter/widgets.dart';

/// [child], fading in and out, one [breath] after the other: a dot that
/// waits. Not exported: the components that wait use it.
class Breathing extends StatefulWidget {
  /// [child], breathing once every [breath].
  const new({required this.breath, required this.child, super.key});

  /// Out, then in again.
  final Duration breath;

  /// What breathes.
  final Widget child;

  @override
  State<Breathing> createState() => _BreathingState();
}

class _BreathingState extends State<Breathing>
    with SingleTickerProviderStateMixin {
  late final _breath = AnimationController(
    vsync: this,
    duration: widget.breath ~/ 2,
  )..repeat(reverse: true);

  @override
  void dispose() {
    _breath.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: _breath.drive(
      Tween<double>(
        begin: 1,
        end: _faintest,
      ).chain(CurveTween(curve: Curves.easeInOut)),
    ),
    child: RepaintBoundary(child: widget.child),
  );

  static const _faintest = 0.3;
}
