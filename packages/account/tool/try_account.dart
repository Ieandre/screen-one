// Tries the account on the real Firebase project: two accounts of invented
// addresses, deleted at the end. No email is sent.
//
//   dart run tool/try_account.dart <project> <apiKey>
// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:screen_one_account/screen_one_account.dart';
import 'package:screen_one_core/screen_one_core.dart';

var _failed = false;

void _check(String what, {required bool ok}) {
  print('${ok ? 'ok  ' : 'FAIL'} $what');
  if (!ok) _failed = true;
}

Future<String> _failureOf(Future<Object?> Function() action) async {
  try {
    await action();
    return 'none';
  } on AccountFailure catch (failure) {
    return '$failure';
  }
}

Future<void> main(List<String> arguments) async {
  final [project, apiKey] = arguments;
  FirebaseAccountService device() => FirebaseAccountService(
    project: project,
    apiKey: apiKey,
    clock: const SystemClock(),
  );
  final stamp = DateTime.now().microsecondsSinceEpoch;
  final email = 'screen-one-trial-$stamp@example.com';
  final other = 'screen-one-trial-$stamp-b@example.com';
  const password = 'essai du compte';
  const changed = 'essai du compte 2';
  const row = PersonalRow(
    part: PersonalPart.progress,
    key: ['p', 's', 1, 'dune|2021', 0, 0],
    values: {'position': 40, 'duration': 90, 'finished': 0},
    modifiedAt: 10,
  );

  final tv = device();
  final mac = device();
  final stranger = device();
  final phone = Dio(BaseOptions(validateStatus: (_) => true));
  final documents =
      'https://firestore.googleapis.com/v1/projects/$project/databases/'
      '(default)/documents';
  AccountSession? session;
  AccountSession? theirs;
  var current = password;
  try {
    session = await tv.create(email, password);
    final first = await tv.write(
      session,
      await tv.read(session),
      parts: {
        PersonalPart.progress: [row],
      },
      secrets: 'the subscription',
      sources: ['source-1'],
    );
    _check('creates an account and writes', ok: first.version != null);

    final onMac = await mac.signIn(email, password);
    final state = await mac.read(onMac);
    _check('another device opens it', ok: state.secrets == 'the subscription');
    final rows = await mac.readPart(onMac, PersonalPart.progress);
    _check(
      'and reads what it shares',
      ok: rows.single.values['position'] == 40,
    );
    await mac.write(onMac, state, parts: {PersonalPart.myList: const []});
    _check(
      'the first one cannot write over it',
      ok:
          await _failureOf(() => tv.write(session!, first, secrets: 'x')) ==
          '${const AccountFailure.changedMeanwhile()}',
    );

    theirs = await stranger.create(other, password);
    final spying = AccountSession(
      userId: session.userId,
      email: other,
      refreshToken: theirs.refreshToken,
      vaultKey: theirs.vaultKey,
    );
    for (final (what, action) in [
      ('read', () => stranger.read(spying)),
      ('read a part of', () => stranger.readPart(spying, row.part)),
      ('write', () => stranger.write(spying, state, secrets: 'x')),
    ]) {
      _check(
        'another account cannot $what it',
        ok: await _failureOf(action) == '${const AccountFailure.signedOut()}',
      );
    }
    for (final path in ['users/${session.userId}', 'users', 'pairings']) {
      final answer = await phone.get<Object?>('$documents/$path?key=$apiKey');
      _check('nobody else reads $path', ok: answer.statusCode == 403);
    }

    final pairing = await tv.startPairing();
    _check('the TV waits', ok: await tv.paired(pairing) == null);
    // As the page of the site does.
    final keys = await AccountCrypto.keysOf(email, password);
    final signedIn = await phone.post<Map<String, Object?>>(
      'https://identitytoolkit.googleapis.com/v1/accounts:signInWithPassword'
      '?key=$apiKey',
      data: {
        'email': email,
        'password': keys.signIn,
        'returnSecureToken': true,
      },
    );
    final box = await AccountCrypto().seal(
      utf8.encode(
        jsonEncode({
          'userId': session.userId,
          'email': email,
          'refreshToken': signedIn.data!['refreshToken'],
          'vaultKey': onMac.vaultKey,
        }),
      ),
      key: base64Url.decode(base64Url.normalize(pairing.key)),
      use: 'screen-one/pairing/1:${pairing.id}',
    );
    Future<int?> leave(Duration life) async => (await phone.post<Object?>(
      '$documents:commit?key=$apiKey',
      options: Options(
        headers: {'Authorization': 'Bearer ${signedIn.data!['idToken']}'},
      ),
      data: {
        'writes': [
          {
            'update': {
              'name':
                  'projects/$project/databases/(default)/documents/pairings/'
                  '${pairing.id}',
              'fields': {
                'owner': {'stringValue': session!.userId},
                'box': {'bytesValue': base64.encode(box)},
                'expires': {
                  'timestampValue': DateTime.now()
                      .toUtc()
                      .add(life)
                      .toIso8601String(),
                },
              },
            },
            'currentDocument': {'exists': false},
          },
        ],
      },
    )).statusCode;
    _check(
      'a pairing cannot last a day',
      ok: await leave(const Duration(days: 1)) == 403,
    );
    _check(
      'the phone leaves the session',
      ok: await leave(const Duration(minutes: 10)) == 200,
    );
    final fresh = device();
    final onTv = await fresh.paired(pairing);
    _check(
      'the TV is signed in',
      ok: (await fresh.read(onTv!)).secrets == 'the subscription',
    );
    _check('and only once', ok: await fresh.paired(pairing) == null);

    final after = await mac.changePassword(
      onMac,
      current: password,
      next: changed,
    );
    current = changed;
    _check(
      'the password changes, the subscription stays',
      ok: (await mac.read(after)).secrets == 'the subscription',
    );
    _check(
      'a device of before has to sign in again',
      ok:
          await _failureOf(() => device().read(session!)) ==
          '${const AccountFailure.signedOut()}',
    );
    _check(
      'the password of before is refused',
      ok:
          await _failureOf(() => tv.signIn(email, password)) ==
          '${const AccountFailure.wrongCredentials()}',
    );
  } finally {
    for (final (it, secret) in [(session, current), (theirs, password)]) {
      if (it == null) continue;
      await device().delete(it, password: secret);
      _check(
        'deleted',
        ok:
            await _failureOf(() => device().signIn(it.email, secret)) ==
            '${const AccountFailure.wrongCredentials()}',
      );
    }
  }
  exit(_failed ? 1 : 0);
}
