import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/home/state/home_rows.dart';
import 'package:screen_one/profiles/state/profile_list.dart';
import 'package:screen_one/titles/data/title_matching.dart';
import 'package:screen_one/titles/state/title_page_state.dart';
import 'package:screen_one/titles/state/title_services.dart';
import 'package:screen_one/titles/state/title_source.dart' hide titleSource;
import 'package:screen_one/titles/state/title_upkeep.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_database/screen_one_database.dart';

import '../support/profiles.dart';
import '../support/titles.dart';

/// One page for a title the provider names in two ways, from the matching to
/// the screens, on the real database.
void main() {
  final source = titleSource.id;
  const kind = CatalogKind.series;
  final english = movieWork(
    'The Lighthouse Keepers',
    id: 11,
    added: 9,
    kind: kind,
  ).copyWith(languages: {'en'});
  final frenchOne = movieWork('Les Gardiens du phare', id: 12, kind: kind);
  final other = movieWork('Une autre', id: 13, added: 20, kind: kind);
  final summary = titleSummary(
    7,
    'Les Gardiens du phare',
    originalTitle: 'The Lighthouse Keepers',
    kind: kind,
    year: 1999,
  );

  late ScreenOneDatabase database;
  late ScriptedMetadata metadata;
  late ProviderContainer container;

  setUp(() async {
    database = ScreenOneDatabase.inMemory();
    metadata = ScriptedMetadata(
      withoutYear: {
        for (final work in [english, frenchOne]) work.title: [summary],
      },
    );
    await WorkStore(database)
        .replace(source, kind, [english, frenchOne, other]);
    container = ProviderContainer.test(
      overrides: [
        clockProvider.overrideWithValue(ManualClock(titleNow)),
        localDatabaseProvider.overrideWith((ref) async => database),
        profileListProvider.overrideWithBuild((ref, notifier) => [camille]),
        titleSourceProvider.overrideWith((ref) async => titleSubscription),
        titleClientProvider.overrideWith((ref) async => null),
        metadataServiceProvider.overrideWithValue(metadata),
        titleLanguageProvider.overrideWithValue('fr'),
        metadataLanguageProvider.overrideWithValue(french),
      ],
    );
  });
  tearDown(() => database.close());

  Future<void> watch(Work work, int episode, {required int minutesAgo}) async =>
      await (await container.read(watchRepositoryProvider.future)).save(
        source,
        WatchProgress(
          key: WatchKey(
            kind: kind,
            work: work.key,
            season: 1,
            episode: episode,
          ),
          position: const Duration(minutes: 4),
          duration: const Duration(minutes: 50),
          finished: false,
          modifiedAt: titleNow.subtract(Duration(minutes: minutesAgo)),
        ),
      );

  Future<List<RowTitleView>> resumed() async {
    container.invalidate(homeRowProvider(HomeRow.resume));
    final row = await container.read(homeRowProvider(HomeRow.resume).future);
    return [
      for (final title in row)
        (name: title.name, episode: title.progress?.key.episode),
    ];
  }

  Future<int?> open(Work work) async {
    final id = titleMetadataIdProvider(kind, work.key);
    final listening = container.listen(id, (_, _) {});
    addTearDown(listening.close);
    return await container.read(id.future);
  }

  test('« Reprendre la lecture » shows a series once, where it was left, '
      'once both names are known', () async {
    await watch(english, 3, minutesAgo: 1);
    await watch(frenchOne, 2, minutesAgo: 60);
    expect(await resumed(), hasLength(2));

    expect(await open(english), 7);
    expect(await open(frenchOne), 7);
    expect(await resumed(), [(name: 'Les Gardiens du phare', episode: 3)]);

    final page = await container.read(
      titleWorkProvider(kind, frenchOne.key).future,
    );
    expect(page?.work.languages, {'fr', 'en'});
    expect(
      await container.read(titleProgressProvider(kind, frenchOne.key).future),
      hasLength(2),
    );
  });

  test('a correction takes the version shown off the page', () async {
    await open(english);
    await open(frenchOne);
    final version = titleVersionProvider(kind, frenchOne.key);
    container
      ..listen(version, (_, _) {})
      ..listen(titleShownVersionProvider(kind, frenchOne.key), (_, _) {});
    await container.read(version.notifier).choose(11);
    await container.read(titleWorkProvider(kind, frenchOne.key).future);

    final corrected = await container
        .read(titleMetadataIdProvider(kind, frenchOne.key).notifier)
        .correct(titleSummary(8, 'Autre phare', kind: kind));

    expect(corrected, english.key);
    final works = await container.read(workRepositoryProvider.future);
    final [left, gone] = await works.titlesOf(source, kind, [
      frenchOne.key,
      english.key,
    ], metadata: french);
    expect(left.work, frenchOne);
    expect(left.metadata?.id, 7);
    expect(gone.work, english);
    expect(gone.metadata?.id, 8);
  });

  test('the series watched are matched before the newest', () async {
    await watch(english, 1, minutesAgo: 1);
    final listening = container.listen(titleUpkeepProvider, (_, _) {});
    addTearDown(listening.close);
    await container.read(titleUpkeepProvider.notifier).start();

    expect(metadata.asked.first, 'search The Lighthouse Keepers -');
    expect(metadata.asked, contains('search Une autre -'));
  });

  test('a trend finds the page under any of its names', () async {
    await open(english);
    await open(frenchOne);
    final matcher = await container.read(titleMatcherProvider.future);
    final found = await matcher.findTrends(
      source,
      kind,
      [titleSummary(7, 'The Lighthouse Keepers', kind: kind, year: 1999)],
      languages: const {'fr'},
      language: french,
    );
    expect([for (final title in found) title.work.key], [frenchOne.key]);
  });

  test('an identifier had meanwhile is not lost to the search', () async {
    final works = await container.read(workRepositoryProvider.future);
    final cache = await container.read(metadataCacheProvider.future);
    final exact = WorkMatch(
      method: MatchMethod.provider,
      confidence: 1,
      matchedAt: titleNow,
      metadataId: 9,
    );
    final searching = TitleMatcher(
      works: works,
      cache: _SavedMeanwhile(cache, () async {
        await cache.saveMatch(source, kind, english.key, exact);
      }),
      metadata: metadata,
      clock: ManualClock(titleNow),
    );
    await searching.matchFirst(source, kind, [english.key], language: french);

    expect(await cache.match(source, kind, english.key), exact);
  });
}

/// What a card of « Reprendre la lecture » says.
typedef RowTitleView = ({String name, int? episode});

/// A cache in which a match comes while the summary found is written.
final class _SavedMeanwhile implements MetadataCache {
  new(this._cache, this._save);

  final MetadataCache _cache;
  final Future<void> Function() _save;

  @override
  Future<void> saveSummaries(
    List<TitleSummary> titles,
    MetadataLanguage language, {
    required DateTime at,
  }) async {
    await _cache.saveSummaries(titles, language, at: at);
    await _save();
  }

  @override
  Future<WorkMatch?> match(SourceId source, CatalogKind kind, WorkKey work) =>
      _cache.match(source, kind, work);

  @override
  Future<void> saveMatch(
    SourceId source,
    CatalogKind kind,
    WorkKey work,
    WorkMatch match,
  ) => _cache.saveMatch(source, kind, work, match);

  @override
  Future<TitleSummary?> summary(
    CatalogKind kind,
    int id,
    MetadataLanguage language,
  ) => _cache.summary(kind, id, language);

  @override
  Future<CachedText?> read(String key) => _cache.read(key);

  @override
  Future<void> write(String key, String text, {required DateTime at}) =>
      _cache.write(key, text, at: at);
}
