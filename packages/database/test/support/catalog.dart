import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_database/screen_one_database.dart';

// Every value below is invented for the tests.

/// The source of most tests.
const source = SourceId('source-1');

/// The time the clock of the tests gives.
final now = DateTime.utc(2026, 12, 9, 12);

/// A time in December 2026, on [day] at noon.
DateTime december(int day) => DateTime.utc(2026, 12, day, 12);

/// Live channels: news, then sports.
final channels = [
  LiveEntry(
    streamId: 101,
    name: 'FR| TF1 HD',
    categoryId: '1',
    number: 1,
    logo: Uri.parse('http://img.example.net/tf1.png'),
    guideId: 'TF1.fr',
    addedAt: december(1),
    archiveDays: 7,
  ),
  const LiveEntry(streamId: 102, name: 'FR| France 2', categoryId: '1'),
  const LiveEntry(streamId: 103, name: 'FR| Équipe 21', categoryId: '2'),
];

/// Movies, the last added being "Élève modèle".
final movies = [
  MovieEntry(
    streamId: 201,
    name: 'Dune (2021)',
    categoryId: '10',
    poster: Uri.parse('http://img.example.net/dune.jpg'),
    rating: 7.9,
    addedAt: december(2),
    containerExtension: 'mkv',
  ),
  MovieEntry(
    streamId: 202,
    name: 'Élève modèle',
    categoryId: '10',
    addedAt: december(5),
  ),
  const MovieEntry(streamId: 203, name: 'The Spider Story', categoryId: '11'),
  MovieEntry(
    streamId: 204,
    name: 'Spider-Man',
    categoryId: '11',
    addedAt: december(3),
  ),
];

/// Series, the last updated being "Les Revenants".
final series = [
  SeriesEntry(
    seriesId: 301,
    name: 'Les Revenants',
    categoryId: '20',
    cover: Uri.parse('http://img.example.net/revenants.jpg'),
    genre: 'Drame',
    releaseDate: DateTime.utc(2012, 11, 26),
    rating: 8.1,
    updatedAt: december(4),
  ),
  SeriesEntry(
    seriesId: 302,
    name: 'Spider Tales',
    categoryId: '20',
    updatedAt: december(1),
  ),
];

/// The categories of every part, in the provider's order.
const categories = [
  CatalogCategory(id: '1', name: 'News', kind: CatalogKind.live),
  CatalogCategory(id: '2', name: 'Sports', kind: CatalogKind.live),
  CatalogCategory(id: '10', name: 'Drama', kind: CatalogKind.movie),
  CatalogCategory(id: '11', name: 'Action', kind: CatalogKind.movie),
  CatalogCategory(id: '20', name: 'French series', kind: CatalogKind.series),
];

/// Begins an import into [database], at [time] ([now] by default).
Future<CatalogImport> beginImport(
  ScreenOneDatabase database, {
  SourceId of = source,
  DateTime? time,
}) =>
    CatalogImport.begin(database, source: of, clock: ManualClock(time ?? now));

/// Imports [channels], [movies] and [series] with their categories.
Future<void> importAll(
  ScreenOneDatabase database, {
  SourceId of = source,
}) async {
  final import = await beginImport(database, of: of);
  for (final kind in CatalogKind.values) {
    import.addCategories(kind, categories);
  }
  await import.addLiveChannels(Stream.fromIterable(channels));
  await import.addMovies(Stream.fromIterable(movies));
  await import.addSeries(Stream.fromIterable(series));
  await import.commit();
}
