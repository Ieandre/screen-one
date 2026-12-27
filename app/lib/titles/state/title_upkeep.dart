import 'dart:async';
import 'dart:isolate';

import 'package:logging/logging.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/profiles/state/profile_list.dart';
import 'package:screen_one/subscriptions/state/catalog_import.dart';
import 'package:screen_one/titles/data/stored_works.dart';
import 'package:screen_one/titles/data/title_matching.dart';
import 'package:screen_one/titles/state/title_source.dart';
import 'package:screen_one_core/screen_one_core.dart';

part 'title_upkeep.g.dart';

final _log = Logger('TitleUpkeep');

/// How many times the movies and series were matched again while the app
/// runs: the rows read them again.
@Riverpod(keepAlive: true)
class TitleRevision extends _$TitleRevision {
  @override
  int build() => 0;

  /// The works changed.
  void changed() => state++;
}

/// How far the versions kept are grouped into works, from 0 to 1, as the
/// app opens (`TitleUpkeep`): null until the app knows whether they need
/// to be, 1 once they are, or need not be. Grouping them takes a while,
/// once, after an update of the app: the opening waits for it, and says so.
@Riverpod(keepAlive: true)
class WorksGrouping extends _$WorksGrouping {
  @override
  double? build() => null;

  /// The grouping is [done] so far, from 0 to 1.
  void progress(double done) => state = done.clamp(0, 1);

  /// The works are ready: grouped, or needing it not.
  void over() => state = 1;
}

/// The languages whose movies and series are shown: the viewer's
/// (`viewerLanguage`), else the language of the interface, if a list of
/// the catalog is in it (DECISIONS.md, findings « Films et séries », and
/// point 8, « Paramètres »). All of them when no list is: a provider may
/// not say the language of its lists.
///
/// The sound chosen in the settings hides nothing: a title of a French
/// list often holds the original sound too, which its name does not tell.
@Riverpod(keepAlive: true)
Future<Set<String>> shownLanguages(Ref ref, CatalogKind kind) async {
  ref.watch(catalogRevisionProvider);
  final source = await ref.watch(titleSourceProvider.future);
  final viewer = ref.watch(viewerLanguageProvider);
  final interface = ref.watch(titleLanguageProvider);
  final metadata = ref.watch(metadataLanguageProvider);
  if (source == null) return {viewer};
  final works = await ref.watch(workRepositoryProvider.future);
  for (final language in {viewer, interface}) {
    final some = await works.titles(
      source.id,
      kind,
      languages: {language},
      metadata: metadata,
      limit: 1,
    );
    if (some.isNotEmpty) return {language};
  }
  return const {};
}

/// The matcher of the works with the metadata source.
@Riverpod(keepAlive: true)
Future<TitleMatcher> titleMatcher(Ref ref) async => TitleMatcher(
  works: await ref.watch(workRepositoryProvider.future),
  cache: await ref.watch(metadataCacheProvider.future),
  metadata: ref.watch(metadataServiceProvider),
  clock: ref.watch(clockProvider),
);

/// Keeps the movies and series ready while the app runs: their versions
/// grouped, if the catalog was imported before the works existed, then
/// matched with the metadata source, the last added first, a few each
/// second, until every one has been searched.
@Riverpod(keepAlive: true)
class TitleUpkeep extends _$TitleUpkeep {
  var _running = false;
  Timer? _next;

  /// The catalog changed since the round began: both kinds may have works
  /// to match again.
  var _revised = false;

  /// After how many works the rows are first read again: the newest of
  /// both kinds are matched within seconds, and show at once.
  static const shownFirst = [20, 50, 100];

  /// Then after how many works the rows are read again: reading them costs
  /// the database, and moves what they show under the remote.
  static const shownEvery = 500;

  /// How many of the works watched last are matched before the others.
  static const keptFirst = 200;

  /// How long to wait after the metadata source did not answer.
  static const retryAfter = Duration(minutes: 10);

  /// How long to wait, once everything was matched, before looking for
  /// works imported since.
  static const checkEvery = Duration(hours: 1);

  @override
  bool build() {
    ref
      ..onDispose(() => _next?.cancel())
      // A new import brings works to match.
      ..listen(catalogRevisionProvider, (_, _) => _catalogChanged());
    return false;
  }

  /// Starts keeping the movies and series ready; does nothing if it runs
  /// already.
  Future<void> start() => _run();

  /// Matching waits for the movies and series on their way: the import says
  /// once more that the catalog changed when it has them.
  void _catalogChanged() {
    final import = ref.read(catalogImportProvider);
    if (import != null &&
        (import.awaits(ImportPart.movies) ||
            import.awaits(ImportPart.series))) {
      return;
    }
    _revised = true;
    _soon();
  }

  void _soon([Duration after = Duration.zero]) {
    _next?.cancel();
    _next = Timer(after, () => unawaited(_run()));
  }

  Future<void> _run() async {
    if (_running) return;
    _running = true;
    _revised = false;
    state = true;
    try {
      final wait = await _round();
      if (ref.mounted && (wait != null || _revised)) {
        _soon(_revised ? Duration.zero : wait!);
      }
    } on Object catch (error, stack) {
      // The database, or the device: tried again later.
      _log.severe('Keeping the titles ready failed: $error', null, stack);
      if (ref.mounted) _soon(retryAfter);
    } finally {
      _running = false;
      if (ref.mounted) state = false;
      _groupingOver();
    }
  }

  /// One round: how long to wait before the next one, or null for none.
  Future<Duration?> _round() async {
    final source = await ref.read(titleSourceProvider.future);
    if (source == null || !ref.mounted) return null;
    try {
      await _groupIfMissing(source.id);
    } finally {
      _groupingOver();
    }
    final matcher = await ref.read(titleMatcherProvider.future);
    var done = 0;
    var shown = 0;
    void matched() {
      done++;
      if (done == _shownNext(shown) && ref.mounted) {
        shown = done;
        ref.read(titleRevisionProvider.notifier).changed();
      }
    }

    void showLeft() {
      if (done > shown && ref.mounted) {
        ref.read(titleRevisionProvider.notifier).changed();
      }
    }

    final reached = await _matchKept(source.id, matcher, matched);
    if (!ref.mounted) return null;
    showLeft();
    if (!reached) return retryAfter;

    // Movies and series in turn, a round of each (50 works): the rows of
    // both fill from the start, the last added first.
    final left = [CatalogKind.movie, CatalogKind.series];
    while (left.isNotEmpty) {
      if (_revised) {
        _revised = false;
        left
          ..clear()
          ..addAll([CatalogKind.movie, CatalogKind.series]);
      }
      for (final kind in [...left]) {
        if (!ref.mounted) return null;
        final end = await matcher.matchSome(
          source.id,
          kind,
          languages: await ref.read(shownLanguagesProvider(kind).future),
          language: ref.read(metadataLanguageProvider),
          matched: matched,
        );
        if (end == MatchingEnd.unavailable) return null;
        if (end == MatchingEnd.unreachable) {
          showLeft();
          return retryAfter;
        }
        if (end == MatchingEnd.nothingLeft) left.remove(kind);
      }
    }
    showLeft();
    return checkEvery;
  }

  /// Matches first what the profile watched or keeps in « Ma liste »: it is
  /// on the home, and a title started under two names has one page once both
  /// are matched. Whether the metadata source answered.
  Future<bool> _matchKept(
    SourceId source,
    TitleMatcher matcher,
    void Function() matched,
  ) async {
    // Before the first profile, nothing is kept.
    if (watchingOf(await ref.read(profileListProvider.future)) == null) {
      return true;
    }
    final watched = await ref.read(watchRepositoryProvider.future);
    final list = await ref.read(myListRepositoryProvider.future);
    final keys = {
      for (final progress in await watched.latest(source, limit: keptFirst))
        (progress.key.kind, progress.key.work),
      for (final entry in await list.entries(source)) (entry.kind, entry.work),
    };
    for (final kind in [CatalogKind.movie, CatalogKind.series]) {
      if (!ref.mounted) return true;
      final end = await matcher.matchFirst(
        source,
        kind,
        [
          for (final (keyKind, key) in keys)
            if (keyKind == kind) key,
        ],
        language: ref.read(metadataLanguageProvider),
        matched: matched,
      );
      if (end == MatchingEnd.unreachable) return false;
    }
    return true;
  }

  /// After how many works, the last time after [shown], the rows are read
  /// again.
  static int _shownNext(int shown) {
    for (final first in shownFirst) {
      if (first > shown) return first;
    }
    return shown + shownEvery;
  }

  /// Groups the versions of a catalog imported before the works existed.
  Future<void> _groupIfMissing(SourceId source) async {
    final imported = await (await ref.read(catalogRepositoryProvider.future))
        .importedAt(source);
    if (!imported.containsKey(CatalogKind.movie) &&
        !imported.containsKey(CatalogKind.series)) {
      return;
    }
    final works = await ref.read(workRepositoryProvider.future);
    for (final kind in [CatalogKind.movie, CatalogKind.series]) {
      final some = await works.titles(
        source,
        kind,
        languages: const {},
        metadata: ref.read(metadataLanguageProvider),
        limit: 1,
      );
      if (some.isNotEmpty) return;
    }
    final file = await ref.read(databaseFileProvider.future);
    _log.info('Grouping the versions of the catalog kept.');
    final grouping = ref.read(worksGroupingProvider.notifier)..progress(0);
    final progress = ReceivePort();
    final told = progress.listen((done) {
      if (ref.mounted && done is double) grouping.progress(done);
    });
    try {
      await Isolate.run(groupStoredWorksJob(file, source, progress.sendPort));
    } finally {
      await told.cancel();
      progress.close();
    }
    if (ref.mounted) ref.read(catalogRevisionProvider.notifier).changed();
  }

  /// The works are ready, or will not be for now: the opening no longer
  /// waits for them.
  void _groupingOver() {
    if (ref.mounted) ref.read(worksGroupingProvider.notifier).over();
  }
}
