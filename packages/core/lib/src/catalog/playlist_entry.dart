import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:screen_one_core/src/catalog/catalog_entries.dart';

part 'playlist_entry.freezed.dart';

/// An entry of a playlist (M3U): a channel, a movie or an episode, with the
/// address of its video.
///
/// `toString` never shows the address: it often carries the credentials.
@Freezed(toStringOverride: false)
abstract class PlaylistEntry with _$PlaylistEntry {
  /// Creates a playlist entry.
  const factory({
    required String name,

    /// Address of the video.
    required Uri url,

    /// What the entry most likely is. Playlists do not say it: it is guessed
    /// from the address.
    required CatalogKind kind,

    /// The provider's category (`group-title`).
    String? group,
    Uri? logo,

    /// Identifier of the channel in the TV guide (`tvg-id`).
    String? guideId,

    /// Name of the channel in the TV guide (`tvg-name`).
    String? guideName,

    /// The provider's channel number (`tvg-chno`).
    int? number,

    /// Days of past programs the provider keeps, 0 when it keeps none.
    @Default(0) int archiveDays,

    /// HTTP headers required to play the video (User-Agent, Referer…).
    @Default(<String, String>{}) Map<String, String> headers,
  }) = _PlaylistEntry;
}
