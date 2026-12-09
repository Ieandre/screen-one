/// API files that users often paste with the server address.
const _apiFiles = {'player_api.php', 'get.php', 'panel_api.php', 'xmltv.php'};

/// Reads a server address typed by the user, with or without `http://`, with
/// or without a port, with or without a final `/` (DECISIONS.md, point 3).
///
/// A known API file pasted with the address (`/player_api.php`, `/get.php`…)
/// is removed, with its query. Returns `null` when [input] is not a usable
/// `http` or `https` address.
Uri? parseServerAddress(String input) {
  var text = input.trim();
  if (text.isEmpty) return null;
  if (!text.contains('://')) text = 'http://$text';
  final uri = Uri.tryParse(text);
  if (uri == null ||
      !(uri.isScheme('http') || uri.isScheme('https')) ||
      uri.host.isEmpty) {
    return null;
  }
  final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();
  if (segments.isNotEmpty && _apiFiles.contains(segments.last.toLowerCase())) {
    segments.removeLast();
  }
  return Uri(
    scheme: uri.scheme.toLowerCase(),
    host: uri.host,
    port: uri.hasPort ? uri.port : null,
    pathSegments: segments.isEmpty ? null : segments,
  );
}
