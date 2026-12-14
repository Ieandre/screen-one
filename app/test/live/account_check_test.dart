import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/live/state/account_check.dart';
import 'package:screen_one/live/state/live_trouble.dart';
import 'package:screen_one/subscriptions/state/subscription_vault.dart';
import 'package:screen_one_core/screen_one_core.dart';

import '../support/kept.dart';
import '../support/live.dart';
import '../support/settings.dart';

void main() {
  late FakeAccount account;
  late MemoryNotices notices;
  late ManualClock clock;

  setUp(() {
    account = FakeAccount();
    notices = MemoryNotices();
    clock = ManualClock(DateTime(2026, 12, 10, 21, 47));
  });

  ProviderContainer containerWith({List<Subscription>? kept}) =>
      ProviderContainer.test(
        overrides: [
          ...settingsOverrides(),
          subscriptionVaultProvider.overrideWithValue(
            MemoryVault(kept ?? [aSubscription]),
          ),
          accountOverride(account),
          noticeRepositoryProvider.overrideWith((ref) => notices),
          clockProvider.overrideWithValue(clock),
        ],
      );

  AccountInfo endingAt(DateTime end) =>
      AccountInfo(status: AccountStatus.active, expiresAt: end);

  test('counts the days left on the device', () {
    final now = DateTime(2026, 12, 10, 21, 47);
    expect(daysLeft(DateTime(2026, 12, 10, 23, 59), now), 0);
    expect(daysLeft(DateTime(2026, 12, 11, 0, 1), now), 1);
    expect(daysLeft(DateTime(2026, 12, 17, 8), now), 7);
    expect(daysLeft(DateTime(2027, 1, 2), now), 23);
    // Over the change of hour of spring.
    expect(daysLeft(DateTime(2027, 4, 2), DateTime(2027, 3, 20, 12)), 13);

    expect(sameDay(now, DateTime(2026, 12, 10, 0, 1)), isTrue);
    expect(sameDay(now, DateTime(2026, 12, 11, 0, 1)), isFalse);
  });

  test('the subscription stops when the provider says it', () {
    final at = DateTime.utc(2026, 12, 10, 21, 47);
    final ended = DateTime.utc(2026, 12, 6);
    expect(
      accountTroubleOf(endingAt(at.add(const Duration(days: 1))), at: at),
      isNull,
    );
    expect(accountTroubleOf(endingAt(ended), at: at)?.endedAt, ended);
    expect(
      accountTroubleOf(
        const AccountInfo(status: AccountStatus.suspended),
        at: at,
      )?.problem,
      AccountProblem.suspended,
    );
    expect(
      accountFailureOf(
        const SourceFailure.invalidCredentials(),
        at: at,
      )?.problem,
      AccountProblem.refused,
    );
    expect(
      accountFailureOf(const SourceFailure.serverUnreachable(), at: at),
      isNull,
    );
  });

  test('finds the subscription stopped', () async {
    account.info = endingAt(DateTime(2026, 12, 6));
    final container = containerWith();

    final trouble = await container.read(accountCheckProvider.notifier).check();

    expect(trouble?.problem, AccountProblem.expired);
    expect(trouble?.endedAt, DateTime(2026, 12, 6));
    expect(container.read(accountCheckProvider).trouble, trouble);
    expect(container.read(accountCheckProvider).endsIn, isNull);
  });

  test('a server that does not answer changes nothing', () async {
    final container = containerWith();
    final check = container.read(accountCheckProvider.notifier);

    account.failure = const SourceFailure.serverUnreachable();
    expect(await check.check(), isNull);

    account
      ..failure = null
      ..info = const AccountInfo(status: AccountStatus.suspended);
    expect((await check.check())?.problem, AccountProblem.suspended);
    // Stopped, and the server silent: still stopped.
    account.failure = const SourceFailure.serverUnreachable();
    expect((await check.check())?.problem, AccountProblem.suspended);
  });

  test('without a subscription of the Xtream kind, checks nothing', () async {
    final container = containerWith(kept: const []);

    expect(await container.read(accountCheckProvider.notifier).check(), isNull);
    expect(account.asked, 0);
  });

  testWidgets('checks again each hour while it is stopped', (tester) async {
    account.info = endingAt(DateTime(2026, 12, 6));
    final container = containerWith();
    unawaited(container.read(accountCheckProvider.notifier).check());
    await tester.pump();
    expect(account.asked, 1);
    expect(container.read(accountCheckProvider).trouble, isNotNull);

    // Renewed: seen within the hour, unasked.
    account.info = endingAt(DateTime(2027, 12, 6));
    await tester.pump(AccountTrouble.checkEvery);
    await tester.pump();
    expect(account.asked, 2);
    expect(container.read(accountCheckProvider).trouble, isNull);

    // No longer stopped: not checked again.
    await tester.pump(AccountTrouble.checkEvery);
    expect(account.asked, 2);
    container.dispose();
  });

  group('says the end is near', () {
    test('from seven days before, once a day', () async {
      account.info = endingAt(DateTime(2026, 12, 15, 12));
      final container = containerWith();
      final check = container.read(accountCheckProvider.notifier);

      await check.check();
      expect(container.read(accountCheckProvider).endsIn, 5);

      await check.endsSoonSaid();
      expect(container.read(accountCheckProvider).endsIn, isNull);
      expect(notices.times[(aSubscription.id, endsSoonNotice)], clock.time);

      // Opened again the same day: not said again.
      clock.advance(const Duration(hours: 1));
      await check.check();
      expect(container.read(accountCheckProvider).endsIn, isNull);

      // The next day.
      clock.time = DateTime(2026, 12, 11, 9);
      await check.check();
      expect(container.read(accountCheckProvider).endsIn, 4);
    });

    test('not before', () async {
      account.info = endingAt(DateTime(2026, 12, 18));
      final container = containerWith();

      await container.read(accountCheckProvider.notifier).check();
      expect(container.read(accountCheckProvider).endsIn, isNull);
    });
  });
}
