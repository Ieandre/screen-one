import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/titles/data/title_pages.dart';
import 'package:screen_one/titles/state/title_source.dart';
import 'package:screen_one_sources/screen_one_sources.dart';

part 'title_services.g.dart';

/// What the pages of the movies and the series show, through the cache.
@Riverpod(keepAlive: true)
Future<TitlePages> titlePages(Ref ref) async => TitlePages(
  metadata: ref.watch(metadataServiceProvider),
  cache: await ref.watch(metadataCacheProvider.future),
  clock: ref.watch(clockProvider),
);

/// The client of the source of the movies and the series: its pages and
/// the addresses of its videos. Null before a subscription is added.
@riverpod
Future<XtreamClient?> titleClient(Ref ref) async {
  final source = await ref.watch(titleSourceProvider.future);
  if (source == null) return null;
  final client = XtreamClient(
    source: source,
    redactor: ref.watch(redactorProvider),
    clock: ref.watch(clockProvider),
  );
  ref.onDispose(client.close);
  return client;
}
