import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:screen_one_core/src/errors/vault_failure.dart';
import 'package:screen_one_core/src/sources/xtream_source.dart';

part 'video_place.freezed.dart';

/// What the addresses of several videos of a playlist share: all but the
/// name of the file, which alone is stored in the database.
///
/// The credentials sit there: a place is only kept encrypted, in a
/// [VideoPlaceVault], and `toString` never shows it.
@Freezed(toStringOverride: false)
abstract class VideoPlace with _$VideoPlace {
  /// Creates a place.
  const factory({
    /// The address, up to the name of the file.
    required String before,

    /// What follows the name of the file: the query.
    @Default('') String after,

    /// HTTP headers required to play the videos.
    @Default(<String, String>{}) Map<String, String> headers,
  }) = _VideoPlace;
}

/// The addresses of the videos of a place.
extension VideoPlaceAddress on VideoPlace {
  /// The address of the video whose file is named [file].
  Uri address(String file) => Uri.parse('$before$file$after');
}

/// Where the places of the videos of the playlists are kept, encrypted by
/// the system.
abstract interface class VideoPlaceVault {
  /// The places of [source], each under the number the database gives it.
  ///
  /// Throws [VaultFailure.unreadable] when they can no longer be read.
  Future<Map<int, VideoPlace>> places(SourceId source);

  /// Keeps [places] for [source], instead of those it had.
  ///
  /// Throws [VaultFailure.unwritable] when they cannot be kept.
  Future<void> keepPlaces(SourceId source, Map<int, VideoPlace> places);
}
