import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:screen_one/device/data/secure_storage.dart';
import 'package:screen_one_core/screen_one_core.dart';

/// The subscriptions, encrypted by the system ([systemSecureStorage]:
/// DECISIONS.md, point 9).
///
/// The vault holds every secret of the app: [clear] empties it all.
final class SecureSubscriptionVault
    implements SubscriptionVault, VideoPlaceVault {
  /// A vault in [storage], or in the system's secure storage.
  const new([FlutterSecureStorage? storage])
    : _storage = storage ?? systemSecureStorage;

  final FlutterSecureStorage _storage;

  /// Before the id of each subscription, in the names of what is kept.
  static const _prefix = 'subscription.';

  /// Before the id of a playlist, in the name of the places of its videos.
  static const _placesPrefix = 'places.';

  /// The version of what is kept, to read older versions after a change.
  static const _format = 1;

  @override
  Future<List<Subscription>> read() async {
    try {
      final kept = await _storage.readAll();
      return [
        for (final MapEntry(:key, :value) in kept.entries)
          if (key.startsWith(_prefix)) _decode(jsonDecode(value)),
      ]..sort((a, b) => a.modifiedAt.compareTo(b.modifiedAt));
    } on PlatformException catch (_, stack) {
      Error.throwWithStackTrace(const VaultFailure.unreadable(), stack);
    } on FormatException catch (_, stack) {
      Error.throwWithStackTrace(const VaultFailure.unreadable(), stack);
    }
  }

  @override
  Future<void> keep(Subscription subscription) => _writing(() async {
    await _storage.write(
      key: '$_prefix${subscription.id.value}',
      value: jsonEncode(_encode(subscription)),
    );
    // Entered again as credentials: its links hold secrets no longer used.
    if (subscription is XtreamSubscription) await _dropPlaces(subscription.id);
  });

  Future<void> _dropPlaces(SourceId id) async {
    final key = '$_placesPrefix${id.value}';
    if (await _storage.containsKey(key: key)) await _storage.delete(key: key);
  }

  @override
  Future<void> forget(SourceId id) => _writing(() async {
    await _storage.delete(key: '$_prefix${id.value}');
    await _dropPlaces(id);
  });

  // Compressed: a playlist whose videos share little has thousands of
  // places, much alike.
  @override
  Future<Map<int, VideoPlace>> places(SourceId source) async {
    try {
      final kept = await _storage.read(key: '$_placesPrefix${source.value}');
      if (kept == null) return const {};
      final json = jsonDecode(utf8.decode(gzip.decode(base64Decode(kept))));
      return _decodePlaces(json);
    } on PlatformException catch (_, stack) {
      Error.throwWithStackTrace(const VaultFailure.unreadable(), stack);
    } on FormatException catch (_, stack) {
      Error.throwWithStackTrace(const VaultFailure.unreadable(), stack);
    }
  }

  @override
  Future<void> keepPlaces(SourceId source, Map<int, VideoPlace> places) =>
      _writing(
        () => _storage.write(
          key: '$_placesPrefix${source.value}',
          value: base64Encode(
            gzip.encode(
              utf8.encode(
                jsonEncode({
                  'format': _format,
                  'places': [
                    for (final MapEntry(key: number, value: place)
                        in places.entries)
                      [number, place.before, place.after, place.headers],
                  ],
                }),
              ),
            ),
          ),
        ),
      );

  /// Throws a [FormatException] when [json] is not what [keepPlaces] wrote.
  static Map<int, VideoPlace> _decodePlaces(Object? json) {
    if (json case {'format': _format, 'places': final List<Object?> places}) {
      return Map.fromEntries(places.map(_decodePlace));
    }
    throw const FormatException('Not places');
  }

  static MapEntry<int, VideoPlace> _decodePlace(Object? json) => switch (json) {
    [
      final int number,
      final String before,
      final String after,
      final Map<String, Object?> headers,
    ] =>
      MapEntry(
        number,
        VideoPlace(
          before: before,
          after: after,
          headers: headers.cast<String, String>(),
        ),
      ),
    _ => throw const FormatException('Not a place'),
  };

  @override
  Future<void> clear() => _writing(_storage.deleteAll);

  Future<void> _writing(Future<void> Function() change) async {
    try {
      await change();
    } on PlatformException catch (_, stack) {
      Error.throwWithStackTrace(const VaultFailure.unwritable(), stack);
    }
  }

  static Map<String, Object?> _encode(Subscription subscription) =>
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

  /// Throws a [FormatException] when [json] is not a subscription kept by
  /// this vault.
  static Subscription _decode(Object? json) => switch (json) {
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
