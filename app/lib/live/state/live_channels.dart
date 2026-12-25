import 'dart:math';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/first_sorting/state/country_picker.dart';
import 'package:screen_one/first_sorting/state/home_country.dart';
import 'package:screen_one/live/state/live_list.dart';
import 'package:screen_one/live/state/read_once.dart';
import 'package:screen_one/profiles/state/profile_list.dart';
import 'package:screen_one/settings/state/device_region.dart';
import 'package:screen_one/subscriptions/state/active_subscription.dart';
import 'package:screen_one_core/screen_one_core.dart';

part 'live_channels.g.dart';

/// The subscription whose channels the screens show; null without one.
@riverpod
Future<Subscription?> liveSource(Ref ref) =>
    ref.watch(activeSubscriptionProvider.future);

/// The countries and regions the viewer shows: a channel of another one
/// is foreign, and the banner says its country. Before a choice, the
/// country of the device and International.
@riverpod
Future<Set<String>> liveCountries(Ref ref) async {
  final defaults = defaultCountriesOf(ref.watch(deviceRegionProvider));
  final source = await ref.watch(liveSourceProvider.future);
  if (source == null) return defaults;
  final choices = await ref.watch(countryChoiceRepositoryProvider.future);
  return await choices.shown(source.id) ?? defaults;
}

/// The channels of each country and region of the subscription, adult
/// channels left out.
@riverpod
Future<Map<String, int>> liveCountryCounts(Ref ref) async {
  final source = await ref.watch(liveSourceProvider.future);
  if (source == null) return const {};
  final channels = await ref.watch(channelRepositoryProvider.future);
  return await channels.countries(source.id);
}

/// The countries the viewer shows that the subscription has, in the order
/// of the first sorting: the suggested ones first, then those with the
/// most channels.
@riverpod
Future<List<String>> shownCountries(Ref ref) async {
  final suggestions = suggestedCountriesOf(ref.watch(deviceRegionProvider));
  final shown = await ref.watch(liveCountriesProvider.future);
  final counts = await ref.watch(liveCountryCountsProvider.future);
  return CountryPicking.of(
    counts,
    suggestions: suggestions,
    chosen: shown,
  ).shown;
}

/// The country the guide visits, if any (`GuideTV.dc.html`): the genres
/// and the provider's lists show only its channels until the visit ends.
/// Nothing is kept: the countries shown stay as they are.
@Riverpod(keepAlive: true)
class CountryVisit extends _$CountryVisit {
  @override
  String? build() => null;

  /// Visits [country], in place of the one visited, if any.
  void start(String country) {
    if (country != state) state = country;
  }

  /// Back to the countries shown.
  void end() => state = null;
}

/// The countries whose channels the genres and the provider's lists hold:
/// the country visited, or those the viewer shows.
@riverpod
Future<Set<String>> browsedCountries(Ref ref) async {
  if (ref.watch(countryVisitProvider) case final visit?) return {visit};
  return await ref.watch(liveCountriesProvider.future);
}

/// Shows [country] along with the others, or stops showing it: false, and
/// nothing changes, for the last one shown, or without a subscription.
Future<bool> chooseCountryOf(
  Ref ref,
  String country, {
  required bool shown,
}) async {
  final source = await ref.once(liveSourceProvider.future);
  if (source == null) return false;
  final before = await ref.once(liveCountriesProvider.future);
  final after = shown ? {...before, country} : ({...before}..remove(country));
  if (after.isEmpty) return false;
  final choices = await ref.once(countryChoiceRepositoryProvider.future);
  await choices.choose(source.id, after, at: ref.read(clockProvider).now());
  if (ref.mounted) ref.invalidate(liveCountriesProvider);
  return true;
}

/// The provider's lists that hold channels of the countries browsed, in
/// the provider's order.
///
/// A child's profile up to 10 has none: they mix every genre.
@riverpod
Future<List<ProviderCategory>> providerCategories(Ref ref) async {
  final source = await ref.watch(liveSourceProvider.future);
  if (source == null) return const [];
  final access = await ref.watch(channelAccessProvider.future);
  if (access == ChannelAccess.kidsOnly) return const [];
  final countries = await ref.watch(browsedCountriesProvider.future);
  final channels = await ref.watch(channelRepositoryProvider.future);
  return await channels.providerCategories(
    source.id,
    countries: countries,
    adults: access == ChannelAccess.withAdults,
  );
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

/// The channels of [genre] in the countries browsed, in the provider's
/// order.
@riverpod
Future<List<SortedChannel>> genreChannels(Ref ref, ChannelGenre genre) async {
  final source = await ref.watch(liveSourceProvider.future);
  if (source == null) return const [];
  final countries = await ref.watch(browsedCountriesProvider.future);
  final channels = await ref.watch(channelRepositoryProvider.future);
  return await channels.channelsOfGenre(source.id, genre, countries: countries);
}

/// The channels of [list], in its order: by number for « Mes chaînes »,
/// the last watched first for « Récentes », the provider's order for a
/// genre and a list of the provider. A channel the list keeps that the
/// source no longer has is left out, and those the profile watching does
/// not see.
@riverpod
Future<List<LiveChannel>> liveChannels(Ref ref, LiveList list) async {
  final access = await ref.watch(channelAccessProvider.future);
  return [
    for (final channel in await ref.watch(_listedChannelsProvider(list).future))
      if (access.shows(channel.channel.genre)) channel,
  ];
}

/// The channels of [list], before those the profile does not see are left
/// out (`liveChannels`).
@riverpod
Future<List<LiveChannel>> _listedChannels(Ref ref, LiveList list) async {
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
  if (list case ProviderList(:final categoryId)) {
    final countries = await ref.watch(browsedCountriesProvider.future);
    final access = await ref.watch(channelAccessProvider.future);
    return [
      for (final channel in await channels.channelsOfCategory(
        source.id,
        categoryId,
        countries: countries,
        adults: access == ChannelAccess.withAdults,
      ))
        (channel: channel, number: numbers[channel.key]),
    ];
  }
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
    GenreList() || ProviderList() => const <String>[],
  };
  final found = await channels.channelsWithKeys(source.id, keys);
  return [
    for (final key in keys)
      if (found[key] case final channel?)
        (channel: channel, number: numbers[key]),
  ];
}
