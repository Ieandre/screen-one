/// How alike [a] and [b] are, from 0 to 1: twice the characters of their
/// matching blocks over their total length.
///
/// The same measure as Python's `difflib.SequenceMatcher(None, a, b)
/// .ratio()`, which the prototype uses, for texts under 200 characters
/// (above, Python leaves out the most frequent characters).
double similarity(String a, String b) {
  final total = a.length + b.length;
  if (total == 0) return 1;
  final positions = <String, List<int>>{};
  for (var j = 0; j < b.length; j++) {
    (positions[b[j]] ??= []).add(j);
  }
  var matched = 0;
  final queue = [(0, a.length, 0, b.length)];
  while (queue.isNotEmpty) {
    final (aLow, aHigh, bLow, bHigh) = queue.removeLast();
    final (i, j, size) = _longestMatch(a, positions, aLow, aHigh, bLow, bHigh);
    if (size == 0) continue;
    matched += size;
    if (aLow < i && bLow < j) queue.add((aLow, i, bLow, j));
    if (i + size < aHigh && j + size < bHigh) {
      queue.add((i + size, aHigh, j + size, bHigh));
    }
  }
  return 2 * matched / total;
}

/// The longest common block of `a[aLow:aHigh]` and `b[bLow:bHigh]`: the
/// one that starts first in a, then first in b.
(int, int, int) _longestMatch(
  String a,
  Map<String, List<int>> positions,
  int aLow,
  int aHigh,
  int bLow,
  int bHigh,
) {
  var (bestI, bestJ, bestSize) = (aLow, bLow, 0);
  var lengths = <int, int>{};
  for (var i = aLow; i < aHigh; i++) {
    final next = <int, int>{};
    for (final j in positions[a[i]] ?? const <int>[]) {
      if (j < bLow) continue;
      if (j >= bHigh) break;
      final size = next[j] = (lengths[j - 1] ?? 0) + 1;
      if (size > bestSize) {
        (bestI, bestJ, bestSize) = (i - size + 1, j - size + 1, size);
      }
    }
    lengths = next;
  }
  return (bestI, bestJ, bestSize);
}
