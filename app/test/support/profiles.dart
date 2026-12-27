import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:screen_one/app_services.dart';
import 'package:screen_one/profiles/state/profile_list.dart';
import 'package:screen_one_core/screen_one_core.dart';

/// When the profiles of the tests were made.
final DateTime profilesMadeAt = DateTime.utc(2026, 12, 1, 20);

/// A grown-up's profile.
final Profile camille = Profile(
  id: const ProfileId('camille'),
  name: 'Camille',
  color: 0,
  createdAt: profilesMadeAt,
  modifiedAt: profilesMadeAt,
);

/// Another grown-up's profile.
final Profile sam = Profile(
  id: const ProfileId('sam'),
  name: 'Sam',
  color: 3,
  createdAt: profilesMadeAt.add(const Duration(minutes: 1)),
  modifiedAt: profilesMadeAt.add(const Duration(minutes: 1)),
);

/// A child's profile, up to 10.
final Profile leo = Profile(
  id: const ProfileId('leo'),
  name: 'Léo',
  color: 4,
  kid: KidLimit.upTo10,
  createdAt: profilesMadeAt.add(const Duration(minutes: 2)),
  modifiedAt: profilesMadeAt.add(const Duration(minutes: 2)),
);

/// The profiles of the device, kept in memory.
final class MemoryProfiles implements ProfileRepository {
  /// The profiles [kept], in the order they were made.
  new([List<Profile> kept = const []]) : kept = [...kept];

  /// The profiles kept.
  final List<Profile> kept;

  /// The profiles deleted, by their id.
  final deleted = <ProfileId>[];

  @override
  Future<List<Profile>> profiles() async => [...kept];

  @override
  Future<void> save(Profile profile) async {
    final index = kept.indexWhere((it) => it.id == profile.id);
    if (index < 0) {
      kept.add(profile);
    } else {
      kept[index] = profile;
    }
  }

  @override
  Future<void> delete(ProfileId id, {required DateTime at}) async {
    kept.removeWhere((it) => it.id == id);
    deleted.add(id);
  }

  @override
  Future<void> chosen(ProfileId id, {required DateTime at}) async {
    final index = kept.indexWhere((it) => it.id == id);
    if (index >= 0) kept[index] = kept[index].copyWith(chosenAt: at);
  }
}

/// The parental code, kept in memory.
final class MemoryParentalVault implements ParentalVault {
  /// A vault with [code], if any, and the contents for adults [adults].
  new({this.code, this.adults = false});

  /// The code kept.
  String? code;

  /// Whether the contents for adults show.
  bool adults;

  /// The failure the next reads throw, if any.
  VaultFailure? readFailure;

  /// The failure the next writes throw, if any.
  VaultFailure? writeFailure;

  @override
  Future<bool> hasCode() async {
    if (readFailure case final failure?) throw failure;
    return code != null;
  }

  @override
  Future<bool> isCode(String code) async {
    if (readFailure case final failure?) throw failure;
    return this.code == code;
  }

  @override
  Future<void> keepCode(String code) async {
    if (writeFailure case final failure?) throw failure;
    this.code = code;
  }

  @override
  Future<bool> showsAdults() async {
    if (readFailure case final failure?) throw failure;
    return adults;
  }

  @override
  Future<void> showAdults({required bool shown}) async {
    if (writeFailure case final failure?) throw failure;
    adults = shown;
  }
}

/// The age ratings of the titles, kept in memory.
final class MemoryAgeRatings implements AgeRatingRepository {
  /// The ratings kept, by kind, title and country.
  final ages = <(CatalogKind, int, String), int?>{};

  /// The titles still to rate, by country.
  final toRate = <String, List<({CatalogKind kind, int id})>>{};

  @override
  Future<void> save(
    CatalogKind kind,
    int id,
    String country, {
    required int? age,
    required DateTime at,
  }) async {
    ages[(kind, id, country)] = age;
    toRate[country]?.removeWhere((it) => it.kind == kind && it.id == id);
  }

  @override
  Future<List<({CatalogKind kind, int id})>> unrated(
    SourceId source,
    String country, {
    required Set<String> languages,
    required DateTime retryBefore,
    int limit = 50,
  }) async => [...?toRate[country]?.take(limit)];
}

/// The profiles of the device in memory: [profiles], Camille's alone
/// unless told; the parental code in [vault], none unless told.
List<Override> profiled({
  MemoryProfiles? profiles,
  MemoryParentalVault? vault,
  MemoryAgeRatings? ratings,
}) => [
  profileRepositoryProvider.overrideWith(
    (ref) async => profiles ?? MemoryProfiles([camille]),
  ),
  parentalVaultProvider.overrideWithValue(vault ?? MemoryParentalVault()),
  ageRatingRepositoryProvider.overrideWith(
    (ref) async => ratings ?? MemoryAgeRatings(),
  ),
];
