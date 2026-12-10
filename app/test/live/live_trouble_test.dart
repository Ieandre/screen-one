import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one/live/state/live_trouble.dart';
import 'package:screen_one_core/screen_one_core.dart';

/// A device that cannot tell its connection.
final class _Mute implements NetworkStatus {
  @override
  Future<bool?> hasInternet() async => throw Exception('no answer');

  @override
  Future<void> openSettings() async {}
}

final class _Network implements NetworkStatus {
  const new(this.internet);

  final bool? internet;

  @override
  Future<bool?> hasInternet() async => internet;

  @override
  Future<void> openSettings() async {}
}

void main() {
  final clock = ManualClock(DateTime.utc(2026, 12, 10, 21, 47));
  const active = AccountInfo(status: AccountStatus.active);
  var asked = 0;

  Future<LiveTrouble?> diagnosed({
    PlaybackFailure failure = const PlaybackFailure.unreachable(),
    NetworkStatus? network,
    AccountInfo account = active,
    SourceFailure? fails,
    bool lastVersion = false,
  }) => diagnose(
    failure: failure,
    network: network ?? const _Network(true),
    account: () async {
      asked++;
      if (fails != null) throw fails;
      return account;
    },
    clock: clock,
    lastVersion: lastVersion,
  );

  setUp(() => asked = 0);

  test('a version not found is its own fault, unless it is the last', () async {
    expect(
      await diagnosed(failure: const PlaybackFailure.unplayable()),
      isNull,
    );
    expect(asked, 0);

    expect(
      await diagnosed(
        failure: const PlaybackFailure.notFound(),
        lastVersion: true,
      ),
      isNull,
    );
    expect(asked, 1);
  });

  test(
    'a device that cannot tell its connection lets the account tell',
    () async {
      final trouble = await diagnosed(
        network: _Mute(),
        fails: const SourceFailure.serverUnreachable(),
      );

      expect(trouble, isA<ConnectionTrouble>());
      expect(trouble!.at, clock.now());
      expect(await diagnosed(network: _Mute()), isNull);
    },
  );

  test(
    'an answer that is no account is the server, when internet works',
    () async {
      expect(
        await diagnosed(fails: const SourceFailure.unexpectedResponse('html')),
        isA<ServerTrouble>(),
      );
      expect(
        await diagnosed(
          network: const _Network(null),
          fails: const SourceFailure.unexpectedResponse('html'),
        ),
        isA<ConnectionTrouble>(),
      );
    },
  );

  test('a request cancelled tells nothing', () async {
    expect(await diagnosed(fails: const SourceFailure.cancelled()), isNull);
  });

  test('the failures of the account say what stopped it', () async {
    final expired = await diagnosed(
      fails: SourceFailure.subscriptionExpired(
        endedAt: DateTime.utc(2026, 12, 6),
      ),
    );
    expect((expired! as AccountTrouble).endedAt, DateTime.utc(2026, 12, 6));
    expect(
      ((await diagnosed(fails: const SourceFailure.subscriptionSuspended()))!
              as AccountTrouble)
          .problem,
      AccountProblem.suspended,
    );
  });

  test('screens are counted only when the provider tells them', () async {
    expect(
      await diagnosed(
        account: const AccountInfo(
          status: AccountStatus.active,
          maxConnections: 0,
          activeConnections: 3,
        ),
      ),
      isNull,
    );
    expect(
      await diagnosed(
        account: const AccountInfo(
          status: AccountStatus.active,
          maxConnections: 2,
          activeConnections: 1,
        ),
      ),
      isNull,
    );
    final full = await diagnosed(
      account: const AccountInfo(
        status: AccountStatus.active,
        maxConnections: 2,
        activeConnections: 2,
      ),
    );
    expect(full, isA<ScreensTrouble>());
    expect(full!.retryEvery, isNull);
  });

  test('each trouble waits its time before it is tried again', () {
    final at = clock.now();
    expect(
      ChannelTrouble(tried: const [], at: at).retryEvery,
      const Duration(seconds: 30),
    );
    expect(ServerTrouble(at: at).retryEvery, const Duration(seconds: 30));
    expect(ConnectionTrouble(at: at).retryEvery, const Duration(seconds: 6));
    expect(
      AccountTrouble(problem: AccountProblem.expired, at: at).retryEvery,
      isNull,
    );
    expect(AccountTrouble.checkEvery, const Duration(hours: 1));
  });
}
