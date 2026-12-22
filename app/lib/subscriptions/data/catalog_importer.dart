import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:screen_one/subscriptions/data/catalog_download.dart';
import 'package:screen_one/subscriptions/data/open_guide.dart';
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
  /// An importer into the database stored in [_file], that sorts the
  /// channels with the help of the reference channels [_references] give:
  /// the iptv-org database, reduced and compressed. The examples of the
  /// sorting show the channels of [_home], the country of the device,
  /// first.
  const new(this._file, {required this._references, this._home});

  final File _file;

  final Future<Uint8List> Function() _references;

  final String? _home;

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
    Future<void> spawn() async {
      await Isolate.spawn(
        _import,
        (
          port.sendPort,
          subscription.source,
          _file.path,
          parts,
          // Read only when the channels are sorted now.
          parts.contains(ImportPart.channels) ? await _references() : null,
          _home,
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
}

/// The import, in its own isolate: what it tells goes through the port.
Future<void> _import(
  (SendPort, XtreamSource, String, Set<ImportPart>, Uint8List?, String?) job,
) async {
  final (port, source, path, parts, references, home) = job;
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
  // Apart: what the provider asks the app to call itself is not told to
  // others.
  final openGuides = XmltvClient(redactor: redactor, clock: clock);
  try {
    await downloadCatalog(
      database,
      source: source.id,
      client: client,
      guides: guides,
      clock: clock,
      tell: port.send,
      references: references == null ? null : readReferences(references),
      home: home,
      parts: parts,
      guideLinks: source.guides,
      openGuide: (guide: frenchOpenGuide, client: openGuides),
    );
  } finally {
    client.close();
    guides.close();
    openGuides.close();
    await database.close();
  }
  Isolate.exit();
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
