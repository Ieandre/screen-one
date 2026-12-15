import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one/first_sorting/state/country_picker.dart';

/// The countries suggested to a device in French, in France.
const _french = ['FR', 'INT', 'BE', 'CH', 'QC'];

/// The countries of [counts] to tick, with [suggestions] first.
CountryPicking pick(
  Map<String, int> counts, {
  List<String> suggestions = _french,
  Set<String>? chosen,
}) => CountryPicking.of(counts, suggestions: suggestions, chosen: chosen);

void main() {
  /// [others] countries other than the suggested ones, the first with the
  /// most channels.
  Map<String, int> withOthers(int others) => {
    'FR': 919,
    'INT': 845,
    'BE': 244,
    for (var index = 0; index < others; index++) 'C$index': 500 - index,
  };

  test('suggests the countries of the list, in their order', () {
    final picking = pick(const {'QC': 133, 'BR': 70, 'FR': 919});

    expect(picking.suggested, [
      (code: 'FR', channels: 919),
      (code: 'QC', channels: 133),
    ]);
    expect(picking.others, [(code: 'BR', channels: 70)]);
    expect(picking.unlisted, 0);
  });

  test('lists the other countries, those with the most channels first', () {
    final picking = pick(const {'US': 6110, 'SE': 1177, 'DE': 838, 'AT': 838});

    expect(
      [for (final other in picking.others) other.code],
      ['US', 'SE', 'AT', 'DE'],
    );
  });

  test('lists 18 other countries at most', () {
    expect(pick(withOthers(18)).others, hasLength(18));
    expect(pick(withOthers(18)).unlisted, 0);

    final many = pick(withOthers(100));
    // The 18th place says how many are not listed.
    expect(many.others, hasLength(17));
    expect(many.others.last.code, 'C16');
    expect(many.unlisted, 83);
  });

  test('ticks France and International before a choice', () {
    final picking = pick(withOthers(3));

    expect(picking.checked, {'FR', 'INT'});
    expect(picking.shown, ['FR', 'INT']);
    expect(picking.channels, 919 + 845);
  });

  test('ticks the country of the device and International', () {
    final picking = pick(
      const {'FR': 919, 'INT': 845, 'GB': 412, 'US': 6110},
      suggestions: const ['GB', 'INT', 'US', 'CA', 'IE', 'AU'],
    );

    expect(picking.checked, {'GB', 'INT'});
    expect(picking.shown, ['GB', 'INT']);
    expect([for (final c in picking.suggested) c.code], ['GB', 'INT', 'US']);
  });

  test('ticks the next country of its language when the list lacks it', () {
    final picking = pick(
      const {'FR': 919, 'INT': 845},
      suggestions: const ['BE', 'INT', 'FR', 'CH', 'QC'],
    );

    expect(picking.checked, {'FR', 'INT'});
  });

  test('ticks the biggest country of a list without them', () {
    final picking = pick(const {'BR': 70, 'US': 6110});

    expect(picking.checked, {'US'});
  });

  test('ticks what was chosen, even a country the list lost', () {
    final picking = pick(withOthers(30), chosen: const {'BE', 'C25', 'BR'});

    expect(picking.checked, {'BE', 'C25', 'BR'});
    // Not listed, but shown all the same.
    expect(picking.shown, ['BE', 'C25']);
    expect(picking.channels, 244 + 475);
  });

  test('ticks the biggest country when none chosen is in the list', () {
    final picking = pick(withOthers(2), chosen: const {'BR'});

    expect(picking.checked, {'FR'});
  });

  test('ticks a country, and leaves it', () {
    final picking = pick(withOthers(3));

    final ticked = picking.toggled('C1')!;
    expect(ticked.shown, ['FR', 'INT', 'C1']);
    expect(ticked.channels, 919 + 845 + 499);

    final left = ticked.toggled('FR')!;
    expect(left.shown, ['INT', 'C1']);
    // The rest stays.
    expect(left.others, picking.others);
  });

  test('keeps the last country shown', () {
    final picking = pick(withOthers(1), chosen: const {'BE', 'BR'});

    expect(picking.toggled('BE'), isNull);
    expect(picking.toggled('BR'), isNotNull);
  });

  test('has nothing to tick in an empty list', () {
    final picking = pick(const {});

    expect(picking.suggested, isEmpty);
    expect(picking.checked, isEmpty);
    expect(picking.channels, 0);
  });
}
