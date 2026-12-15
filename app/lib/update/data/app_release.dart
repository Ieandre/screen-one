import 'package:flutter/foundation.dart';

/// Where the versions of the app are published (DECISIONS.md, point 2): the
/// latest release of its repository on GitHub, as its API tells it.
final Uri latestReleaseAddress = Uri.https(
  'api.github.com',
  '/repos/Ieandre/screen-one/releases/latest',
);

/// The file of the app in each release.
const publishedApkName = 'screen-one.apk';

/// The SHA-256 fingerprint of the certificate that signs the versions
/// published (`.github/workflows/release.yml`): the system replaces this
/// copy of the app only with an APK signed by the same one.
const publishedCertificate =
    'f1422e9b87323c0db6ec666039115fb2bec2acec9d8f5b4df323d41a8c24c7a8';

/// The website, where the latest version is downloaded by hand, in the
/// [language] of the app.
Uri websiteLink(String language) =>
    Uri.https('ieandre.github.io', '/screen-one/', {'lang': language});

/// The website, as it is shown.
const websiteAddress = 'ieandre.github.io/screen-one';

/// The code typed in Downloader, on a TV, to get the latest version.
const downloaderCode = '4682690';

/// A version of the app, published: its number and its APK.
@immutable
final class AppRelease {
  /// The version [version], whose APK is at [apk].
  const new({
    required this.version,
    required this.apk,
    required this.size,
    this.sha256,
  });

  /// Its number: « 0.1.2 ».
  final String version;

  /// Where its APK is downloaded.
  final Uri apk;

  /// The size of its APK, in bytes.
  final int size;

  /// The SHA-256 of its APK, in lowercase hexadecimal, when the release
  /// tells it.
  final String? sha256;

  @override
  bool operator ==(Object other) =>
      other is AppRelease &&
      other.version == version &&
      other.apk == apk &&
      other.size == size &&
      other.sha256 == sha256;

  @override
  int get hashCode => Object.hash(version, apk, size, sha256);

  @override
  String toString() => 'AppRelease($version)';
}

final _versionNumber = RegExp(r'^(\d+)\.(\d+)\.(\d+)$');
final _sha256 = RegExp(r'^[0-9a-f]{64}$');

/// The parts of the version number [version], « 0.1.2 »; null when it is
/// not one.
List<int>? versionParts(String version) {
  final match = _versionNumber.firstMatch(version);
  if (match == null) return null;
  return [for (var part = 1; part <= 3; part++) int.parse(match[part]!)];
}

/// Whether the version [candidate] comes after [current]; false when either
/// is not a version number.
bool isNewerVersion(String candidate, String current) {
  final newer = versionParts(candidate);
  final older = versionParts(current);
  if (newer == null || older == null) return false;
  for (var part = 0; part < 3; part++) {
    if (newer[part] != older[part]) return newer[part] > older[part];
  }
  return false;
}

/// The version of the app the API of GitHub describes with [release]: null
/// when it is not a published version that carries the APK.
AppRelease? releaseFromGitHub(Object? release) {
  if (release is! Map<String, Object?>) return null;
  if (release['draft'] == true || release['prerelease'] == true) return null;
  final tag = release['tag_name'];
  if (tag is! String || !tag.startsWith('v')) return null;
  final version = tag.substring(1);
  if (versionParts(version) == null) return null;
  final assets = release['assets'];
  if (assets is! List<Object?>) return null;
  for (final asset in assets) {
    if (asset
        case {
          'name': publishedApkName,
          'browser_download_url': final String address,
          'size': final int size,
        }
        when size > 0) {
      final apk = Uri.tryParse(address);
      if (apk == null || !apk.isScheme('https')) return null;
      final digest = asset['digest'];
      final sha256 = digest is String && digest.startsWith('sha256:')
          ? digest.substring('sha256:'.length).toLowerCase()
          : null;
      return AppRelease(
        version: version,
        apk: apk,
        size: size,
        sha256: sha256 != null && _sha256.hasMatch(sha256) ? sha256 : null,
      );
    }
  }
  return null;
}
