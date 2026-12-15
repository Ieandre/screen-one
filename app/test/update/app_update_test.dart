import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one/update/data/app_release.dart';
import 'package:screen_one/update/data/update_installer.dart';
import 'package:screen_one/update/state/app_update.dart';
import 'package:screen_one_core/screen_one_core.dart';

import '../support/update.dart';

void main() {
  late FakeReleaseFeed feed;
  late FakeUpdateDownloads downloads;
  late FakeUpdateInstaller installer;

  setUp(() {
    feed = FakeReleaseFeed();
    downloads = FakeUpdateDownloads();
    installer = FakeUpdateInstaller();
  });

  ProviderContainer container() => ProviderContainer.test(
    overrides: updateOverrides(
      feed: feed,
      downloads: downloads,
      installer: installer,
    ),
  );

  group('check', () {
    test('finds a newer version, ready to install', () async {
      feed.release = newerRelease;
      final app = container();

      expect(await app.read(appUpdateProvider.notifier).check(), newerRelease);
      expect(
        app.read(appUpdateProvider),
        isA<UpdateReady>()
            .having((it) => it.release, 'release', newerRelease)
            .having((it) => it.failure, 'failure', isNull),
      );
    });

    test('is up to date with this version, or with none published', () async {
      final app = container();

      expect(await app.read(appUpdateProvider.notifier).check(), isNull);
      expect(app.read(appUpdateProvider), isA<UpdateUpToDate>());

      feed.release = AppRelease(
        version: '0.0.1',
        apk: newerRelease.apk,
        size: 1,
      );
      expect(await app.read(appUpdateProvider.notifier).check(), isNull);
      expect(app.read(appUpdateProvider), isA<UpdateUpToDate>());
    });

    test('asks once while it is asking', () async {
      feed.release = newerRelease;
      final update = container().read(appUpdateProvider.notifier);

      final both = await Future.wait([update.check(), update.check()]);

      expect(both, [newerRelease, newerRelease]);
      expect(feed.asked, 1);
    });

    test('keeps what was known when it cannot ask', () async {
      feed.release = newerRelease;
      final app = container();
      final update = app.read(appUpdateProvider.notifier);
      await update.check();

      feed.failure = const UpdateFailure.unreachable();
      await expectLater(update.check(), throwsA(isA<UpdateUnreachable>()));

      expect(app.read(appUpdateProvider), isA<UpdateReady>());
    });

    test('says checking meanwhile', () async {
      final app = container();

      final asking = app.read(appUpdateProvider.notifier).check();

      expect(app.read(appUpdateProvider), isA<UpdateChecking>());
      await asking;
    });
  });

  group('install', () {
    test('downloads the version, then hands it to the system', () async {
      feed.release = newerRelease;
      installer.outcome = InstallOutcome.installed;
      final app = container();
      final update = app.read(appUpdateProvider.notifier);
      await update.check();
      final states = <UpdateState>[];
      app.listen(appUpdateProvider, (_, state) => states.add(state));

      expect(await update.install(), InstallOutcome.installed);

      expect(downloads.downloaded, [newerRelease]);
      expect(installer.installed.single.$1.path, contains('99.0.0'));
      expect(installer.installed.single.$2, newerRelease.sha256);
      expect(states, [
        isA<UpdateDownloading>().having((it) => it.done, 'done', 0),
        // Each hundredth, not each part of the file.
        isA<UpdateDownloading>().having((it) => it.done, 'done', 0.012),
        isA<UpdateDownloading>().having((it) => it.done, 'done', 0.5),
        isA<UpdateDownloading>().having((it) => it.done, 'done', 1),
        isA<UpdateInstalling>(),
        isA<UpdateReady>().having((it) => it.failure, 'failure', isNull),
      ]);
    });

    test('stays ready when the viewer cancels', () async {
      feed.release = newerRelease;
      final app = container();
      final update = app.read(appUpdateProvider.notifier);
      await update.check();

      expect(await update.install(), InstallOutcome.cancelled);
      expect(
        app.read(appUpdateProvider),
        isA<UpdateReady>().having((it) => it.failure, 'failure', isNull),
      );
    });

    test('keeps what failed with the version', () async {
      feed.release = newerRelease;
      downloads.failure = const UpdateFailure.noRoom();
      final app = container();
      final update = app.read(appUpdateProvider.notifier);
      await update.check();

      await expectLater(update.install(), throwsA(isA<UpdateNoRoom>()));
      expect(
        app.read(appUpdateProvider),
        isA<UpdateReady>().having(
          (it) => it.failure,
          'failure',
          isA<UpdateNoRoom>(),
        ),
      );
      expect(installer.installed, isEmpty);

      // Asked again, the same version still says what failed.
      await update.check();
      expect(
        app.read(appUpdateProvider),
        isA<UpdateReady>().having(
          (it) => it.failure,
          'failure',
          isA<UpdateNoRoom>(),
        ),
      );
    });

    test('says what the system refused', () async {
      feed.release = newerRelease;
      installer.failure = const UpdateFailure.refused();
      final app = container();
      final update = app.read(appUpdateProvider.notifier);
      await update.check();

      await expectLater(update.install(), throwsA(isA<UpdateRefused>()));
      expect(
        app.read(appUpdateProvider),
        isA<UpdateReady>().having(
          (it) => it.failure,
          'failure',
          isA<UpdateRefused>(),
        ),
      );
    });

    test('downloads nothing for a copy not signed as the versions '
        'published', () async {
      feed.release = newerRelease;
      installer.signedWith = 'debug';
      final app = container();
      final update = app.read(appUpdateProvider.notifier);
      await update.check();

      await expectLater(update.install(), throwsA(isA<UpdateUnofficial>()));

      expect(downloads.downloaded, isEmpty);
      expect(
        app.read(appUpdateProvider),
        isA<UpdateReady>().having(
          (it) => it.failure,
          'failure',
          isA<UpdateUnofficial>(),
        ),
      );
    });

    test('does nothing before a newer version is known', () async {
      final app = container();

      expect(await app.read(appUpdateProvider.notifier).install(), isNull);
      expect(downloads.downloaded, isEmpty);
    });
  });

  test('a newer version is said once', () async {
    feed.release = newerRelease;
    final update = container().read(appUpdateProvider.notifier);
    expect(update.toAnnounce(), isNull);

    await update.check();
    expect(update.toAnnounce(), newerRelease);

    update.announced(newerRelease);
    expect(update.toAnnounce(), isNull);
  });

  group('start', () {
    testWidgets('asks after the opening, then every day', (tester) async {
      final app = container();
      final update = app.read(appUpdateProvider.notifier)..start();
      await tester.pump();
      expect(downloads.cleared, 1, reason: 'what an earlier one left');

      await tester.pump(firstUpdateCheck - const Duration(seconds: 1));
      expect(feed.asked, 0);
      await tester.pump(const Duration(seconds: 1));
      expect(feed.asked, 1);

      update.start();
      await tester.pump(updateCheckEvery);
      expect(feed.asked, 2, reason: 'started once');
      app.dispose();
    });

    testWidgets('keeps asking when it cannot', (tester) async {
      feed.failure = const UpdateFailure.unreachable();
      final app = container();
      app.read(appUpdateProvider.notifier).start();

      await tester.pump(firstUpdateCheck);
      await tester.pump(updateCheckEvery);

      expect(feed.asked, 2);
      expect(app.read(appUpdateProvider), isA<UpdateUnknown>());
      app.dispose();
    });

    testWidgets('asks nothing on Windows', (tester) async {
      final app = container();
      app.read(appUpdateProvider.notifier).start();

      await tester.pump(firstUpdateCheck);

      expect(feed.asked, 0);
      expect(downloads.cleared, 0);
      app.dispose();
    }, variant: TargetPlatformVariant.only(TargetPlatform.windows));
  });
}
