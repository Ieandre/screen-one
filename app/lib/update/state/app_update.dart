import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:logging/logging.dart';
import 'package:path_provider/path_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:screen_one/settings/data/app_version.dart';
import 'package:screen_one/update/data/app_release.dart';
import 'package:screen_one/update/data/release_feed.dart';
import 'package:screen_one/update/data/update_downloads.dart';
import 'package:screen_one/update/data/update_installer.dart';
import 'package:screen_one_core/screen_one_core.dart';

part 'app_update.g.dart';

final _log = Logger('AppUpdate');

/// How long after the opening the app first asks for its latest version:
/// the opening and its work come first.
const firstUpdateCheck = Duration(seconds: 30);

/// How often it asks again while it stays open: a TV box keeps an app open
/// for days.
const updateCheckEvery = Duration(days: 1);

/// Where the app learns of its latest version. Tests give their own.
@Riverpod(keepAlive: true)
ReleaseFeed releaseFeed(Ref ref) {
  final feed = GitHubReleaseFeed();
  ref.onDispose(feed.close);
  return feed;
}

/// Where the new versions are downloaded. Tests give their own.
@Riverpod(keepAlive: true)
Future<UpdateDownloads> updateDownloads(Ref ref) async {
  final cache = await getApplicationCacheDirectory();
  final downloads = FolderUpdateDownloads(
    Directory('${cache.path}${Platform.pathSeparator}update'),
  );
  ref.onDispose(downloads.close);
  return downloads;
}

/// What installs the new versions. Tests give their own.
@Riverpod(keepAlive: true)
UpdateInstaller updateInstaller(Ref ref) => const AndroidUpdateInstaller();

/// Whether this device updates the app by itself: on Android only. On
/// Windows and macOS, a new version is downloaded from the website.
bool get updatesItself => defaultTargetPlatform == TargetPlatform.android;

/// Where the update of the app stands.
@immutable
sealed class UpdateState {
  const new();
}

/// Nothing known yet.
final class UpdateUnknown extends UpdateState {
  /// Nothing known yet.
  const new();
}

/// The latest version is being asked.
final class UpdateChecking extends UpdateState {
  /// The latest version is being asked.
  const new();
}

/// This version is the latest.
final class UpdateUpToDate extends UpdateState {
  /// This version is the latest.
  const new();
}

/// A newer version, to install; what failed when it was last tried.
final class UpdateReady extends UpdateState {
  /// [release], to install.
  const new(this.release, {this.failure});

  /// The newer version.
  final AppRelease release;

  /// What failed when it was last tried.
  final UpdateFailure? failure;
}

/// A newer version downloads: [done], from 0 to 1.
final class UpdateDownloading extends UpdateState {
  /// [release] downloads.
  const new(this.release, this.done);

  /// The version that downloads.
  final AppRelease release;

  /// How much came, from 0 to 1.
  final double done;
}

/// The system installs a newer version, once the viewer confirms.
final class UpdateInstalling extends UpdateState {
  /// The system installs [release].
  const new(this.release);

  /// The version that installs.
  final AppRelease release;
}

/// The update of the app (DECISIONS.md, point 2): it asks GitHub for the
/// latest version, after the opening and then once a day, and when asked;
/// a newer one is downloaded, then installed by the system once the viewer
/// confirms.
@Riverpod(keepAlive: true)
class AppUpdate extends _$AppUpdate {
  Timer? _next;
  Future<AppRelease?>? _checking;

  /// The versions already said at the top of the pages.
  final _announced = <String>{};

  @override
  UpdateState build() {
    ref.onDispose(() => _next?.cancel());
    return const UpdateUnknown();
  }

  /// Asks for the latest version after [firstUpdateCheck], then every
  /// [updateCheckEvery], on a device that updates the app by itself; what
  /// an earlier download left is deleted.
  void start() {
    if (!updatesItself || _next != null) return;
    _next = Timer(firstUpdateCheck, _checkInTheBackground);
    unawaited(_clearDownloads());
  }

  Future<void> _checkInTheBackground() async {
    _next = Timer(updateCheckEvery, _checkInTheBackground);
    try {
      await check();
    } on UpdateFailure catch (failure) {
      // Asked again tomorrow, or when the viewer asks.
      _log.info('The latest version could not be asked: $failure');
    }
  }

  Future<void> _clearDownloads() async {
    try {
      await (await ref.read(updateDownloadsProvider.future)).clear();
    } on FileSystemException catch (error) {
      _log.warning('The former download could not be deleted: $error');
    }
  }

  /// Asks for the latest version: it, when newer than this one; null when
  /// this one is the latest.
  ///
  /// Throws an [UpdateFailure] when it cannot be asked: what was known
  /// stays.
  Future<AppRelease?> check() {
    switch (state) {
      // The version that downloads or installs is the newest known.
      case UpdateDownloading(:final release) ||
          UpdateInstalling(:final release):
        return Future.syncValue(release);
      default:
        return _checking ??= _ask().whenComplete(() => _checking = null);
    }
  }

  Future<AppRelease?> _ask() async {
    final before = state;
    state = const UpdateChecking();
    try {
      final latest = await ref.read(releaseFeedProvider).latest();
      if (!ref.mounted) return null;
      if (latest == null || !isNewerVersion(latest.version, appVersion)) {
        state = const UpdateUpToDate();
        return null;
      }
      // What failed with the same version is still said.
      state = UpdateReady(
        latest,
        failure: before is UpdateReady && before.release == latest
            ? before.failure
            : null,
      );
      return latest;
    } on UpdateFailure {
      if (ref.mounted) state = before;
      rethrow;
    }
  }

  /// Downloads the newer version, then has the system install it: the
  /// system asks the viewer first, and closes the app once it is installed.
  /// Null when no newer version is known.
  ///
  /// Throws an [UpdateFailure] when it fails: the version stays ready, with
  /// what failed.
  Future<InstallOutcome?> install() async {
    final ready = state;
    if (ready is! UpdateReady) return null;
    final release = ready.release;
    try {
      final installer = ref.read(updateInstallerProvider);
      if (await installer.certificate() != publishedCertificate) {
        throw const UpdateFailure.unofficial();
      }
      if (!ref.mounted) return null;
      state = UpdateDownloading(release, 0);
      final downloads = await ref.read(updateDownloadsProvider.future);
      final apk = await downloads.download(
        release,
        onProgress: (done) {
          if (!ref.mounted) return;
          // Each hundredth, not each part of the file.
          if (state case UpdateDownloading(done: final shown)
              when (done * 100).floor() > (shown * 100).floor()) {
            state = UpdateDownloading(release, done);
          }
        },
      );
      if (!ref.mounted) return null;
      state = UpdateInstalling(release);
      final outcome = await installer.install(apk, sha256: release.sha256);
      if (ref.mounted) state = UpdateReady(release);
      return outcome;
    } on UpdateFailure catch (failure) {
      _log.warning(
        'The version ${release.version} was not installed: $failure',
      );
      if (ref.mounted) state = UpdateReady(release, failure: failure);
      rethrow;
    }
  }

  /// The newer version to say at the top of the pages, once: null when
  /// there is none, or it was said.
  AppRelease? toAnnounce() => switch (state) {
    UpdateReady(:final release, failure: null)
        when !_announced.contains(release.version) =>
      release,
    _ => null,
  };

  /// Notes that [release] was said, at the top of the pages or in the
  /// settings.
  void announced(AppRelease release) => _announced.add(release.version);
}
