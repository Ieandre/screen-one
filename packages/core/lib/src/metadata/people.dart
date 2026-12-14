import 'package:screen_one_core/src/catalog/catalog_entries.dart';

/// How the metadata source says a person is to be named: an actress, an
/// actor, or, when it does not say, a neutral word (« Interprétation »).
enum PersonGender {
  /// « Actrice », « Réalisatrice », « Créatrice ».
  female,

  /// « Acteur », « Réalisateur », « Créateur ».
  male,

  /// « Interprétation », « Réalisation », « Création ».
  unknown,
}

/// What a person did for a title, in the order the search says them.
enum PersonRole {
  /// Directed a movie or episodes of a series.
  directing,

  /// Created a series.
  creating,

  /// Played in it.
  acting,
}

/// A person the metadata source finds by their name: an actress, a
/// director…
typedef PersonSummary = ({
  int id,
  String name,
  Uri? photo,
  PersonGender gender,
  double popularity,
});

/// A title a person took part in, as the metadata source knows it: its
/// kind and its identifier there, and what they did.
typedef PersonCredit = ({CatalogKind kind, int id, PersonRole role});
