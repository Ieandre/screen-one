// Long regular expressions are split in adjacent strings.
// ignore_for_file: missing_whitespace_between_adjacent_strings

import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_sorting/src/text.dart';

/// The clocks against which the times of matches are read.
final class MatchClocks {
  /// Creates the clocks: [now] and the offset of the provider's server.
  const new({required this.now, this.serverOffset = Duration.zero});

  /// The current time.
  final DateTime now;

  /// How far the server's clock is ahead of UTC.
  final Duration serverOffset;
}

const _months = [
  'jan', 'feb', 'mar', 'apr', 'may', 'jun', //
  'jul', 'aug', 'sep', 'oct', 'nov', 'dec',
];
const _monthNames = 'Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec';

final RegExp _isoTime = pattern(
  r'\((\d{4})-(\d{2})-(\d{2}) (\d{2}):(\d{2})(?::\d{2})?\)',
);
final RegExp _americanTime = pattern(
  '(?:@\\s*)?\\b($_monthNames)\\w*\\s+(\\d{1,2})(?:st|nd|rd|th)?\\s+'
  r'(\d{1,2}):(\d{2})\s*([AP]M)\b',
  ignoreCase: true,
);
final RegExp _clockTime = pattern(
  r'\b(\d{1,2}):(\d{2})\s*(am|pm)?\b',
  ignoreCase: true,
);
final RegExp _hourTime = pattern(
  r'\b(\d{1,2})()\s*(am|pm)\b',
  ignoreCase: true,
);
final RegExp _noise = pattern(
  r'\b(UPCOMING|LIVE NOW)\b|\bET\b|\(\s*\)|[=_]|'
  r'^\s*((UHD|FHD|HD|SD|HEVC|4K)\s+)+',
);
final RegExp _leadingDate = pattern(
  '^\\s*($_monthNames)\\w*\\.?\\s+\\d{1,2}(st|nd|rd|th)?\\s*[-–:|]\\s*',
  ignoreCase: true,
);
final RegExp _parts = pattern(r'\s+\|\s+');
final RegExp _versus = pattern(r'\s+(?:vs\.?|v|x|@)\s+', ignoreCase: true);
final RegExp _competitionFirst = pattern(r'^(.{3,60}?)\s(?:-|:)\s(.+)$');
final RegExp _trailingParentheses = pattern(r'\s*\([^)]*\)\s*$');
final RegExp _roundName = pattern(r'^(Quartas|Round|Ronde)\b');
final RegExp _manySpaces = pattern(r'\s{2,}');
final RegExp _longSports = pattern('cricket|tennis|golf|f1|grand prix|motogp');
final RegExp _mediumSports = pattern('nba|nhl|nfl|basket|hockey|ncaa');

/// Reads the match that an event channel announces between brackets,
/// such as « UEFA Champions League | Lens vs Lille (2026-12-07 19:00) ».
///
/// Three ways of writing the time are read:
/// - « (2026-12-07 19:00:00) », in the server's time;
/// - « Dec 7 7:00 PM », in US Eastern time;
/// - « 17:45pm » or « 8pm », today in the server's time.
///
/// Returns null when there is no title.
ChannelEvent? readMatch(String info, MatchClocks clocks) {
  var t = info.trim();
  DateTime? start;
  final serverToday = clocks.now.toUtc().add(clocks.serverOffset);
  if (_isoTime.firstMatch(t) case final match?) {
    final [year, month, day, hour, minute] = _numbers(match, 1, 5);
    start = _time(year, month, day, hour, minute, clocks.serverOffset);
    t = _without(t, match);
  } else if (_americanTime.firstMatch(t) case final match?) {
    final month = _months.indexOf(match[1]!.substring(0, 3).toLowerCase()) + 1;
    final [day, hour12, minute] = _numbers(match, 2, 4);
    final hour = hour12 % 12 + (match[5]!.toUpperCase() == 'PM' ? 12 : 0);
    start = _latestAmericanTime(month, day, hour, minute, clocks.now);
    t = _without(t, match);
  } else if (_clockTime.firstMatch(t) ?? _hourTime.firstMatch(t)
      case final match?) {
    var hour = int.parse(match[1]!);
    final minute = int.tryParse(match[2] ?? '') ?? 0;
    final half = match[3]?.toLowerCase();
    if (half == 'pm' && hour < 12) hour += 12;
    if (half == 'am' && hour == 12) hour = 0;
    start = _time(
      serverToday.year,
      serverToday.month,
      serverToday.day,
      hour,
      minute,
      clocks.serverOffset,
    );
    t = _without(t, match);
  }
  t = t.replaceAll(_noise, ' ').replaceFirst(_leadingDate, '');
  final parts = [
    for (final part in t.split(_parts))
      if (stripChars(part, ' -:|').isNotEmpty) stripChars(part, ' -:|'),
  ];
  final matchIndex = parts.indexWhere(_versus.hasMatch);
  String title;
  var competition = '';
  if (matchIndex < 0) {
    title = parts.isEmpty ? '' : parts.first;
    competition = parts.skip(1).take(1).join(' · ');
  } else {
    var part = parts[matchIndex];
    final split = _competitionFirst.firstMatch(part);
    if (split != null && _versus.hasMatch(split[2]!)) {
      competition = split[1]!;
      part = split[2]!;
    }
    part = part.replaceAll(_trailingParentheses, '');
    final versus = _versus.firstMatch(part);
    title = versus == null
        ? part
        : '${part.substring(0, versus.start).trim()} – '
              '${part.substring(versus.end).trim()}';
    if (competition.isEmpty) {
      final others = [
        for (final (index, other) in parts.indexed)
          if (index != matchIndex && !_roundName.hasMatch(other)) other,
      ];
      if (others.isNotEmpty) competition = others.first;
    }
  }
  title = title.replaceAll(_manySpaces, ' ').trim();
  if (title.isEmpty) return null;
  final sport = lower('$competition $title');
  final minutes = _longSports.hasMatch(sport)
      ? 180
      : _mediumSports.hasMatch(sport)
      ? 150
      : 120;
  return ChannelEvent(
    title: title,
    competition: competition.isEmpty ? null : competition,
    start: start,
    end: start?.add(Duration(minutes: minutes)),
  );
}

List<int> _numbers(RegExpMatch match, int first, int last) => [
  for (var group = first; group <= last; group++) int.parse(match[group]!),
];

String _without(String text, RegExpMatch match) =>
    text.substring(0, match.start) + text.substring(match.end);

/// The UTC time of a wall-clock time [offset] ahead of UTC; null when the
/// date or the time does not exist.
DateTime? _time(
  int year,
  int month,
  int day,
  int hour,
  int minute,
  Duration offset,
) {
  final wall = DateTime.utc(year, month, day, hour, minute);
  if (wall.month != month || wall.day != day || hour > 23 || minute > 59) {
    return null;
  }
  return wall.subtract(offset);
}

/// How far ahead a channel announces a match, at most.
const _announcedAhead = Duration(days: 60);

/// The US Eastern time on [month]/[day] at [hour]:[minute], in the latest
/// year that does not put it more than two months after [now]: names give
/// no year. « Jan 2 » read on 30 December is next year's; « Apr 20 » read
/// in December, a match long played that the provider has not renamed, is
/// this year's.
DateTime? _latestAmericanTime(
  int month,
  int day,
  int hour,
  int minute,
  DateTime now,
) {
  for (var year = now.year + 1; year >= now.year - 1; year--) {
    final wall = _time(year, month, day, hour, minute, Duration.zero);
    if (wall == null) continue;
    final time = wall.subtract(usEasternOffset(wall));
    if (!time.isAfter(now.add(_announcedAhead))) return time;
  }
  return null;
}

/// How far US Eastern time is ahead of UTC at the wall-clock time [wall]:
/// −4 h in summer time, from the second Sunday of March at 2:00 to the
/// first Sunday of November at 2:00, −5 h otherwise.
Duration usEasternOffset(DateTime wall) {
  final summerStart = DateTime.utc(wall.year, 3, _sunday(wall.year, 3, 2), 2);
  final summerEnd = DateTime.utc(wall.year, 11, _sunday(wall.year, 11, 1), 2);
  final summer = !wall.isBefore(summerStart) && wall.isBefore(summerEnd);
  return Duration(hours: summer ? -4 : -5);
}

/// The day of the [nth] Sunday of [month].
int _sunday(int year, int month, int nth) {
  final first = DateTime.utc(year, month);
  final firstSunday = 1 + (DateTime.sunday - first.weekday) % 7;
  return firstSunday + 7 * (nth - 1);
}
