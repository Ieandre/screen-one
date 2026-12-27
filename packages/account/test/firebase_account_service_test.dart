import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:screen_one_account/screen_one_account.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:test/test.dart';

import 'support/fake_firebase.dart';
import 'support/quick_keys.dart';

const _email = 'camille@example.com';
const _password = 'un mot de passe';
const _subscription = 'http://tv.example/camille/s3cret';
final DateTime _now = DateTime.utc(2026, 12, 28, 20);

final class _Clock implements Clock {
  DateTime time = _now;

  @override
  DateTime now() => time;
}

void main() {
  late FakeFirebase firebase;
  late _Clock clock;
  late FirebaseAccountService service;

  FirebaseAccountService device() => FirebaseAccountService(
    project: 'screen-one',
    apiKey: 'public',
    clock: clock,
    keysOf: quickKeysOf,
    dio: Dio()..httpClientAdapter = firebase,
  );

  setUp(() {
    firebase = FakeFirebase();
    clock = _Clock();
    service = device();
  });
  tearDown(() => service.close());

  Future<AccountSession> withSubscription() async {
    final session = await service.create(_email, _password);
    await service.write(
      session,
      await service.read(session),
      secrets: _subscription,
      sources: ['source-1'],
    );
    return session;
  }

  test('another device finds the subscription with the password', () async {
    await withSubscription();

    final other = device();
    final session = await other.signIn(' Camille@Example.com', _password);
    final state = await other.read(session);

    expect(session.email, _email);
    expect(state.secrets, _subscription);
    expect(state.sources, ['source-1']);
  });

  test('neither the password nor the subscription is ever sent', () async {
    final session = await withSubscription();
    await service.changePassword(
      session,
      current: _password,
      next: 'un autre mot de passe',
    );

    for (final (:path, :body, :token) in firebase.received) {
      for (final secret in [
        _password,
        'un autre mot de passe',
        _subscription,
        base64.encode(utf8.encode(_password)),
        base64.encode(utf8.encode(_subscription)),
        session.vaultKey,
      ]) {
        expect('$path $body $token', isNot(contains(secret)));
      }
    }
  });

  test('says what was wrong when signing in', () async {
    await service.create(_email, _password);

    await expectLater(
      service.create(_email, _password),
      throwsA(isA<AccountEmailTaken>()),
    );
    await expectLater(
      service.create('camille', _password),
      throwsA(isA<AccountInvalidEmail>()),
    );
    await expectLater(
      service.signIn(_email, 'pas le bon'),
      throwsA(isA<AccountWrongCredentials>()),
    );
  });

  test('a link asked for an unknown email looks like any other', () async {
    await service.create(_email, _password);

    await service.sendPasswordLink(_email, language: 'fr');
    await service.sendPasswordLink('nobody@example.com', language: 'fr');

    expect(firebase.count('/v1/accounts:sendOobCode'), 2);
  });

  test('after a forgotten password, only the subscription is lost', () async {
    final before = await withSubscription();
    final keys = await quickKeysOf(_email, 'le nouveau mot');
    firebase.resetPassword(_email, keys.signIn);
    clock.time = _now.add(const Duration(hours: 1));

    // The device signed in before has to sign in again.
    await expectLater(service.read(before), throwsA(isA<AccountSignedOut>()));

    final session = await service.signIn(_email, 'le nouveau mot');
    final lost = await service.read(session);
    expect(lost.secrets, isNull);
    expect(lost.sources, ['source-1']);

    // Typed again once, it is there for every device.
    await service.write(session, lost, secrets: _subscription);
    final other = device();
    final state = await other.read(
      await other.signIn(_email, 'le nouveau mot'),
    );
    expect(state.secrets, _subscription);
  });

  test('changing the password keeps the subscription', () async {
    final session = await withSubscription();

    final changed = await service.changePassword(
      session,
      current: _password,
      next: 'le nouveau mot',
    );

    expect((await service.read(changed)).secrets, _subscription);
    final other = device();
    final state = await other.read(
      await other.signIn(_email, 'le nouveau mot'),
    );
    expect(state.secrets, _subscription);
    await expectLater(
      other.signIn(_email, _password),
      throwsA(isA<AccountWrongCredentials>()),
    );
  });

  test('a change of password cut short loses nothing', () async {
    final session = await withSubscription();
    var commits = 0;
    firebase.instead = (request, _) async =>
        request.uri.path.endsWith(':commit') && ++commits == 2
        ? FakeFirebase.failure('', status: 503)
        : null;

    await service.changePassword(
      session,
      current: _password,
      next: 'le nouveau mot',
    );
    firebase.instead = null;

    final other = device();
    final state = await other.read(
      await other.signIn(_email, 'le nouveau mot'),
    );
    expect(state.secrets, _subscription);
  });

  test('deleting the account leaves nothing', () async {
    final session = await withSubscription();
    await service.write(
      session,
      await service.read(session),
      parts: {PersonalPart.profiles: const []},
    );

    await expectLater(
      service.delete(session, password: 'pas le bon'),
      throwsA(isA<AccountWrongCredentials>()),
    );
    expect(firebase.documents, isNotEmpty);
    await service.delete(session, password: _password);

    expect(firebase.documents, isEmpty);
    expect(firebase.accounts, 0);
  });

  group('a TV', () {
    Future<void> phone(AccountPairing pairing, AccountSession session) async {
      final box = await AccountCrypto().seal(
        utf8.encode(
          jsonEncode({
            'userId': session.userId,
            'email': session.email,
            'refreshToken': session.refreshToken,
            'vaultKey': session.vaultKey,
          }),
        ),
        key: base64Url.decode(base64Url.normalize(pairing.key)),
        use: 'screen-one/pairing/1:${pairing.id}',
      );
      firebase.put('pairings/${pairing.id}', {
        'box': {'bytesValue': base64.encode(box)},
      });
    }

    test('is signed in by a phone, once', () async {
      final session = await withSubscription();
      final tv = device();
      final pairing = await tv.startPairing();
      expect(pairing.id, hasLength(32));
      expect(pairing.code, hasLength(4));
      expect(await tv.paired(pairing), isNull);

      await phone(pairing, session);

      final received = await tv.paired(pairing);
      expect((await tv.read(received!)).secrets, _subscription);
      expect(firebase.documents, isNot(contains('pairings/${pairing.id}')));
    });

    test('refuses what was meant for another', () async {
      final session = await withSubscription();
      final pairing = await service.startPairing();
      final other = await service.startPairing();
      await phone(
        AccountPairing(id: pairing.id, key: other.key, code: ''),
        session,
      );

      await expectLater(
        service.paired(pairing),
        throwsA(isA<AccountUnreadable>()),
      );
    });
  });

  test('two devices never write over each other', () async {
    final session = await withSubscription();
    final state = await service.read(session);
    await service.write(session, state, secrets: 'first');

    await expectLater(
      service.write(session, state, secrets: 'second'),
      throwsA(isA<AccountChangedMeanwhile>()),
    );
    expect((await service.read(session)).secrets, 'first');
  });

  test('asks for a new token only once the hour is over', () async {
    final session = await withSubscription();
    await service.read(session);
    expect(firebase.count('/v1/token'), 0);

    clock.time = _now.add(const Duration(hours: 1));
    await service.read(session);
    await service.read(session);

    expect(firebase.count('/v1/token'), 1);
  });

  group('when the service fails', () {
    late AccountSession session;

    setUp(() async => session = await withSubscription());

    void answers(Future<ResponseBody> Function() answer) =>
        firebase.instead = (_, _) => answer();

    test('tells a network that does not answer', () async {
      firebase.instead = (request, _) => throw DioException.connectionError(
        requestOptions: request,
        reason: '${request.uri}',
      );
      await expectLater(
        service.read(session),
        throwsA(isA<AccountUnreachable>()),
      );
    });

    test('tells each refusal', () async {
      for (final (message, status, name, matcher) in [
        ('', 503, null, isA<AccountUnreachable>()),
        ('', 429, null, isA<AccountTooManyRequests>()),
        ('Quota.', 400, 'RESOURCE_EXHAUSTED', isA<AccountTooManyRequests>()),
        ('', 401, null, isA<AccountSignedOut>()),
        ('Odd', 400, null, isA<AccountUnreadable>()),
      ]) {
        answers(
          () async => FakeFirebase.failure(message, status: status, name: name),
        );
        await expectLater(service.read(session), throwsA(matcher));
      }
      answers(
        () async => FakeFirebase.failure(
          'TOO_MANY_ATTEMPTS_TRY_LATER : Access was disabled.',
        ),
      );
      await expectLater(
        service.signIn(_email, _password),
        throwsA(isA<AccountTooManyRequests>()),
      );
    });

    test('tells an answer that cannot be read', () async {
      answers(() async => ResponseBody.fromString('<html>', 200));
      await expectLater(
        service.read(session),
        throwsA(isA<AccountUnreadable>()),
      );
      answers(() async => FakeFirebase.answer(const {}));
      await expectLater(
        service.signIn(_email, _password),
        throwsA(isA<AccountUnreadable>()),
      );
    });

    test('says that rows of a later version cannot be read', () async {
      firebase.put('users/${session.userId}/parts/profiles', {
        'rows': {'bytesValue': 'AAAA'},
      });
      await expectLater(
        service.readPart(session, PersonalPart.profiles),
        throwsA(isA<AccountUnreadable>()),
      );
    });
  });

  test('a session never shows its secrets', () async {
    final session = await service.create(_email, _password);
    expect('$session', 'AccountSession(***)');
    expect('${await service.startPairing()}', 'AccountPairing(***)');
  });
}
