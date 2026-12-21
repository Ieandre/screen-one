import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one/titles/state/catalog_rows.dart';
import 'package:screen_one/titles/state/title_rows.dart';
import 'package:screen_one_core/screen_one_core.dart';

import '../support/titles.dart';

// Every title below is invented.

void main() {
  /// The movie [title], matched with the title [id] of the metadata source
  /// when given, recorded as [recordings] say.
  RowTitle aTitle(
    String title, {
    int? id,
    List<RecordingQuality> recordings = const [RecordingQuality.normal],
  }) {
    final work = movieWork(title, year: 2025).copyWith(
      versions: [
        for (final (index, recording) in recordings.indexed)
          WorkVersion(
            id: index + 1,
            tags: VersionTags(recording: recording),
          ),
      ],
    );
    return RowTitle(
      CatalogTitle(
        work: work,
        metadata: id == null ? null : titleSummary(id, title),
      ),
    );
  }

  List<String> names(List<RowTitle> titles) => [
    for (final title in titles) title.name,
  ];

  group('a dealer', () {
    test('deals a title in the first row it falls in only', () {
      final dealer = RowDealer();
      final alpha = aTitle('Alpha', id: 1);
      final bravo = aTitle('Bravo');
      final charlie = aTitle('Charlie', id: 3);

      expect(names(dealer.deal([alpha, bravo])), ['Alpha', 'Bravo']);
      expect(names(dealer.deal([bravo, charlie, alpha])), ['Charlie']);
    });

    test('tells a title of the metadata source under two names', () {
      final dealer = RowDealer();

      expect(
        names(dealer.deal([aTitle('Alpha', id: 1), aTitle('Alpha VF', id: 1)])),
        ['Alpha'],
      );
      expect(dealer.deal([aTitle('Alpha VOSTFR', id: 1)]), isEmpty);
    });

    test('leaves out a work recorded in a theatre only', () {
      final dealer = RowDealer();

      expect(
        names(
          dealer.deal([
            aTitle('Caméra', recordings: [RecordingQuality.camera]),
            aTitle(
              'Salle',
              recordings: [RecordingQuality.camera, RecordingQuality.telesync],
            ),
            // A copy of its own too: kept.
            aTitle(
              'Copie',
              recordings: [RecordingQuality.telesync, RecordingQuality.normal],
            ),
          ]),
        ),
        ['Copie'],
      );
    });

    test('deals a row at most of the length asked', () {
      final dealer = RowDealer();
      final titles = [
        for (var index = 0; index < 30; index++) aTitle('$index'),
      ];

      expect(dealer.deal(titles), hasLength(catalogRowLength));
      expect(names(dealer.deal(titles, length: 3)), ['20', '21', '22']);
    });

    test('deals nothing under the fewest asked, and keeps them for the rows '
        'under', () {
      final dealer = RowDealer();
      final titles = [aTitle('Alpha'), aTitle('Bravo')];

      expect(dealer.deal(titles, least: 3), isEmpty);
      expect(names(dealer.deal(titles)), ['Alpha', 'Bravo']);
    });
  });

  test('tells a work recorded in a theatre only', () {
    expect(onlyFromTheatre(aTitle('Alpha').work), isFalse);
    expect(
      onlyFromTheatre(
        aTitle('Bravo', recordings: [RecordingQuality.telesync]).work,
      ),
      isTrue,
    );
    expect(onlyFromTheatre(aTitle('Charlie', recordings: []).work), isFalse);
  });

  group('the rows of a page', () {
    test('start with the trends and the newest, then genres and themes in '
        'turn, each once', () {
      for (final kind in [CatalogKind.movie, CatalogKind.series]) {
        final rows = catalogRows(kind);
        expect(rows.take(2), [isA<TrendsRow>(), isA<NewestRow>()]);
        final ids = [
          for (final row in rows.skip(2))
            switch (row) {
              GenreRow(:final genre) => genre,
              ThemeRow(:final theme) => theme,
              TrendsRow() || NewestRow() => fail('Once at the top only'),
            },
        ];
        expect(ids.toSet(), hasLength(ids.length));
        expect(ids[0], isA<Genre>());
        expect(ids[1], isA<CatalogTheme>());
      }
      expect(catalogRows(CatalogKind.live), isEmpty);
    });

    test('show 4K among the movies only: few series have it', () {
      bool uhd(CatalogKind kind) =>
          catalogRows(kind)
              .any((row) => row is ThemeRow && row.theme == CatalogTheme.uhd);
      expect(uhd(CatalogKind.movie), isTrue);
      expect(uhd(CatalogKind.series), isFalse);
    });
  });

  group('a theme', () {
    test('looks only among the first works of its order', () {
      for (final theme in CatalogTheme.values) {
        expect(
          themeQuery(theme, CatalogKind.movie, 0).filter.among,
          themeScope,
        );
      }
    });

    test('of classics asks for more votes of a movie than of a series', () {
      final movies = themeQuery(CatalogTheme.classics, CatalogKind.movie, 0);
      final series = themeQuery(CatalogTheme.classics, CatalogKind.series, 0);
      expect(movies.order, WorkOrder.rating);
      expect(movies.filter.minVotes, classicVotes.$1);
      expect(series.filter.minVotes, classicVotes.$2);
      expect(movies.drawn, isTrue);
    });

    test('of gems keeps the well rated with few votes, but the shows', () {
      final query = themeQuery(CatalogTheme.gems, CatalogKind.movie, 0);
      expect(query.filter.minRating, gemRating);
      expect(query.filter.minVotes, gemVotes.$1.$1);
      expect(query.filter.maxVotes, gemVotes.$1.$2);
      expect(query.filter.withoutGenres, contains(Genre.documentary));
      expect(query.drawn, isTrue);
    });

    test('of the original languages keeps them, by popularity', () {
      final anime = themeQuery(CatalogTheme.anime, CatalogKind.series, 0);
      expect(anime.filter.originalLanguages, {'ja'});
      expect(anime.genre, Genre.animation);
      expect(anime.order, WorkOrder.popular);
      expect(
        themeQuery(
          CatalogTheme.korean,
          CatalogKind.series,
          0,
        ).filter.originalLanguages,
        {'ko'},
      );
      expect(
        themeQuery(
          CatalogTheme.french,
          CatalogKind.movie,
          0,
        ).filter.originalLanguages,
        {'fr'},
      );
    });

    test('of a decade changes each day', () {
      expect(
        [for (var day = 0; day < 4; day++) decadeOn(day)],
        [1980, 1990, 2000, 1980],
      );
      final query = themeQuery(CatalogTheme.decade, CatalogKind.movie, 1);
      expect(query.filter.releasedFrom, DateTime.utc(1990));
      expect(query.filter.releasedBefore, DateTime.utc(2000));
      expect(query.drawn, isFalse);
    });

    test('of 4K keeps the works with a version in 4K', () {
      expect(
        themeQuery(CatalogTheme.uhd, CatalogKind.movie, 0).filter.uhd,
        isTrue,
      );
    });
  });

  test('counts the days from 2000, whatever the hour', () {
    expect(dayOf(DateTime(2000)), 0);
    expect(
      dayOf(DateTime(2026, 12, 21, 23, 59)),
      dayOf(DateTime(2026, 12, 21)),
    );
    expect(dayOf(DateTime(2026, 12, 22)), dayOf(DateTime(2026, 12, 21)) + 1);
  });

  test('draws the titles of a theme in an order of the day', () {
    final titles = [for (var index = 0; index < 20; index++) index];
    final today = drawnOn(9000, CatalogTheme.classics, titles);

    expect(today, unorderedEquals(titles));
    expect(drawnOn(9000, CatalogTheme.classics, titles), today);
    expect(drawnOn(9001, CatalogTheme.classics, titles), isNot(today));
    expect(drawnOn(9000, CatalogTheme.gems, titles), isNot(today));
    expect(titles.first, 0, reason: 'The titles given stay as they are');
  });
}
