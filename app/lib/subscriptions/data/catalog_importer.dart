import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:screen_one/subscriptions/data/catalog_download.dart';
import 'package:screen_one/subscriptions/data/open_guide.dart';
import 'package:screen_one/subscriptions/data/playlist_download.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_database/screen_one_database.dart';
import 'package:screen_one_sorting/screen_one_sorting.dart';
import 'package:screen_one_sources/screen_one_sources.dart';

export 'package:screen_one/subscriptions/data/catalog_download.dart'
    show ImportNews, ImportPart, PartBegun, PartFailed, PartReady;

/// Imports the catalog of a subscription into the database of the device.
abstract interface class CatalogImporter {
  /// Imports [parts] of the catalog of [subscription], and tells how it
  /// goes. The stream ends with the import; it fails when the import stops
  /// on an error other than a part the provider did not give.
  Stream<ImportNews> run(Subscription subscription, {Set<ImportPart> parts});
}

/// The import stopped on an error, in its own isolate.
final class ImportStopped implements Exception {
  /// The import stopped on [error], at [stack]: their descriptions.
  const new(this.error, this.stack);

  /// What the error said.
  final String error;

  /// Where it happened.
  final String stack;

  @override
  String toString() => 'ImportStopped: $error';
}

/// Imports into the database stored in [_file], on an isolate of its own:
/// the interface never waits for the network or for SQLite.
final class IsolateCatalogImporter implements CatalogImporter {
  /// An importer into the database stored in [_file], that sorts the
  /// channels with the help of the reference channels [_references] give:
  /// the iptv-org database, reduced and compressed. The examples of the
  /// sorting show the channels of [_home], the country of the device,
  /// first. The places of the videos of a playlist are kept in [_places].
  const new(
    this._file, {
    required this._references,
    required this._places,
    this._home,
  });

  final File _file;

  final Future<Uint8List> Function() _references;

  final VideoPlaceVault _places;

  final String? _home;

  @override
  Stream<ImportNews> run(
    Subscription subscription, {
    Set<ImportPart> parts = const {...ImportPart.values},
  }) {
    final news = StreamController<ImportNews>();
    // The news, then the error if any, then the exit, in this order: they
    // all come through this one port.
    final port = ReceivePort();
    port.listen((message) {
      switch (message) {
        case ImportNews():
          news.add(message);
        case _PlacesFound():
          unawaited(_keep(subscription.id, message));
        case [final Object? error, final Object? stack]:
          news.addError(ImportStopped('$error', '$stack'));
        case null:
          port.close();
          unawaited(news.close());
      }
    });
    Future<void> spawn() async {
      await Isolate.spawn(
        _import,
        (
          port: port.sendPort,
          subscription: subscription,
          path: _file.path,
          parts: parts,
          // Read only when the channels are sorted now: a playlist brings
          // them with the rest.
          references:
              parts.contains(ImportPart.channels) ||
                  subscription is PlaylistSubscription
              ? await _references()
              : null,
          home: _home,
          places: subscription is PlaylistSubscription
              ? await _places.places(subscription.id)
              : const <int, VideoPlace>{},
        ),
        onError: port.sendPort,
        onExit: port.sendPort,
        debugName: 'import',
      );
    }

    unawaited(
      spawn().then<void>(
        (_) {},
        onError: (Object error, StackTrace stack) {
          news.addError(error, stack);
          port.close();
          unawaited(news.close());
        },
      ),
    );
    return news.stream;
  }

  Future<void> _keep(SourceId source, _PlacesFound found) async {
    try {
      await _places.keepPlaces(source, found.places);
      found.reply.send(null);
    } on VaultFailure catch (failure) {
      found.reply.send(failure);
    }
  }
}

/// The places of the videos of a playlist, to keep encrypted: only the
/// interface can. [reply] is told what went wrong, or null.
final class _PlacesFound {
  const new(this.places, this.reply);

  final Map<int, VideoPlace> places;
  final SendPort reply;
}

/// What the isolate of an import is given.
typedef _Job = ({
  SendPort port,
  Subscription subscription,
  String path,
  Set<ImportPart> parts,
  Uint8List? references,
  String? home,
  Map<int, VideoPlace> places,
});

/// The import, in its own isolate: what it tells goes through the port.
Future<void> _import(_Job job) async {
  const clock = SystemClock();
  // Logs of this isolate hide what the source registers in it.
  final redactor = Redactor();
  final database = ScreenOneDatabase.openHere(File(job.path));
  final guides = XmltvClient(
    redactor: redactor,
    clock: clock,
    userAgent:
        switch (job.subscription) {
          XtreamSubscription(:final source) => source.userAgent,
          PlaylistSubscription(:final source) => source.userAgent,
        } ??
        'ScreenOne',
  );
  // Apart: what the provider asks the app to call itself is not told to
  // others.
  final openGuides = XmltvClient(redactor: redactor, clock: clock);
  final openGuide = (guide: frenchOpenGuide, client: openGuides);
  final references = switch (job.references) {
    null => null,
    final compressed => readReferences(compressed),
  };
  try {
    switch (job.subscription) {
      case XtreamSubscription(:final source):
        final client = XtreamClient(
          source: source,
          redactor: redactor,
          clock: clock,
        );
        try {
          await downloadCatalog(
            database,
            source: source.id,
            client: client,
            guides: guides,
            clock: clock,
            tell: job.port.send,
            references: references,
            home: job.home,
            parts: job.parts,
            guideLinks: source.guides,
            openGuide: openGuide,
          );
        } finally {
          client.close();
        }
      case PlaylistSubscription(:final source):
        final client = PlaylistClient(source: source, redactor: redactor);
        try {
          await downloadPlaylist(
            database,
            source: source.id,
            client: client,
            guides: guides,
            clock: clock,
            tell: job.port.send,
            known: job.places,
            keepPlaces: (places) => _askToKeep(job.port, places),
            references: references,
            home: job.home,
            parts: job.parts,
            guideLinks: source.guides,
            openGuide: openGuide,
          );
        } finally {
          client.close();
        }
    }
  } finally {
    guides.close();
    openGuides.close();
    await database.close();
  }
  Isolate.exit();
}

/// Asks the interface to keep [places], and waits until it has.
Future<void> _askToKeep(SendPort interface, Map<int, VideoPlace> places) async {
  final reply = ReceivePort();
  interface.send(_PlacesFound(places, reply.sendPort));
  if (await reply.first case final VaultFailure failure) throw failure;
}

/// The reference channels of [compressed]: the iptv-org database, reduced
/// by `tool/reduce_references.dart`. Nothing when it cannot be read: the
/// sorting then relies on its dictionary and the provider's categories.
ReferenceChannels readReferences(Uint8List compressed) {
  if (compressed.isEmpty) return ReferenceChannels.none;
  final json = jsonDecode(utf8.decode(gzip.decode(compressed)));
  if (json is! List<Object?>) return ReferenceChannels.none;
  return ReferenceChannels([
    for (final channel in json) ?ReferenceChannel.fromJson(channel),
  ]);
}
