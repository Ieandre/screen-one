import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_sources/src/m3u/scan.dart';

/// Video file extensions that mark an on-demand title rather than a channel.
const _videoFiles = {'mp4', 'mkv', 'avi', 'mov', 'm4v', 'wmv', 'webm'};

/// Directives `#EXTVLCOPT` that carry an HTTP header, and the header.
const _vlcHeaders = {
  'http-user-agent': 'User-Agent',
  'http-referrer': 'Referer',
  'http-referer': 'Referer',
  'http-origin': 'Origin',
};

/// Header names written after `|` at the end of an address (Kodi style), in
/// their usual case.
const _pipeHeaders = {
  'user-agent': 'User-Agent',
  'referer': 'Referer',
  'referrer': 'Referer',
  'origin': 'Origin',
  'cookie': 'Cookie',
};

/// Reads an M3U playlist, one line at a time.
///
/// There is no formal M3U standard (DECISIONS.md, point 3): the reader
/// accepts the forms met in practice. `#EXTINF` attributes with double,
/// single or no quotes, `#EXTGRP` categories, `#EXTVLCOPT` and `#EXTHTTP`
/// headers, headers after `|` at the end of an address, Windows line ends.
/// The playlist is never held whole: a provider's full playlist can list
/// 250,000 entries.
final class M3uReader {
  /// TV guide addresses announced by the playlist (`url-tvg`, `x-tvg-url`).
  List<Uri> get guideUrls => List.unmodifiable(_guideUrls);
  final _guideUrls = <Uri>[];

  /// Number of address lines that could not be read.
  int get skipped => _skipped;
  var _skipped = 0;

  var _sawHeader = false;
  var _sawContent = false;
  var _entries = 0;
  Map<String, String> _attributes = {};
  String? _title;
  String? _group;
  final _headers = <String, String>{};

  /// Reads [line], and returns the entry it completes, if any.
  ///
  /// Throws a [FormatException] when the data is clearly not a playlist (an
  /// HTML page or JSON, sent by some servers instead of an error code).
  PlaylistEntry? addLine(String line) {
    // `trim` takes the byte order mark away too.
    final text = line.trim();
    if (text.isEmpty) return null;
    if (!_sawContent) {
      _sawContent = true;
      if (text.startsWith('<') ||
          text.startsWith('{') ||
          text.startsWith('[')) {
        throw const FormatException('Not an M3U playlist.');
      }
    }
    if (text.startsWith('#')) {
      _directive(text);
      return null;
    }
    return _entry(text);
  }

  /// Checks that the data read was a playlist. Empty data counts as an empty
  /// playlist.
  void close() {
    if (_sawContent && !_sawHeader && _entries == 0) {
      throw const FormatException('Not an M3U playlist.');
    }
  }

  void _directive(String text) {
    // The name ends at the first `:` or space:
    // `#EXTINF:-1 …`, `#EXTM3U url-tvg=…`.
    var end = 0;
    while (end < text.length &&
        text[end] != ':' &&
        !isSpace(text.codeUnitAt(end))) {
      end++;
    }
    final name = text.substring(0, end).toUpperCase();
    final value = end == text.length || text[end] != ':'
        ? ''
        : text.substring(end + 1).trim();
    switch (name) {
      case '#EXTM3U':
        _sawHeader = true;
        final attributes = _readAttributes(text.substring('#EXTM3U'.length));
        for (final key in const ['url-tvg', 'x-tvg-url', 'tvg-url']) {
          for (final address in (attributes[key] ?? '').split(',')) {
            final uri = _webUri(address);
            if (uri != null && !_guideUrls.contains(uri)) _guideUrls.add(uri);
          }
        }
      case '#EXTINF':
        _readExtinf(value);
      case '#EXTGRP':
        _group = value.isEmpty ? null : value;
      case '#EXTVLCOPT':
        final equals = value.indexOf('=');
        if (equals > 0) {
          final header = _vlcHeaders[value.substring(0, equals).toLowerCase()];
          final headerValue = value.substring(equals + 1).trim();
          if (header != null && headerValue.isNotEmpty) {
            _headers[header] = headerValue;
          }
        }
      case '#EXTHTTP':
        _readJsonHeaders(value);
    }
  }

  /// `#EXTINF:<duration> <attributes>,<title>`
  void _readExtinf(String value) {
    var i = 0;
    while (i < value.length) {
      final unit = value.codeUnitAt(i);
      if (unit == 0x20 || unit == comma) break;
      i++;
    }
    final rest = value.substring(i);
    final cut = _titleComma(rest);
    _attributes = _readAttributes(cut < 0 ? rest : rest.substring(0, cut));
    final title = cut < 0 ? '' : rest.substring(cut + 1).trim();
    _title = title.isEmpty ? null : title;
  }

  PlaylistEntry? _entry(String text) {
    final (address, pipeHeaders) = _splitPipeHeaders(text);
    final url = _webUri(address) ?? _streamUri(address);
    final attributes = _attributes;
    final title = _title;
    final group = _group;
    final headers = {..._headers, ...pipeHeaders};
    _attributes = {};
    _title = null;
    _group = null;
    _headers.clear();
    if (url == null) {
      _skipped++;
      return null;
    }
    final name =
        title ??
        _nonEmpty(attributes['tvg-name']) ??
        _decoded(_rawSegments(url).lastOrNull ?? url.host);
    _entries++;
    final archive = int.tryParse(
      attributes['catchup-days'] ?? attributes['timeshift'] ?? '',
    );
    return PlaylistEntry(
      name: name,
      url: url,
      kind: _guessKind(url),
      group: _nonEmpty(attributes['group-title']) ?? group,
      logo: _webUri(attributes['tvg-logo'] ?? ''),
      guideId: _nonEmpty(attributes['tvg-id']),
      guideName: _nonEmpty(attributes['tvg-name']),
      number: int.tryParse(attributes['tvg-chno'] ?? ''),
      archiveDays: archive != null && archive > 0 ? archive : 0,
      headers: headers,
    );
  }

  void _readJsonHeaders(String value) {
    // `#EXTHTTP:{"User-Agent":"…","cookie":"…"}`, a flat JSON object.
    final pairs = RegExp(r'"([^"]+)"\s*:\s*"((?:[^"\\]|\\.)*)"');
    for (final match in pairs.allMatches(value)) {
      final header = _pipeHeaders[match[1]!.toLowerCase()];
      if (header != null && match[2]!.isNotEmpty) {
        _headers[header] = match[2]!.replaceAll(r'\"', '"');
      }
    }
  }
}

/// Index of the comma that starts the title: the first one outside quotes.
int _titleComma(String text) {
  int? quote;
  for (var i = 0; i < text.length; i++) {
    final unit = text.codeUnitAt(i);
    if (quote != null) {
      if (unit == quote) quote = null;
    } else if (unit == doubleQuote || unit == singleQuote) {
      quote = unit;
    } else if (unit == comma) {
      return i;
    }
  }
  return -1;
}

/// Reads `key="value"` pairs, with double, single or no quotes; names are
/// lower-cased.
Map<String, String> _readAttributes(String text) {
  final attributes = <String, String>{};
  var from = 0;
  while (true) {
    final equals = text.indexOf('=', from);
    if (equals < 0) return attributes;
    var nameEnd = equals;
    while (nameEnd > from && isSpace(text.codeUnitAt(nameEnd - 1))) {
      nameEnd--;
    }
    var nameStart = nameEnd;
    while (nameStart > from && isNameUnit(text.codeUnitAt(nameStart - 1))) {
      nameStart--;
    }
    from = equals + 1;
    if (nameStart == nameEnd) continue;
    final (value, end) = _readValue(text, from);
    if (value == null) continue;
    attributes[text.substring(nameStart, nameEnd).toLowerCase()] = value.trim();
    from = end;
  }
}

/// The value that starts at [from], and where it ends; null without any.
(String?, int) _readValue(String text, int from) {
  var start = from;
  while (start < text.length && isSpace(text.codeUnitAt(start))) {
    start++;
  }
  if (start == text.length) return (null, start);
  final first = text.codeUnitAt(start);
  if (first == doubleQuote || first == singleQuote) {
    final end = text.indexOf(text[start], start + 1);
    if (end < 0) return (null, start);
    return (text.substring(start + 1, end), end + 1);
  }
  var end = start;
  while (end < text.length) {
    final unit = text.codeUnitAt(end);
    if (isSpace(unit) ||
        unit == comma ||
        unit == doubleQuote ||
        unit == singleQuote) {
      break;
    }
    end++;
  }
  return end == start ? (null, start) : (text.substring(start, end), end);
}

/// Splits `address|User-Agent=…&Referer=…` into the address and its headers.
(String, Map<String, String>) _splitPipeHeaders(String text) {
  final pipe = text.indexOf('|');
  if (pipe < 0) return (text, const {});
  final headers = <String, String>{};
  for (final pair in text.substring(pipe + 1).split('&')) {
    final equals = pair.indexOf('=');
    if (equals <= 0) continue;
    final header = _pipeHeaders[pair.substring(0, equals).trim().toLowerCase()];
    final value = _decoded(pair.substring(equals + 1), query: true).trim();
    if (header != null && value.isNotEmpty) headers[header] = value;
  }
  return (text.substring(0, pipe), headers);
}

Uri? _webUri(String text) {
  final uri = Uri.tryParse(text.trim());
  if (uri == null ||
      !(uri.isScheme('http') || uri.isScheme('https')) ||
      uri.host.isEmpty) {
    return null;
  }
  return uri;
}

/// Streaming protocols other than HTTP, played as they are.
Uri? _streamUri(String text) {
  final uri = Uri.tryParse(text.trim());
  const schemes = {'rtmp', 'rtmps', 'rtsp', 'rtp', 'udp', 'mms'};
  if (uri == null || !schemes.contains(uri.scheme.toLowerCase())) return null;
  return uri;
}

/// Guesses what an entry is from its address: Xtream Codes servers put
/// `movie` or `series` in it, and on-demand titles end with a video file
/// extension. Anything else is a live channel.
CatalogKind _guessKind(Uri url) {
  final path = url.path.toLowerCase();
  var end = path.length;
  while (end > 0 && path[end - 1] == '/') {
    end--;
  }
  final folders = '${path.substring(0, end)}/';
  if (folders.contains('/series/')) return CatalogKind.series;
  if (folders.contains('/movie/') || folders.contains('/movies/')) {
    return CatalogKind.movie;
  }
  final dot = folders.lastIndexOf('.');
  if (dot >= 0 && _videoFiles.contains(folders.substring(dot + 1, end))) {
    return CatalogKind.movie;
  }
  return CatalogKind.live;
}

/// The segments of the path of [url], still escaped: `Uri.pathSegments`
/// throws on escapes that do not form valid UTF-8.
List<String> _rawSegments(Uri url) =>
    url.path.split('/').where((s) => s.isNotEmpty).toList();

final _brokenEscape = RegExp('%(?![0-9A-Fa-f]{2})');

/// Decodes `%xx` escapes, and keeps the text as it is when they are broken.
String _decoded(String text, {bool query = false}) {
  if (_brokenEscape.hasMatch(text)) return text;
  try {
    return query ? Uri.decodeQueryComponent(text) : Uri.decodeComponent(text);
  } on FormatException {
    // The escapes do not form valid UTF-8.
    return text;
  }
}

String? _nonEmpty(String? text) =>
    text == null || text.trim().isEmpty ? null : text.trim();
