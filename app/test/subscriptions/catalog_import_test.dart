import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one/subscriptions/data/catalog_importer.dart';
import 'package:screen_one/subscriptions/state/catalog_import.dart';
import 'package:screen_one/subscriptions/state/subscription_vault.dart';
import 'package:screen_one_core/screen_one_core.dart';

import '../support/importing.dart';
import '../support/kept.dart';

void main() {
  late FakeImporter importer;

  setUp(() => importer = FakeImporter());

  final xtream = aSubscription as XtreamSubscription;
  final playlist = Subscription.playlist(
    PlaylistSource(
      id: const SourceId('playlist'),
      playlists: [Uri.parse('http://lists.example.org/fr.m3u')],
    ),
    modifiedAt: DateTime.utc(2026, 12, 9),
  );

  ProviderContainer containerWith({
    List<Subscription> kept = const [],
    CatalogRepository? catalog,
  }) => ProviderContainer.test(
    overrides: [
      subscriptionVaultProvider.overrideWithValue(MemoryVault(kept)),
      ...importing(importer, catalog: catalog),
    ],
  );

  /// The state of each part, in order.
  List<PartState> partsOf(ImportProgress? progress) => [
    for (final part in ImportPart.values) progress!.parts[part]!,
  ];

  const next = PartState.next;
  const running = PartState.running;
  const ready = PartState.ready;
  const failed = PartState.failed;

  test('follows each part, and how many channels arrived', () async {
    final container = containerWith();
    final notifier = container.read(catalogImportProvider.notifier);
    ImportProgress? progress() => container.read(catalogImportProvider);

    expect(progress(), isNull);
    final started = notifier.start(xtream);
    await pumpEventQueue();
    expect(partsOf(progress()), [next, next, next, next]);

    importer.tell(const PartBegun(ImportPart.channels));
    await pumpEventQueue();
    expect(partsOf(progress()), [running, next, next, next]);

    importer
      ..tell(const PartReady(ImportPart.channels, 23823))
      ..tell(const PartBegun(ImportPart.movies))
      ..tell(
        const PartFailed(ImportPart.movies, SourceFailure.serverUnreachable()),
      );
    await pumpEventQueue();
    expect(partsOf(progress()), [ready, failed, next, next]);
    expect(progress()!.channels, 23823);
    expect(progress()!.ended, isFalse);

    importer
      ..tell(const PartReady(ImportPart.series, 3))
      ..tell(const PartReady(ImportPart.guide, 100));
    await importer.end();
    await started;
    expect(partsOf(progress()), [ready, failed, ready, ready]);
    expect(progress()!.ended, isTrue);
    expect(importer.runs.single.$1, xtream);
  });

  test('runs one import at a time', () async {
    final container = containerWith();
    final notifier = container.read(catalogImportProvider.notifier);

    final first = notifier.start(xtream);
    await pumpEventQueue();
    await notifier.start(xtream);
    expect(importer.runs, hasLength(1));

    for (final part in ImportPart.values) {
      importer.tell(PartReady(part, 1));
    }
    await importer.end();
    await first;

    // Ended: a new import can run.
    final second = notifier.start(xtream, parts: {ImportPart.guide});
    await pumpEventQueue();
    expect(importer.runs, hasLength(2));
    expect(partsOf(container.read(catalogImportProvider)), [
      ready,
      ready,
      ready,
      next,
    ]);
    await importer.end();
    await second;
  });

  test('fails what was not ready when it stops', () async {
    final container = containerWith();

    final started = container
        .read(catalogImportProvider.notifier)
        .start(xtream);
    await pumpEventQueue();
    importer
      ..tell(const PartReady(ImportPart.channels, 2))
      ..tell(const PartBegun(ImportPart.movies));
    await importer.stop(const ImportStopped('disk full', ''));
    await started;

    expect(partsOf(container.read(catalogImportProvider)), [
      ready,
      failed,
      failed,
      failed,
    ]);
  });

  group('resumes at launch', () {
    test('what was never imported', () async {
      final container = containerWith(
        kept: [playlist, xtream],
        catalog: ImportedCatalog({CatalogKind.live: DateTime.utc(2026)}),
      );

      final resumed = container.read(catalogImportProvider.notifier).resume();
      await pumpEventQueue();
      // Not the playlist: it is not imported yet.
      expect(importer.runs.single.$1, xtream);
      expect(importer.runs.single.$2, {ImportPart.movies, ImportPart.series});
      await importer.end();
      await resumed;
    });

    test('nothing when everything is there', () async {
      final container = containerWith(kept: [xtream]);

      await container.read(catalogImportProvider.notifier).resume();

      expect(importer.runs, isEmpty);
      expect(container.read(catalogImportProvider), isNull);
    });
  });

  test('imports everything again when the channels are missing', () {
    expect(missingParts({}), ImportPart.values.toSet());
    expect(
      missingParts({
        CatalogKind.movie: DateTime.utc(2026),
        CatalogKind.series: DateTime.utc(2026),
      }),
      ImportPart.values.toSet(),
    );
    expect(
      missingParts({
        for (final kind in CatalogKind.values) kind: DateTime.utc(2026),
      }),
      isEmpty,
    );
  });
}
