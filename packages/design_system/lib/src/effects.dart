import 'package:flutter/widgets.dart';

/// How rich the effects are: the app picks the level for the device, and
/// falls to the light one by itself if it sees too many late frames
/// (DECISIONS.md, point 9, « Performance »).
///
/// Moving around stays as smooth at both levels: only the decorative effects
/// change (blur, shadows, layers of transparency).
enum EffectsLevel {
  /// Glass is blurred, what is selected casts a shadow.
  full,

  /// Glass is a tint without blur, nothing casts a shadow.
  light,
}

/// Gives the effects level to everything under it.
class Effects extends InheritedWidget {
  /// Gives [level] to [child] and everything under it.
  const new({required this.level, required super.child, super.key});

  /// The level in use.
  final EffectsLevel level;

  /// The level in use where [context] is: full, if no [Effects] says.
  static EffectsLevel of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<Effects>()?.level ??
      EffectsLevel.full;

  @override
  bool updateShouldNotify(Effects oldWidget) => level != oldWidget.level;
}
