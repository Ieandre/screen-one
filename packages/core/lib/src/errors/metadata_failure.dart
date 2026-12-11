import 'package:freezed_annotation/freezed_annotation.dart';

part 'metadata_failure.freezed.dart';

/// An expected failure while asking the metadata source (TMDB).
///
/// The metadata only enrich the catalog: none of these failures leads to an
/// error screen. The pages then show what the provider gives (DECISIONS.md,
/// point 5: « mieux vaut une fiche sobre qu'une fiche fausse »). None of
/// them carries the key of the source.
@freezed
sealed class MetadataFailure with _$MetadataFailure implements Exception {
  /// The source cannot be used: no key was given with the app, or the
  /// source refused it.
  const factory unavailable() = MetadataUnavailable;

  /// The source did not answer.
  const factory unreachable() = MetadataUnreachable;

  /// The source asks to slow down, and to wait [retryAfter] when it says.
  const factory tooManyRequests({Duration? retryAfter}) =
      MetadataTooManyRequests;

  /// The source does not know the title asked.
  const factory notFound() = MetadataNotFound;

  /// The source answered something that could not be read. [detail] tells
  /// what, for the logs.
  const factory unreadable(String detail) = MetadataUnreadable;
}
