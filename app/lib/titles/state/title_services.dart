import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/subscriptions/state/subscription_client.dart';
import 'package:screen_one/titles/data/title_pages.dart';
import 'package:screen_one/titles/data/title_ratings.dart';
import 'package:screen_one/titles/state/title_source.dart';

part 'title_services.g.dart';

/// What the pages of the movies and the series show, through the cache.
@Riverpod(keepAlive: true)
Future<TitlePages> titlePages(Ref ref) async {
  final pages = TitlePages(
    metadata: ref.watch(metadataServiceProvider),
    clock: ref.watch(clockProvider),
    cache: await ref.watch(metadataCacheProvider.future),
  );
  ref.mounted ? ref.onDispose(pages.close) : pages.close();
  return pages;
}

/// The ratings of IMDb and of the press, through what the device keeps.
@Riverpod(keepAlive: true)
Future<TitleRatings> titleRatings(Ref ref) async => TitleRatings(
  metadata: ref.watch(metadataServiceProvider),
  imdb: await ref.watch(imdbRatingServiceProvider.future),
  kept: await ref.watch(imdbRatingRepositoryProvider.future),
  press: ref.watch(pressRatingServiceProvider),
  cache: await ref.watch(metadataCacheProvider.future),
  clock: ref.watch(clockProvider),
);

/// The client of the source of the movies and the series: its pages and
/// what plays its videos. Null before a subscription is added.
@riverpod
Future<SubscriptionClient?> titleClient(Ref ref) async {
  final source = await ref.watch(titleSourceProvider.future);
  if (source == null) return null;
  final client = await openClient(ref, source);
  if (ref.mounted) {
    ref.onDispose(client.close);
  } else {
    client.close();
  }
  return client;
}
