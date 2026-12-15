import 'package:dio/dio.dart';
import 'package:screen_one/settings/data/app_version.dart';
import 'package:screen_one/update/data/app_release.dart';
import 'package:screen_one_core/screen_one_core.dart';

/// Where the app learns of its latest version.
abstract interface class ReleaseFeed {
  /// The latest version published; null when none carries the app.
  ///
  /// Throws [UpdateFailure.unreachable] when it cannot be asked.
  Future<AppRelease?> latest();
}

/// The latest release of the repository, as the API of GitHub tells it.
/// Nothing is sent but the request itself.
final class GitHubReleaseFeed implements ReleaseFeed {
  /// Asks GitHub through [dio], or its own.
  new({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              connectTimeout: const Duration(seconds: 20),
              receiveTimeout: const Duration(seconds: 20),
            ),
          );

  final Dio _dio;

  @override
  Future<AppRelease?> latest() async {
    try {
      final response = await _dio.getUri<Object?>(
        latestReleaseAddress,
        options: Options(
          responseType: ResponseType.json,
          headers: {
            'accept': 'application/vnd.github+json',
            'user-agent': 'ScreenOne/$appVersion',
          },
        ),
      );
      return releaseFromGitHub(response.data);
    } on DioException catch (error) {
      // No version published yet.
      if (error.response?.statusCode == 404) return null;
      throw const UpdateFailure.unreachable();
    }
  }

  /// Closes its connections.
  void close() => _dio.close();
}
