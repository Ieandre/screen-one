import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one/first_sorting/state/my_channels_picker.dart';
import 'package:screen_one_core/screen_one_core.dart';

import '../support/sorting.dart';

void main() {
  final tnt = tntWithout19();
  final canal = frenchChannel('Canal+');
  final bein = frenchChannel('beIN SPORTS 1');

  MyChannelsPicking picking({Map<String, int>? kept}) => MyChannelsPicking.of(
    country: 'FR',
    numbered: tnt,
    suggested: [canal, bein],
    kept: kept,
  );

  test('numbers the TNT, a channel the list lacks left free', () {
    final first = picking();

    expect(first.country, 'FR');
    expect(first.numbered, hasLength(25));
    expect(first.numberedFound, 24);
    expect(first.numbered.first, (number: 1, name: 'TF1', channel: tnt.first));
    expect(first.numbered[18], (number: 19, name: 'Novo19', channel: null));
    expect(first.firstAdded, 26);
    expect(first.numbers, {
      for (final channel in tnt) channel.key: channel.countryNumber!,
    });
    expect(first.addedCount, 0);
  });

  test('takes a channel of the TNT out, and puts it back', () {
    final (removed, out) = picking().pressNumbered(1);

    expect(removed, (
      kind: MyChannelsChangeKind.removed,
      name: 'TF1',
      number: 1,
    ));
    expect(out.removed, {1});
    expect(out.numbers.containsKey('FR/TF1'), isFalse);

    final (restored, back) = out.pressNumbered(1);
    expect(restored.kind, MyChannelsChangeKind.restored);
    expect(back.numbers['FR/TF1'], 1);
  });

  test('says a channel of the TNT is missing, and changes nothing', () {
    final first = picking();

    final (change, same) = first.pressNumbered(19);

    expect(change, (
      kind: MyChannelsChangeKind.missing,
      name: 'Novo19',
      number: 19,
    ));
    expect(identical(same, first), isTrue);
    expect(same.numbers, first.numbers);
  });

  test('adds channels from 26, in the order added', () {
    final (bySport, first) = picking().pressSuggested(bein);
    final (byCanal, both) = first.pressSuggested(canal);

    expect(bySport, (
      kind: MyChannelsChangeKind.added,
      name: 'beIN SPORTS 1',
      number: 26,
    ));
    expect(byCanal.number, 27);
    expect(both.numberOf(canal), 27);
    expect(both.addedCount, 2);
    expect(both.numbers[bein.key], 26);

    // Taken out, beIN SPORTS 1 frees 26: Canal+ takes it.
    final (removed, left) = both.pressSuggested(bein);
    expect(removed, (
      kind: MyChannelsChangeKind.removed,
      name: 'beIN SPORTS 1',
      number: 26,
    ));
    expect(left.numberOf(bein), isNull);
    expect(left.numberOf(canal), 26);
  });

  test('starts from what was kept, and keeps what it does not show', () {
    final kept = {
      for (final channel in tnt)
        if (channel.name != 'M6') channel.key: channel.countryNumber!,
      bein.key: 27,
      canal.key: 28,
      'FR/Paris Première': 26,
    };

    final again = picking(kept: kept);

    expect(again.removed, {6});
    expect(again.added, [bein.key, canal.key]);
    // 26 is taken by a channel this screen does not show.
    expect(again.numberOf(bein), 27);
    expect(again.numberOf(canal), 28);
    expect(again.numbers['FR/Paris Première'], 26);
    expect(again.numbers, kept);
  });

  test('numbers the main channels of another country, adds after them', () {
    SortedChannel british(String name, int number) => SortedChannel(
      name: name,
      country: 'GB',
      genre: ChannelGenre.general,
      countryNumber: number,
      versions: const [ChannelVersion(streamId: 1, quality: ChannelQuality.hd)],
    );
    final atlantic = british('Sky Atlantic', 0).copyWith(countryNumber: null);

    final first = MyChannelsPicking.of(
      country: 'GB',
      numbered: [british('BBC One', 1), british('BBC Two', 2)],
      suggested: [atlantic],
    );

    expect(first.numbered.first.name, 'BBC One');
    expect(first.numbered.last, (
      number: 27,
      name: 'U&Yesterday',
      channel: null,
    ));
    expect(first.numberedFound, 2);
    expect(first.firstAdded, 28);
    expect(first.pressSuggested(atlantic).$1.number, 28);
  });

  test('begins empty without a numbering, additions from 1', () {
    final first = MyChannelsPicking.of(
      country: null,
      numbered: const [],
      suggested: [canal],
    );

    expect(first.numbered, isEmpty);
    expect(first.numbers, isEmpty);
    expect(first.firstAdded, 1);
    expect(first.pressSuggested(canal).$1.number, 1);
  });
}
