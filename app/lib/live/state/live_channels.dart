import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/first_sorting/state/country_picker.dart';
import 'package:screen_one/live/state/live_list.dart';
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

/// The channels of [list], in its order: by number for « Mes chaînes »,
/// the last watched first for « Récentes ». A channel the list keeps that
/// the source no longer has is left out.
@riverpod
Future<List<LiveChannel>> liveChannels(Ref ref, LiveList list) async {
  final source = await ref.watch(liveSourceProvider.future);
  if (source == null) return const [];
  final channels = await ref.watch(channelRepositoryProvider.future);
  final mine = await ref.watch(myChannelsRepositoryProvider.future);
  final numbers = await mine.numbers(source.id) ?? const <String, int>{};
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
  };
  final found = await channels.channelsWithKeys(source.id, keys);
  return [
    for (final key in keys)
      if (found[key] case final channel?)
        (channel: channel, number: numbers[key]),
  ];
}
