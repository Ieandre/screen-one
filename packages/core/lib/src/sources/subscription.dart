import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:screen_one_core/src/sources/playlist_source.dart';
import 'package:screen_one_core/src/sources/xtream_source.dart';

part 'subscription.freezed.dart';

/// A subscription the user added, as the device keeps it: its source, and
/// when it was last changed (DECISIONS.md, point 7).
///
/// `toString` never shows the credentials: its source hides them.
@freezed
sealed class Subscription with _$Subscription {
  /// A subscription reached through the Xtream Codes API.
  const factory xtream(XtreamSource source, {required DateTime modifiedAt}) =
      XtreamSubscription;

  /// A subscription given as a playlist link.
  const factory playlist(
    PlaylistSource source, {
    required DateTime modifiedAt,
  }) = PlaylistSubscription;
}

/// What every subscription has, whatever its kind.
extension SubscriptionId on Subscription {
  /// The identifier of its source, stable for its whole life.
  SourceId get id => switch (this) {
    XtreamSubscription(:final source) => source.id,
    PlaylistSubscription(:final source) => source.id,
  };

  /// Whether [other] has the same source, whenever each was changed.
  bool hasSourceOf(Subscription other) => switch ((this, other)) {
    (XtreamSubscription(:final source), XtreamSubscription(source: final it)) =>
      source == it,
    (
      PlaylistSubscription(:final source),
      PlaylistSubscription(source: final it),
    ) =>
      source == it,
    _ => false,
  };
}
