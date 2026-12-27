import 'package:screen_one_core/src/sources/playlist_source.dart';
import 'package:screen_one_core/src/sources/subscription.dart';
import 'package:screen_one_core/src/sources/xtream_source.dart';

/// A subscription as the vault of the device and the one of the account keep
/// it: what was written once is read for ever.
///
/// It holds the credentials: only ever kept encrypted.
abstract final class SubscriptionJson {
  /// The version of what is kept, to read older versions after a change.
  static const _format = 1;

  /// What to keep of [subscription].
  static Map<String, Object?> encode(Subscription subscription) =>
      switch (subscription) {
        XtreamSubscription(:final source, :final modifiedAt) => {
          'format': _format,
          'kind': 'xtream',
          'id': source.id.value,
          'servers': [for (final server in source.servers) '$server'],
          'username': source.username,
          'password': source.password,
          'userAgent': source.userAgent,
          'guides': [for (final link in source.guides) '$link'],
          'modifiedAt': modifiedAt.toUtc().toIso8601String(),
        },
        PlaylistSubscription(:final source, :final modifiedAt) => {
          'format': _format,
          'kind': 'playlist',
          'id': source.id.value,
          'playlists': [for (final link in source.playlists) '$link'],
          'guides': [for (final link in source.guides) '$link'],
          'userAgent': source.userAgent,
          'modifiedAt': modifiedAt.toUtc().toIso8601String(),
        },
      };

  /// The subscription [encode] made [json] of.
  ///
  /// Throws a [FormatException] when it is something else.
  static Subscription decode(Object? json) => switch (json) {
    {
      'format': _format,
      'kind': 'xtream',
      'id': final String id,
      'servers': final List<Object?> servers,
      'username': final String username,
      'password': final String password,
      'userAgent': final String? userAgent,
      'modifiedAt': final String modifiedAt,
    } =>
      Subscription.xtream(
        XtreamSource(
          id: SourceId(id),
          servers: _addresses(servers),
          username: username,
          password: password,
          userAgent: userAgent,
          // Kept since the settings: none before.
          guides: switch (json['guides']) {
            null => const [],
            final List<Object?> guides => _addresses(guides),
            _ => throw const FormatException('Not addresses'),
          },
        ),
        modifiedAt: DateTime.parse(modifiedAt),
      ),
    {
      'format': _format,
      'kind': 'playlist',
      'id': final String id,
      'playlists': final List<Object?> playlists,
      'guides': final List<Object?> guides,
      'userAgent': final String? userAgent,
      'modifiedAt': final String modifiedAt,
    } =>
      Subscription.playlist(
        PlaylistSource(
          id: SourceId(id),
          playlists: _addresses(playlists),
          guides: _addresses(guides),
          userAgent: userAgent,
        ),
        modifiedAt: DateTime.parse(modifiedAt),
      ),
    _ => throw const FormatException('Not a kept subscription'),
  };

  static List<Uri> _addresses(List<Object?> values) => [
    for (final value in values)
      if (value is String)
        Uri.parse(value)
      else
        throw const FormatException('Not an address'),
  ];
}
