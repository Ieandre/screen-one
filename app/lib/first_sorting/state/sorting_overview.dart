import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart'
    show ProviderListenableSelect;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/subscriptions/state/catalog_import.dart';
import 'package:screen_one/subscriptions/state/subscription_vault.dart';
import 'package:screen_one_core/screen_one_core.dart';

part 'sorting_overview.g.dart';

/// What the sorting did with the list of a subscription, for the first
/// step of the first sorting (`Organisation.dc.html`).
@immutable
final class SortingOverview {
  /// What a sorting did.
  const new({
    required this.entries,
    required this.categories,
    required this.channels,
    required this.genres,
    required this.countries,
    required this.removed,
    required this.gathered,
    required this.eventChannels,
    required this.matchesTonight,
    required this.withGenre,
    required this.adult,
    required this.examples,
  });

  /// The provider's entries.
  final int entries;

  /// The provider's categories that hold entries.
  final int categories;

  /// The channels, adult ones left out.
  final int channels;

  /// The genres that have channels, adults left out.
  final int genres;

  /// The countries and regions that have channels.
  final int countries;

  /// The separators and the entries that are not channels, left out.
  final int removed;

  /// The entries gathered as versions of another.
  final int gathered;

  /// The channels of events.
  final int eventChannels;

  /// The matches announced from now to tomorrow morning.
  final int matchesTonight;

  /// The share of the channels with a genre other than « Autres », from 0
  /// to 1, adult ones left out.
  final double withGenre;

  /// The adult channels, hidden.
  final int adult;

  /// Examples of what it did, on entries of the provider's list.
  final List<SortingExample> examples;
}

/// The overview of the last sorting of [source], or null before the first
/// one: the matches tonight are counted from [now] to 6:00 the next day.
Future<SortingOverview?> overviewOf(
  ChannelRepository channels,
  SourceId source, {
  required DateTime now,
}) async {
  final last = await channels.lastSorting(source);
  if (last == null) return null;
  final figures = last.figures;
  final genres = await channels.genres(source);
  final countries = await channels.countries(source);
  final adult = genres[ChannelGenre.adult] ?? 0;
  final all = genres.values.fold(0, (sum, count) => sum + count);
  final shown = all - adult;
  final local = now.toLocal();
  final morning = DateTime(local.year, local.month, local.day + 1, 6);
  return SortingOverview(
    entries: figures.entries,
    categories: figures.categories,
    channels: shown,
    genres: genres.keys.where((genre) => genre != ChannelGenre.adult).length,
    countries: countries.length,
    removed: figures.separators + figures.junk,
    gathered: figures.entries - figures.separators - figures.junk - all,
    eventChannels: genres[ChannelGenre.events] ?? 0,
    matchesTonight: await channels.countMatches(source, from: now, to: morning),
    withGenre: shown == 0
        ? 0
        : (shown - (genres[ChannelGenre.other] ?? 0)) / shown,
    adult: adult,
    examples: await channels.examples(source),
  );
}

/// What the sorting did with the list of the subscription kept, once its
/// channels are sorted: null until then, or without an Xtream
/// subscription.
@riverpod
Future<SortingOverview?> sortingOverview(Ref ref) async {
  // Again once the channels of an import under way are sorted.
  ref.watch(
    catalogImportProvider.select(
      (progress) => progress?.parts[ImportPart.channels],
    ),
  );
  final kept = await ref.watch(subscriptionVaultProvider).read();
  final subscription = kept.whereType<XtreamSubscription>().firstOrNull;
  if (subscription == null) return null;
  final overview = await overviewOf(
    await ref.watch(channelRepositoryProvider.future),
    subscription.id,
    now: ref.watch(clockProvider).now(),
  );
  return overview;
}
