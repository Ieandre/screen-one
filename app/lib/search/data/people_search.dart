import 'package:logging/logging.dart';
import 'package:screen_one_core/screen_one_core.dart';

final _log = Logger('PeopleSearch');

/// A person found, with the titles of the catalog they took part in, the
/// most popular first, and what they did for them.
typedef PersonFound = ({
  PersonSummary person,
  Set<PersonRole> roles,
  List<CatalogTitle> films,
  List<CatalogTitle> series,
  int score,
});

/// Letters typed from which people are looked for: the metadata source
/// finds too many with fewer.
const peopleQueryLength = 3;

/// The search of the actors and directors (`Recherche.dc.html`): the
/// people the metadata source finds by their name, then their filmography
/// crossed with the titles of the catalog already matched with it. Only
/// those with a title of the catalog are kept.
///
/// What the metadata source answers is kept while the app runs, a few
/// dozens of names and people at most: typing the same letters again asks
/// nothing.
final class PeopleSearch {
  /// The search of the people of [_metadata], crossed with the titles of
  /// [_titles].
  new(this._metadata, this._titles);

  final MetadataService _metadata;
  final TitleSearchRepository _titles;

  /// The people looked at for each search: the best known.
  static const _looked = 8;

  /// Searches and filmographies kept, the last used last.
  static const _kept = 64;

  final _found = <String, List<PersonSummary>>{};
  final _credits = <int, List<PersonCredit>>{};

  /// The people [query] finds, as typed ([typed]), with their titles of
  /// the catalog of [scope]; nothing when the metadata source cannot be
  /// reached, which is logged.
  Future<List<PersonFound>> find(
    SearchText query,
    String typed,
    SearchScope scope,
  ) async {
    final source = scope.source;
    if (source == null ||
        !_metadata.isAvailable ||
        query.joined.length < peopleQueryLength) {
      return const [];
    }
    try {
      final people = (await _peopleNamed(
        query,
        typed,
        scope.metadata,
      )).take(_looked).toList();
      final lists = await Future.wait([
        for (final person in people) _creditsOf(person.id, scope.metadata),
      ]);
      final credits = {
        for (final (index, person) in people.indexed) person.id: lists[index],
      };
      final matched = <CatalogKind, Map<int, CatalogTitle>>{};
      for (final kind in [CatalogKind.movie, CatalogKind.series]) {
        final ids = {
          for (final list in credits.values)
            for (final credit in list)
              if (credit.kind == kind) credit.id,
        };
        if (ids.isEmpty) continue;
        final titles = await _titles.matched(
          source,
          kind,
          ids,
          languages: scope.languages[kind] ?? const {},
          metadata: scope.metadata,
          ages: scope.ages,
        );
        // A title held twice by the catalog: its most popular work.
        final byId = matched[kind] = {};
        for (final title in titles) {
          if (title.metadata case final metadata?) {
            byId.putIfAbsent(metadata.id, () => title);
          }
        }
      }
      // What each person did for the titles of the catalog, in the order
      // of the catalog: the most popular first.
      PersonFound foundOf(PersonSummary person, int score) {
        final mine = credits[person.id] ?? const [];
        final roles = <PersonRole>{};
        List<CatalogTitle> titlesOf(CatalogKind kind) {
          final ids = <int>{};
          for (final credit in mine) {
            if (credit.kind != kind) continue;
            if (matched[kind]?.containsKey(credit.id) ?? false) {
              ids.add(credit.id);
              roles.add(credit.role);
            }
          }
          return [
            for (final MapEntry(:key, :value)
                in (matched[kind] ?? const <int, CatalogTitle>{}).entries)
              if (ids.contains(key)) value,
          ];
        }

        final films = titlesOf(CatalogKind.movie);
        final series = titlesOf(CatalogKind.series);
        return (
          person: person,
          roles: roles,
          films: films,
          series: series,
          score: score,
        );
      }

      final all = {for (final person in people) person.id: foundOf(person, 0)};
      return [
        for (final (:person, :score, titles: _) in rankPeople(
          query,
          people,
          titles: {
            for (final MapEntry(:key, :value) in all.entries)
              key: value.films.length + value.series.length,
          },
        ))
          foundOf(person, score),
      ];
    } on MetadataFailure catch (failure) {
      _log.info('No people found: $failure');
      return const [];
    }
  }

  Future<List<PersonSummary>> _peopleNamed(
    SearchText query,
    String typed,
    MetadataLanguage language,
  ) async {
    final key = '${language.language}:${query.words.join(' ')}';
    final kept = _found.remove(key);
    final people =
        kept ?? await _metadata.searchPeople(typed, language: language);
    _keep(_found, key, people);
    return people;
  }

  Future<List<PersonCredit>> _creditsOf(
    int person,
    MetadataLanguage language,
  ) async {
    final kept = _credits.remove(person);
    final credits = kept ?? await _metadata.credits(person, language: language);
    _keep(_credits, person, credits);
    return credits;
  }

  static void _keep<K, V>(Map<K, V> kept, K key, V value) {
    kept[key] = value;
    if (kept.length > _kept) kept.remove(kept.keys.first);
  }
}
