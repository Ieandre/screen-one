import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/first_sorting/state/country_picker.dart';
import 'package:screen_one/first_sorting/state/home_country.dart';
import 'package:screen_one/settings/state/device_region.dart';
import 'package:screen_one/subscriptions/state/active_subscription.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_sorting/screen_one_sorting.dart';

part 'my_channels_picker.g.dart';

/// The channels suggested at most, after the numbered ones.
const maxSuggestions = 9;

/// A place of the numbering of a country (the TNT in France): its
/// `number`, the `name` of its channel, and the channel if the list has
/// it.
typedef NumberedPlace = ({int number, String name, SortedChannel? channel});

/// The countries « Mes chaînes » starts from: the country whose numbered
/// channels begin it (`numberingCountryOf`), null when none is, and the
/// countries shown, in the order of the first sorting.
typedef MyChannelsCountries = ({String? numbering, List<String> shown});

/// What pressing a channel did, for the screen to say it.
enum MyChannelsChangeKind {
  /// Taken out of « Mes chaînes ».
  removed,

  /// A numbered channel, put back under its number.
  restored,

  /// A channel suggested, added under the next number.
  added,

  /// A numbered channel that the list lacks: nothing changes.
  missing,
}

/// What pressing a channel did: `kind`, to the channel `name`, under
/// `number`.
typedef MyChannelsChange = ({
  MyChannelsChangeKind kind,
  String name,
  int number,
});

/// « Mes chaînes » as the first sorting sets it: the main channels of a
/// country under their numbers (the TNT in France), then channels
/// suggested.
@immutable
final class MyChannelsPicking {
  /// The channels of the list [numbered] in [country], the channels
  /// [suggested], and the numbers [kept] before, by channel key: without
  /// them, all the numbered channels and nothing more. Without [country],
  /// « Mes chaînes » begins empty.
  factory of({
    required String? country,
    required List<SortedChannel> numbered,
    required List<SortedChannel> suggested,
    Map<String, int>? kept,
  }) {
    final byNumber = {
      for (final channel in numbered) channel.countryNumber: channel,
    };
    final places = [
      if (country != null)
        for (final house in countryNumbering(country))
          (
            number: house.number!,
            name: house.name,
            channel: byNumber[house.number],
          ),
    ];
    final shownKeys = {
      for (final (number: _, name: _, :channel) in places) ?channel?.key,
      for (final channel in suggested) channel.key,
    };
    final added = [
      if (kept != null)
        for (final channel in suggested)
          if (kept.containsKey(channel.key)) channel.key,
    ];
    if (kept != null) added.sort((a, b) => kept[a]!.compareTo(kept[b]!));
    return MyChannelsPicking._(
      country: country,
      numbered: places,
      suggested: suggested,
      removed: kept == null
          ? const {}
          : {
              for (final (:number, name: _, :channel) in places)
                if (channel != null && !kept.containsKey(channel.key)) number,
            },
      added: added,
      others: {
        for (final MapEntry(key: channel, value: number)
            in (kept ?? const <String, int>{}).entries)
          if (!shownKeys.contains(channel)) channel: number,
      },
    );
  }

  const new _({
    required this.country,
    required this.numbered,
    required this.suggested,
    required this.removed,
    required this.added,
    required this._others,
  });

  /// The country whose main channels keep their numbers: null when none
  /// does.
  final String? country;

  /// The places of the numbering of [country], by number: the 25 of the
  /// TNT in France.
  final List<NumberedPlace> numbered;

  /// The channels suggested, in the order of `myChannelsSuggestions`.
  final List<SortedChannel> suggested;

  /// The numbers of [numbered] taken out.
  final Set<int> removed;

  /// The keys of the channels suggested that are added, in their order.
  final List<String> added;

  /// The channels kept before that this screen does not show, under their
  /// numbers: they stay.
  final Map<String, int> _others;

  /// How many channels of [numbered] the list has.
  int get numberedFound =>
      numbered.where((place) => place.channel != null).length;

  /// The first number after those of [numbered]: additions take it, then
  /// the next ones. 26 in France, after the TNT; 1 without [country].
  int get firstAdded =>
      numbered.fold(0, (last, place) => max(last, place.number)) + 1;

  /// The number of each channel of « Mes chaînes », by channel key.
  Map<String, int> get numbers {
    final added = _addedNumbers;
    return {
      ..._others,
      for (final (:number, name: _, :channel) in numbered)
        if (channel != null && !removed.contains(number)) channel.key: number,
      for (final channel in suggested) channel.key: ?added[channel.key],
    };
  }

  /// The number of [channel], suggested, if added.
  int? numberOf(SortedChannel channel) => _addedNumbers[channel.key];

  /// Additions take the numbers from [firstAdded], in their order,
  /// skipping those of channels this screen does not show.
  Map<String, int> get _addedNumbers {
    final taken = _others.values.toSet();
    final numbers = <String, int>{};
    var next = firstAdded;
    for (final key in added) {
      while (taken.contains(next)) {
        next++;
      }
      numbers[key] = next++;
    }
    return numbers;
  }

  /// How many channels of « Mes chaînes » this screen added.
  int get addedCount => added.length;

  /// Presses the numbered place [number]: what it did, and what « Mes
  /// chaînes » becomes.
  (MyChannelsChange, MyChannelsPicking) pressNumbered(int number) {
    final place = numbered.firstWhere((place) => place.number == number);
    if (place.channel == null) {
      return (
        (kind: MyChannelsChangeKind.missing, name: place.name, number: number),
        this,
      );
    }
    final out = removed.contains(number);
    return (
      (
        kind: out
            ? MyChannelsChangeKind.restored
            : MyChannelsChangeKind.removed,
        name: place.name,
        number: number,
      ),
      _with(
        removed: out ? ({...removed}..remove(number)) : {...removed, number},
      ),
    );
  }

  /// Presses the channel suggested [channel]: what it did, and what
  /// « Mes chaînes » becomes.
  (MyChannelsChange, MyChannelsPicking) pressSuggested(SortedChannel channel) {
    final key = channel.key;
    if (added.contains(key)) {
      return (
        (
          kind: MyChannelsChangeKind.removed,
          name: channel.name,
          number: numberOf(channel)!,
        ),
        _with(added: [...added]..remove(key)),
      );
    }
    final next = _with(added: [...added, key]);
    return (
      (
        kind: MyChannelsChangeKind.added,
        name: channel.name,
        number: next.numberOf(channel)!,
      ),
      next,
    );
  }

  MyChannelsPicking _with({Set<int>? removed, List<String>? added}) =>
      MyChannelsPicking._(
        country: country,
        numbered: numbered,
        suggested: suggested,
        removed: removed ?? this.removed,
        added: added ?? this.added,
        others: _others,
      );
}

/// The countries « Mes chaînes » of the subscription kept starts from,
/// from the country of the device and the countries shown (DECISIONS.md,
/// point 8, « Au-delà de la France »). No country without an Xtream
/// subscription, or before its channels are there.
///
/// The channels are read once, as `CountryPicker` does.
@riverpod
Future<MyChannelsCountries> myChannelsCountries(Ref ref) async {
  final region = ref.watch(deviceRegionProvider);
  final source = (await ref.watch(activeXtreamSourceProvider.future))?.id;
  if (source == null) return (numbering: null, shown: const <String>[]);
  final channels = await ref.read(channelRepositoryProvider.future);
  final choices = await ref.watch(countryChoiceRepositoryProvider.future);
  final counts = await channels.countries(source);
  final shown = CountryPicking.of(
    counts,
    suggestions: suggestedCountriesOf(region),
    chosen: await choices.shown(source),
  ).shown;
  return (
    numbering: numberingCountryOf(
      region,
      shown: shown,
      listed: counts.keys.toSet(),
    ),
    shown: shown,
  );
}

/// « Mes chaînes » of the subscription kept, as the third step of the
/// first sorting sets it: null without an Xtream subscription, or before
/// its channels are there. An import that ends meanwhile does not undo what
/// is being set.
@riverpod
class MyChannelsPicker extends _$MyChannelsPicker {
  SourceId? _source;

  @override
  Future<MyChannelsPicking?> build() async {
    final source = (await ref.watch(activeXtreamSourceProvider.future))?.id;
    _source = source;
    if (source == null) return null;
    final channels = await ref.read(channelRepositoryProvider.future);
    final mine = await ref.watch(myChannelsRepositoryProvider.future);
    final (:numbering, :shown) = await ref.watch(
      myChannelsCountriesProvider.future,
    );
    if (shown.isEmpty) return null;
    // Without a numbering, the general channels of the countries shown.
    final suggested = numbering == null
        ? await channels.channelsOfGenre(
            source,
            ChannelGenre.general,
            countries: {...shown}..remove(Regions.international),
          )
        : await channels.channelsNamed(
            source,
            country: numbering,
            names: myChannelsSuggestions[numbering] ?? const [],
          );
    return MyChannelsPicking.of(
      country: numbering,
      numbered: numbering == null
          ? const []
          : await channels.numberedChannels(source, numbering),
      suggested: suggested.take(maxSuggestions).toList(),
      kept: await mine.numbers(source),
    );
  }

  /// Presses the numbered place [number]: what it did, or null before the
  /// channels are there.
  MyChannelsChange? pressNumbered(int number) =>
      _press((picking) => picking.pressNumbered(number));

  /// Presses the channel suggested [channel]: what it did, or null before
  /// the channels are there.
  MyChannelsChange? pressSuggested(SortedChannel channel) =>
      _press((picking) => picking.pressSuggested(channel));

  MyChannelsChange? _press(
    (MyChannelsChange, MyChannelsPicking) Function(MyChannelsPicking) press,
  ) {
    final picking = state.value;
    if (picking == null) return null;
    final (change, next) = press(picking);
    state = AsyncData(next);
    return change;
  }

  /// Keeps « Mes chaînes ».
  Future<void> save() async {
    final picking = state.value;
    final source = _source;
    if (picking == null || source == null) return;
    final mine = await ref.read(myChannelsRepositoryProvider.future);
    await mine.keep(source, picking.numbers, at: ref.read(clockProvider).now());
  }
}
