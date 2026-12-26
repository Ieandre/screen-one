import 'dart:convert';

import 'package:screen_one_core/screen_one_core.dart';

/// The lines of a file of subtitles (SubRip, WebVTT, SubStation Alpha), in
/// order, without their styles: the app has its own.
///
/// The files are made by hand and by many tools: what cannot be read is left
/// out, and the rest is kept.
List<SubtitleCue> readSubtitleFile(String file) {
  final lines = const LineSplitter().convert(file.replaceFirst('\uFEFF', ''));
  final cues = lines.any(_dialogue.hasMatch) ? _readAss(lines) : _readSrt(lines)
    ..sort((a, b) => a.start.compareTo(b.start));
  return cues;
}

final _timing = RegExp(
  r'^\s*(?:(\d+):)?(\d{1,2}):(\d{1,2})[,.](\d{1,3})\s*-->'
  r'\s*(?:(\d+):)?(\d{1,2}):(\d{1,2})[,.](\d{1,3})',
);
final _number = RegExp(r'^\s*\d+\s*$');
final _tag = RegExp('</?[a-zA-Z][^<>]*>');
final _styles = RegExp(r'\{[^{}]*\}');

List<SubtitleCue> _readSrt(List<String> lines) {
  final vtt = lines.firstOrNull?.startsWith('WEBVTT') ?? false;
  final timings = [
    for (final (index, line) in lines.indexed)
      if (_timing.firstMatch(line) case final match?) (index, match),
  ];
  final cues = <SubtitleCue>[];
  for (final (i, (index, match)) in timings.indexed) {
    final last = i + 1 == timings.length;
    var text = lines.sublist(
      index + 1,
      last ? lines.length : timings[i + 1].$1,
    );
    if (vtt) {
      // Notes and names may follow a cue: only an empty line ends it.
      text = text.takeWhile((line) => line.trim().isNotEmpty).toList();
    } else if (!last && text.isNotEmpty && _number.hasMatch(text.last)) {
      // The number of the next cue. An empty line may lie within a cue, or
      // miss between two.
      text.removeLast();
    }
    _add(cues, _time(match, 1), _time(match, 5), text.join('\n'));
  }
  return cues;
}

/// The time in the four groups of [match] from [group].
Duration _time(RegExpMatch match, int group) => Duration(
  hours: int.parse(match[group] ?? '0'),
  minutes: int.parse(match[group + 1]!),
  seconds: int.parse(match[group + 2]!),
  // « ,5 » is half a second.
  milliseconds: int.parse(match[group + 3]!.padRight(3, '0')),
);

final _dialogue = RegExp(r'^Dialogue\s*:', caseSensitive: false);
final _format = RegExp(r'^Format\s*:', caseSensitive: false);
final _events = RegExp(r'^\[Events\]', caseSensitive: false);
final _assTime = RegExp(r'^\s*(\d+):(\d{1,2}):(\d{1,2})[.,](\d{1,3})\s*$');
final _drawing = RegExp(r'\\p[1-9]');

List<SubtitleCue> _readAss(List<String> lines) {
  // The fields in their usual order, unless the file says another.
  var start = 1;
  var end = 2;
  var fields = 10;
  var inEvents = false;
  final cues = <SubtitleCue>[];
  for (final line in lines) {
    if (line.startsWith('[')) inEvents = _events.hasMatch(line);
    if (inEvents && _format.hasMatch(line)) {
      final names = [
        for (final name in line.substring(line.indexOf(':') + 1).split(','))
          name.trim().toLowerCase(),
      ];
      final (from, to) = (names.indexOf('start'), names.indexOf('end'));
      if (from >= 0 && to >= 0 && names.last == 'text') {
        (start, end, fields) = (from, to, names.length);
      }
      continue;
    }
    if (!_dialogue.hasMatch(line)) continue;
    final parts = line.substring(line.indexOf(':') + 1).split(',');
    if (parts.length < fields) continue;
    final from = _assTime.firstMatch(parts[start]);
    final to = _assTime.firstMatch(parts[end]);
    // The text comes last, and may hold commas.
    final text = parts.sublist(fields - 1).join(',');
    if (from == null || to == null || _drawing.hasMatch(text)) continue;
    _add(
      cues,
      _time(from, 1),
      _time(to, 1),
      text.replaceAll(RegExp(r'\\[Nn]'), '\n').replaceAll(r'\h', ' '),
    );
  }
  return cues;
}

/// Adds what [text] says from [start] to [end], if anything.
void _add(List<SubtitleCue> cues, Duration start, Duration end, String text) {
  final said = [
    for (final line
        in text
            .replaceAll(_tag, '')
            .replaceAll(_styles, '')
            .replaceAll('&nbsp;', ' ')
            .replaceAll('&lt;', '<')
            .replaceAll('&gt;', '>')
            .replaceAll('&amp;', '&')
            .split('\n'))
      if (line.trim() case final line when line.isNotEmpty) line,
  ];
  if (said.isEmpty || end <= start) return;
  cues.add(SubtitleCue(start, end, said.join('\n')));
}
