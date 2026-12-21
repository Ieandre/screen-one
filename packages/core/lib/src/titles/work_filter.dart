import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:screen_one_core/src/titles/genre.dart';

part 'work_filter.freezed.dart';

/// What the works of a page must be, beyond their kind, their languages and
/// their genre: for the rows of the pages Films and Séries chosen among what
/// the device keeps (« Les incontournables », « Cinéma français »…).
///
/// Its conditions on the metadata (original language, votes, rating) leave
/// out the works not matched with the metadata source. The default keeps
/// every work.
@freezed
abstract class WorkFilter with _$WorkFilter {
  /// Creates a filter of the works.
  const factory({
    /// ISO 639-1 codes of the original languages kept; all when empty.
    @Default(<String>{}) Set<String> originalLanguages,

    /// The fewest votes its rating may have.
    int? minVotes,

    /// The most votes its rating may have.
    int? maxVotes,

    /// The lowest rating it may have, out of 10.
    double? minRating,

    /// Released on that day or after.
    DateTime? releasedFrom,

    /// Released before that day.
    DateTime? releasedBefore,

    /// Only the works with a version in 4K.
    @Default(false) bool uhd,

    /// The genres left out.
    @Default(<Genre>{}) Set<Genre> withoutGenres,

    /// Only among the first [among] works of the order, in the languages
    /// asked: a filter few works pass would otherwise go through the whole
    /// catalog, which takes seconds on a weak device.
    int? among,
  }) = _WorkFilter;
}
