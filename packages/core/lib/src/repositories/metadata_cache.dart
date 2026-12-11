import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:screen_one_core/src/catalog/catalog_entries.dart';
import 'package:screen_one_core/src/metadata/title_metadata.dart';
import 'package:screen_one_core/src/sources/xtream_source.dart';
import 'package:screen_one_core/src/titles/watching.dart';
import 'package:screen_one_core/src/titles/work.dart';

part 'metadata_cache.freezed.dart';

/// A text kept in the cache, with when it was saved.
@freezed
abstract class CachedText with _$CachedText {
  /// Creates a cached text.
  const factory({required String text, required DateTime savedAt}) =
      _CachedText;
}

/// What the device keeps of the metadata source and of the provider's
/// detailed pages: the results are kept for good (DECISIONS.md, point 5),
/// and the pages open at once the next time.
abstract interface class MetadataCache {
  /// The match of the work [work] of [kind] of [source], if it was matched
  /// or searched.
  Future<WorkMatch?> match(SourceId source, CatalogKind kind, WorkKey work);

  /// Keeps [match] for the work [work]. A match made by the user is never
  /// replaced by another kind of match.
  Future<void> saveMatch(
    SourceId source,
    CatalogKind kind,
    WorkKey work,
    WorkMatch match,
  );

  /// Keeps [titles], as given in [language]: they replace what was kept of
  /// the same titles in the same language.
  Future<void> saveSummaries(
    List<TitleSummary> titles,
    MetadataLanguage language, {
    required DateTime at,
  });

  /// What was kept of the title [id] of [kind] in [language].
  Future<TitleSummary?> summary(
    CatalogKind kind,
    int id,
    MetadataLanguage language,
  );

  /// The text kept under [key], if any.
  Future<CachedText?> read(String key);

  /// Keeps [text] under [key], in place of what was kept there.
  Future<void> write(String key, String text, {required DateTime at});
}
