import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/subscriptions/state/active_subscription.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_sorting/screen_one_sorting.dart';

part 'my_channels_picker.g.dart';

/// The first number after the TNT: additions take it, then the next ones.
const firstAddedNumber = 26;

/// The channels suggested at most, after the TNT.
const maxSuggestions = 9;

/// A place of the TNT: its `number`, the `name` of its channel, and the
/// channel if the list has it.
typedef TntPlace = ({int number, String name, SortedChannel? channel});

/// What pressing a channel did, for the screen to say it.
enum MyChannelsChangeKind {
  /// Taken out of « Mes chaînes ».
  removed,

  /// A channel of the TNT, put back under its number.
  restored,

  /// A channel suggested, added under the next number.
  added,

  /// A channel of the TNT that the list lacks: nothing changes.
  missing,
}

/// What pressing a channel did: `kind`, to the channel `name`, under
/// `number`.
typedef MyChannelsChange = ({
  MyChannelsChangeKind kind,
  String name,
  int number,
});

/// « Mes chaînes » as the first sorting sets it: the TNT under its
/// numbers, then channels suggested.
@immutable
final class MyChannelsPicking {
  /// The [tnt] channels of the list, the channels [suggested], and the
  /// numbers [kept] before, by channel key: without them, the whole TNT
  /// and nothing more.
  factory of({
    required List<SortedChannel> tnt,
    required List<SortedChannel> suggested,
    Map<String, int>? kept,
  }) {
    final byNumber = {
      for (final channel in tnt) channel.countryNumber: channel,
    };
    final places = [
      for (final house in countryNumbering('FR'))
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
      tnt: places,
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
    required this.tnt,
    required this.suggested,
    required this.removed,
    required this.added,
    required this._others,
  });

  /// The 25 places of the TNT, by number.
  final List<TntPlace> tnt;

  /// The channels suggested, in the order of `myChannelsSuggestions`.
  final List<SortedChannel> suggested;

  /// The numbers of the TNT taken out.
  final Set<int> removed;

  /// The keys of the channels suggested that are added, in their order.
  final List<String> added;

  /// The channels kept before that this screen does not show, under their
  /// numbers: they stay.
  final Map<String, int> _others;

  /// How many channels of the TNT the list has.
  int get tntFound => tnt.where((place) => place.channel != null).length;

  /// The number of each channel of « Mes chaînes », by channel key.
  Map<String, int> get numbers {
    final added = _addedNumbers;
    return {
      ..._others,
      for (final (:number, name: _, :channel) in tnt)
        if (channel != null && !removed.contains(number)) channel.key: number,
      for (final channel in suggested) channel.key: ?added[channel.key],
    };
  }

  /// The number of [channel], suggested, if added.
  int? numberOf(SortedChannel channel) => _addedNumbers[channel.key];

  /// Additions take the numbers from [firstAddedNumber], in their order,
  /// skipping those of channels this screen does not show.
  Map<String, int> get _addedNumbers {
    final taken = _others.values.toSet();
    final numbers = <String, int>{};
    var next = firstAddedNumber;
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

  /// Presses the place of the TNT [number]: what it did, and what
  /// « Mes chaînes » becomes.
  (MyChannelsChange, MyChannelsPicking) pressTnt(int number) {
    final place = tnt.firstWhere((place) => place.number == number);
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
        tnt: tnt,
        suggested: suggested,
        removed: removed ?? this.removed,
        added: added ?? this.added,
        others: _others,
      );
}

/// « Mes chaînes » of the subscription kept, as the third step of the
/// first sorting sets it: null without an Xtream subscription.
@riverpod
class MyChannelsPicker extends _$MyChannelsPicker {
  SourceId? _source;

  @override
  Future<MyChannelsPicking?> build() async {
    final source = (await ref.watch(activeXtreamSourceProvider.future))?.id;
    _source = source;
    if (source == null) return null;
    final channels = await ref.watch(channelRepositoryProvider.future);
    final mine = await ref.watch(myChannelsRepositoryProvider.future);
    final suggested = await channels.channelsNamed(
      source,
      country: 'FR',
      names: myChannelsSuggestions['FR'] ?? const [],
    );
    return MyChannelsPicking.of(
      tnt: await channels.numberedChannels(source, 'FR'),
      suggested: suggested.take(maxSuggestions).toList(),
      kept: await mine.numbers(source),
    );
  }

  /// Presses the place of the TNT [number]: what it did, or null before
  /// the channels are there.
  MyChannelsChange? pressTnt(int number) =>
      _press((picking) => picking.pressTnt(number));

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
