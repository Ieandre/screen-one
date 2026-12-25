import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/live/state/guide_focus.dart';
import 'package:screen_one/live/state/guide_grid.dart';
import 'package:screen_one/live/state/live_channels.dart';
import 'package:screen_one/live/state/live_list.dart';
import 'package:screen_one/profiles/state/profile_list.dart';
import 'package:screen_one/search/data/people_search.dart';
import 'package:screen_one/search/data/search_worker.dart';
import 'package:screen_one/search/state/search_session.dart';
import 'package:screen_one/titles/state/catalog_rows.dart';
import 'package:screen_one/titles/state/title_rows.dart';
import 'package:screen_one/titles/state/title_source.dart' hide titleSource;
import 'package:screen_one/titles/state/title_upkeep.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_database/screen_one_database.dart';

import '../support/profiles.dart';
import '../support/search.dart';
import '../support/sorting.dart';
import '../support/titles.dart';

/// 20:40 on the device.
final DateTime _now = DateTime(2026, 12, 11, 20, 40);

const PersonSummary _actor = (
  id: 4,
  name: 'Jonas Grand',
  photo: null,
  gender: PersonGender.male,
  popularity: 3,
);

void main() {
  late ScriptedSearch search;
  late FakeMetadata metadata;
  late MatchedTitles matched;

  setUp(() {
    search = ScriptedSearch();
    metadata = FakeMetadata();
    matched = MatchedTitles();
  });

  ProviderContainer container({
    List<Override> overrides = const [],
    KidLimit kid = KidLimit.none,
  }) => ProviderContainer.test(
    overrides: [
      clockProvider.overrideWithValue(ManualClock(_now)),
      currentKidLimitProvider.overrideWith((ref) async => kid),
      parentalVaultProvider.overrideWithValue(MemoryParentalVault()),
      searchBackendProvider.overrideWith((ref) async => search),
      peopleSearchProvider.overrideWith(
        (ref) async => PeopleSearch(metadata, matched),
      ),
      titleSourceProvider.overrideWith((ref) async => titleSubscription),
      liveSourceProvider.overrideWith((ref) async => titleSubscription),
      liveCountriesProvider.overrideWith((ref) async => {'FR'}),
      liveCountryCountsProvider.overrideWith((ref) async => {'FR': 3, 'BR': 1}),
      myNumbersProvider.overrideWith((ref) async => {tf1.key: 1}),
      shownLanguagesProvider.overrideWith((ref, kind) async => {'fr'}),
      metadataLanguageProvider.overrideWithValue(french),
      ...overrides,
    ],
  );

  test('searches what is typed, then the people once typing pauses', () async {
    final scope = container();
    final session = scope.read(searchSessionProvider.notifier);
    search.answers['grand'] = (query) => LocalFindings(
      query: query,
      films: const [(title: CatalogTitle(work: voyage), score: 92)],
    );
    metadata
      ..people = [_actor]
      ..credited[4] = [
        (kind: CatalogKind.movie, id: 1001, role: PersonRole.acting),
      ];
    matched.kept.add(
      const CatalogTitle(
        work: voyage,
        metadata: TitleSummary(
          id: 1001,
          kind: CatalogKind.movie,
          title: 'Le Grand Voyage',
        ),
      ),
    );

    await session.search('grand', countryName: (code) => 'Pays $code');
    var results = scope.read(searchSessionProvider);
    expect(results.typed, 'grand');
    expect(results.findings!.films, hasLength(1));
    expect(results.people, isEmpty);

    await Future<void>.delayed(
      SearchSession.peoplePause + const Duration(milliseconds: 50),
    );
    results = scope.read(searchSessionProvider);
    expect(
      [for (final found in results.people) found.person.name],
      ['Jonas Grand'],
    );

    // The people still answer while the next letters are searched.
    await session.search('grand j', countryName: (code) => code);
    expect(scope.read(searchSessionProvider).people, hasLength(1));
    await session.search('grand x', countryName: (code) => code);
    expect(scope.read(searchSessionProvider).people, isEmpty);

    await session.search(' ', countryName: (code) => code);
    results = scope.read(searchSessionProvider);
    expect(results.hasQuery, isFalse);
    expect(results.findings, isNull);
  });

  test(
    'looks everywhere for a grown-up, but at the channels for adults',
    () async {
      final scope = container();
      final session = scope.read(searchSessionProvider.notifier);

      await session.search('dune', countryName: (code) => code);

      final where = search.scopes.last;
      expect(where.ages, isNull);
      expect(where.kidsOnly, isFalse);
      expect(where.countryNames, isNotEmpty);
    },
  );

  test('looks only at what a child up to 10 may see', () async {
    final scope = container(kid: KidLimit.upTo10);
    final session = scope.read(searchSessionProvider.notifier);

    await session.search('dune', countryName: (code) => code);

    final where = search.scopes.last;
    expect(where.ages, const AgeLimit(maxAge: 10, country: 'FR'));
    expect(where.kidsOnly, isTrue);
  });

  test('prepares the search with where to look', () async {
    final scope = container();

    await scope
        .read(searchSessionProvider.notifier)
        .prepare(countryName: (code) => code);

    expect(search.prepared, 1);
  });

  test('keeps the recent searches', () async {
    final recent = MemoryRecentSearches();
    final scope = container(
      overrides: [
        recentSearchesRepositoryProvider.overrideWith((ref) async => recent),
      ],
    );
    expect(await scope.read(recentSearchesProvider.future), isEmpty);
    final listening = scope.listen(recentSearchesProvider, (_, _) {});
    addTearDown(listening.close);

    await scope.read(searchSessionProvider.notifier).keep('dune');

    expect(
      [
        for (final search in await scope.read(recentSearchesProvider.future))
          search.query,
      ],
      ['dune'],
    );
    expect(recent.kept.single.searchedAt, _now);
  });

  test('the trends: a movie, then a series', () async {
    RowTitle row(Work work) => RowTitle(CatalogTitle(work: work));
    final scope = container(
      overrides: [
        trendingTitlesProvider.overrideWith(
          (ref, kind) async => kind == CatalogKind.movie
              ? [row(voyage), row(route)]
              : [row(neighbours)],
        ),
      ],
    );

    expect(
      [
        for (final title in await scope.read(searchTrendsProvider.future))
          title.work,
      ],
      [voyage, neighbours, route],
    );
  });

  group('the list to watch a channel in', () {
    test('« Mes chaînes », for one of them', () async {
      final scope = container();

      expect(
        await scope.read(searchSessionProvider.notifier).listOf(tf1),
        const MineList(),
      );
    });

    test('its genre, visiting its country if it is not shown', () async {
      final scope = container();
      final session = scope.read(searchSessionProvider.notifier);
      final brazil = frenchChannel('Globo').copyWith(country: 'BR');

      expect(
        await session.listOf(brazil),
        const GenreList(ChannelGenre.general),
      );
      expect(scope.read(countryVisitProvider), 'BR');

      expect(
        await session.listOf(frenchChannel('France 2')),
        const GenreList(ChannelGenre.general),
      );
      expect(scope.read(countryVisitProvider), isNull);
    });

    test('the part of the events that holds a match', () async {
      final scope = container();
      final session = scope.read(searchSessionProvider.notifier);

      expect(
        await session.listOf(uefa),
        GenreList.subgroup(ChannelGenre.events, uefa.subgroup!),
      );
      expect(
        await session.listOf(uefa.copyWith(subgroup: null)),
        const GenreList.others(ChannelGenre.events),
      );
    });
  });

  test('sets the guide on a programme to come, at its time', () async {
    final france2 = frenchChannel('France 2');
    final scope = container(
      overrides: [
        liveChannelsProvider.overrideWith(
          (ref, list) async => [
            (channel: tf1, number: null),
            (channel: france2, number: null),
          ],
        ),
      ],
    );
    final start = DateTime(2026, 12, 11, 23, 10);

    await scope
        .read(searchSessionProvider.notifier)
        .showInGuide(
          TonightProgram(channel: france2, title: 'Le Débat', start: start),
        );

    final focus = scope.read(guideNavigatorProvider);
    expect(focus.list, const GenreList(ChannelGenre.general));
    expect(focus.row, 1);
    expect(focus.at, start);
    expect(focus.zone, GuideZone.grid);
    expect(focus.gridStart, GuideTimes.gridStartAt(_now));
    expect(focus.window.isAfter(start), isFalse);
    expect(focus.windowEnd.isAfter(start), isTrue);
  });

  test('the services of the search', () async {
    final folder = await Directory.systemTemp.createTemp('search_session');
    addTearDown(() => folder.delete(recursive: true));
    final file = File('${folder.path}/s.db');
    final database = ScreenOneDatabase.openHere(file);
    addTearDown(database.close);
    // The searches kept are those of the profile watching.
    await ProfileStore(database).save(camille);
    final scope = ProviderContainer.test(
      overrides: [
        databaseFileProvider.overrideWith((ref) async => file),
        localDatabaseProvider.overrideWithValue(AsyncData(database)),
      ],
    );

    expect(
      await scope.read(titleSearchRepositoryProvider.future),
      isA<TitleSearchStore>(),
    );
    expect(
      await scope.read(recentSearchesRepositoryProvider.future),
      isA<RecentSearchesStore>(),
    );
    expect(await scope.read(peopleSearchProvider.future), isA<PeopleSearch>());
    final worker = await scope.read(searchBackendProvider.future);
    expect(worker, isA<SearchWorker>());
    // Stopped before its folder goes: the app stops it with its services.
    await worker.close();
  });
}
