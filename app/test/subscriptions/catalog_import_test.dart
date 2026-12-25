import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/subscriptions/data/catalog_importer.dart';
import 'package:screen_one/subscriptions/state/catalog_import.dart';
import 'package:screen_one/subscriptions/state/subscription_vault.dart';
import 'package:screen_one_core/screen_one_core.dart';

import '../support/importing.dart';
import '../support/kept.dart';
import '../support/settings.dart';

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
    Clock clock = const SystemClock(),
    MemorySettings? settings,
  }) => ProviderContainer.test(
    overrides: [
      ...settingsOverrides(settings: settings),
      subscriptionVaultProvider.overrideWithValue(MemoryVault(kept)),
      clockProvider.overrideWithValue(clock),
      ...importing(importer, catalog: catalog),
    ],
  );

  /// Every part of a catalog, imported at [at].
  ImportedCatalog importedAt(DateTime at) =>
      ImportedCatalog({for (final kind in CatalogKind.values) kind: at});

  /// Ends the import running, every part ready.
  Future<void> endImport() async {
    for (final part in ImportPart.values) {
      importer.tell(PartReady(part, 1));
    }
    await importer.end();
  }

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

  group('another subscription, asked for while an import runs', () {
    final second = Subscription.xtream(
      xtream.source.copyWith(id: const SourceId('second')),
      modifiedAt: xtream.modifiedAt,
    ) as XtreamSubscription;

    test('waits for its turn, and tells its own progress', () async {
      final container = containerWith(
        kept: [xtream, second],
        catalog: ImportedCatalog({}),
      );
      final notifier = container.read(catalogImportProvider.notifier);
      final first = notifier.start(xtream);
      await pumpEventQueue();
      final waiting = notifier.start(second);
      importer.tell(const PartReady(ImportPart.channels, 5));
      await pumpEventQueue();

      expect(importer.runs, hasLength(1));
      expect(partsOf(container.read(catalogImportProvider)), [
        next,
        next,
        next,
        next,
      ]);

      await importer.end();
      expect(await first, isTrue);
      await pumpEventQueue();
      expect(importer.runs.map((run) => run.$1.id.value), ['test', 'second']);
      await endImport();
      expect(await waiting, isTrue);
      expect(container.read(catalogImportProvider)!.failed, isEmpty);
    });

    test('is not imported once deleted', () async {
      final container = containerWith(kept: [xtream]);
      final notifier = container.read(catalogImportProvider.notifier);
      final first = notifier.start(xtream);
      await pumpEventQueue();
      final waiting = notifier.start(second);
      await endImport();
      await first;

      expect(await waiting, isFalse);
      expect(importer.runs, hasLength(1));
      expect(container.read(catalogImportProvider)!.ended, isTrue);
    });

    test('is imported again when its address changed meanwhile', () async {
      final edited = Subscription.xtream(
        xtream.source.copyWith(password: 'changed'),
        modifiedAt: xtream.modifiedAt,
      ) as XtreamSubscription;
      final container = containerWith(kept: [edited]);
      final notifier = container.read(catalogImportProvider.notifier);
      final first = notifier.start(xtream);
      await pumpEventQueue();
      final again = notifier.start(edited);
      await endImport();
      await first;
      await pumpEventQueue();

      expect(importer.runs.last.$1, edited);
      await endImport();
      expect(await again, isTrue);
    });
  });

  test('retries the channels once the rest is there', () async {
    final container = containerWith(catalog: ImportedCatalog({}));
    final notifier = container.read(catalogImportProvider.notifier);
    ImportProgress progress() => container.read(catalogImportProvider)!;
    final first = notifier.start(xtream);
    await pumpEventQueue();
    importer
      ..tell(
        const PartFailed(
          ImportPart.channels,
          SourceFailure.serverUnreachable(),
        ),
      )
      ..tell(const PartBegun(ImportPart.movies));
    await pumpEventQueue();
    expect(progress().lacks(ImportPart.channels), isTrue);
    expect(progress().awaits(ImportPart.movies), isTrue);

    final again = notifier.retry();
    expect(partsOf(progress()), [next, running, next, next]);
    // Asked once already.
    expect(await notifier.retry(), isFalse);
    expect(importer.runs, hasLength(1));

    importer
      ..tell(const PartReady(ImportPart.movies, 1))
      ..tell(const PartReady(ImportPart.series, 1))
      ..tell(const PartReady(ImportPart.guide, 1));
    await importer.end();
    await first;
    await pumpEventQueue();
    expect(importer.runs.last.$2, {ImportPart.channels, ImportPart.guide});
    await endImport();
    expect(await again, isTrue);
    expect(progress().failed, isEmpty);
  });

  test('an import that ends without a word is not left running', () async {
    final container = containerWith();
    final started = container
        .read(catalogImportProvider.notifier)
        .start(xtream);
    await pumpEventQueue();
    importer.tell(const PartBegun(ImportPart.channels));
    await importer.end();
    await started;

    expect(partsOf(container.read(catalogImportProvider)), [
      failed,
      failed,
      failed,
      failed,
    ]);
  });

  test('the first import shows each part as it comes', () async {
    final container = containerWith(catalog: ImportedCatalog({}));
    int revision() => container.read(catalogRevisionProvider);
    final started = container
        .read(catalogImportProvider.notifier)
        .start(xtream);
    await pumpEventQueue();
    importer.tell(const PartReady(ImportPart.channels, 1));
    await pumpEventQueue();
    expect(revision(), 1);
    importer.tell(const PartReady(ImportPart.movies, 1));
    await pumpEventQueue();
    expect(revision(), 2);
    await importer.end();
    await started;
  });

  test('an update shows once, at its end', () async {
    final container = containerWith();
    int revision() => container.read(catalogRevisionProvider);
    final started = container
        .read(catalogImportProvider.notifier)
        .start(xtream);
    await pumpEventQueue();
    importer.tell(const PartReady(ImportPart.channels, 1));
    await pumpEventQueue();
    expect(revision(), 0);
    await importer.end();
    await started;
    expect(revision(), 1);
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
      // The one in use only, a playlist as any other.
      expect(importer.runs.single.$1, playlist);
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

  test('a catalog is due once a night went by, at 4:00 on the device', () {
    final evening = DateTime(2026, 12, 9, 22);
    expect(updateDue(evening, DateTime(2026, 12, 10, 3, 59)), isFalse);
    expect(updateDue(evening, DateTime(2026, 12, 10, 4)), isTrue);
    expect(updateDue(evening, DateTime(2026, 12, 10, 21, 47)), isTrue);

    final morning = DateTime(2026, 12, 10, 4, 30);
    expect(updateDue(morning, DateTime(2026, 12, 10, 23)), isFalse);
    expect(updateDue(morning, DateTime(2026, 12, 11, 3)), isFalse);
    expect(updateDue(morning, DateTime(2026, 12, 11, 4)), isTrue);

    // From one month, and one year, to the next.
    expect(
      updateDue(DateTime(2026, 12, 31, 5), DateTime(2027, 1, 1, 2)),
      false,
    );
    expect(updateDue(DateTime(2026, 12, 31, 3), DateTime(2027, 1, 1, 2)), true);
    expect(
      updateDue(DateTime(2026, 11, 30, 5), DateTime(2026, 12, 1, 9)),
      true,
    );
  });

  group('updates every night', () {
    final now = ManualClock(DateTime(2026, 12, 10, 21, 47));

    test('the whole catalog, once due', () async {
      final container = containerWith(
        kept: [playlist, xtream],
        catalog: importedAt(DateTime(2026, 12, 9, 22)),
        clock: now,
      );

      final updated = container.read(catalogImportProvider.notifier).update();
      await pumpEventQueue();
      expect(importer.runs.single.$1, playlist);
      expect(importer.runs.single.$2, ImportPart.values.toSet());
      await endImport();
      expect(await updated, isTrue);
    });

    test('nothing before the night, nor without channels', () async {
      for (final catalog in [
        importedAt(DateTime(2026, 12, 10, 4)),
        ImportedCatalog({CatalogKind.movie: DateTime(2026, 12, 2)}),
      ]) {
        final container = containerWith(
          kept: [xtream],
          catalog: catalog,
          clock: now,
        );
        expect(
          await container.read(catalogImportProvider.notifier).update(),
          isFalse,
        );
      }
      expect(importer.runs, isEmpty);
    });

    test('not while an import runs', () async {
      final container = containerWith(
        kept: [xtream],
        catalog: importedAt(DateTime(2026, 12, 9, 22)),
        clock: now,
      );
      final notifier = container.read(catalogImportProvider.notifier);
      final first = notifier.start(xtream, parts: {ImportPart.guide});
      await pumpEventQueue();

      expect(await notifier.update(), isFalse);
      expect(importer.runs, hasLength(1));
      await importer.end();
      await first;
    });

    testWidgets('keeps them up to date while the app runs, read again after '
        'each import', (tester) async {
      final clock = ManualClock(DateTime(2026, 12, 10, 21, 47));
      final catalog = ImportedCatalog({
        CatalogKind.live: DateTime(2026, 12, 10, 5),
      });
      final container = containerWith(
        kept: [xtream],
        catalog: catalog,
        clock: clock,
      );
      final notifier = container.read(catalogImportProvider.notifier);
      int revision() => container.read(catalogRevisionProvider);

      // What the first import missed.
      unawaited(notifier.keepUpToDate(resuming: true));
      await tester.pump();
      expect(importer.runs.single.$2, {ImportPart.movies, ImportPart.series});
      await endImport();
      await tester.pump();
      // The movies, the series, then the end.
      expect(revision(), 3);
      catalog.imported.addAll({
        CatalogKind.movie: DateTime(2026, 12, 10, 21, 47),
        CatalogKind.series: DateTime(2026, 12, 10, 21, 47),
      });
      // Asked again, it does not look twice as often.
      await notifier.keepUpToDate(resuming: true);
      expect(importer.runs, hasLength(1));

      // An hour later, the night has not come.
      clock.advance(updateCheckEvery);
      await tester.pump(updateCheckEvery);
      expect(importer.runs, hasLength(1));

      // It came.
      clock.time = DateTime(2026, 12, 11, 4, 10);
      await tester.pump(updateCheckEvery);
      expect(importer.runs.last.$2, ImportPart.values.toSet());
      await endImport();
      await tester.pump();
      // An update shows once.
      expect(revision(), 4);

      container.dispose();
    });
  });

  group('updates as the settings say', () {
    final now = ManualClock(DateTime(2026, 12, 10, 21, 47));
    MemorySettings updating(CatalogUpdate update) =>
        MemorySettings({SettingKeys.update(xtream.id): update.name});

    test('at each launch, once', () async {
      final container = containerWith(
        kept: [xtream],
        catalog: importedAt(DateTime(2026, 12, 10, 21)),
        clock: now,
        settings: updating(CatalogUpdate.everyLaunch),
      );
      final notifier = container.read(catalogImportProvider.notifier);

      final updated = notifier.update();
      await pumpEventQueue();
      expect(importer.runs.single.$2, ImportPart.values.toSet());
      await endImport();
      expect(await updated, isTrue);
      expect(await notifier.update(), isFalse);
      expect(importer.runs, hasLength(1));
    });

    test('only when asked', () async {
      final container = containerWith(
        kept: [xtream],
        catalog: importedAt(DateTime(2026, 11, 2)),
        clock: now,
        settings: updating(CatalogUpdate.onDemand),
      );
      final notifier = container.read(catalogImportProvider.notifier);

      expect(await notifier.update(), isFalse);
      expect(importer.runs, isEmpty);

      final asked = notifier.updateNow();
      await pumpEventQueue();
      expect(importer.runs.single.$2, ImportPart.values.toSet());
      // Not twice at once.
      expect(await notifier.updateNow(), isFalse);
      await endImport();
      expect(await asked, isTrue);
    });

    test('for the subscription in use only', () async {
      final other = Subscription.xtream(
        XtreamSource(
          id: const SourceId('other'),
          servers: [Uri.parse('http://other.example.net')],
          username: 'bob',
          password: 'pa55',
        ),
        modifiedAt: DateTime.utc(2026, 12, 9),
      );
      final container = containerWith(
        kept: [xtream, other],
        catalog: importedAt(DateTime(2026, 12, 9, 22)),
        clock: now,
        settings: MemorySettings({SettingKeys.activeSource: 'other'}),
      );

      final updated = container.read(catalogImportProvider.notifier).update();
      await pumpEventQueue();
      expect(importer.runs.single.$1, other);
      await endImport();
      expect(await updated, isTrue);
    });

    test('tells when no import runs any more', () async {
      final container = containerWith(kept: [xtream]);
      final notifier = container.read(catalogImportProvider.notifier);
      await notifier.idle();

      final started = notifier.start(xtream, parts: {ImportPart.guide});
      await pumpEventQueue();
      var idle = false;
      unawaited(notifier.idle().then((_) => idle = true));
      await pumpEventQueue();
      expect(idle, isFalse);
      await importer.end();
      await started;
      await pumpEventQueue();
      expect(idle, isTrue);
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
