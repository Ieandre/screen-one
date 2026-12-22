import 'package:screen_one_core/screen_one_core.dart';

/// Where a TV guide says nothing, for the channels it is asked about: what
/// another guide can fill in, without ever touching what the first one
/// gives.
///
/// Two guides of one channel never agree to the minute. Programs of the
/// other guide are therefore kept only between those of the first one, cut
/// where they meet ([fill]).
final class GuideGaps {
  /// The gaps of the channels [channelIds]: the whole time, until the
  /// programs of the first guide are [note]d.
  new(Iterable<String> channelIds)
    : _programs = {for (final id in channelIds) _keyOf(id): []};

  /// What is left of a program once cut, at least: shorter, it only comes
  /// from two guides that do not agree to the minute.
  static const shortest = Duration(minutes: 5);

  /// How long the last program of a channel is taken to last, when the
  /// first guide does not say.
  static const _assumed = Duration(hours: 1);

  /// The programs of the first guide, by channel, as they come.
  final Map<String, List<_Span>> _programs;

  /// When the first guide says something, by channel: in order, apart.
  /// Worked out once, at the first question about a channel.
  final _told = <String, List<_Told>>{};

  /// Guides and lists do not write the identifiers in the same case.
  static String _keyOf(String channelId) => channelId.toLowerCase();

  /// Whether [channelId] is one of the channels asked about.
  bool concerns(String channelId) => _programs.containsKey(_keyOf(channelId));

  /// Notes [program], that the first guide gives.
  void note(GuideProgram program) {
    final key = _keyOf(program.channelId);
    _programs[key]?.add((start: program.start, end: program.end));
    _told.remove(key);
  }

  /// How long the first guide says nothing of [channelId], between [from]
  /// and [until].
  Duration missing(
    String channelId, {
    required DateTime from,
    required DateTime until,
  }) {
    var missing = until.difference(from);
    for (final told in _toldOf(_keyOf(channelId))) {
      final start = told.start.isAfter(from) ? told.start : from;
      final end = told.end.isBefore(until) ? told.end : until;
      if (end.isAfter(start)) missing -= end.difference(start);
    }
    return missing;
  }

  /// The part of [program], of another guide, that falls in a gap: its
  /// first one, when it spans several. Null when the first guide already
  /// says what is on.
  GuideProgram? fill(GuideProgram program) {
    if (!concerns(program.channelId)) return null;
    var start = program.start;
    var end = program.end;
    for (final told in _toldOf(_keyOf(program.channelId))) {
      if (!told.end.isAfter(start)) continue;
      if (told.start.isAfter(start)) {
        // The first program of the first guide after the gap.
        if (end == null || told.start.isBefore(end)) end = told.start;
        break;
      }
      start = told.end;
    }
    final cutAtStart = start != program.start;
    if (!cutAtStart && end == program.end) return program;
    // Without its end, what is left after its start is not known.
    if (cutAtStart && program.end == null) return null;
    if (end!.difference(start) < shortest) return null;
    return program.copyWith(start: start, end: end);
  }

  List<_Told> _toldOf(String key) => _told[key] ??= _join(_programs[key]);

  static List<_Told> _join(List<_Span>? programs) {
    if (programs == null) return const [];
    final sorted = [...programs]..sort((a, b) => a.start.compareTo(b.start));
    final joined = <_Told>[];
    for (final (index, program) in sorted.indexed) {
      final end =
          program.end ??
          (index + 1 < sorted.length
              ? sorted[index + 1].start
              : program.start.add(_assumed));
      final last = joined.lastOrNull;
      if (last == null || program.start.isAfter(last.end)) {
        joined.add((start: program.start, end: end));
      } else if (end.isAfter(last.end)) {
        joined.last = (start: last.start, end: end);
      }
    }
    return joined;
  }
}

/// A program, with its end when the guide gives it.
typedef _Span = ({DateTime start, DateTime? end});

/// A time without a gap.
typedef _Told = ({DateTime start, DateTime end});
