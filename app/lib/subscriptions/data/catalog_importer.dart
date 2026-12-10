import 'dart:async';
import 'dart:io';
import 'dart:isolate';

import 'package:screen_one/subscriptions/data/catalog_download.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_database/screen_one_database.dart';
import 'package:screen_one_sources/screen_one_sources.dart';

export 'package:screen_one/subscriptions/data/catalog_download.dart'
    show ImportNews, ImportPart, PartBegun, PartFailed, PartReady;

/// Imports the catalog of a subscription into the database of the device.
abstract interface class CatalogImporter {
  /// Imports [parts] of the catalog of [subscription], and tells how it
  /// goes. The stream ends with the import; it fails when the import stops
  /// on an error other than a part the provider did not give.
  Stream<ImportNews> run(
    XtreamSubscription subscription, {
    Set<ImportPart> parts,
  });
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
  /// An importer into the database stored in [_file].
  const new(this._file);

  final File _file;

  @override
  Stream<ImportNews> run(
    XtreamSubscription subscription, {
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
        case [final Object? error, final Object? stack]:
          news.addError(ImportStopped('$error', '$stack'));
        case null:
          port.close();
          unawaited(news.close());
      }
    });
    unawaited(
      Isolate.spawn(
        _import,
        (port.sendPort, subscription.source, _file.path, parts),
        onError: port.sendPort,
        onExit: port.sendPort,
        debugName: 'import',
      ).then<void>(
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
}

/// The import, in its own isolate: what it tells goes through the port.
Future<void> _import(
  (SendPort, XtreamSource, String, Set<ImportPart>) job,
) async {
  final (port, source, path, parts) = job;
  const clock = SystemClock();
  // Logs of this isolate hide what the source registers in it.
  final redactor = Redactor();
  final database = ScreenOneDatabase.openHere(File(path));
  final client = XtreamClient(source: source, redactor: redactor, clock: clock);
  final guides = XmltvClient(
    redactor: redactor,
    clock: clock,
    userAgent: source.userAgent ?? 'ScreenOne',
  );
  try {
    await downloadCatalog(
      database,
      source: source.id,
      client: client,
      guides: guides,
      clock: clock,
      tell: port.send,
      parts: parts,
    );
  } finally {
    client.close();
    guides.close();
    await database.close();
  }
  Isolate.exit();
}
