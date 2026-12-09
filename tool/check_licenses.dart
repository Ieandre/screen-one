/// Checks the license of every Dart dependency, indirect ones included,
/// against the licenses allowed by DECISIONS.md (point 9).
///
/// Run from the repository root, after `flutter pub get`:
/// `dart run tool/check_licenses.dart`
///
/// Packages of the workspace (MPL-2.0) and of the Flutter SDK (BSD-3-Clause)
/// are skipped. A license file that is not recognized fails the check: read
/// it, then add the package to [_reviewed] with the reason.
library;

import 'dart:convert';
import 'dart:io';

const _allowed = {
  'Apache-2.0',
  'BSD-2-Clause',
  'BSD-3-Clause',
  'MIT',
  'MPL-2.0',
  'Zlib',
};

/// Packages whose license was read by hand, with the reason they are allowed.
const _reviewed = <String, String>{};

const _licenseFileNames = {'license', 'license.md', 'license.txt', 'copying'};

void main() {
  final configFile = File('.dart_tool/package_config.json');
  if (!configFile.existsSync()) {
    stderr.writeln('Run `flutter pub get` at the repository root first.');
    exitCode = 64;
    return;
  }
  final config = jsonDecode(configFile.readAsStringSync()) as Map;
  final packages = (config['packages'] as List).cast<Map<String, Object?>>();
  final workspace = _directoryPath(Directory.current.uri);
  final flutterRoot = _flutterRoot(packages, configFile.absolute.uri);

  final failures = <String>[];
  var checked = 0;
  for (final package in packages) {
    final name = package['name']! as String;
    final root = _packageRoot(package, configFile.absolute.uri);
    if (root.startsWith(workspace) || root.startsWith(flutterRoot)) continue;
    checked++;
    final reason = _reviewed[name];
    if (reason != null) {
      stdout.writeln('$name: reviewed by hand ($reason)');
      continue;
    }
    final text = _licenseText(root);
    if (text == null) {
      failures.add('$name: no license file');
      continue;
    }
    final licenses = detectLicenses(text);
    final refused = licenses.difference(_allowed);
    if (licenses.isEmpty) {
      failures.add('$name: license not recognized');
    } else if (refused.isNotEmpty) {
      failures.add('$name: ${refused.join(', ')} is not allowed');
    } else {
      stdout.writeln('$name: ${licenses.join(', ')}');
    }
  }

  stdout.writeln('\n$checked dependencies checked.');
  if (failures.isNotEmpty) {
    stderr
      ..writeln('${failures.length} license problem(s):')
      ..writeln(failures.map((failure) => '  $failure').join('\n'));
    exitCode = 1;
  }
}

/// Returns the licenses found in a license [text]. `GPL-family` marks any
/// GNU license, which is never allowed.
Set<String> detectLicenses(String text) {
  final t = text
      .toLowerCase()
      .replaceAll(RegExp(r'\s+'), ' ')
      // The MPL-2.0 names the GNU licenses as its "Secondary Licenses": that
      // definition does not make it one.
      .replaceAll(_mplSecondaryLicenses, '');
  final bsd = t.contains('redistribution and use in source and binary forms');
  final bsdThirdClause =
      t.contains('neither the name') || t.contains('names of its contributors');
  return {
    if (t.contains('mozilla public license') && t.contains('2.0')) 'MPL-2.0',
    if (t.contains('apache license') && t.contains('version 2.0')) 'Apache-2.0',
    if (t.contains('permission is hereby granted, free of charge')) 'MIT',
    if (bsd && bsdThirdClause) 'BSD-3-Clause',
    if (bsd && !bsdThirdClause) 'BSD-2-Clause',
    if (t.contains("this software is provided 'as-is'") &&
        t.contains('altered source versions must be plainly marked'))
      'Zlib',
    if (t.contains('gnu general public license') ||
        t.contains('gnu lesser general public license') ||
        t.contains('gnu affero general public license'))
      'GPL-family',
  };
}

final _mplSecondaryLicenses = RegExp(
  '"secondary license" means either the gnu general public license.*?'
  'any later versions of those licenses',
);

String _directoryPath(Uri uri) {
  final path = Directory.fromUri(uri).absolute.path;
  final separator = Platform.pathSeparator;
  return path.endsWith(separator) ? path : '$path$separator';
}

String _packageRoot(Map<String, Object?> package, Uri configUri) {
  final rootUri = package['rootUri']! as String;
  return _directoryPath(
    configUri.resolve(rootUri.endsWith('/') ? rootUri : '$rootUri/'),
  );
}

/// The Flutter SDK holds `packages/flutter`: its root is two levels up.
String _flutterRoot(List<Map<String, Object?>> packages, Uri configUri) {
  final flutter = packages.firstWhere(
    (package) => package['name'] == 'flutter',
  );
  return _directoryPath(
    Uri.directory(_packageRoot(flutter, configUri)).resolve('../../'),
  );
}

String? _licenseText(String root) {
  for (final entity in Directory(root).listSync()) {
    final name = entity.uri.pathSegments.last.toLowerCase();
    if (entity is File && _licenseFileNames.contains(name)) {
      return entity.readAsStringSync();
    }
  }
  return null;
}
