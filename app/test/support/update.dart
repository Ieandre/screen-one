import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:screen_one/update/data/app_release.dart';
import 'package:screen_one/update/data/release_feed.dart';
import 'package:screen_one/update/data/update_downloads.dart';
import 'package:screen_one/update/data/update_installer.dart';
import 'package:screen_one/update/state/app_update.dart';
import 'package:screen_one_core/screen_one_core.dart';

/// A version newer than this one, invented for the tests.
final AppRelease newerRelease = AppRelease(
  version: '99.0.0',
  apk: Uri.parse('https://example.org/screen-one.apk'),
  size: 44 * 1024 * 1024,
  sha256: 'ab' * 32,
);

/// The latest version, as told, or failing as told.
final class FakeReleaseFeed implements ReleaseFeed {
  /// The latest version is [release]: none, unless told.
  new({this.release, this.failure});

  /// The latest version.
  AppRelease? release;

  /// What [latest] throws, if anything.
  UpdateFailure? failure;

  /// How many times it was asked.
  int asked = 0;

  @override
  Future<AppRelease?> latest() async {
    asked++;
    if (failure case final failure?) throw failure;
    return release;
  }
}

/// Downloads nothing: it tells [steps] of progress, then gives a file that
/// is not written, or fails as told.
final class FakeUpdateDownloads implements UpdateDownloads {
  /// Downloads that fail with [failure], if given.
  new({this.failure});

  /// What [download] throws, once it told its progress.
  UpdateFailure? failure;

  /// The progress told while it downloads.
  List<double> steps = const [0.004, 0.012, 0.015, 0.5, 1];

  /// Holds the download once its progress is told, until completed.
  Completer<void>? hold;

  /// The versions downloaded.
  final List<AppRelease> downloaded = [];

  /// How many times what was downloaded was deleted.
  int cleared = 0;

  @override
  Future<File> download(
    AppRelease release, {
    required void Function(double done) onProgress,
  }) async {
    downloaded.add(release);
    steps.forEach(onProgress);
    await hold?.future;
    if (failure case final failure?) throw failure;
    return File('screen-one-${release.version}.apk');
  }

  @override
  Future<void> clear() async => cleared++;
}

/// The system, as told: signed as the versions published, the viewer
/// cancels, unless told.
final class FakeUpdateInstaller implements UpdateInstaller {
  /// An installer of a copy signed with [signedWith].
  new({
    this.signedWith = publishedCertificate,
    this.outcome = InstallOutcome.cancelled,
    this.failure,
  });

  /// The certificate of this copy.
  String? signedWith;

  /// What becomes of an installation.
  InstallOutcome outcome;

  /// What [install] throws, if anything.
  UpdateFailure? failure;

  /// The files the system was asked to install, with their SHA-256.
  final List<(File, String?)> installed = [];

  @override
  Future<String?> certificate() async => signedWith;

  @override
  Future<InstallOutcome> install(File apk, {String? sha256}) async {
    installed.add((apk, sha256));
    if (failure case final failure?) throw failure;
    return outcome;
  }
}

/// The update of the app, faked: up to date, unless told.
List<Override> updateOverrides({
  FakeReleaseFeed? feed,
  FakeUpdateDownloads? downloads,
  FakeUpdateInstaller? installer,
}) => [
  releaseFeedProvider.overrideWithValue(feed ?? FakeReleaseFeed()),
  updateDownloadsProvider.overrideWith(
    (ref) => Future.syncValue(downloads ?? FakeUpdateDownloads()),
  ),
  updateInstallerProvider.overrideWithValue(installer ?? FakeUpdateInstaller()),
];
