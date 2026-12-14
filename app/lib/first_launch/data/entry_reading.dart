import 'package:flutter/foundation.dart';
import 'package:screen_one/first_launch/data/subscription_entry.dart';
import 'package:screen_one_sources/screen_one_sources.dart';

/// A field of the entry of a subscription.
enum EntryField {
  /// The address of the server.
  server,

  /// The user name.
  username,

  /// The password.
  password,

  /// The link of the playlist.
  playlist,

  /// The link of the TV guide.
  guide,
}

/// What reading an entry gives: a [CheckPlan], or an [EntryProblem].
@immutable
sealed class EntryReading {
  const new();
}

/// What is wrong with a [field], before asking the provider anything.
final class EntryProblem extends EntryReading {
  /// [field] is wrong: empty when [missing], else not an address.
  const new(this.field, {required this.missing});

  /// The field in cause: the selection goes to it.
  final EntryField field;

  /// Whether the field is empty. Otherwise, it does not look like an
  /// address.
  final bool missing;

  @override
  bool operator ==(Object other) =>
      other is EntryProblem && other.field == field && other.missing == missing;

  @override
  int get hashCode => Object.hash(field, missing);
}

/// What to check, read from the entry.
///
/// `toString` shows none of it: it holds credentials.
sealed class CheckPlan extends EntryReading {
  const new({required this.addedScheme});

  /// Whether `http://` was put in front of the address, missing.
  final bool addedScheme;

  /// The server, as the user may see it: `tv.example.net:8080`.
  String get host;
}

/// Credentials, typed or found in a link.
final class XtreamPlan extends CheckPlan {
  /// The [server], the [username] and the [password] to check.
  const new({
    required this.server,
    required this.username,
    required this.password,
    required super.addedScheme,
    this.fromLink = false,
  });

  /// The address of the server.
  final Uri server;

  /// The user name.
  final String username;

  /// The password.
  final String password;

  /// Whether they were found in the link of a playlist: the app uses them,
  /// for movies, series and TV guide too.
  final bool fromLink;

  @override
  String get host => server.authority;

  @override
  bool operator ==(Object other) =>
      other is XtreamPlan &&
      other.server == server &&
      other.username == username &&
      other.password == password &&
      other.addedScheme == addedScheme &&
      other.fromLink == fromLink;

  @override
  int get hashCode =>
      Object.hash(server, username, password, addedScheme, fromLink);
}

/// The link of a playlist, and of its TV guide.
final class PlaylistPlan extends CheckPlan {
  /// The [playlist] to check, and its [guide].
  const new({required this.playlist, required super.addedScheme, this.guide});

  /// The link of the playlist.
  final Uri playlist;

  /// The link of the TV guide, if one was given.
  final Uri? guide;

  @override
  String get host => playlist.authority;

  @override
  bool operator ==(Object other) =>
      other is PlaylistPlan &&
      other.playlist == playlist &&
      other.guide == guide &&
      other.addedScheme == addedScheme;

  @override
  int get hashCode => Object.hash(playlist, guide, addedScheme);
}

/// Reads what was typed (DECISIONS.md, point 6, « Vérification »).
///
/// - Spaces around each field are ignored, and `http://` is put in front of
///   an address that has none.
/// - A playlist link that holds credentials is read as credentials: they
///   give movies, series and the TV guide too.
EntryReading readEntry(SubscriptionEntry entry) => switch (entry) {
  EnteredCredentials(:final server, :final username, :final password) =>
    _credentials(server.trim(), username.trim(), password.trim()),
  EnteredLink(:final playlist, :final guide) => _link(
    playlist.trim(),
    guide?.trim() ?? '',
  ),
};

EntryReading _credentials(String server, String username, String password) {
  if (server.isEmpty) {
    return const EntryProblem(EntryField.server, missing: true);
  }
  if (username.isEmpty) {
    return const EntryProblem(EntryField.username, missing: true);
  }
  if (password.isEmpty) {
    return const EntryProblem(EntryField.password, missing: true);
  }
  final address = parseServerAddress(server);
  if (address == null || !_looksLikeHost(address.host)) {
    return const EntryProblem(EntryField.server, missing: false);
  }
  return XtreamPlan(
    server: address,
    username: username,
    password: password,
    addedScheme: !_hasScheme(server),
  );
}

EntryReading _link(String playlist, String guide) {
  if (playlist.isEmpty) {
    return const EntryProblem(EntryField.playlist, missing: true);
  }
  final addedScheme = !_hasScheme(playlist);
  final link = addedScheme ? 'http://$playlist' : playlist;
  if (parseXtreamLink(link)
      case (:final server, :final username, :final password)
      when _looksLikeHost(server.host)) {
    return XtreamPlan(
      server: server,
      username: username,
      password: password,
      addedScheme: addedScheme,
      fromLink: true,
    );
  }
  final playlistUri = _address(link);
  if (playlistUri == null) {
    return const EntryProblem(EntryField.playlist, missing: false);
  }
  Uri? guideUri;
  if (guide.isNotEmpty) {
    guideUri = _address(_hasScheme(guide) ? guide : 'http://$guide');
    if (guideUri == null) {
      return const EntryProblem(EntryField.guide, missing: false);
    }
  }
  return PlaylistPlan(
    playlist: playlistUri,
    guide: guideUri,
    addedScheme: addedScheme,
  );
}

/// The address of a server typed alone, as a backup server in the
/// settings: as the server of the credentials. Null when it is not one.
Uri? readServerAddress(String typed) {
  final address = parseServerAddress(typed);
  return address == null || !_looksLikeHost(address.host) ? null : address;
}

/// A link typed alone, as a TV guide in the settings: an `http` or
/// `https` address, the scheme added when it is missing. Null when it is
/// not one.
Uri? readLink(String typed) {
  final text = typed.trim();
  if (text.isEmpty) return null;
  return _address(_hasScheme(text) ? text : 'http://$text');
}

final _scheme = RegExp(r'^[a-z][a-z0-9+.\-]*://', caseSensitive: false);

bool _hasScheme(String text) => _scheme.hasMatch(text);

/// [link] when it is an `http` or `https` address of a server.
Uri? _address(String link) {
  final uri = Uri.tryParse(link);
  if (uri == null ||
      !(uri.isScheme('http') || uri.isScheme('https')) ||
      !_looksLikeHost(uri.host)) {
    return null;
  }
  return uri;
}

/// Whether [host] can be the name of a server: a domain with a dot, an IP
/// address, or `localhost`. A word alone (`monserveur`) is a typing
/// mistake far more often than a machine of the local network.
bool _looksLikeHost(String host) =>
    host == 'localhost' ||
    host.contains(':') ||
    (host.contains('.') && !host.startsWith('.') && !host.endsWith('.'));
