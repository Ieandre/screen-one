import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one/first_sorting/state/number_examples.dart';

void main() {
  /// « Mes chaînes » with the channels of the TNT [numbers], keyed as the
  /// screen keeps them, and a channel added under 26.
  Map<String, int> mine(Iterable<int> numbers) => {
    for (final number in numbers) 'FR/channel $number': number,
    'FR/Canal+': 26,
  };

  List<NumberExample> examples(Map<String, int>? kept) =>
      numberExamplesOf(kept, country: 'FR');

  test('gives 13 and 21, as the mockup does', () {
    expect(examples(mine([for (var n = 1; n <= 25; n++) n])), [
      (number: 13, name: 'BFMTV'),
      (number: 21, name: 'L’Équipe'),
    ]);
  });

  test('gives another number with two figures for one taken out', () {
    final without13 = [
      for (var n = 1; n <= 25; n++)
        if (n != 13) n,
    ];

    expect(examples(mine(without13)), [
      (number: 10, name: 'TMC'),
      (number: 21, name: 'L’Équipe'),
    ]);
  });

  test('gives numbers with one figure last', () {
    expect(examples(mine([2, 1, 11])), [
      (number: 1, name: 'TF1'),
      (number: 11, name: 'TFX'),
    ]);
    expect(examples(mine([2])), [(number: 2, name: 'France 2')]);
  });

  test('gives none without a channel of the TNT', () {
    expect(examples(mine([])), isEmpty);
    expect(examples(null), isEmpty);
  });

  test('gives the channels of the numbering of the country', () {
    const british = {'GB/BBC One': 1, 'GB/BBC Two': 2, 'GB/E4': 13};

    expect(numberExamplesOf(british, country: 'GB'), [
      (number: 1, name: 'BBC One'),
      (number: 13, name: 'E4'),
    ]);
    expect(numberExamplesOf(mine([1, 2]), country: null), isEmpty);
  });
}
