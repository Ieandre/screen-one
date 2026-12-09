/// Readers of XMLTV values, which tolerate the variations met in practice.
library;

final _time = RegExp(
  r'^(\d{4})(\d{2})(\d{2})(\d{2})(\d{2})(\d{2})?\s*'
  r'(?:([+-])(\d{2}):?(\d{2})|Z|UTC|GMT)?$',
  caseSensitive: false,
);

/// Reads an XMLTV time, `20261209214700 +0100`, as a UTC time.
///
/// Seconds and the time zone may be missing; without a time zone the time
/// is UTC, as the XMLTV format says. Returns null when [text] is not a
/// valid time.
DateTime? readXmltvTime(String text) {
  final match = _time.firstMatch(text.trim());
  if (match == null) return null;
  int field(int group) => int.parse(match[group] ?? '0');
  final (year, month, day) = (field(1), field(2), field(3));
  final (hour, minute, second) = (field(4), field(5), field(6));
  final local = DateTime.utc(year, month, day, hour, minute, second);
  // DateTime.utc carries overflows over (31 April becomes 1 May): a time
  // that does not come back the same was not a valid one.
  if (local.month != month ||
      local.day != day ||
      local.hour != hour ||
      local.minute != minute ||
      local.second != second) {
    return null;
  }
  final offsetHours = field(8);
  final offsetMinutes = field(9);
  if (offsetHours > 14 || offsetMinutes > 59) return null;
  final offset = Duration(hours: offsetHours, minutes: offsetMinutes);
  return match[7] == '-' ? local.add(offset) : local.subtract(offset);
}

final _seasonEpisode = RegExp(
  r'S\s*(\d{1,4})\s*[.:\-]?\s*E[a-z]*\.?\s*(\d{1,4})',
  caseSensitive: false,
);
final _crossed = RegExp(r'\b(\d{1,4})\s*x\s*(\d{1,4})\b', caseSensitive: false);
final _episodeOnly = RegExp(
  r'^\s*E(?:p(?:isode)?)?\.?\s*(\d{1,4})\b',
  caseSensitive: false,
);

/// Reads an `episode-num` value, as (season, episode), both counted from 1.
///
/// [system] `xmltv_ns` counts from 0: `0.4.0/1` is season 1, episode 5.
/// Other systems are read as they are shown: `S01E05`, `S1 E5`, `1x05`,
/// `E5`.
(int?, int?) readEpisode(String text, String? system) {
  if (system == 'xmltv_ns') {
    final parts = text.split('.');
    int? part(int index) {
      if (index >= parts.length) return null;
      final number = int.tryParse(parts[index].split('/').first.trim());
      return number == null || number < 0 || number > 9999 ? null : number + 1;
    }

    return (part(0), part(1));
  }
  final match = _seasonEpisode.firstMatch(text) ?? _crossed.firstMatch(text);
  if (match != null) return (int.parse(match[1]!), int.parse(match[2]!));
  final episode = _episodeOnly.firstMatch(text);
  return (null, episode == null ? null : int.parse(episode[1]!));
}

/// Reads the year of a `date` value (`2021`, `20210512`).
int? readYear(String text) {
  final match = RegExp(r'^\s*(\d{4})').firstMatch(text);
  final year = match == null ? null : int.parse(match[1]!);
  return year != null && year >= 1880 && year <= 2200 ? year : null;
}

/// Reads a web address (http or https), or returns null.
Uri? readWebAddress(String? text) {
  final uri = Uri.tryParse(text?.trim() ?? '');
  if (uri == null ||
      !(uri.isScheme('http') || uri.isScheme('https')) ||
      uri.host.isEmpty) {
    return null;
  }
  return uri;
}
