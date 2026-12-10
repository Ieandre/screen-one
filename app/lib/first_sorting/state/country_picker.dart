import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/subscriptions/state/subscription_vault.dart';
import 'package:screen_one_core/screen_one_core.dart';

part 'country_picker.g.dart';

/// A country or region to tick: its code in the sorting and its channels.
typedef CountryOption = ({String code, int channels});

/// The countries suggested, in this order, when the list has them
/// (DECISIONS.md, point 8, « Premier rangement »).
const suggestedCountries = ['FR', 'INT', 'BE', 'CH', 'QC'];

/// The countries shown before the user chose any: France and the channels
/// of no country, mostly big sports events.
const defaultCountries = {'FR', 'INT'};

/// The other countries listed at most: past them, one more place says how
/// many are not listed.
const listedCountries = 18;

/// The countries of a list to tick, and those ticked.
@immutable
final class CountryPicking {
  /// The countries of [counts], their channels by code, with those
  /// [chosen] before ticked: [defaultCountries] without a choice, or the
  /// country with the most channels if the list has neither.
  factory of(Map<String, int> counts, {Set<String>? chosen}) {
    final suggested = [
      for (final code in suggestedCountries)
        if (counts[code] case final channels?) (code: code, channels: channels),
    ];
    final others =
        [
          for (final MapEntry(key: code, value: channels) in counts.entries)
            if (!suggestedCountries.contains(code))
              (code: code, channels: channels),
        ]..sort(
          (a, b) => b.channels != a.channels
              ? b.channels.compareTo(a.channels)
              : a.code.compareTo(b.code),
        );
    final listed = others.length > listedCountries
        ? others.take(listedCountries - 1).toList()
        : others;
    var checked = chosen ?? defaultCountries.intersection(counts.keys.toSet());
    if (!checked.any(counts.containsKey) && counts.isNotEmpty) {
      checked = {
        [...suggested, ...others].first.code,
      };
    }
    return CountryPicking._(
      counts: counts,
      suggested: suggested,
      others: listed,
      unlisted: others.length - listed.length,
      checked: checked,
    );
  }

  const new _({
    required this._counts,
    required this.suggested,
    required this.others,
    required this.unlisted,
    required this.checked,
  });

  final Map<String, int> _counts;

  /// The countries suggested, in the order of [suggestedCountries].
  final List<CountryOption> suggested;

  /// The other countries listed, those with the most channels first.
  final List<CountryOption> others;

  /// How many other countries are not listed.
  final int unlisted;

  /// The countries ticked. It keeps those chosen before that the list no
  /// longer has: they come back with it.
  final Set<String> checked;

  /// The countries ticked that the list has, in the order of the list.
  List<String> get shown => [
    for (final (:code, channels: _) in [...suggested, ...others])
      if (checked.contains(code)) code,
    for (final code in _unlistedCodes)
      if (checked.contains(code)) code,
  ];

  /// The channels of the countries ticked.
  int get channels => shown.fold(0, (sum, code) => sum + (_counts[code] ?? 0));

  Iterable<String> get _unlistedCodes {
    final listed = {
      for (final (:code, channels: _) in [...suggested, ...others]) code,
    };
    final rest = _counts.keys.where((code) => !listed.contains(code)).toList()
      ..sort();
    return rest;
  }

  /// With [code] ticked, or left: null when it is the last one ticked.
  CountryPicking? toggled(String code) {
    final left = checked.contains(code);
    if (left && shown.every((shown) => shown == code)) return null;
    return CountryPicking._(
      counts: _counts,
      suggested: suggested,
      others: others,
      unlisted: unlisted,
      checked: left ? ({...checked}..remove(code)) : {...checked, code},
    );
  }
}

/// The countries of the subscription kept, to tick, as the second step of
/// the first sorting: null without an Xtream subscription.
@riverpod
class CountryPicker extends _$CountryPicker {
  SourceId? _source;

  @override
  Future<CountryPicking?> build() async {
    final kept = await ref.watch(subscriptionVaultProvider).read();
    final source = kept.whereType<XtreamSubscription>().firstOrNull?.id;
    _source = source;
    if (source == null) return null;
    final channels = await ref.watch(channelRepositoryProvider.future);
    final choices = await ref.watch(countryChoiceRepositoryProvider.future);
    return CountryPicking.of(
      await channels.countries(source),
      chosen: await choices.shown(source),
    );
  }

  /// Ticks [code], or leaves it: false, and nothing changes, when it is
  /// the last one ticked.
  bool toggle(String code) {
    final picking = state.value;
    if (picking == null) return true;
    final next = picking.toggled(code);
    if (next == null) return false;
    state = AsyncData(next);
    return true;
  }

  /// Keeps the countries ticked.
  Future<void> save() async {
    final picking = state.value;
    final source = _source;
    if (picking == null || source == null) return;
    final choices = await ref.read(countryChoiceRepositoryProvider.future);
    await choices.choose(
      source,
      picking.checked,
      at: ref.read(clockProvider).now(),
    );
  }
}
