import 'dart:math';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/first_sorting/state/country_picker.dart';
import 'package:screen_one/live/state/live_list.dart';
import 'package:screen_one/live/state/read_once.dart';
import 'package:screen_one/subscriptions/state/subscription_vault.dart';
import 'package:screen_one_core/screen_one_core.dart';

part 'live_channels.g.dart';

/// The subscription whose channels the screens show; null without one.
@riverpod
Future<XtreamSource?> liveSource(Ref ref) async {
  final kept = await ref.watch(subscriptionVaultProvider).read();
  return kept.whereType<XtreamSubscription>().firstOrNull?.source;
}

/// The countries and regions the viewer shows: a channel of another one
/// is foreign, and the banner says its country.
@riverpod
Future<Set<String>> liveCountries(Ref ref) async {
  final source = await ref.watch(liveSourceProvider.future);
  if (source == null) return defaultCountries;
  final choices = await ref.watch(countryChoiceRepositoryProvider.future);
  return await choices.shown(source.id) ?? defaultCountries;
}

/// The number of each channel of « Mes chaînes », by the key of the
/// channel.
@riverpod
Future<Map<String, int>> myNumbers(Ref ref) async {
  final source = await ref.watch(liveSourceProvider.future);
  if (source == null) return const {};
  final mine = await ref.watch(myChannelsRepositoryProvider.future);
  return await mine.numbers(source.id) ?? const {};
}

/// A channel added to « Mes chaînes », or taken out, and its number there.
typedef MineChange = ({bool added, int number});

/// Adds [channel] to « Mes chaînes » after the last number, or takes it
/// out; null without a subscription, or once [ref] is gone.
Future<MineChange?> toggleMineOf(Ref ref, SortedChannel channel) async {
  final source = await ref.once(liveSourceProvider.future);
  if (source == null) return null;
  final repository = await ref.once(myChannelsRepositoryProvider.future);
  final numbers = {...?(await repository.numbers(source.id))};
  final key = channel.key;
  final removed = numbers.remove(key);
  final number = removed ?? numbers.values.fold(0, max) + 1;
  if (removed == null) numbers[key] = number;
  await repository.keep(source.id, numbers, at: ref.read(clockProvider).now());
  if (!ref.mounted) return null;
  ref.invalidate(myNumbersProvider);
  return (added: removed == null, number: number);
}

/// The channels of [genre] in the countries shown, in the provider's
/// order.
@riverpod
Future<List<SortedChannel>> genreChannels(Ref ref, ChannelGenre genre) async {
  final source = await ref.watch(liveSourceProvider.future);
  if (source == null) return const [];
  final countries = await ref.watch(liveCountriesProvider.future);
  final channels = await ref.watch(channelRepositoryProvider.future);
  return await channels.channelsOfGenre(source.id, genre, countries: countries);
}

/// The channels of [list], in its order: by number for « Mes chaînes »,
/// the last watched first for « Récentes », the provider's order for a
/// genre. A channel the list keeps that the source no longer has is left
/// out.
@riverpod
Future<List<LiveChannel>> liveChannels(Ref ref, LiveList list) async {
  final source = await ref.watch(liveSourceProvider.future);
  if (source == null) return const [];
  final numbers = await ref.watch(myNumbersProvider.future);
  if (list case final GenreList list) {
    final all = await ref.watch(genreChannelsProvider(list.genre).future);
    return [
      for (final channel in list.pick(all, ref.read(clockProvider).now()))
        (channel: channel, number: numbers[channel.key]),
    ];
  }
  final channels = await ref.watch(channelRepositoryProvider.future);
  final keys = switch (list) {
    MineList() => [
      for (final MapEntry(:key)
          in numbers.entries.toList()
            ..sort((a, b) => a.value.compareTo(b.value)))
        key,
    ],
    RecentList() => [
      for (final recent in await (await ref.watch(
        recentChannelsRepositoryProvider.future,
      )).recent(source.id))
        recent.channel,
    ],
    GenreList() => const <String>[],
  };
  final found = await channels.channelsWithKeys(source.id, keys);
  return [
    for (final key in keys)
      if (found[key] case final channel?)
        (channel: channel, number: numbers[key]),
  ];
}
