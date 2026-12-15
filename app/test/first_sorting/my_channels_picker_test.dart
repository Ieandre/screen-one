import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one/first_sorting/state/my_channels_picker.dart';
import 'package:screen_one_core/screen_one_core.dart';

import '../support/sorting.dart';

void main() {
  final tnt = tntWithout19();
  final canal = frenchChannel('Canal+');
  final bein = frenchChannel('beIN SPORTS 1');

  MyChannelsPicking picking({Map<String, int>? kept}) =>
      MyChannelsPicking.of(tnt: tnt, suggested: [canal, bein], kept: kept);

  test('numbers the TNT, a channel the list lacks left free', () {
    final first = picking();

    expect(first.tnt, hasLength(25));
    expect(first.tntFound, 24);
    expect(first.tnt.first, (number: 1, name: 'TF1', channel: tnt.first));
    expect(first.tnt[18], (number: 19, name: 'Novo19', channel: null));
    expect(first.numbers, {
      for (final channel in tnt) channel.key: channel.countryNumber!,
    });
    expect(first.addedCount, 0);
  });

  test('takes a channel of the TNT out, and puts it back', () {
    final (removed, out) = picking().pressTnt(1);

    expect(removed, (
      kind: MyChannelsChangeKind.removed,
      name: 'TF1',
      number: 1,
    ));
    expect(out.removed, {1});
    expect(out.numbers.containsKey('FR/TF1'), isFalse);

    final (restored, back) = out.pressTnt(1);
    expect(restored.kind, MyChannelsChangeKind.restored);
    expect(back.numbers['FR/TF1'], 1);
  });

  test('says a channel of the TNT is missing, and changes nothing', () {
    final first = picking();

    final (change, same) = first.pressTnt(19);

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
}
