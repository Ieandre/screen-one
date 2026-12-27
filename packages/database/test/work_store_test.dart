import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_database/screen_one_database.dart';
import 'package:screen_one_database/src/works/work_columns.dart'
    show decodeVersions, encodeVersions;
import 'package:test/test.dart';

const _source = SourceId('source-1');
const _other = SourceId('source-2');
const _french = MetadataLanguage(language: 'fr', country: 'FR');
const _english = MetadataLanguage(language: 'en', country: 'US');
final DateTime _now = DateTime.utc(2026, 12, 11, 22);

Work _movie(
  String title, {
  int? year,
  int added = 1,
  Set<String> languages = const {'fr'},
  List<int> versions = const [1],
  Set<int> uhd = const {},
  Set<Genre> genres = const {},
}) {
  final key = title.toLowerCase();
  return Work(
    key: WorkKey('$key|${year ?? ''}'),
    kind: CatalogKind.movie,
    title: title,
    titleKey: key,
    year: year,
    addedAt: DateTime.utc(2026, 1, added),
    languages: languages,
    genres: genres,
    poster: Uri.parse('https://example.org/$key.jpg'),
    versions: [
      for (final id in versions)
        WorkVersion(
          id: id,
          tags: VersionTags(
            language: 'fr',
            audio: id.isEven ? AudioVersion.subtitled : AudioVersion.dubbed,
            subtitles: id.isEven ? 'fr' : null,
            uhd: uhd.contains(id),
          ),
          extension: 'mkv',
        ),
    ],
  );
}

TitleSummary _summary(
  int id,
  String title, {
  double popularity = 1,
  double? vote,
  int votes = 0,
  DateTime? released,
  String? language,
  Set<Genre> genres = const {},
}) => TitleSummary(
  id: id,
  kind: CatalogKind.movie,
  title: title,
  originalLanguage: language,
  popularity: popularity,
  voteAverage: vote,
  voteCount: votes,
  releaseDate: released,
  genres: genres,
  backdrop: Uri.parse('https://example.org/$id.jpg'),
);

void main() {
  late ScreenOneDatabase database;
  late WorkStore works;
  late MetadataStore metadata;

  setUp(() {
    database = ScreenOneDatabase.inMemory();
    works = WorkStore(database);
    metadata = MetadataStore(database);
  });

  tearDown(() => database.close());

  Future<List<String>> titles({
    Set<String> languages = const {'fr'},
    WorkOrder order = WorkOrder.added,
    Genre? genre,
    WorkFilter filter = const WorkFilter(),
    int offset = 0,
    int limit = 40,
    SourceId source = _source,
  }) async => [
    for (final title in await works.titles(
      source,
      CatalogKind.movie,
      languages: languages,
      metadata: _french,
      order: order,
      genre: genre,
      filter: filter,
      offset: offset,
      limit: limit,
    ))
      title.work.title,
  ];

  Future<void> match(String key, int id) => metadata.saveMatch(
    _source,
    CatalogKind.movie,
    WorkKey(key),
    WorkMatch(
      metadataId: id,
      method: MatchMethod.search,
      confidence: 1,
      matchedAt: _now,
    ),
  );

  test('keeps the works with their versions', () async {
    final odyssey = _movie('Odyssée', year: 2026, versions: [3, 4]);
    await works.replace(_source, CatalogKind.movie, [odyssey]);

    final [title] = await works.titles(
      _source,
      CatalogKind.movie,
      languages: const {},
      metadata: _french,
    );

    expect(title.work, odyssey);
    expect(title.metadata, isNull);
  });

  test('tells how many works are written, as they are', () async {
    final written = <int>[];
    await works.replace(_source, CatalogKind.movie, [
      for (var index = 0; index < 4500; index++) _movie('Film $index'),
    ], written: written.add);

    expect(written, [2000, 4000, 4500]);
  });

  test('keeps of each version its number, extension and tags', () {
    final versions = [
      const WorkVersion(
        id: 7,
        extension: 'mkv',
        tags: VersionTags(
          language: 'fr',
          audio: AudioVersion.subtitled,
          subtitles: 'fr',
          uhd: true,
          hdr: true,
          recording: RecordingQuality.camera,
        ),
      ),
      const WorkVersion(id: 8),
    ];
    final kept = encodeVersions([
      versions.first.copyWith(
        categoryId: '12',
        poster: Uri.parse('https://example.org/7.jpg'),
        addedAt: _now,
      ),
      versions.last,
    ]);

    // The catalog keeps the rest.
    expect(decodeVersions(kept), versions);
    expect(kept.length, lessThan(80));
    expect(
      () => decodeVersions('[{"id": 7}]'),
      throwsA(isA<FormatException>()),
    );
  });

  test('reads a page at a time, the last added first', () async {
    await works.replace(_source, CatalogKind.movie, [
      _movie('Alpha', added: 3),
      _movie('Bravo', added: 5),
      _movie('Charlie'),
      _movie('Delta', added: 4),
    ]);

    expect(await titles(limit: 2), ['Bravo', 'Delta']);
    expect(await titles(offset: 2, limit: 2), ['Alpha', 'Charlie']);
  });

  test('keeps the works of the languages asked', () async {
    await works.replace(_source, CatalogKind.movie, [
      _movie('Alpha'),
      _movie('Bravo', languages: {'en'}),
      _movie('Charlie', languages: {'fr', 'en'}),
      _movie('Delta', languages: {}),
    ]);

    expect(await titles(order: WorkOrder.title), ['Alpha', 'Charlie']);
    expect(await titles(languages: {'en'}, order: WorkOrder.title), [
      'Bravo',
      'Charlie',
    ]);
    expect(await titles(languages: {}, order: WorkOrder.title), [
      'Alpha',
      'Bravo',
      'Charlie',
      'Delta',
    ]);
  });

  test('replaces the works of one kind of one source only', () async {
    await works.replace(_source, CatalogKind.movie, [_movie('Alpha')]);
    await works.replace(_other, CatalogKind.movie, [_movie('Bravo')]);
    await works.replace(_source, CatalogKind.series, [
      _movie('Charlie').copyWith(kind: CatalogKind.series),
    ]);
    await works.replace(_source, CatalogKind.movie, [_movie('Delta')]);

    expect(await titles(), ['Delta']);
    expect(await titles(source: _other), ['Bravo']);
    final series = await works.titles(
      _source,
      CatalogKind.series,
      languages: const {},
      metadata: _french,
    );
    expect(series.single.work.title, 'Charlie');
  });

  test(
    'joins the metadata of the matched works, in the language asked',
    () async {
      await works.replace(_source, CatalogKind.movie, [
        _movie('Alpha'),
        _movie('Bravo'),
      ]);
      await metadata.saveSummaries(
        [_summary(10, 'Alpha FR', vote: 7.5, votes: 120)],
        _french,
        at: _now,
      );
      await metadata.saveSummaries(
        [_summary(10, 'Alpha EN')],
        _english,
        at: _now,
      );
      await match('alpha|', 10);

      final list = await works.titles(
        _source,
        CatalogKind.movie,
        languages: const {'fr'},
        metadata: _french,
        order: WorkOrder.title,
      );

      expect(list.first.metadata?.title, 'Alpha FR');
      expect(list.first.metadata?.voteAverage, 7.5);
      expect(list.first.metadata?.voteCount, 120);
      expect(list.last.metadata, isNull);
    },
  );

  test('keeps the ranks of the matches through an import', () async {
    final catalog = [
      _movie('alpha', added: 2),
      _movie('Bravo', added: 3),
      _movie('Charlie', added: 4),
    ];
    await works.replace(_source, CatalogKind.movie, catalog);
    await metadata.saveSummaries(
      [_summary(1, 'alpha', popularity: 50), _summary(2, 'Bravo')],
      _french,
      at: _now,
    );
    await match('alpha|', 1);
    await match('bravo|', 2);

    await works.replace(_source, CatalogKind.movie, catalog);

    expect(await titles(order: WorkOrder.popular), [
      'alpha',
      'Bravo',
      'Charlie',
    ]);
  });

  test('ranks a work matched before its summary came', () async {
    await works.replace(_source, CatalogKind.movie, [
      _movie('alpha', added: 2),
      _movie('Bravo', added: 3),
    ]);
    // The provider gives the title: its summary comes with its page.
    await metadata.saveMatch(
      _source,
      CatalogKind.movie,
      const WorkKey('alpha|'),
      WorkMatch(
        metadataId: 1,
        method: MatchMethod.provider,
        confidence: 1,
        matchedAt: _now,
      ),
    );
    expect(await titles(order: WorkOrder.popular), ['Bravo', 'alpha']);

    await metadata.saveSummaries(
      [_summary(1, 'alpha', vote: 7, votes: 80)],
      _french,
      at: _now,
    );

    expect(await titles(order: WorkOrder.popular), ['alpha', 'Bravo']);
    expect(await titles(order: WorkOrder.rating), ['alpha', 'Bravo']);
  });

  test('ranks a work again when its match changes', () async {
    await works.replace(_source, CatalogKind.movie, [
      _movie('alpha', year: 1990, added: 2),
      _movie('Bravo', year: 2000, added: 3),
    ]);
    await metadata.saveSummaries(
      [_summary(1, 'alpha', released: DateTime.utc(2024))],
      _french,
      at: _now,
    );
    await match('alpha|1990', 1);
    expect(await titles(order: WorkOrder.released), ['alpha', 'Bravo']);

    // « Corriger la fiche »: the provider's information only.
    await metadata.saveMatch(
      _source,
      CatalogKind.movie,
      const WorkKey('alpha|1990'),
      WorkMatch(method: MatchMethod.manual, confidence: 1, matchedAt: _now),
    );

    expect(await titles(order: WorkOrder.released), ['Bravo', 'alpha']);
    expect(await titles(order: WorkOrder.popular), ['Bravo', 'alpha']);
  });

  test('sorts by popularity, release, rating and title', () async {
    await works.replace(_source, CatalogKind.movie, [
      _movie('Écho', year: 2001, added: 9),
      _movie('alpha', added: 2),
      _movie('Bravo', year: 2020, added: 3),
      _movie('Charlie', added: 4),
      _movie('Delta', added: 5),
    ]);
    await metadata.saveSummaries(
      [
        _summary(1, 'alpha', popularity: 50, vote: 9.5, votes: 10),
        _summary(
          2,
          'Bravo',
          popularity: 80,
          vote: 6,
          votes: 300,
          released: DateTime.utc(2019, 5),
        ),
        _summary(
          3,
          'Charlie',
          popularity: 10,
          vote: 8,
          votes: 900,
          released: DateTime.utc(2024, 2),
        ),
      ],
      _french,
      at: _now,
    );
    await match('alpha|', 1);
    await match('bravo|2020', 2);
    await match('charlie|', 3);

    expect(await titles(order: WorkOrder.popular), [
      'Bravo',
      'alpha',
      'Charlie',
      'Écho',
      'Delta',
    ]);
    expect(await titles(order: WorkOrder.released), [
      'Charlie',
      'Bravo',
      'Écho',
      // Neither has a date: the last of the provider's list first.
      'Delta',
      'alpha',
    ]);
    expect(await titles(order: WorkOrder.rating), [
      'Charlie',
      'Bravo',
      'alpha',
      'Delta',
      'Écho',
    ]);
    // The title keys sort them, accents and case ignored by the sorting.
    expect(await titles(order: WorkOrder.title), [
      'alpha',
      'Bravo',
      'Charlie',
      'Delta',
      'Écho',
    ]);
  });

  test(
    'keeps the works of a genre, from the provider or the metadata',
    () async {
      await works.replace(_source, CatalogKind.movie, [
        _movie('Alpha', genres: {Genre.drama}),
        _movie('Bravo'),
        _movie('Charlie', genres: {Genre.comedy}),
      ]);
      await metadata.saveSummaries(
        [
          _summary(2, 'Bravo', genres: {Genre.drama, Genre.crime}),
        ],
        _french,
        at: _now,
      );
      await match('bravo|', 2);

      expect(await titles(genre: Genre.drama, order: WorkOrder.title), [
        'Alpha',
        'Bravo',
      ]);
      expect(await titles(genre: Genre.crime), ['Bravo']);
      expect(await titles(genre: Genre.war), isEmpty);
    },
  );

  test('reads works by key, in the order asked', () async {
    await works.replace(_source, CatalogKind.movie, [
      _movie('Alpha'),
      _movie('Bravo'),
      _movie('Charlie'),
    ]);

    final found = await works.titlesOf(_source, CatalogKind.movie, const [
      WorkKey('charlie|'),
      WorkKey('gone|'),
      WorkKey('alpha|'),
    ], metadata: _french);

    expect([for (final title in found) title.work.title], ['Charlie', 'Alpha']);
    expect(
      await works.titlesOf(_source, CatalogKind.movie, [], metadata: _french),
      isEmpty,
    );
  });

  test('reads many works by key', () async {
    await works.replace(_source, CatalogKind.movie, [
      for (var i = 0; i < 1200; i++) _movie('Title $i', added: i % 28 + 1),
    ]);

    final found = await works.titlesOf(_source, CatalogKind.movie, [
      for (var i = 1199; i >= 0; i--) WorkKey('title $i|'),
    ], metadata: _french);

    expect(found, hasLength(1200));
    expect(found.first.work.title, 'Title 1199');
  });

  test('finds the works of given titles, in the languages asked', () async {
    await works.replace(_source, CatalogKind.movie, [
      _movie('Alpha'),
      _movie('Bravo', languages: {'en'}),
      _movie('Charlie'),
    ]);

    final found = await works.titled(
      _source,
      CatalogKind.movie,
      {'alpha', 'bravo', 'zulu'},
      languages: {'fr'},
      metadata: _french,
    );

    expect([for (final title in found) title.work.title], ['Alpha']);
    expect(
      await works.titled(
        _source,
        CatalogKind.movie,
        {},
        languages: {'fr'},
        metadata: _french,
      ),
      isEmpty,
    );
  });

  test('tells which works are left to match, the last added first', () async {
    await works.replace(_source, CatalogKind.movie, [
      _movie('Alpha', added: 2),
      _movie('Bravo', added: 3),
      _movie('Charlie', added: 4, languages: {'en'}),
    ]);
    await metadata.saveMatch(
      _source,
      CatalogKind.movie,
      const WorkKey('bravo|'),
      WorkMatch(method: MatchMethod.search, confidence: 0, matchedAt: _now),
    );

    final left = await works.unmatched(
      _source,
      CatalogKind.movie,
      languages: {'fr'},
    );

    expect([for (final work in left) work.title], ['Alpha']);
    expect(
      await works.unmatched(
        _source,
        CatalogKind.movie,
        languages: {},
        limit: 1,
      ),
      [isA<Work>().having((work) => work.title, 'title', 'Charlie')],
    );
  });

  test(
    'keeps the year as the release date when nothing else gives one',
    () async {
      await works.replace(_source, CatalogKind.movie, [
        _movie('Alpha', year: 1999),
        _movie('Bravo', year: 2004),
      ]);

      expect(await titles(order: WorkOrder.released), ['Bravo', 'Alpha']);
    },
  );

  group('a filter', () {
    setUp(() async {
      await works.replace(_source, CatalogKind.movie, [
        _movie('Alpha', year: 1994),
        _movie('Bravo', year: 2025, added: 2),
        _movie('Charlie', year: 1988, added: 3),
        _movie('Delta', year: 1999, added: 4, genres: {Genre.documentary}),
        // Never matched: nothing is known of its votes nor its language.
        _movie('Écho', year: 1995, added: 5),
      ]);
      await metadata.saveSummaries(
        [
          _summary(
            1,
            'Alpha',
            popularity: 50,
            vote: 8.5,
            votes: 5000,
            language: 'fr',
            released: DateTime.utc(1994, 9),
          ),
          _summary(
            2,
            'Bravo',
            popularity: 90,
            vote: 6.1,
            votes: 800,
            language: 'en',
            released: DateTime.utc(2025, 3),
          ),
          _summary(
            3,
            'Charlie',
            popularity: 20,
            vote: 7.8,
            votes: 400,
            language: 'ko',
            released: DateTime.utc(1988, 4),
          ),
          _summary(
            4,
            'Delta',
            popularity: 10,
            vote: 7.9,
            votes: 450,
            language: 'fr',
            released: DateTime.utc(1999, 12, 31),
          ),
        ],
        _french,
        at: _now,
      );
      await match('alpha|1994', 1);
      await match('bravo|2025', 2);
      await match('charlie|1988', 3);
      await match('delta|1999', 4);
    });

    Future<List<String>> filtered(WorkFilter filter) =>
        titles(order: WorkOrder.popular, filter: filter);

    test('keeps every work by default', () async {
      expect(await filtered(const WorkFilter()), [
        'Bravo',
        'Alpha',
        'Charlie',
        'Delta',
        'Écho',
      ]);
    });

    test('keeps the original languages asked', () async {
      expect(
        await filtered(const WorkFilter(originalLanguages: {'fr', 'ko'})),
        ['Alpha', 'Charlie', 'Delta'],
      );
    });

    test('keeps the votes and the rating asked', () async {
      expect(await filtered(const WorkFilter(minVotes: 1000)), ['Alpha']);
      expect(await filtered(const WorkFilter(minVotes: 400, maxVotes: 800)), [
        'Bravo',
        'Charlie',
        'Delta',
      ]);
      expect(await filtered(const WorkFilter(minRating: 7.8)), [
        'Alpha',
        'Charlie',
        'Delta',
      ]);
    });

    test('keeps the release dates asked, the year without a date', () async {
      expect(
        await filtered(
          WorkFilter(
            releasedFrom: DateTime.utc(1990),
            releasedBefore: DateTime.utc(2000),
          ),
        ),
        ['Alpha', 'Delta', 'Écho'],
      );
    });

    test(
      'leaves out the genres asked, from the provider or the metadata',
      () async {
        await metadata.saveSummaries(
          [
            _summary(
              2,
              'Bravo',
              popularity: 90,
              genres: {Genre.documentary, Genre.history},
            ),
          ],
          _french,
          at: _now,
        );

        expect(
          await filtered(const WorkFilter(withoutGenres: {Genre.documentary})),
          ['Alpha', 'Charlie', 'Écho'],
        );
      },
    );

    test('looks only among the first works of the order', () async {
      expect(
        await filtered(
          const WorkFilter(originalLanguages: {'fr', 'ko'}, among: 3),
        ),
        ['Alpha', 'Charlie'],
      );
      // The first works of the languages asked.
      await works.replace(_source, CatalogKind.movie, [
        _movie('Alpha', year: 1994),
        _movie('Bravo', year: 2025, languages: {'en'}),
        _movie('Charlie', year: 1988),
      ]);
      expect(await filtered(const WorkFilter(among: 2)), ['Alpha', 'Charlie']);
    });
  });

  test('keeps the works with a version in 4K', () async {
    await works.replace(_source, CatalogKind.movie, [
      _movie('Alpha', versions: [1, 2], uhd: {2}),
      _movie('Bravo', versions: [3]),
      // In HDR, not in 4K.
      _movie('Charlie').copyWith(
        versions: const [WorkVersion(id: 5, tags: VersionTags(hdr: true))],
      ),
    ]);

    expect(await titles(filter: const WorkFilter(uhd: true)), ['Alpha']);
  });

  test('writes thousands of works at once', () async {
    await works.replace(_source, CatalogKind.movie, [
      for (var i = 0; i < 4500; i++) _movie('Title $i'),
    ]);
    await works.replace(_source, CatalogKind.movie, [
      for (var i = 0; i < 4500; i++) _movie('Other $i'),
    ]);

    expect(await titles(limit: 5000), hasLength(4500));
  });
}
