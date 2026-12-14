import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_metadata/src/tmdb_images.dart';
import 'package:screen_one_metadata/src/tmdb_json.dart';

/// The jobs of the crew that the search shows: directing a movie or
/// episodes, creating a series.
const Map<String, PersonRole> _jobs = {
  'Director': PersonRole.directing,
  'Creator': PersonRole.creating,
};

/// What the cast plays when the person appears as themselves: a talk show,
/// a ceremony, a documentary about them. Such appearances are not roles.
final _self = RegExp(
  r'^\s*(self|himself|herself|themselves|themself)\b',
  caseSensitive: false,
);

/// Reads the `results` of a search of people, the most known first.
///
/// Throws [MetadataUnreadable] when [json] has no results. People without
/// an id or a name are left out, and so are those for adults.
List<PersonSummary> parsePeople(Map<String, Object?> json) {
  final results = json['results'];
  if (results is! List) {
    throw const MetadataFailure.unreadable(
      'people: the answer has no results.',
    );
  }
  return [
    for (final person in readObjects(results))
      if (person['adult'] != true)
        if ((readInt(person['id']), readText(person['name'])) case (
          final id?,
          final name?,
        ))
          (
            id: id,
            name: name,
            photo: tmdbImage(person['profile_path'], TmdbImageSize.profile),
            gender: switch (readInt(person['gender'])) {
              1 => PersonGender.female,
              2 => PersonGender.male,
              _ => PersonGender.unknown,
            },
            popularity: readDouble(person['popularity']) ?? 0,
          ),
  ];
}

/// Reads the `combined_credits` of a person: the movies and series they
/// played in, directed or created, each role once.
///
/// Appearances as themselves, titles for adults and entries without an id
/// or a known kind are left out.
List<PersonCredit> parseCredits(Map<String, Object?> json) {
  final credits = <PersonCredit>{};
  void add(Map<String, Object?> entry, PersonRole role) {
    final id = readInt(entry['id']);
    final kind = switch (readText(entry['media_type'])) {
      'movie' => CatalogKind.movie,
      'tv' => CatalogKind.series,
      _ => null,
    };
    if (id == null || kind == null || entry['adult'] == true) return;
    credits.add((kind: kind, id: id, role: role));
  }

  for (final entry in readObjects(json['crew'])) {
    if (_jobs[readText(entry['job'])] case final role?) add(entry, role);
  }
  for (final entry in readObjects(json['cast'])) {
    if (_self.hasMatch(readText(entry['character']) ?? '')) continue;
    add(entry, PersonRole.acting);
  }
  return credits.toList();
}
