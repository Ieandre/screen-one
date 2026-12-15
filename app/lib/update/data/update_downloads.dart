import 'dart:io';

import 'package:dio/dio.dart';
import 'package:screen_one/update/data/app_release.dart';
import 'package:screen_one_core/screen_one_core.dart';

/// Downloads the new versions of the app.
abstract interface class UpdateDownloads {
  /// Downloads the APK of [release], telling [onProgress] how much came,
  /// from 0 to 1: the file, once complete.
  ///
  /// Throws an [UpdateFailure] when it fails.
  Future<File> download(
    AppRelease release, {
    required void Function(double done) onProgress,
  });

  /// Deletes what was downloaded.
  Future<void> clear();
}

/// Downloads the new versions into a folder of their own, in the cache of
/// the app. What a download leaves is deleted at the next opening.
final class FolderUpdateDownloads implements UpdateDownloads {
  /// Downloads into [folder], through [dio] or its own.
  new(this.folder, {Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              connectTimeout: const Duration(seconds: 20),
              // Between two parts of the file.
              receiveTimeout: const Duration(seconds: 30),
            ),
          );

  /// The folder of the downloads.
  final Directory folder;

  final Dio _dio;

  File _file(String name) =>
      File('${folder.path}${Platform.pathSeparator}$name');

  /// An APK already downloaded whole is not downloaded again.
  ///
  /// Throws [UpdateFailure.unreachable] when it cannot be downloaded,
  /// [UpdateFailure.noRoom] when it cannot be written, and
  /// [UpdateFailure.damaged] when it is not of the size published.
  @override
  Future<File> download(
    AppRelease release, {
    required void Function(double done) onProgress,
  }) async {
    final apk = _file('screen-one-${release.version}.apk');
    if (apk.existsSync() && await apk.length() == release.size) return apk;
    await clear();
    final part = _file('screen-one-${release.version}.part');
    try {
      await folder.create(recursive: true);
      await _dio.downloadUri(
        release.apk,
        part.path,
        onReceiveProgress: (received, _) =>
            onProgress((received / release.size).clamp(0, 1)),
      );
    } on DioException catch (error) {
      await clear();
      // The file could not be written: the device is full, most likely.
      if (error.error is FileSystemException) {
        throw const UpdateFailure.noRoom();
      }
      throw const UpdateFailure.unreachable();
    } on FileSystemException {
      await clear();
      throw const UpdateFailure.noRoom();
    }
    if (await part.length() != release.size) {
      await clear();
      throw const UpdateFailure.damaged();
    }
    return await part.rename(apk.path);
  }

  @override
  Future<void> clear() async {
    if (folder.existsSync()) await folder.delete(recursive: true);
  }

  /// Closes its connections.
  void close() => _dio.close();
}
