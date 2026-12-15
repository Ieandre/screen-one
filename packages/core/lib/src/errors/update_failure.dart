import 'package:freezed_annotation/freezed_annotation.dart';

part 'update_failure.freezed.dart';

/// An expected failure of the update of the app (DECISIONS.md, point 2):
/// the settings say it in plain words, never as a code.
@freezed
sealed class UpdateFailure with _$UpdateFailure implements Exception {
  /// Where the versions are published could not be reached: no internet,
  /// or it does not answer.
  const factory unreachable() = UpdateUnreachable;

  /// What was downloaded is not the version published: damaged on the way.
  const factory damaged() = UpdateDamaged;

  /// The device lacks room for the new version.
  const factory noRoom() = UpdateNoRoom;

  /// The system did not install the new version.
  const factory refused() = UpdateRefused;

  /// This copy of the app is not signed as the versions published (a
  /// version built by hand, or from a store): the system would refuse to
  /// replace it with one of them.
  const factory unofficial() = UpdateUnofficial;
}
