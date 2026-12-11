import 'package:screen_one_core/screen_one_core.dart';

/// The language of the interface in the tests.
const french = MetadataLanguage(language: 'fr', country: 'FR');

/// The source of the tests.
const titleSource = SourceId('source-1');

/// A movie of the catalog, in French lists, with one version [id].
Work movieWork(
  String title, {
  int? year,
  int id = 1,
  int added = 1,
  CatalogKind kind = CatalogKind.movie,
  Uri? backdrop,
}) {
  final key = title.toLowerCase();
  return Work(
    key: WorkKey('$key|${year ?? ''}'),
    kind: kind,
    title: title,
    titleKey: key,
    year: year,
    addedAt: DateTime.utc(2026, 1, added),
    languages: const {'fr'},
    poster: Uri.parse('https://pictures.example/$key.jpg'),
    backdrop: backdrop,
    versions: [
      WorkVersion(
        id: id,
        tags: const VersionTags(language: 'fr'),
        extension: 'mkv',
      ),
    ],
  );
}

/// What the metadata source says of the title [id].
TitleSummary titleSummary(
  int id,
  String title, {
  CatalogKind kind = CatalogKind.movie,
  int? year,
  String? originalTitle,
  double popularity = 10,
  double? vote,
  int votes = 0,
}) => TitleSummary(
  id: id,
  kind: kind,
  title: title,
  originalTitle: originalTitle,
  releaseDate: year == null ? null : DateTime.utc(year, 6),
  popularity: popularity,
  voteAverage: vote,
  voteCount: votes,
  backdrop: Uri.parse('https://metadata.example/$id.jpg'),
  overview: 'Le résumé de $title.',
);

/// A metadata source that answers what it is given, and says what it was
/// asked.
final class FakeMetadata implements MetadataService {
  /// A source that answers [searches] by title, then without a year
  /// [withoutYear], [details] by identifier, and [trends].
  new({
    this.searches = const {},
    this.withoutYear = const {},
    this.details_ = const {},
    this.trends = const {},
    this.available = true,
  });

  /// The results of a search by title, with the year.
  final Map<String, List<TitleSummary>> searches;

  /// The results of a search by title, without the year.
  final Map<String, List<TitleSummary>> withoutYear;

  /// The details, by identifier.
  final Map<int, TitleDetails> details_;

  /// The trends, by kind.
  final Map<CatalogKind, List<TitleSummary>> trends;

  /// Whether it can be asked.
  bool available;

  /// What it fails with, once, if set.
  MetadataFailure? failure;

  /// What it was asked, in words.
  final asked = <String>[];

  void _ask(String request) {
    asked.add(request);
    final failure = this.failure;
    if (failure != null) {
      this.failure = null;
      throw failure;
    }
  }

  @override
  bool get isAvailable => available;

  @override
  Future<List<TitleSummary>> search(
    CatalogKind kind,
    String title, {
    required MetadataLanguage language,
    int? year,
  }) async {
    _ask('search $title ${year ?? '-'}');
    return (year == null ? withoutYear[title] : searches[title]) ?? const [];
  }

  @override
  Future<TitleDetails> details(
    CatalogKind kind,
    int id, {
    required MetadataLanguage language,
  }) async {
    _ask('details $id');
    return details_[id] ?? (throw const MetadataFailure.notFound());
  }

  @override
  Future<SeasonDetails> season(
    int seriesId,
    int season, {
    required MetadataLanguage language,
  }) async {
    _ask('season $seriesId $season');
    return SeasonDetails(number: season);
  }

  @override
  Future<List<TitleSummary>> trending(
    CatalogKind kind, {
    required MetadataLanguage language,
    int page = 1,
  }) async {
    _ask('trending ${kind.name} $page');
    return page == 1 ? trends[kind] ?? const [] : const [];
  }
}
