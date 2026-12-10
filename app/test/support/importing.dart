import 'dart:async';

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:screen_one/app_services.dart';
import 'package:screen_one/subscriptions/data/catalog_importer.dart';
import 'package:screen_one/subscriptions/state/catalog_import.dart';
import 'package:screen_one_core/screen_one_core.dart';

/// An importer that tells what the test tells it, when it does.
final class FakeImporter implements CatalogImporter {
  /// The imports asked, in order: the subscription and its parts.
  final List<(XtreamSubscription, Set<ImportPart>)> runs = [];

  StreamController<ImportNews>? _news;

  /// Tells [news] to the import running.
  void tell(ImportNews news) => _news!.add(news);

  /// Ends the import running.
  Future<void> end() => _news!.close();

  /// Stops the import running on [error].
  Future<void> stop(Object error) {
    _news!.addError(error);
    return end();
  }

  @override
  Stream<ImportNews> run(
    XtreamSubscription subscription, {
    Set<ImportPart> parts = const {...ImportPart.values},
  }) {
    runs.add((subscription, parts));
    return (_news = StreamController<ImportNews>()).stream;
  }
}

/// A catalog that only says when its parts were [imported], for any
/// source.
final class ImportedCatalog implements CatalogRepository {
  /// A catalog whose parts were [imported]: all of them, just now, by
  /// default, so that none is due for its update.
  new([Map<CatalogKind, DateTime>? imported])
    : imported =
          imported ??
          {for (final kind in CatalogKind.values) kind: DateTime.now()};

  /// When each part was imported.
  final Map<CatalogKind, DateTime> imported;

  @override
  Future<Map<CatalogKind, DateTime>> importedAt(SourceId source) async =>
      imported;

  @override
  Future<List<CategoryCount>> categories(SourceId source, CatalogKind kind) =>
      throw UnimplementedError();

  @override
  Future<CatalogEntry?> entry(SourceId source, CatalogKind kind, int id) =>
      throw UnimplementedError();

  @override
  Future<List<LiveEntry>> liveChannels(
    SourceId source, {
    String? categoryId,
    int offset = 0,
    int limit = 100,
  }) => throw UnimplementedError();

  @override
  Future<List<MovieEntry>> movies(
    SourceId source, {
    String? categoryId,
    int offset = 0,
    int limit = 60,
  }) => throw UnimplementedError();

  @override
  Future<List<SeriesEntry>> series(
    SourceId source, {
    String? categoryId,
    int offset = 0,
    int limit = 60,
  }) => throw UnimplementedError();

  @override
  Future<List<CatalogEntry>> search(
    SourceId source,
    String text, {
    required CatalogKind kind,
    int limit = 50,
  }) => throw UnimplementedError();
}

/// The import through [importer], from [catalog]: nothing touches the
/// device.
List<Override> importing(
  FakeImporter importer, {
  CatalogRepository? catalog,
}) => [
  catalogImporterProvider.overrideWith((ref) => importer),
  catalogRepositoryProvider.overrideWith((ref) => catalog ?? ImportedCatalog()),
];
