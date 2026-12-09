import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:screen_one_core/src/sources/xtream_source.dart';

part 'playlist_source.freezed.dart';

/// A subscription given as a playlist link (M3U), with its TV guide.
///
/// `toString` never shows the links: they often carry the credentials.
@Freezed(toStringOverride: false)
abstract class PlaylistSource with _$PlaylistSource {
  /// Creates a playlist source.
  ///
  /// [playlists] holds the main link first, then the backup links, tried in
  /// this order when the previous one does not answer.
  const factory({
    required SourceId id,
    required List<Uri> playlists,

    /// TV guide links (XMLTV) given by the user. The playlist may announce
    /// others.
    @Default(<Uri>[]) List<Uri> guides,

    /// The User-Agent sent to the provider, when it requires a given one.
    String? userAgent,
  }) = _PlaylistSource;
}
