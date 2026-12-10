import 'package:flutter/foundation.dart';

/// A subscription as it was typed, on the phone or with the remote, before
/// it is checked.
///
/// `toString` shows none of it: it holds credentials.
@immutable
sealed class SubscriptionEntry {
  const new();
}

/// A server address, a user name and a password.
final class EnteredCredentials extends SubscriptionEntry {
  /// What was typed in each field.
  const new({
    required this.server,
    required this.username,
    required this.password,
  });

  /// The address of the provider's server.
  final String server;

  /// The user name of the subscription.
  final String username;

  /// Its password.
  final String password;

  @override
  bool operator ==(Object other) =>
      other is EnteredCredentials &&
      other.server == server &&
      other.username == username &&
      other.password == password;

  @override
  int get hashCode => Object.hash(server, username, password);
}

/// The link of a playlist, and of its TV guide when one was given.
final class EnteredLink extends SubscriptionEntry {
  /// What was typed in each field.
  const new({required this.playlist, this.guide});

  /// The link of the playlist.
  final String playlist;

  /// The link of the TV guide, if any.
  final String? guide;

  @override
  bool operator ==(Object other) =>
      other is EnteredLink &&
      other.playlist == playlist &&
      other.guide == guide;

  @override
  int get hashCode => Object.hash(playlist, guide);
}
