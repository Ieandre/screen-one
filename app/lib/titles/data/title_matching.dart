import 'package:logging/logging.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_sorting/screen_one_sorting.dart';

final _log = Logger('TitleMatching');

/// How a round of matching ended.
enum MatchingEnd {
  /// Every work asked was matched, or found without a match.
  done,

  /// Nothing is left to match.
  nothingLeft,

  /// The metadata source cannot be asked: without its key.
  unavailable,

  /// The metadata source did not answer: to try again later.
  unreachable,
}

/// Matches the works of the catalog with the metadata source, in the
/// background (DECISIONS.md, point 5): the title cleaned and the year are
/// searched, and the closest result kept, if it is close enough.
///
/// Below the threshold of [bestMatch], the work keeps the provider's
/// information: better a sober page than a wrong one. Either way, the work
/// is not searched again. The provider's page, at the opening of a work,
/// gives the exact identifier and takes precedence; a correction made by
/// the user is never replaced.
final class TitleMatcher {
  /// Matches the works of the catalog with the metadata source, keeping
  /// what it finds in the cache; [wait] waits between two requests.
  new({
    required this._works,
    required this._cache,
    required this._metadata,
    required this._clock,
    this._pause = const Duration(milliseconds: 250),
    Future<void> Function(Duration)? wait,
  }) : _wait = wait ?? Future<void>.delayed;

  final WorkRepository _works;
  final MetadataCache _cache;
  final MetadataService _metadata;
  final Clock _clock;

  /// Between two requests: the metadata source is asked gently.
  final Duration _pause;
  final Future<void> Function(Duration) _wait;

  /// Matches up to [count] works of [kind] of [source] not matched yet,
  /// the last added first, among those of [languages]; their summaries are
  /// kept in [language]. Calls [matched] after each work.
  Future<MatchingEnd> matchSome(
    SourceId source,
    CatalogKind kind, {
    required Set<String> languages,
    required MetadataLanguage language,
    int count = 50,
    void Function()? matched,
  }) async {
    if (!_metadata.isAvailable) return MatchingEnd.unavailable;
    final works = await _works.unmatched(
      source,
      kind,
      languages: languages,
      limit: count,
    );
    if (works.isEmpty) return MatchingEnd.nothingLeft;
    for (final work in works) {
      try {
        await _match(source, work, language);
      } on MetadataTooManyRequests catch (failure) {
        // Asked too fast: the next round waits as long as it says.
        _log.info('The metadata source asks to wait: $failure');
        await _wait(failure.retryAfter ?? const Duration(seconds: 10));
        return MatchingEnd.done;
      } on MetadataFailure catch (failure) {
        _log.warning('Matching stopped: $failure');
        return MatchingEnd.unreachable;
      }
      matched?.call();
      await _wait(_pause);
    }
    return MatchingEnd.done;
  }

  Future<void> _match(
    SourceId source,
    Work work,
    MetadataLanguage language,
  ) async {
    var found = await _search(work, language, year: work.year);
    // The provider's year may be off by one: the search then filters out
    // the right title.
    if (found == null && work.year != null) {
      await _wait(_pause);
      found = await _search(work, language);
    }
    final at = _clock.now();
    if (found != null) {
      await _cache.saveSummaries([found.candidate], language, at: at);
    }
    await _cache.saveMatch(
      source,
      work.kind,
      work.key,
      WorkMatch(
        method: MatchMethod.search,
        confidence: found?.confidence ?? 0,
        matchedAt: at,
        metadataId: found?.candidate.id,
      ),
    );
  }

  Future<TitleMatch?> _search(
    Work work,
    MetadataLanguage language, {
    int? year,
  }) async {
    final candidates = await _metadata.search(
      work.kind,
      work.title,
      language: language,
      year: year,
    );
    return bestMatch(work, candidates);
  }

  /// The works of [kind] of [source] among [trends] of the metadata source,
  /// in their order: the same title, or original title, and the same year
  /// within one. Each is kept as matched, unless it was already.
  Future<List<CatalogTitle>> findTrends(
    SourceId source,
    CatalogKind kind,
    List<TitleSummary> trends, {
    required Set<String> languages,
    required MetadataLanguage language,
  }) async {
    final keys = {
      for (final trend in trends)
        for (final title in [trend.title, ?trend.originalTitle])
          titleKeyOf(title),
    }..remove('');
    if (keys.isEmpty) return const [];
    final titles = await _works.titled(
      source,
      kind,
      keys,
      languages: languages,
      metadata: language,
    );
    final found = <CatalogTitle>[];
    final taken = <WorkKey>{};
    for (final trend in trends) {
      for (final title in titles) {
        final work = title.work;
        if (taken.contains(work.key) || !sameWork(work, trend)) continue;
        taken.add(work.key);
        if (title.metadata?.id != trend.id) {
          await _keepTrendMatch(source, work, trend);
        }
        found.add(CatalogTitle(work: work, metadata: trend));
        break;
      }
    }
    return found;
  }

  Future<void> _keepTrendMatch(
    SourceId source,
    Work work,
    TitleSummary trend,
  ) async {
    final kept = await _cache.match(source, work.kind, work.key);
    // A match of the provider, or of the user, is surer.
    if (kept != null && kept.method != MatchMethod.search) return;
    if (kept?.metadataId != null) return;
    await _cache.saveMatch(
      source,
      work.kind,
      work.key,
      WorkMatch(
        method: MatchMethod.search,
        confidence: 1,
        matchedAt: _clock.now(),
        metadataId: trend.id,
      ),
    );
  }
}
