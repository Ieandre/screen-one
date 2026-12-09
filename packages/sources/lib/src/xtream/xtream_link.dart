import 'package:screen_one_sources/src/server_address.dart';

/// Sign-in details found in a link to an Xtream Codes server.
typedef XtreamLogin = ({Uri server, String username, String password});

const _linkFiles = {'get.php', 'player_api.php'};

/// Recognizes a link to an Xtream Codes server, such as a playlist link
/// `…/get.php?username=…&password=…&type=m3u`.
///
/// The app then offers the Xtream Codes API instead of the playlist: it is
/// richer and faster (DECISIONS.md, point 3). Returns `null` for any other
/// link.
XtreamLogin? parseXtreamLink(String link) {
  final uri = Uri.tryParse(link.trim());
  if (uri == null ||
      uri.pathSegments.isEmpty ||
      !_linkFiles.contains(uri.pathSegments.last.toLowerCase())) {
    return null;
  }
  final username = uri.queryParameters['username'];
  final password = uri.queryParameters['password'];
  final server = parseServerAddress(link);
  if (username == null ||
      username.isEmpty ||
      password == null ||
      password.isEmpty ||
      server == null) {
    return null;
  }
  return (server: server, username: username, password: password);
}
