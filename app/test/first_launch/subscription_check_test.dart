import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one/first_launch/data/subscription_entry.dart';
import 'package:screen_one/first_launch/state/subscription_check.dart';
import 'package:screen_one/subscriptions/state/subscription_vault.dart';
import 'package:screen_one_core/screen_one_core.dart';

import '../support/account.dart';
import '../support/checking.dart';
import '../support/kept.dart';
import '../support/settings.dart';

const _credentials = EnteredCredentials(
  server: 'tv.example.net:8080',
  username: 'alice',
  password: 's3cret',
);
const _link = EnteredLink(playlist: 'https://lists.example.org/fr.m3u');

void main() {
  late FakeChecker checker;
  late MemoryVault vault;

  setUp(() {
    checker = FakeChecker();
    vault = MemoryVault();
  });

  /// Checks [entry], and gives each state it goes through.
  (ProviderContainer, List<CheckProgress>) check(SubscriptionEntry entry) {
    final container = ProviderContainer.test(
      overrides: [
        ...settingsOverrides(),
        ...checking(checker),
        subscriptionVaultProvider.overrideWithValue(vault),
        ...accountOverrides(),
      ],
    );
    final states = <CheckProgress>[];
    container.listen(
      subscriptionCheckProvider(entry),
      (_, next) => states.add(next),
      fireImmediately: true,
    );
    return (container, states);
  }

  Future<void> settle() async {
    for (var i = 0; i < 30; i++) {
      await Future<void>.delayed(Duration.zero);
    }
  }

  List<StepState> linesOf(CheckProgress progress) =>
      progress.lines.values.toList();

  const waiting = StepState.waiting;
  const running = StepState.running;
  const done = StepState.done;
  const failed = StepState.failed;

  group('credentials', () {
    test('tick one line after the other', () async {
      final (_, states) = check(_credentials);
      await settle();

      // What the lines go through, each step once.
      final steps = <List<StepState>>[];
      for (final lines in states.map(linesOf)) {
        if (steps.isEmpty || !listEquals(steps.last, lines)) steps.add(lines);
      }
      expect(steps, [
        [running, waiting, waiting, waiting, waiting],
        [done, running, waiting, waiting, waiting],
        [done, done, running, waiting, waiting],
        [done, done, done, running, waiting],
        [done, done, done, done, running],
        [done, done, done, done, done],
      ]);
      expect(states.first.lines.keys, [
        CheckStep.server,
        CheckStep.credentials,
        CheckStep.expiry,
        CheckStep.screens,
        CheckStep.content,
      ]);
      expect(states.last.recognized, isTrue);
      expect(states.last.failure, isNull);
    });

    test('find the account and what it holds', () async {
      final (_, states) = check(_credentials);
      await settle();

      final last = states.last;
      expect(last.account, anAccount);
      // From 7 December 2026 to 14 March 2027.
      expect(last.daysLeft, 97);
      expect(last.content, CatalogKind.values.toSet());
      expect(checker.asked.single, isA<XtreamPlan>());
    });

    test('of a subscription without end', () async {
      checker.answerAccount = () =>
          const AccountInfo(status: AccountStatus.active);
      final (_, states) = check(_credentials);
      await settle();

      expect(states.last.daysLeft, isNull);
      expect(states.last.recognized, isTrue);
    });

    test('refused: the server answered, the credentials fail', () async {
      checker.answerAccount = () =>
          throw const SourceFailure.invalidCredentials();
      final (_, states) = check(_credentials);
      await settle();

      expect(linesOf(states.last), [done, failed, waiting, waiting, waiting]);
      expect(states.last.failure, isA<InvalidCredentials>());
      expect(states.last.recognized, isFalse);
    });

    test('of a subscription ended or suspended', () async {
      for (final failure in [
        SourceFailure.subscriptionExpired(endedAt: DateTime(2026, 11, 30)),
        const SourceFailure.subscriptionSuspended(),
      ]) {
        checker.answerAccount = () => throw failure;
        final (_, states) = check(_credentials);
        await settle();

        expect(linesOf(states.last), [done, done, failed, waiting, waiting]);
        expect(states.last.failure, failure);
      }
    });

    test('on a server that does not answer, or is not one', () async {
      for (final failure in const [
        SourceFailure.serverUnreachable(),
        SourceFailure.unexpectedResponse('HTTP 404'),
      ]) {
        checker.answerAccount = () => throw failure;
        final (_, states) = check(_credentials);
        await settle();

        expect(linesOf(states.last), [
          failed,
          waiting,
          waiting,
          waiting,
          waiting,
        ]);
        expect(states.last.failure, failure);
      }
    });

    test('on a server that stops answering', () async {
      checker.answerContent = () =>
          throw const SourceFailure.serverUnreachable();
      final (_, states) = check(_credentials);
      await settle();

      expect(linesOf(states.last), [done, done, done, done, failed]);
      expect(states.last.failure, isA<ServerUnreachable>());
    });

    test('are checked again', () async {
      checker.answerAccount = () =>
          throw const SourceFailure.serverUnreachable();
      final (container, states) = check(_credentials);
      await settle();

      checker.answerAccount = () => anAccount;
      container.read(subscriptionCheckProvider(_credentials).notifier).retry();
      await settle();

      expect(checker.asked, hasLength(2));
      expect(states.last.recognized, isTrue);
      expect(states.last.failure, isNull);
    });

    test('left in the middle, stop there', () async {
      final answer = Completer<AccountInfo>();
      checker.answerAccount = () => answer.future;
      final (container, states) = check(_credentials);
      await settle();

      container.dispose();
      answer.complete(anAccount);
      await settle();

      expect(states, hasLength(1));
    });
  });

  group('a playlist', () {
    test('ticks its lines', () async {
      final (_, states) = check(_link);
      await settle();

      expect(states.last.lines, {
        CheckStep.link: done,
        CheckStep.list: done,
        CheckStep.guide: done,
        CheckStep.limits: done,
      });
      expect(states.last.recognized, isTrue);
      expect(checker.asked.single, isA<PlaylistPlan>());
    });

    test('that does not answer', () async {
      checker.answerPlaylist = () =>
          throw const SourceFailure.serverUnreachable();
      final (_, states) = check(_link);
      await settle();

      expect(linesOf(states.last), [failed, waiting, waiting, waiting]);
    });

    test('that leads to something else', () async {
      checker.answerPlaylist = () =>
          throw const SourceFailure.unexpectedResponse('Not a playlist');
      final (_, states) = check(_link);
      await settle();

      expect(linesOf(states.last), [done, failed, waiting, waiting]);
    });
  });

  test('a wrong entry asks nothing', () async {
    final (_, states) = check(
      const EnteredCredentials(server: 'tv', username: 'a', password: 'b'),
    );
    await settle();

    expect(states.single.reading, isA<EntryProblem>());
    expect(states.single.lines, isEmpty);
    expect(states.single.recognized, isFalse);
    expect(checker.asked, isEmpty);
  });

  group('the subscription recognized', () {
    test('is kept, with an identifier of its own', () async {
      final (container, _) = check(_credentials);
      await settle();

      await container
          .read(subscriptionCheckProvider(_credentials).notifier)
          .keep();

      final kept = vault.kept.single as XtreamSubscription;
      expect(kept.source.servers, [Uri.parse('http://tv.example.net:8080')]);
      expect(kept.source.username, 'alice');
      expect(kept.source.password, 's3cret');
      expect(kept.source.id.value, hasLength(32));
      expect(kept.modifiedAt, today);
    });

    test('is not kept before it is', () async {
      final answer = Completer<AccountInfo>();
      checker.answerAccount = () => answer.future;
      final (container, _) = check(_credentials);
      await settle();

      expect(
        container.read(subscriptionCheckProvider(_credentials).notifier).keep,
        throwsStateError,
      );
      answer.complete(anAccount);
    });

    test('says when the vault cannot be written', () async {
      vault.writeFailure = const VaultFailure.unwritable();
      final (container, _) = check(_link);
      await settle();

      await expectLater(
        container.read(subscriptionCheckProvider(_link).notifier).keep(),
        throwsA(isA<VaultUnwritable>()),
      );
      expect(vault.kept, isEmpty);
    });
  });
}
