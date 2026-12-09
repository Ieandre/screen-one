import 'package:freezed_annotation/freezed_annotation.dart';

part 'guide_items.freezed.dart';

/// An item of a TV guide, in the order the guide gives them: usually every
/// channel, then every program.
sealed class GuideItem;

/// A channel described by a TV guide.
@freezed
abstract class GuideChannel with _$GuideChannel implements GuideItem {
  /// Creates a guide channel.
  const factory({
    /// Identifier of the channel in the guide, matched against the `guideId`
    /// of the catalog entries.
    required String id,

    /// Names of the channel, the first being the main one.
    @Default(<String>[]) List<String> names,
    Uri? logo,
  }) = _GuideChannel;
}

/// A program of a TV guide.
@freezed
abstract class GuideProgram with _$GuideProgram implements GuideItem {
  /// Creates a guide program.
  const factory({
    /// Identifier of the channel in the guide.
    required String channelId,
    required DateTime start,
    required String title,

    /// Null when the guide does not give it: the program then ends when the
    /// next one of the channel starts.
    DateTime? end,

    /// The episode title, or a short line about the program.
    String? subtitle,
    String? description,

    /// Genres, as the guide writes them.
    @Default(<String>[]) List<String> categories,
    int? season,
    int? episode,

    /// Year the program was made.
    int? year,

    /// Age rating, as the guide writes it (`-12`, `16+`…).
    String? rating,

    /// A first broadcast.
    @Default(false) bool isNew,
    Uri? image,
  }) = _GuideProgram;
}
