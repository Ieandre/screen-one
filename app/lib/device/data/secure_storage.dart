import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// The secure storage of the system, where the secrets of the app are kept,
/// encrypted (DECISIONS.md, point 9):
///
/// - on Android, with a key of the Keystore; a key that fails must not
///   erase the secrets in silence: the app tells it, and offers to enter
///   them again;
/// - on Windows, with the protection of the user's data;
/// - on macOS, in the user's keychain: the one every Mac has, which needs
///   no provisioning profile, unlike the keychain of data protection.
const systemSecureStorage = FlutterSecureStorage(
  aOptions: AndroidOptions(resetOnError: false),
  mOptions: MacOsOptions(usesDataProtectionKeychain: false),
);
