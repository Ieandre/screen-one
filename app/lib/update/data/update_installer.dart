import 'dart:io';

import 'package:flutter/services.dart';
import 'package:logging/logging.dart';
import 'package:screen_one_core/screen_one_core.dart';

final _log = Logger('UpdateInstaller');

/// What became of an installation the system was asked for.
enum InstallOutcome {
  /// Installed: the system closes the app to replace it.
  installed,

  /// The viewer said no, or left without answering.
  cancelled,
}

/// Installs a new version of the app, through the system, which asks the
/// viewer first.
abstract interface class UpdateInstaller {
  /// The SHA-256 fingerprint of the certificate that signs this copy of the
  /// app, in lowercase hexadecimal; null when it cannot be told.
  Future<String?> certificate();

  /// Has the system install [apk], whose SHA-256 is [sha256] when known.
  ///
  /// Throws an [UpdateFailure] when it is not installed.
  Future<InstallOutcome> install(File apk, {String? sha256});
}

/// Through `MainActivity` (`AppUpdater.kt`), on Android.
final class AndroidUpdateInstaller implements UpdateInstaller {
  /// The installer of Android.
  const new();

  static const _channel = MethodChannel('org.screenone.app/update');

  @override
  Future<String?> certificate() async {
    try {
      return await _channel.invokeMethod<String>('certificate');
    } on PlatformException catch (error) {
      _log.warning('The certificate of the app could not be read: $error');
      return null;
    }
  }

  @override
  Future<InstallOutcome> install(File apk, {String? sha256}) async {
    final String? outcome;
    try {
      outcome = await _channel.invokeMethod<String>('install', {
        'path': apk.path,
        'sha256': sha256,
      });
    } on PlatformException catch (error) {
      _log.warning('The system could not be asked to install: $error');
      throw const UpdateFailure.refused();
    }
    return switch (outcome) {
      'installed' => InstallOutcome.installed,
      'cancelled' => InstallOutcome.cancelled,
      'damaged' => throw const UpdateFailure.damaged(),
      'noRoom' => throw const UpdateFailure.noRoom(),
      _ => throw const UpdateFailure.refused(),
    };
  }
}
