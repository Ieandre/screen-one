import 'package:screen_one_core/src/profiles/profile.dart';

/// The profiles of the device.
abstract interface class ProfileRepository {
  /// Every profile, the first created first.
  Future<List<Profile>> profiles();

  /// Keeps [profile], in place of the one with the same id.
  Future<void> save(Profile profile);

  /// Deletes the profile [id], with what it kept: its progress, « Ma
  /// liste », its choices and « Récentes ».
  Future<void> delete(ProfileId id);

  /// The profile [id] was chosen [at] that time.
  Future<void> chosen(ProfileId id, {required DateTime at});
}
