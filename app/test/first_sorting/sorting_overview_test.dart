import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one/first_sorting/state/sorting_overview.dart';
import 'package:screen_one_core/screen_one_core.dart';

import '../support/sorting.dart';

void main() {
  const source = SourceId('test');
  final evening = DateTime(2026, 12, 10, 20, 30);

  test('says what the sorting did, adult channels apart', () async {
    final channels = aSorting();

    final overview = (await overviewOf(channels, source, now: evening))!;

    expect(overview.entries, 12);
    expect(overview.categories, 3);
    // Adult channels are counted on their own.
    expect(overview.channels, 6);
    expect(overview.genres, 3);
    expect(overview.adult, 1);
    expect(overview.countries, 2);
    expect(overview.removed, 2);
    // 12 entries, 2 left out, 7 channels.
    expect(overview.gathered, 3);
    expect(overview.eventChannels, 2);
    // 5 channels of 6 have a genre other than « Autres ».
    expect(overview.withGenre, closeTo(5 / 6, 1e-9));
    expect(overview.examples, examples);
  });

  test('counts the matches until tomorrow morning', () async {
    final channels = aSorting(matches: 42);

    final overview = (await overviewOf(channels, source, now: evening))!;

    expect(overview.matchesTonight, 42);
    expect(channels.matchWindows, [(evening, DateTime(2026, 12, 11, 6))]);
  });

  test('is null before the first sorting', () async {
    expect(await overviewOf(SortedSource(), source, now: evening), isNull);
  });

  test('has no share of channels with a genre without channels', () async {
    final channels = SortedSource(
      figures: (entries: 1, categories: 1, separators: 1, junk: 0, typos: 0),
    );

    final overview = (await overviewOf(channels, source, now: evening))!;

    expect(overview.channels, 0);
    expect(overview.withGenre, 0);
  });
}
