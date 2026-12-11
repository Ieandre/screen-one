import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_sorting/screen_one_sorting.dart';
import 'package:test/test.dart';

/// Invented categories, as a provider names them.
const _categories = {
  '1': '[FR] FILMS',
  '2': '[EN] MOVIES',
  '3': '[FR] FILMS VOSTFR',
  '4': '[FR] FILMS 4K',
  '5': '[FR] ADULTES',
  '6': '[DE] FILME',
};

void main() {
  group('groupMovies', () {
    test('gathers the versions of a movie into one work', () {
      final works = groupMovies([
        _movie(10, 'FR| Le Voyage - 2013', category: '1'),
        _movie(11, 'EN| The Journey (2013)', category: '2'),
        _movie(12, 'Le Voyage (2013) [VOSTFR]', category: '3'),
        _movie(13, 'Autre Film', category: '1'),
      ], _categories);
      expect(_keys(works), [
        'le voyage|2013',
        'the journey|2013',
        'autre film|',
      ]);
      final voyage = works.first;
      expect(voyage.kind, CatalogKind.movie);
      expect(voyage.title, 'Le Voyage');
      expect(voyage.titleKey, 'le voyage');
      expect(voyage.year, 2013);
      expect(_ids(voyage), [10, 12]);
      expect(voyage.languages, {'fr'});
    });

    test('joins years one apart, never more', () {
      final works = groupMovies([
        _movie(1, 'Le Voyage - 2013'),
        _movie(2, 'Le Voyage - 2014'),
        _movie(3, 'Le Voyage - 2015'),
        _movie(4, 'Le Voyage - 2030'),
      ], _categories);
      expect(_keys(works), [
        'le voyage|2013',
        'le voyage|2015',
        'le voyage|2030',
      ]);
      expect(_ids(works.first), [1, 2]);
      expect(works.first.year, 2013);
    });

    test('keeps apart following years whose posters disagree', () {
      final works = groupMovies([
        _movie(1, 'Le Voyage - 2025', category: '2', poster: 'a.jpg'),
        _movie(2, 'Le Voyage - 2026', category: '2', poster: 'b.jpg'),
      ], _categories);
      expect(_keys(works), ['le voyage|2025', 'le voyage|2026']);
    });

    test('joins following years whose posters agree in each list', () {
      final shared = groupMovies([
        _movie(1, 'Le Voyage - 2025', category: '2', poster: 'a.jpg'),
        _movie(2, 'Le Voyage - 2026', category: '2', poster: 'a.jpg'),
        _movie(3, 'Le Voyage - 2026', category: '2', poster: 'b.jpg'),
      ], _categories);
      expect(_keys(shared), ['le voyage|2025']);
      final otherLists = groupMovies([
        _movie(1, 'Le Voyage - 2025', category: '1', poster: 'a.jpg'),
        _movie(2, 'Le Voyage - 2026', category: '2', poster: 'b.jpg'),
      ], _categories);
      expect(_keys(otherLists), ['le voyage|2025']);
    });

    test('joins the entries without a year to the only dated work', () {
      final works = groupMovies([
        _movie(1, 'Le Voyage', category: '1', poster: 'a.jpg'),
        _movie(2, 'Le Voyage - 2013', category: '2', poster: 'b.jpg'),
        _movie(3, 'Le Voyage', category: '6'),
      ], _categories);
      expect(_keys(works), ['le voyage|2013']);
      expect(_ids(works.single)..sort(), [1, 2, 3]);
    });

    test('makes one work of a title that never has a year', () {
      final works = groupMovies([
        _movie(1, 'Le Voyage', category: '1', poster: 'a.jpg'),
        _movie(2, 'Le Voyage', category: '2', poster: 'b.jpg'),
        _movie(3, 'Le Voyage [VOSTFR]', category: '1', poster: 'c.jpg'),
      ], _categories);
      expect(_keys(works), ['le voyage|']);
    });

    test('splits a title without a year when one version has two posters', () {
      final works = groupMovies([
        _movie(1, 'Le Voyage', category: '1', poster: 'a.jpg'),
        _movie(2, 'Le Voyage', category: '1', poster: 'b.jpg'),
        _movie(3, 'Le Voyage', category: '2', poster: 'a.jpg'),
        _movie(4, 'Le Voyage', category: '1'),
      ], _categories);
      expect(_keys(works), ['le voyage|', 'le voyage|#2', 'le voyage|#3']);
      expect(_ids(works[0])..sort(), [1, 3]);
      expect(_ids(works[1]), [2]);
      expect(_ids(works[2]), [4]);
    });

    test('joins an entry without a year to a dated work by its poster', () {
      final works = groupMovies([
        _movie(1, 'Le Voyage - 1990', poster: 'old.jpg'),
        _movie(2, 'Le Voyage - 2020', poster: 'new.jpg'),
        _movie(3, 'Le Voyage', poster: 'https://b.example/w300/new.jpg'),
        _movie(4, 'Le Voyage', poster: 'other.jpg'),
        _movie(5, 'Le Voyage', category: '2', poster: 'other.jpg'),
        _movie(6, 'Le Voyage'),
      ], _categories);
      expect(_keys(works), [
        'le voyage|1990',
        'le voyage|2020',
        'le voyage|',
        'le voyage|#2',
      ]);
      expect(_ids(works[1])..sort(), [2, 3]);
      final undated = {
        for (final work in works.skip(2)) (_ids(work)..sort()).join(','),
      };
      expect(undated, {'4,5', '6'});
    });

    test('keeps alone an entry whose poster two dated works share', () {
      final works = groupMovies([
        _movie(1, 'Le Voyage - 1990', poster: 'same.jpg'),
        _movie(2, 'Le Voyage - 2020', poster: 'same.jpg'),
        _movie(3, 'Le Voyage', poster: 'same.jpg'),
      ], _categories);
      expect(_keys(works), ['le voyage|1990', 'le voyage|2020', 'le voyage|']);
      expect(_ids(works.last), [3]);
    });

    test('takes a poster many titles share for a placeholder', () {
      final works = groupMovies([
        for (var i = 0; i < 4; i++)
          _movie(100 + i, 'Film $i', poster: 'none.jpg'),
        _movie(1, 'Le Voyage - 1990', poster: 'none.jpg'),
        _movie(2, 'Le Voyage - 2020', poster: 'b.jpg'),
        _movie(3, 'Le Voyage', poster: 'none.jpg'),
      ], _categories);
      final voyage = [
        for (final work in works)
          if (work.titleKey == 'le voyage') work,
      ];
      expect(_keys(voyage), ['le voyage|1990', 'le voyage|2020', 'le voyage|']);
      expect(_ids(voyage.last), [3]);
    });

    test('compares posters by their file name', () {
      final works = groupMovies([
        _movie(1, 'Le Voyage - 1990', poster: 'https://a.example/w92/a.jpg'),
        _movie(2, 'Le Voyage - 2020', poster: 'https://a.example/w92/b.jpg/'),
        _movie(3, 'Le Voyage', poster: 'https://c.example/original/b.jpg'),
        _movie(4, 'Le Voyage', poster: 'https://c.example/'),
      ], _categories);
      expect(_ids(works[1])..sort(), [2, 3]);
      expect(_ids(works.last), [4]);
    });

    test('keeps alone each entry without a title key', () {
      final works = groupMovies([
        _movie(1, '!!!'),
        _movie(2, '???'),
      ], _categories);
      expect(_keys(works), ['|', '|#2']);
      expect(works.first.title, '!!!');
    });

    test('gives the same keys whatever the order of the entries', () {
      final movies = [
        _movie(30, 'Le Voyage', category: '1', poster: 'c.jpg'),
        _movie(10, 'Le Voyage', category: '1', poster: 'a.jpg'),
        _movie(20, 'Le Voyage', category: '1', poster: 'b.jpg'),
      ];
      Map<String, List<int>> keysOf(List<MovieEntry> entries) => {
        for (final work in groupMovies(entries, _categories))
          work.key.value: _ids(work),
      };
      final expected = {
        'le voyage|': [10],
        'le voyage|#2': [20],
        'le voyage|#3': [30],
      };
      expect(keysOf(movies), expected);
      expect(keysOf(movies.reversed.toList()), expected);
    });

    test('leaves out the adult entries', () {
      final works = groupMovies([
        _movie(1, 'Le Voyage', category: '5'),
        _movie(2, 'XXX| Le Voyage'),
        _movie(3, 'Le Voyage', category: '1'),
      ], _categories);
      expect(works.single.versions.single.id, 3);
      expect(groupMovies([_movie(1, 'XXX| A')], _categories), isEmpty);
      expect(groupMovies(const [], _categories), isEmpty);
    });

    test('reads an entry of an unknown category without its tags', () {
      final work = groupMovies([
        _movie(1, 'Le Voyage', category: '99'),
      ], _categories).single;
      expect(work.versions.single.tags, const VersionTags());
    });

    test('orders the versions, the best first', () {
      final work = groupMovies([
        _movie(1, 'Le Voyage [HDCAM]', category: '1', added: 9),
        _movie(2, 'Le Voyage [HDTS]', category: '1', added: 9),
        _movie(3, 'Le Voyage (VO)', category: '2', added: 9),
        _movie(4, 'Le Voyage', category: '3', added: 9),
        _movie(5, 'Le Voyage', category: '1', added: 2),
        _movie(6, 'Le Voyage [MULTI]', category: '1', added: 3),
        _movie(7, 'Le Voyage', category: '4', added: 1),
        _movie(8, 'Le Voyage', category: '1'),
        _movie(9, 'Le Voyage', category: '6', added: 2),
      ], _categories).single;
      expect(_ids(work), [7, 6, 5, 9, 8, 4, 3, 2, 1]);
    });

    test('takes the fields of the work from its versions', () {
      final work = groupMovies([
        _movie(1, 'LE VOYAGE - 2014 [VOSTFR]', category: '1', added: 5),
        _movie(2, 'Le Voyage - 2013', category: '6', added: 3),
        _movie(3, 'Le Voyage (2014)', category: '1', added: 1, poster: 'b.jpg'),
      ], _categories).single;
      expect(work.title, 'Le Voyage');
      expect(work.year, 2013);
      expect(work.key, const WorkKey('le voyage|2013'));
      expect(work.poster, Uri.parse('https://img.example/b.jpg'));
      expect(work.addedAt, DateTime.utc(2026, 1, 5));
      expect(work.languages, {'fr', 'de'});
      expect(work.genres, isEmpty);
      expect(work.plot, isNull);
      expect(work.backdrop, isNull);
      expect(
        work.versions.last,
        WorkVersion(
          id: 1,
          tags: const VersionTags(
            language: 'fr',
            audio: AudioVersion.subtitled,
            subtitles: 'fr',
          ),
          categoryId: '1',
          addedAt: DateTime.utc(2026, 1, 5),
          extension: 'mkv',
        ),
      );
    });

    test('keeps the order in which titles first appear', () {
      final works = groupMovies([
        _movie(1, 'B'),
        _movie(2, 'A'),
        _movie(3, 'B - 2001'),
        _movie(4, 'C'),
      ], _categories);
      expect(works.map((work) => work.titleKey), ['b', 'a', 'c']);
    });
  });

  group('groupSeries', () {
    test('groups series with the rules of the movies', () {
      final works = groupSeries([
        _series(1, 'FR| La Maison - 2019', category: '1'),
        _series(2, 'EN| La Maison (2020)', category: '2'),
        _series(3, 'La Maison - 2024'),
        _series(4, 'XXX| La Maison'),
      ], _categories);
      expect(_keys(works), ['la maison|2019', 'la maison|2024']);
      expect(works.first.kind, CatalogKind.series);
      expect(_ids(works.first), [1, 2]);
    });

    test('takes the genres, the summary and the date of its versions', () {
      final work = groupSeries([
        _series(1, 'La Maison', category: '1', plot: ' ', genre: 'Inconnu'),
        _series(
          2,
          'La Maison',
          category: '2',
          plot: ' Une maison. ',
          genre: 'Drame, Policier',
          updated: 7,
          cover: 'a.jpg',
        ),
        _series(
          3,
          'La Maison',
          category: '6',
          plot: 'Ein Haus.',
          genre: 'Komödie',
        ),
      ], _categories).single;
      expect(work.genres, {Genre.drama, Genre.crime});
      expect(work.plot, 'Une maison.');
      expect(work.addedAt, DateTime.utc(2026, 1, 7));
      expect(work.poster, Uri.parse('https://img.example/a.jpg'));
      expect(work.versions.first.extension, isNull);
    });

    test('gives a series without a genre or a summary none', () {
      final work = groupSeries([_series(1, 'La Maison')], _categories).single;
      expect(work.genres, isEmpty);
      expect(work.plot, isNull);
    });
  });
}

MovieEntry _movie(
  int id,
  String name, {
  String? category,
  String? poster,
  int? added,
}) => MovieEntry(
  streamId: id,
  name: name,
  categoryId: category,
  poster: _uri(poster),
  addedAt: added == null ? null : DateTime.utc(2026, 1, added),
  containerExtension: 'mkv',
);

SeriesEntry _series(
  int id,
  String name, {
  String? category,
  String? cover,
  String? plot,
  String? genre,
  int? updated,
}) => SeriesEntry(
  seriesId: id,
  name: name,
  categoryId: category,
  cover: _uri(cover),
  plot: plot,
  genre: genre,
  updatedAt: updated == null ? null : DateTime.utc(2026, 1, updated),
);

Uri? _uri(String? poster) => poster == null
    ? null
    : Uri.parse(
        poster.startsWith('https:') ? poster : 'https://img.example/$poster',
      );

List<String> _keys(List<Work> works) => [
  for (final work in works) work.key.value,
];

List<int> _ids(Work work) => [for (final version in work.versions) version.id];
