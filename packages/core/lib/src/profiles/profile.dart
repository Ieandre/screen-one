import 'dart:math';

import 'package:freezed_annotation/freezed_annotation.dart';

part 'profile.freezed.dart';

/// The stable identifier of a profile: made once, at random, when the
/// profile is created, and kept whatever its name becomes (DECISIONS.md,
/// point 7).
extension type const ProfileId(String value);

/// What a child's profile shows: the titles rated for its age at most, by
/// the age rating of the device's country (DECISIONS.md, point 6).
///
/// Stored by its index: never reorder its values.
enum KidLimit {
  /// Not a child's profile: everything shows.
  none(null),

  /// « Jusqu'à 10 ans »: the titles rated 10 at most, and the channels of
  /// the genre Jeunesse.
  upTo10(10),

  /// « Jusqu'à 12 ans »: the titles rated 12 at most, and every channel but
  /// those for adults.
  upTo12(12);

  new(this.maxAge);

  /// The oldest age rating shown; null when every title shows.
  final int? maxAge;

  /// A child's profile.
  bool get isKid => maxAge != null;
}

/// A profile: a person who watches, with its own progress, « Ma liste » and
/// « Récentes » (DECISIONS.md, point 6).
@freezed
abstract class Profile with _$Profile {
  /// Creates a profile.
  const factory({
    /// Its stable identifier.
    required ProfileId id,

    /// Its name: 14 characters at most, capitalized ([profileNameOf]).
    required String name,

    /// The index of the color of its avatar, from 0 to 7.
    required int color,

    /// When it was created: the profiles show in that order.
    required DateTime createdAt,

    /// When its name, color or limit last changed.
    required DateTime modifiedAt,

    /// What it shows, for a child.
    @Default(KidLimit.none) KidLimit kid,

    /// When it was last chosen: « Qui regarde ? » selects it first, and the
    /// app opens on it when it alone exists.
    DateTime? chosenAt,
  }) = _Profile;
}

/// A new identifier of a profile: 16 random bytes, in hexadecimal, from
/// [random] (a secure one by default).
ProfileId newProfileId([Random? random]) {
  final bytes = random ?? Random.secure();
  return ProfileId(
    [
      for (var i = 0; i < 16; i++)
        bytes.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ].join(),
  );
}

/// The most profiles a device keeps.
const int maxProfiles = 6;

/// The most characters in the name of a profile.
const int profileNameMaxLength = 14;

/// How many colors the avatars have.
const int profileColorCount = 8;

/// [typed] as the name of a profile shows: a capital at its start and after
/// each space or hyphen, as the keyboard on screen types in small letters.
String profileNameOf(String typed) {
  final name = StringBuffer();
  var capital = true;
  for (final character in typed.split('')) {
    name.write(capital ? character.toUpperCase() : character);
    capital = character == ' ' || character == '-';
  }
  return '$name';
}

/// Why a name cannot be given to a profile.
enum ProfileNameProblem {
  /// Nothing but spaces.
  empty,

  /// Longer than [profileNameMaxLength].
  tooLong,

  /// Another profile has it, whatever the case.
  taken,
}

/// What is wrong with [name] for the profile [id] (a new one when null),
/// among [profiles]; null when nothing is.
ProfileNameProblem? profileNameProblem(
  String name,
  List<Profile> profiles, {
  ProfileId? id,
}) {
  final trimmed = name.trim();
  if (trimmed.isEmpty) return ProfileNameProblem.empty;
  if (trimmed.length > profileNameMaxLength) return ProfileNameProblem.tooLong;
  final lower = trimmed.toLowerCase();
  final taken = profiles.any(
    (profile) => profile.id != id && profile.name.toLowerCase() == lower,
  );
  return taken ? ProfileNameProblem.taken : null;
}

/// The color of a new profile among [profiles]: the first no profile has,
/// else the first.
int newProfileColor(List<Profile> profiles) {
  final used = {for (final profile in profiles) profile.color};
  for (var color = 0; color < profileColorCount; color++) {
    if (!used.contains(color)) return color;
  }
  return 0;
}
