import 'package:screen_one_sorting/src/data/house_channels.dart';
import 'package:test/test.dart';

void main() {
  test('the TNT numbers its 25 channels, once each', () {
    expect(
      [for (final channel in frenchTnt) channel.tnt],
      [for (var number = 1; number <= 25; number++) number],
    );
    expect(frenchTnt.first.name, 'TF1');
    expect(frenchTnt.last.name, 'RMC Life');
  });

  test('suggests French channels that the dictionary knows', () {
    final french = {
      for (final channel in houseChannels)
        if (channel.country == 'FR') channel.name,
    };

    expect(french.containsAll(myChannelsSuggestions), isTrue);
    expect(myChannelsSuggestions.toSet(), hasLength(12));
    // None is on the TNT: they come after it.
    expect(
      frenchTnt
          .map((channel) => channel.name)
          .toSet()
          .intersection(myChannelsSuggestions.toSet()),
      isEmpty,
    );
  });
}
