import 'package:flutter/foundation.dart';
import 'package:screen_one_core/screen_one_core.dart';

/// A list of channels to zap through (DECISIONS.md, point 6): « Mes
/// chaînes », « Récentes ».
@immutable
sealed class LiveList {
  const new();

  /// The list an [id] names; « Mes chaînes » for an id it does not know.
  factory parse(String? id) => switch (id) {
    RecentList.key => const RecentList(),
    _ => const MineList(),
  };

  /// What names the list, kept with the recent channels: `mine`.
  String get id;

  @override
  bool operator ==(Object other) => other is LiveList && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

/// « Mes chaînes », by number.
final class MineList extends LiveList {
  /// « Mes chaînes ».
  const new();

  /// Its [id].
  static const key = 'mine';

  @override
  String get id => key;
}

/// « Récentes », the last watched first.
final class RecentList extends LiveList {
  /// « Récentes ».
  const new();

  /// Its [id].
  static const key = 'recent';

  @override
  String get id => key;
}

/// A channel of a list, with its number in « Mes chaînes », if any.
typedef LiveChannel = ({SortedChannel channel, int? number});
