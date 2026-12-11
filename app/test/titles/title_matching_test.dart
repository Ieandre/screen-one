import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one/titles/data/title_matching.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_database/screen_one_database.dart';

import '../support/titles.dart';

void main() {
  final source = titleSource.id;
  late ScreenOneDatabase database;
  late WorkStore works;
  late MetadataStore cache;
  final clock = ManualClock(DateTime.utc(2026, 12, 11, 23));
  final waits = <Duration>[];

  setUp(() {
    database = ScreenOneDatabase.inMemory();
    works = WorkStore(database);
    cache = MetadataStore(database);
    waits.clear();
  });

  tearDown(() => database.close());

  TitleMatcher matcher(ScriptedMetadata metadata) => TitleMatcher(
    works: works,
    cache: cache,
    metadata: metadata,
    clock: clock,
    wait: (duration) async => waits.add(duration),
  );

  Future<MatchingEnd> matchSome(ScriptedMetadata metadata, {int count = 50}) =>
      matcher(metadata).matchSome(
        source,
        CatalogKind.movie,
        languages: const {'fr'},
        language: french,
        count: count,
      );

  Future<WorkMatch?> matchOf(Work work) =>
      cache.match(source, CatalogKind.movie, work.key);

  group('matching', () {
    test('keeps the closest title of the search, and its summary', () async {
      final dune = movieWork('Dune', year: 2021);
      await works.replace(source, CatalogKind.movie, [dune]);
      final metadata = ScriptedMetadata(
        searches: {
          'Dune': [
            titleSummary(1, 'Dune', year: 1984, popularity: 5),
            titleSummary(2, 'Dune', year: 2021, popularity: 90),
          ],
        },
      );

      expect(await matchSome(metadata), MatchingEnd.done);
      final match = (await matchOf(dune))!;
      expect(match.metadataId, 2);
      expect(match.method, MatchMethod.search);
      expect(match.confidence, 1);
      expect(match.matchedAt, clock.now());
      expect(
        (await cache.summary(CatalogKind.movie, 2, french))!.title,
        'Dune',
      );
      // Asked gently.
      expect(waits, [const Duration(milliseconds: 250)]);
    });

    test('searches again without the year when it finds nothing', () async {
      final heat = movieWork('Heat', year: 1996);
      await works.replace(source, CatalogKind.movie, [heat]);
      final metadata = ScriptedMetadata(
        withoutYear: {
          'Heat': [titleSummary(7, 'Heat', year: 1995)],
        },
      );

      await matchSome(metadata);
      expect(metadata.asked, ['search Heat 1996', 'search Heat -']);
      final match = (await matchOf(heat))!;
      expect(match.metadataId, 7);
      expect(match.confidence, lessThan(1));
    });

    test('keeps a work without a close title as searched, '
        'not to search it again', () async {
      final odd = movieWork('Un titre introuvable', year: 2020);
      await works.replace(source, CatalogKind.movie, [odd]);
      final metadata = ScriptedMetadata(
        searches: {
          'Un titre introuvable': [titleSummary(3, 'Autre chose', year: 2020)],
        },
      );

      expect(await matchSome(metadata), MatchingEnd.done);
      final match = (await matchOf(odd))!;
      expect(match.metadataId, isNull);
      expect(match.confidence, 0);
      expect(await matchSome(metadata), MatchingEnd.nothingLeft);
    });

    test('matches the last added first, a few at a time', () async {
      await works.replace(source, CatalogKind.movie, [
        movieWork('Ancien'),
        movieWork('Récent', id: 2, added: 9),
      ]);
      final metadata = ScriptedMetadata();

      await matchSome(metadata, count: 1);
      expect(metadata.asked, ['search Récent -']);
    });

    test('does nothing without the metadata source', () async {
      await works.replace(source, CatalogKind.movie, [movieWork('Dune')]);
      final metadata = ScriptedMetadata(available: false);
      expect(await matchSome(metadata), MatchingEnd.unavailable);
      expect(metadata.asked, isEmpty);
    });

    test(
      'stops when the source does not answer, and waits when asked',
      () async {
        final dune = movieWork('Dune');
        await works.replace(source, CatalogKind.movie, [dune]);
        final metadata = ScriptedMetadata()
          ..failure = const MetadataFailure.unreachable();
        expect(await matchSome(metadata), MatchingEnd.unreachable);
        expect(await matchOf(dune), isNull);

        metadata.failure = const MetadataFailure.tooManyRequests(
          retryAfter: Duration(seconds: 3),
        );
        expect(await matchSome(metadata), MatchingEnd.done);
        expect(waits, [const Duration(seconds: 3)]);
        expect(await matchOf(dune), isNull);
      },
    );
  });

  group('the trends', () {
    test('are the works of the catalog among them, in their order', () async {
      final dune = movieWork('Dune', year: 2021);
      final heat = movieWork('Heat', year: 1995, id: 2);
      await works.replace(source, CatalogKind.movie, [
        dune,
        heat,
        movieWork('Absent', id: 3),
      ]);
      final trends = [
        titleSummary(10, 'Heat', year: 1995),
        titleSummary(11, 'Pas au catalogue', year: 2026),
        titleSummary(
          12,
          'Dune : Première partie',
          originalTitle: 'Dune',
          year: 2021,
        ),
        // The same title, another year: another work.
        titleSummary(13, 'Dune', year: 1984),
      ];

      final found = await matcher(ScriptedMetadata()).findTrends(
        source,
        CatalogKind.movie,
        trends,
        languages: const {'fr'},
        language: french,
      );
      expect([for (final title in found) title.work.title], ['Heat', 'Dune']);
      expect([for (final title in found) title.metadata!.id], [10, 12]);
      // Matched now.
      expect((await matchOf(heat))!.metadataId, 10);
      expect((await matchOf(dune))!.metadataId, 12);
    });

    test('leave the matches of the provider and of the user', () async {
      final dune = movieWork('Dune', year: 2021);
      await works.replace(source, CatalogKind.movie, [dune]);
      await cache.saveMatch(
        source,
        CatalogKind.movie,
        dune.key,
        WorkMatch(
          method: MatchMethod.manual,
          confidence: 1,
          matchedAt: clock.now(),
          metadataId: 99,
        ),
      );

      await matcher(ScriptedMetadata()).findTrends(
        source,
        CatalogKind.movie,
        [titleSummary(12, 'Dune', year: 2021)],
        languages: const {'fr'},
        language: french,
      );
      expect((await matchOf(dune))!.metadataId, 99);
    });
  });
}
