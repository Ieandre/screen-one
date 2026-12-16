import 'dart:async';

import 'package:flutter/widgets.dart';

/// [child], fading in and out, one [breath] after the other: a dot that
/// waits. Not exported: the components that wait use it.
class Breathing extends StatefulWidget {
  /// [child], breathing once every [breath], down to [faintest]; [breaths]
  /// times, then at rest, whole, or for as long as it shows if null.
  const new({
    required this.breath,
    required this.child,
    this.faintest = 0.3,
    this.breaths,
    super.key,
  });

  /// Out, then in again.
  final Duration breath;

  /// How many times it breathes before it rests; null for ever.
  final int? breaths;

  /// How faint it gets, out: from 0 (gone) to 1.
  final double faintest;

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
  );

  @override
  void initState() {
    super.initState();
    final breaths = widget.breaths;
    if (breaths == null) {
      _breath.repeat(reverse: true);
      return;
    }
    // Each breath runs out, then in. The last run may end past its end:
    // at rest, it is whole again.
    unawaited(
      _breath.repeat(reverse: true, count: breaths * 2).then((_) {
        if (mounted) _breath.value = 0;
      }),
    );
  }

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
        end: widget.faintest,
      ).chain(CurveTween(curve: Curves.easeInOut)),
    ),
    child: RepaintBoundary(child: widget.child),
  );
}
