import 'package:logging/logging.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/profiles/data/secure_parental_vault.dart';
import 'package:screen_one/titles/state/title_source.dart';
import 'package:screen_one_core/screen_one_core.dart';

part 'profile_list.g.dart';

final _log = Logger('Profiles');

/// The profiles of the device, the first created first.
@Riverpod(keepAlive: true)
class ProfileList extends _$ProfileList {
  Future<Profile?>? _making;

  @override
  Future<List<Profile>> build() async =>
      await (await ref.watch(profileRepositoryProvider.future)).profiles();

  /// Keeps [profile]: a new one, or one changed.
  Future<void> save(Profile profile) =>
      _change((profiles) => profiles.save(profile));

  /// Makes the profile [name], its avatar in [color], a child's when
  /// [kid] says so.
  Future<void> add({
    required String name,
    required int color,
    required KidLimit kid,
  }) {
    final now = ref.read(clockProvider).now();
    return save(
      Profile(
        id: newProfileId(),
        name: name,
        color: color,
        kid: kid,
        createdAt: now,
        modifiedAt: now,
      ),
    );
  }

  /// Changes the name, the color and the age limit of [profile].
  Future<void> edit(
    Profile profile, {
    required String name,
    required int color,
    required KidLimit kid,
  }) => save(
    profile.copyWith(
      name: name,
      color: color,
      kid: kid,
      modifiedAt: ref.read(clockProvider).now(),
    ),
  );

  /// Deletes the profile [id], with what it kept.
  Future<void> delete(ProfileId id) => _change(
    (profiles) => profiles.delete(id, at: ref.read(clockProvider).now()),
  );

  /// The profile [id] watches from now on.
  Future<void> choose(ProfileId id) => _change(
    (profiles) => profiles.chosen(id, at: ref.read(clockProvider).now()),
  );

  /// Makes the first profile, named as the language of the app names it,
  /// if there is none yet: « Plus tard », or the opening of the app after a
  /// first launch left before. Returns it; null when one was there already.
  Future<Profile?> makeFirst() =>
      _making ??= _makeFirst().whenComplete(() => _making = null);

  Future<Profile?> _makeFirst() async {
    if ((await future).isNotEmpty) return null;
    final now = ref.read(clockProvider).now();
    final profile = Profile(
      id: newProfileId(),
      name: firstProfileName(ref),
      color: 0,
      createdAt: now,
      modifiedAt: now,
      chosenAt: now,
    );
    await save(profile);
    return profile;
  }

  Future<void> _change(
    Future<void> Function(ProfileRepository profiles) change,
  ) async {
    final repository = await ref.read(profileRepositoryProvider.future);
    await change(repository);
    final profiles = await repository.profiles();
    if (ref.mounted) state = AsyncData(profiles);
  }
}

/// The name of the first profile, in the language of the app: « Principal
/// ».
String firstProfileName(Ref ref) =>
    lookupAppLocalizations(ref.read(interfaceLocaleProvider)).profileMain;

/// The profile of [profiles] that watches: the one chosen last, else the
/// first one; null when there is none.
Profile? watchingOf(List<Profile> profiles) {
  Profile? watching;
  for (final profile in profiles) {
    final chosen = profile.chosenAt;
    final before = watching?.chosenAt;
    if (watching == null ||
        (chosen != null && (before == null || chosen.isAfter(before)))) {
      watching = profile;
    }
  }
  return watching;
}

/// The profile watching (`watchingOf`); null before the first one is
/// made.
@Riverpod(keepAlive: true)
Future<Profile?> currentProfile(Ref ref) async =>
    watchingOf(await ref.watch(profileListProvider.future));

/// The id of the profile watching, under which what each profile keeps is
/// kept: its progress, « Ma liste », its choices and « Récentes ».
///
/// The app makes the first profile before any of it is kept: « Plus tard »
/// at the first launch, or the opening of the app when there is none
/// (`startScreen`). Throws a [StateError] before.
@Riverpod(keepAlive: true)
Future<ProfileId> currentProfileId(Ref ref) async {
  final watching = watchingOf(await ref.watch(profileListProvider.future));
  if (watching == null) throw StateError('No profile yet');
  return watching.id;
}

/// The age limit of the profile watching: [KidLimit.none] for a grown-up's.
@Riverpod(keepAlive: true)
Future<KidLimit> currentKidLimit(Ref ref) async =>
    watchingOf(await ref.watch(profileListProvider.future))?.kid ??
    KidLimit.none;

/// The titles the profile watching may see: those rated for its age in
/// the country of the ratings, for a child's profile; null for a
/// grown-up's, who sees them all (DECISIONS.md, point 8).
@Riverpod(keepAlive: true)
Future<AgeLimit?> ageLimit(Ref ref) async {
  final maxAge = (await ref.watch(currentKidLimitProvider.future)).maxAge;
  if (maxAge == null) return null;
  return AgeLimit(
    maxAge: maxAge,
    country: ref.watch(metadataLanguageProvider).country,
  );
}

/// Where the parental code is kept, encrypted. Tests keep it in memory.
@Riverpod(keepAlive: true)
ParentalVault parentalVault(Ref ref) => const SecureParentalVault();

/// The parental code: whether one was made. One code for the whole device.
@Riverpod(keepAlive: true)
class ParentalCode extends _$ParentalCode {
  @override
  Future<bool> build() async {
    try {
      return await ref.watch(parentalVaultProvider).hasCode();
    } on VaultUnreadable catch (error) {
      // The keys of the device are lost: a new code is asked for.
      _log.warning('The parental code can no longer be read: $error');
      return false;
    }
  }

  /// Whether [code] is the parental code.
  Future<bool> isCode(String code) async {
    try {
      return await ref.read(parentalVaultProvider).isCode(code);
    } on VaultUnreadable catch (error) {
      _log.warning('The parental code can no longer be read: $error');
      return false;
    }
  }

  /// Keeps [code] as the parental code; false when the device could not.
  Future<bool> keep(String code) async {
    try {
      await ref.read(parentalVaultProvider).keepCode(code);
    } on VaultUnwritable catch (error) {
      _log.warning('The parental code could not be kept: $error');
      return false;
    }
    if (ref.mounted) state = const AsyncData(true);
    return true;
  }
}

/// Whether the contents for adults show, but on a child's profile: hidden
/// until the parental code shows them.
@Riverpod(keepAlive: true)
class AdultContent extends _$AdultContent {
  @override
  Future<bool> build() async {
    try {
      return await ref.watch(parentalVaultProvider).showsAdults();
    } on VaultUnreadable catch (error) {
      _log.warning('The choice of the adult content is lost: $error');
      return false;
    }
  }

  /// Shows the contents for adults, or hides them; false when the device
  /// could not keep it.
  Future<bool> show({required bool shown}) async {
    try {
      await ref.read(parentalVaultProvider).showAdults(shown: shown);
    } on VaultUnwritable catch (error) {
      _log.warning('The choice of the adult content was not kept: $error');
      return false;
    }
    if (ref.mounted) state = AsyncData(shown);
    return true;
  }
}

/// Which live channels a profile sees.
enum ChannelAccess {
  /// Every channel, but those for adults.
  all,

  /// Every channel, those for adults too: shown with the parental code.
  withAdults,

  /// The channels of the genre Jeunesse only: a child's profile up to 10.
  kidsOnly;

  /// Whether a channel of [genre] is seen.
  bool shows(ChannelGenre genre) => switch (this) {
    all => genre != ChannelGenre.adult,
    withAdults => true,
    kidsOnly => genre == ChannelGenre.kids,
  };
}

/// The live channels the profile watching sees: a child's profile never
/// sees those for adults, and up to 10 only those of Jeunesse.
@Riverpod(keepAlive: true)
Future<ChannelAccess> channelAccess(Ref ref) async {
  final kid = await ref.watch(currentKidLimitProvider.future);
  if (kid == KidLimit.upTo10) return ChannelAccess.kidsOnly;
  if (kid.isKid) return ChannelAccess.all;
  return await ref.watch(adultContentProvider.future)
      ? ChannelAccess.withAdults
      : ChannelAccess.all;
}
