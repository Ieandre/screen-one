import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:screen_one_core/screen_one_core.dart';

/// The subscriptions, encrypted by the system: with a key of the Android
/// Keystore, or with the protection of the user's data on Windows
/// (DECISIONS.md, point 9).
///
/// The vault holds every secret of the app: [clear] empties it all.
final class SecureSubscriptionVault implements SubscriptionVault {
  /// A vault in [storage], or in the system's secure storage.
  const new([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage(aOptions: _android);

  final FlutterSecureStorage _storage;

  /// A key that fails must not erase the subscriptions in silence: the app
  /// tells it, and offers to enter them again.
  static const _android = AndroidOptions(resetOnError: false);

  /// Before the id of each subscription, in the names of what is kept.
  static const _prefix = 'subscription.';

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
  Future<void> keep(Subscription subscription) => _writing(
    () => _storage.write(
      key: '$_prefix${subscription.id.value}',
      value: jsonEncode(_encode(subscription)),
    ),
  );

  @override
  Future<void> forget(SourceId id) =>
      _writing(() => _storage.delete(key: '$_prefix${id.value}'));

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
