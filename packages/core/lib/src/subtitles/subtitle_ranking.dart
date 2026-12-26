import 'package:screen_one_core/src/subtitles/online_subtitles.dart';

/// Subtitles whose last lines end this close have the same timings.
const _sameLength = Duration(seconds: 2);

/// Subtitles that go on this long after the video are for another cut.
const _overrun = Duration(seconds: 5);

/// Subtitles with less than this share of the usual number of lines only
/// tell some of them: the forced ones, or a part of the movie.
const _leastShare = 0.6;

/// Sorts [files] for a video [duration] long, at [frameRate], in groups that
/// have the same timings: the group most likely to be in time first, and in
/// each group the file to try first. When a group is out of time, so are all
/// its files: only another group may do better.
///
/// The timings most files agree on are those of the version most seen.
List<List<OnlineSubtitle>> rankSubtitles(
  List<OnlineSubtitle> files, {
  Duration? duration,
  double? frameRate,
}) {
  final groups = <List<OnlineSubtitle>>[];
  for (final file in files) {
    final length = file.length;
    final group = length == null
        ? null
        : groups.where((group) {
            final other = group.first.length;
            return other != null && (other - length).abs() <= _sameLength;
          }).firstOrNull;
    group == null ? groups.add([file]) : group.add(file);
  }
  final counts = [
    for (final file in files)
      if (file.lines > 0) file.lines,
  ]..sort();
  final usual = counts.isEmpty ? 0 : counts[counts.length ~/ 2];

  int faults(List<OnlineSubtitle> group) {
    final length = group.first.length;
    var faults = 0;
    if (duration != null && length != null && length > duration + _overrun) {
      faults += 2;
    }
    if (group.every((it) => it.lines > 0 && it.lines < usual * _leastShare)) {
      faults += 2;
    }
    if (_otherSpeed(group, frameRate)) faults++;
    if (group.every((it) => it.isMachineMade)) faults++;
    return faults;
  }

  return [
    for (final (_, group) in _sorted(
      groups,
      (group) => (faults(group), -group.length),
    ))
      [
        for (final (_, file) in _sorted(
          group,
          (file) =>
              (file.isMachineMade ? 1 : 0, file.isHearingImpaired ? 1 : 0),
        ))
          file,
      ],
  ];
}

/// Whether most files of [group] were made for a video that plays faster or
/// slower than one at [frameRate]: a film at 24 frames per second plays 4 %
/// faster at 25. At 30, it keeps its speed.
bool _otherSpeed(List<OnlineSubtitle> group, double? frameRate) {
  if (frameRate == null) return false;
  bool isPal(double rate) =>
      (rate - 25).abs() < 0.01 || (rate - 50).abs() < 0.01;
  var others = 0;
  for (final file in group) {
    final rate = file.frameRate;
    if (rate == null) continue;
    others += isPal(rate) == isPal(frameRate) ? -1 : 1;
  }
  return others > 0;
}

/// [items] sorted by [key], those of the same key left in their order.
List<(int, T)> _sorted<T>(List<T> items, (int, int) Function(T) key) =>
    items.indexed.toList()..sort((a, b) {
      final (a1, a2) = key(a.$2);
      final (b1, b2) = key(b.$2);
      if (a1 != b1) return a1.compareTo(b1);
      if (a2 != b2) return a2.compareTo(b2);
      return a.$1.compareTo(b.$1);
    });
