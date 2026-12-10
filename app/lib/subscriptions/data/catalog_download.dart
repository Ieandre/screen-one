import 'dart:async';

import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_database/screen_one_database.dart';
import 'package:screen_one_sources/screen_one_sources.dart';

/// The parts of a catalog, imported one after the other, in this order.
enum ImportPart {
  /// Live channels: first, the use of every day.
  channels,

  /// Movies.
  movies,

  /// Series.
  series,

  /// The TV guide of the channels.
  guide,
}

/// What an import tells along the way.
sealed class ImportNews {
  const new();
}

/// The import of [part] has begun.
final class PartBegun extends ImportNews {
  /// [part] has begun.
  const new(this.part);

  /// The part.
  final ImportPart part;
}

/// [part] is in the database, with [count] entries: channels, movies,
/// series, or programs of the guide.
final class PartReady extends ImportNews {
  /// [part] is ready, with [count] entries.
  const new(this.part, this.count);

  /// The part.
  final ImportPart part;

  /// How many entries it holds.
  final int count;
}

/// [part] could not be received this time, because of [failure]. What the
/// database held of it stays as it was.
final class PartFailed extends ImportNews {
  /// [part] failed, because of [failure].
  const new(this.part, this.failure);

  /// The part.
  final ImportPart part;

  /// Why.
  final SourceFailure failure;
}

/// Imports [parts] of the catalog of an Xtream Codes subscription into
/// [database], one after the other, and [tell]s how it goes.
///
/// - Each part is put in use as soon as it is received: the channels can
///   be watched while the movies arrive.
/// - A part that the provider does not give is told failed, and the next
///   one begins. Any other error stops the import, and is thrown.
/// - The guide keeps the programs of the channels received, when they were
///   received now.
///
/// Heavy work: it runs away from the interface (see `CatalogImporter`).
Future<void> downloadCatalog(
  ScreenOneDatabase database, {
  required SourceId source,
  required XtreamClient client,
  required XmltvClient guides,
  required Clock clock,
  required void Function(ImportNews news) tell,
  Set<ImportPart> parts = const {...ImportPart.values},
}) async {
  Future<void> run(ImportPart part, Future<int> Function() import) async {
    if (!parts.contains(part)) return;
    tell(PartBegun(part));
    try {
      tell(PartReady(part, await import()));
    } on SourceFailure catch (failure) {
      tell(PartFailed(part, failure));
    }
  }

  Future<int> catalog(
    CatalogKind kind,
    Future<int> Function(CatalogImport import) receive,
  ) async {
    final import = await CatalogImport.begin(
      database,
      source: source,
      clock: clock,
    );
    try {
      import.addCategories(kind, await client.categories(kind).toList());
      final count = await receive(import);
      await import.commit();
      return count;
    } on Object {
      await import.abandon();
      rethrow;
    }
  }

  // The guide identifiers of the channels, when they are received now.
  final guideIds = <String>{};
  Set<String>? channels;
  await run(ImportPart.channels, () async {
    final count = await catalog(
      CatalogKind.live,
      (import) => import.addLiveChannels(
        client.liveEntries().map((channel) {
          if (channel.guideId case final id?) guideIds.add(id);
          return channel;
        }),
      ),
    );
    channels = guideIds;
    return count;
  });
  await run(
    ImportPart.movies,
    () => catalog(
      CatalogKind.movie,
      (import) => import.addMovies(client.movies()),
    ),
  );
  await run(
    ImportPart.series,
    () => catalog(
      CatalogKind.series,
      (import) => import.addSeries(client.series()),
    ),
  );
  await run(ImportPart.guide, () async {
    final import = await GuideImport.begin(
      database,
      source: source,
      clock: clock,
    );
    try {
      final count = await import.add(
        guides.read(client.guideUrls, keepChannel: channels?.contains),
      );
      await import.commit();
      return count;
    } on Object {
      await import.abandon();
      rethrow;
    }
  });
}
