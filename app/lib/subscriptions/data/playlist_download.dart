import 'dart:async';

import 'package:screen_one/subscriptions/data/catalog_download.dart';
import 'package:screen_one/subscriptions/data/import_steps.dart';
import 'package:screen_one/subscriptions/data/open_guide.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_database/screen_one_database.dart';
import 'package:screen_one_sorting/screen_one_sorting.dart';
import 'package:screen_one_sources/screen_one_sources.dart';

/// Imports [parts] of a playlist into [database], and [tell]s how it goes:
/// as `downloadCatalog` does for an Xtream Codes subscription, but for what
/// a playlist imposes.
///
/// - One download gives the channels, the movies and the series: they are
///   put in use together, whichever of them is asked.
/// - The places of its videos are numbered after those [known], and given to
///   [keepPlaces] before the videos that refer to them are in use: stopped
///   at any time, what is stored can be played.
/// - The TV guide is read from [guideLinks], the user's own, else from the
///   links the playlist announces. [openGuide] fills its gaps, or stands for
///   it when there is none, and finds the channels by their names too.
///
/// Heavy work: it runs away from the interface (see `CatalogImporter`).
Future<void> downloadPlaylist(
  ScreenOneDatabase database, {
  required SourceId source,
  required PlaylistClient client,
  required XmltvClient guides,
  required Clock clock,
  required void Function(ImportNews news) tell,
  required Map<int, VideoPlace> known,
  required Future<void> Function(Map<int, VideoPlace> places) keepPlaces,
  ReferenceChannels? references,
  String? home,
  Set<ImportPart> parts = const {...ImportPart.values},
  List<Uri> guideLinks = const [],
  OpenGuideReader? openGuide,
}) async {
  void say(ImportNews news, ImportPart part) {
    if (parts.contains(part)) tell(news);
  }

  Set<String>? channels;
  var sorted = const <SortedChannel>[];
  List<Uri>? announced;

  final listParts = [
    for (final part in ImportPart.values)
      if (part != ImportPart.guide) part,
  ];
  if (listParts.any(parts.contains)) {
    say(const PartBegun(ImportPart.channels), ImportPart.channels);
    final _Received received;
    try {
      received = await _receive(
        database,
        source: source,
        client: client,
        clock: clock,
        known: known,
        keepPlaces: keepPlaces,
      );
    } on SourceFailure catch (failure) {
      for (final part in ImportPart.values) {
        say(PartFailed(part, failure), part);
      }
      return;
    }
    announced = received.guides;
    final catalog = received.catalog;
    channels = {for (final channel in received.channels) ?channel.guideId};
    sorted = await storeSortedChannels(
      database,
      source: source,
      categories: catalog.categories(CatalogKind.live),
      entries: received.channels,
      clock: clock,
      references: references,
      home: home,
      playlist: true,
      namedIn: guideLinks.isEmpty ? openGuide?.guide.country : null,
    );
    say(
      PartReady(ImportPart.channels, countShown(sorted)),
      ImportPart.channels,
    );

    final works = WorkStore(database);
    // A category of a playlist has no other identifier than its name.
    Map<String, String> namesOf(CatalogKind kind) => {
      for (final category in catalog.categories(kind)) category.id: category.id,
    };
    say(const PartBegun(ImportPart.movies), ImportPart.movies);
    await works.replace(
      source,
      CatalogKind.movie,
      groupMovies(received.movies, namesOf(CatalogKind.movie)),
    );
    say(
      PartReady(ImportPart.movies, received.movies.length),
      ImportPart.movies,
    );
    say(const PartBegun(ImportPart.series), ImportPart.series);
    final series = catalog.series.toList();
    await works.replace(
      source,
      CatalogKind.series,
      groupSeries(series, namesOf(CatalogKind.series)),
    );
    say(PartReady(ImportPart.series, series.length), ImportPart.series);
  }

  if (!parts.contains(ImportPart.guide)) return;
  tell(const PartBegun(ImportPart.guide));
  try {
    final count = await importGuide(
      database,
      source: source,
      guides: guides,
      clock: clock,
      links: guideLinks.isEmpty
          ? announced ?? await client.guideUrls()
          : guideLinks,
      channels: channels,
      // The user's own guide is a choice: nothing is added to it.
      openGuide: guideLinks.isEmpty ? openGuide : null,
      sorted: sorted,
      home: home,
      byName: true,
    );
    tell(PartReady(ImportPart.guide, count));
  } on SourceFailure catch (failure) {
    tell(PartFailed(ImportPart.guide, failure));
  }
}

/// What a playlist gave, once stored.
typedef _Received = ({
  PlaylistCatalog catalog,
  List<LiveEntry> channels,
  List<MovieEntry> movies,
  List<Uri> guides,
});

/// Receives the playlist and puts its videos in use.
Future<_Received> _receive(
  ScreenOneDatabase database, {
  required SourceId source,
  required PlaylistClient client,
  required Clock clock,
  required Map<int, VideoPlace> known,
  required Future<void> Function(Map<int, VideoPlace> places) keepPlaces,
}) async {
  final catalog = PlaylistCatalog(known: known);
  final channels = <LiveEntry>[];
  final movies = <MovieEntry>[];
  var guides = const <Uri>[];
  var empty = true;
  final import = await CatalogImport.begin(
    database,
    source: source,
    clock: clock,
  );
  try {
    await import.addPlaylist(
      client.entries(onGuideUrls: (urls) => guides = urls).map((entry) {
        empty = false;
        final video = catalog.add(entry);
        switch (video) {
          case ListedChannel(:final entry):
            channels.add(entry);
          case ListedMovie(:final entry):
            movies.add(entry);
          case ListedEpisode():
        }
        return video;
      }),
      series: () => catalog.series,
    );
    // Some servers answer so when the subscription is over: what is stored
    // stays.
    if (empty) {
      throw const SourceFailure.unexpectedResponse('The playlist is empty.');
    }
    for (final kind in CatalogKind.values) {
      import.addCategories(kind, catalog.categories(kind));
    }
    final places = catalog.places;
    if (places.length > known.length) await keepPlaces(places);
    await import.commit();
    // Nothing stored refers to the others any more.
    final used = catalog.usedPlaces;
    if (used.length < places.length) await keepPlaces(used);
  } on Object {
    await import.abandon();
    rethrow;
  }
  return (catalog: catalog, channels: channels, movies: movies, guides: guides);
}
