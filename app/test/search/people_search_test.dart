import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one/search/data/people_search.dart';
import 'package:screen_one_core/screen_one_core.dart';

import '../support/search.dart';
import '../support/titles.dart';

const PersonSummary _maren = (
  id: 1,
  name: 'Maren Ostby',
  photo: null,
  gender: PersonGender.female,
  popularity: 9,
);

const PersonSummary _marek = (
  id: 2,
  name: 'Marek Lind',
  photo: null,
  gender: PersonGender.male,
  popularity: 5,
);

const PersonSummary _nobody = (
  id: 3,
  name: 'Mara Nobody',
  photo: null,
  gender: PersonGender.unknown,
  popularity: 1,
);

CatalogTitle _matched(Work work, int id) => CatalogTitle(
  work: work,
  metadata: TitleSummary(id: id, kind: work.kind, title: work.title),
);

void main() {
  late FakeMetadata metadata;
  late MatchedTitles titles;
  late PeopleSearch search;
  final scope = SearchScope(
    now: titleNow,
    source: titleSource.id,
    metadata: french,
  );

  setUp(() {
    metadata = FakeMetadata()..people = [_maren, _marek, _nobody];
    titles = MatchedTitles()
      ..kept.addAll([
        _matched(voyage, 1001),
        _matched(route, 2002),
        _matched(neighbours, 3003),
      ]);
    metadata.credited
      ..[1] = [
        (kind: CatalogKind.movie, id: 1001, role: PersonRole.directing),
        (kind: CatalogKind.movie, id: 1001, role: PersonRole.acting),
        (kind: CatalogKind.series, id: 3003, role: PersonRole.acting),
        // Not in the catalog: it says nothing of her.
        (kind: CatalogKind.series, id: 9999, role: PersonRole.creating),
      ]
      ..[2] = [(kind: CatalogKind.movie, id: 2002, role: PersonRole.acting)]
      ..[3] = [(kind: CatalogKind.movie, id: 8888, role: PersonRole.acting)];
    search = PeopleSearch(metadata, titles);
  });

  test('finds the people with titles in the catalog, and what they did for '
      'them', () async {
    final found = await search.find(SearchText('mare'), 'Mare', scope);

    expect(
      [for (final person in found) person.person.name],
      ['Maren Ostby', 'Marek Lind'],
    );
    final maren = found.first;
    expect(maren.roles, {PersonRole.directing, PersonRole.acting});
    expect([for (final title in maren.films) title.work], [voyage]);
    expect([for (final title in maren.series) title.work], [neighbours]);
    expect(maren.score, greaterThan(0));
    expect(metadata.peopleAsked, ['Mare']);
    // One question for each kind, for all the people.
    expect(titles.asked, hasLength(2));
  });

  test('asks the metadata source once for the same letters', () async {
    await search.find(SearchText('mare'), 'Mare', scope);
    await search.find(SearchText('MARE'), 'MARE', scope);

    expect(metadata.peopleAsked, ['Mare']);
  });

  test('looks for nobody with too few letters, or without a source', () async {
    expect(await search.find(SearchText('ma'), 'ma', scope), isEmpty);
    expect(
      await search.find(SearchText('mare'), 'mare', SearchScope(now: titleNow)),
      isEmpty,
    );
    expect(metadata.peopleAsked, isEmpty);
  });

  test('finds nobody when the metadata source fails', () async {
    final failing = PeopleSearch(_Failing(), titles);

    expect(await failing.find(SearchText('mare'), 'mare', scope), isEmpty);
  });
}

/// A metadata source that cannot be reached.
final class _Failing implements MetadataService {
  @override
  Future<int?> imdbId(CatalogKind kind, int id) =>
      Future.error(const MetadataFailure.unreachable());

  @override
  bool get isAvailable => true;

  @override
  Future<List<PersonSummary>> searchPeople(
    String name, {
    required MetadataLanguage language,
  }) => Future.error(const MetadataFailure.unreachable());

  @override
  Future<List<PersonCredit>> credits(
    int personId, {
    required MetadataLanguage language,
  }) => Future.error(const MetadataFailure.unreachable());

  @override
  Future<String?> certification(
    CatalogKind kind,
    int id, {
    required String country,
  }) => Future.error(const MetadataFailure.unreachable());

  @override
  Future<TitleDetails> details(
    CatalogKind kind,
    int id, {
    required MetadataLanguage language,
  }) => Future.error(const MetadataFailure.unreachable());

  @override
  Future<SeasonDetails> season(
    int seriesId,
    int season, {
    required MetadataLanguage language,
  }) => Future.error(const MetadataFailure.unreachable());

  @override
  Future<List<TitleSummary>> search(
    CatalogKind kind,
    String title, {
    required MetadataLanguage language,
    int? year,
  }) => Future.error(const MetadataFailure.unreachable());

  @override
  Future<List<TitleSummary>> trending(
    CatalogKind kind, {
    required MetadataLanguage language,
    int page = 1,
  }) => Future.error(const MetadataFailure.unreachable());
}
