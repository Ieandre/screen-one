import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_sources/screen_one_sources.dart';
import 'package:test/test.dart';

// Every value below is invented for the tests.
PlaylistEntry _entry(
  String name,
  String url, {
  CatalogKind kind = CatalogKind.live,
  String? group,
  Map<String, String> headers = const {},
}) => PlaylistEntry(
  name: name,
  url: Uri.parse(url),
  kind: kind,
  group: group,
  headers: headers,
);

const _server = 'http://tv.example.net:8080';

void main() {
  group('the address of a video', () {
    (String, String, String) split(String url) {
      final (place, file) = splitAddress(Uri.parse(url));
      expect(place.address(file), Uri.parse(url), reason: 'joined again');
      return (place.before, file, place.after);
    }

    test('leaves only the name of its file out of its place', () {
      expect(split('$_server/live/alice/s3cret/101.ts'), (
        '$_server/live/alice/s3cret/',
        '101.ts',
        '',
      ));
      expect(split('$_server/alice/s3cret/101'), (
        '$_server/alice/s3cret/',
        '101',
        '',
      ));
      expect(split('$_server/films/Dune.2021.mkv?token=a/b'), (
        '$_server/films/',
        'Dune.2021.mkv',
        '?token=a/b',
      ));
    });

    test('is its place, whole, when it may end with a secret', () {
      for (final url in [
        '$_server/play/s3cret',
        '$_server/play/a1b2c3d4e5f6a7b8c9d0e1f2.m3u8',
        '$_server/live.php?id=12&token=s3cret',
        _server,
        '$_server/',
      ]) {
        expect(split(url), (url, '', ''), reason: url);
      }
    });

    test('ends at the first mark, query or fragment', () {
      expect(split('$_server/a/1.ts#b?c'), ('$_server/a/', '1.ts', '#b?c'));
    });

    test('never shows', () {
      final (place, _) = splitAddress(Uri.parse('$_server/alice/s3cret/1.ts'));
      expect('$place', isNot(contains('s3cret')));
    });
  });

  group('the name of an episode', () {
    test('tells its series, its season, its number and its title', () {
      for (final (name, series, season, number, title) in [
        ('Dark S01 E02', 'Dark', 1, 2, null),
        ('Dark S01E02', 'Dark', 1, 2, null),
        ('FR| Dark - S1.EP2 - Mensonges', 'FR| Dark', 1, 2, 'Mensonges'),
        ('Dark (2017) (S02 E08)', 'Dark (2017)', 2, 8, null),
        ('Dark Saison 1 Épisode 3', 'Dark', 1, 3, null),
        ('Dark - Season 1, Episode 3: Past', 'Dark', 1, 3, 'Past'),
        ('Dark 1x03', 'Dark', 1, 3, null),
        ('Dark_S01E02', 'Dark', 1, 2, null),
        ('Les Saisons Saison 2 Episode 4', 'Les Saisons', 2, 4, null),
        ('One Piece S01 E1071', 'One Piece', 1, 1071, null),
      ]) {
        expect(readEpisodeName(name), (
          series: series,
          season: season,
          number: number,
          title: title,
        ), reason: name);
      }
    });

    test('is not read in the name of a movie', () {
      for (final name in [
        'Dune (2021)',
        'S01 E02',
        '1917',
        'Film 1920x1080',
        'Café1x02',
        '1,12x345',
        'As1 E2',
      ]) {
        expect(readEpisodeName(name), isNull, reason: name);
      }
    });
  });

  test('sorts channels, movies and series, with their categories', () {
    final catalog = PlaylistCatalog();
    final videos = [
      _entry('TF1', '$_server/live/a/b/1.ts', group: 'TNT;General'),
      _entry('Dune', '$_server/movie/a/b/2.mkv', kind: CatalogKind.movie),
      _entry(
        'Dark S01 E01',
        '$_server/series/a/b/3.mkv',
        kind: CatalogKind.series,
        group: 'VF',
      ),
      // The kind guessed from the address says a movie: the name knows better.
      _entry(
        'Dark S01 E02',
        '$_server/files/4.mkv',
        kind: CatalogKind.movie,
        group: 'VF',
      ),
      _entry(
        'Dark S01 E01',
        '$_server/series/a/b/5.mkv',
        kind: CatalogKind.series,
        group: 'VOSTFR',
      ),
      _entry(
        'Making of',
        '$_server/series/a/b/6.mkv',
        kind: CatalogKind.series,
      ),
    ].map(catalog.add).toList();

    expect((videos[0] as ListedChannel).entry.categoryId, 'TNT');
    expect((videos[1] as ListedMovie).entry.containerExtension, 'mkv');
    final [french, second, subtitled] = videos
        .whereType<ListedEpisode>()
        .toList();
    expect(second.seriesId, french.seriesId);
    expect(second.episode.number, 2);
    expect(subtitled.seriesId, isNot(french.seriesId));
    expect((videos[5] as ListedMovie).entry.name, 'Making of');
    expect(
      [for (final series in catalog.series) (series.name, series.categoryId)],
      [('Dark', 'VF'), ('Dark', 'VOSTFR')],
    );
    expect(
      [for (final one in catalog.categories(CatalogKind.series)) one.name],
      ['VF', 'VOSTFR'],
    );
    expect(catalog.categories(CatalogKind.movie), isEmpty);
  });

  test('keeps the identifiers when the address or the password changes', () {
    int idOf(String url) => (PlaylistCatalog().add(
      _entry('TF1', url),
    ) as ListedChannel).entry.streamId;

    final id = idOf('$_server/live/alice/s3cret/1.ts');
    expect(idOf('https://new.example.org/live/alice/n3w/1.ts'), id);
    expect(idOf('$_server/live/alice/s3cret/2.ts'), isNot(id));
  });

  test('tells apart the entries listed twice', () {
    final catalog = PlaylistCatalog();
    final ids = {
      for (var i = 0; i < 3; i++)
        (catalog.add(
          _entry('TF1', '$_server/1.ts'),
        ) as ListedChannel).entry.streamId,
    };
    expect(ids, hasLength(3));
  });

  test('shares the places, and keeps the numbers of those known', () {
    final (kept, _) = splitAddress(Uri.parse('$_server/live/a/b/1.ts'));
    const gone = VideoPlace(before: 'http://old.example.net/');
    final catalog = PlaylistCatalog(known: {3: gone, 7: kept});

    int placeOf(PlaylistEntry entry) =>
        (catalog.add(entry) as ListedChannel).spot.place;

    expect(placeOf(_entry('A', '$_server/live/a/b/1.ts')), 7);
    expect(placeOf(_entry('B', '$_server/live/a/b/2.ts')), 7);
    expect(placeOf(_entry('C', '$_server/other/3.ts')), 8);
    // Same address, but with a header: another place.
    expect(
      placeOf(
        _entry('D', '$_server/other/4.ts', headers: {'Referer': 'http://r'}),
      ),
      9,
    );
    expect(catalog.places.keys, unorderedEquals([3, 7, 8, 9]));
    expect(catalog.usedPlaces.keys, unorderedEquals([7, 8, 9]));
  });
}
