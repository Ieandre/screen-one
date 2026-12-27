import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:logging/logging.dart';
import 'package:screen_one_account/src/account_crypto.dart';
import 'package:screen_one_account/src/firestore_values.dart';
import 'package:screen_one_account/src/personal_row_file.dart';
import 'package:screen_one_core/screen_one_core.dart';

final _log = Logger('FirebaseAccountService');

typedef _Json = Map<String, Object?>;
typedef _SignedIn = ({String userId, String idToken, String refreshToken});
typedef _Document = ({_Json fields, String? version});

/// The account on Firebase, through its REST services: no Google library, so
/// that it also works on Fire TV (DECISIONS.md, point 7).
///
/// `firebase/firestore.rules` says who may read and write what.
final class FirebaseAccountService implements AccountService {
  /// The accounts of [project]. The service owns [dio] and closes it in
  /// [close]. The [apiKey] only names the project: it is not a secret.
  new({
    required this.project,
    required this.apiKey,
    required this._clock,
    AccountCrypto? crypto,
    this._keysOf = AccountCrypto.keysOf,
    Dio? dio,
  }) : _crypto = crypto ?? AccountCrypto(),
       _dio = dio ?? Dio() {
    _dio.options = _dio.options.copyWith(
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 20),
      responseType: ResponseType.plain,
      validateStatus: (_) => true,
    );
  }

  /// The name of the Firebase project.
  final String project;

  /// The public key of the project.
  final String apiKey;

  final Clock _clock;
  final AccountCrypto _crypto;

  /// [AccountCrypto.keysOf], slow on purpose: the tests have their own.
  final Future<AccountKeys> Function(String email, String password) _keysOf;
  final Dio _dio;

  /// The tokens that sign the requests, by account: each lasts an hour.
  final _tokens = <String, ({String token, DateTime until})>{};

  String get _documents => 'projects/$project/databases/(default)/documents';

  @override
  Future<AccountSession> create(String email, String password) async {
    final keys = await _keysOf(email, password);
    final signedIn = await _signIn('signUp', email, keys.signIn);
    return await _withKey(signedIn, email, keys.wrap);
  }

  @override
  Future<AccountSession> signIn(String email, String password) async {
    final keys = await _keysOf(email, password);
    final signedIn = await _signIn('signInWithPassword', email, keys.signIn);
    return await _withKey(signedIn, email, keys.wrap);
  }

  /// The session of [signedIn], with the key of the subscriptions: the one
  /// that [wrap] opens, else a new one.
  Future<AccountSession> _withKey(
    _SignedIn signedIn,
    String email,
    List<int> wrap,
  ) async {
    final (:userId, :idToken, :refreshToken) = signedIn;
    final document = await _get('users/$userId', idToken);
    final use = _wrapUse(userId);
    AccountSession session(List<int> key) => AccountSession(
      userId: userId,
      email: AccountCrypto.normalized(email),
      refreshToken: refreshToken,
      vaultKey: base64.encode(key),
    );
    // The second is there when a change of password was cut short.
    for (final name in ['wrappedKey', 'wrappedNext']) {
      final wrapped = FirestoreValues.readBytes(document?.fields[name]);
      if (wrapped == null) continue;
      final key = await AccountCrypto.open(wrapped, key: wrap, use: use);
      if (key != null) return session(key);
    }
    // A new account, or a forgotten password: what the old key closed is
    // lost.
    final key = _crypto.bytes(32);
    await _commit(idToken, [
      _update(
        'users/$userId',
        {
          'wrappedKey': FirestoreValues.bytes(
            await _crypto.seal(key, key: wrap, use: use),
          ),
        },
        mask: ['wrappedKey', 'wrappedNext', 'vault'],
        version: document?.version,
      ),
    ]);
    return session(key);
  }

  @override
  Future<void> sendPasswordLink(
    String email, {
    required String language,
  }) async {
    try {
      await _identity(
        'sendOobCode',
        {
          'requestType': 'PASSWORD_RESET',
          'email': AccountCrypto.normalized(email),
        },
        headers: {'X-Firebase-Locale': language},
      );
    } on AccountWrongCredentials {
      // No such account: whoever asks is not told.
      _log.info('A link for an email without account');
    }
  }

  @override
  Future<AccountSession> changePassword(
    AccountSession session, {
    required String current,
    required String next,
  }) async {
    final before = await _keysOf(session.email, current);
    final after = await _keysOf(session.email, next);
    final signedIn = await _signIn(
      'signInWithPassword',
      session.email,
      before.signIn,
    );
    final userId = signedIn.userId;
    final wrapped = FirestoreValues.bytes(
      await _crypto.seal(
        base64.decode(session.vaultKey),
        key: after.wrap,
        use: _wrapUse(userId),
      ),
    );
    // Closed with both passwords while it changes: cut short at any point,
    // the one the service then takes opens it.
    await _commit(signedIn.idToken, [
      _update('users/$userId', {'wrappedNext': wrapped}, mask: ['wrappedNext']),
    ]);
    final changed = _signedIn(
      await _identity('update', {
        'idToken': signedIn.idToken,
        'password': after.signIn,
        'returnSecureToken': true,
      }),
      userId: userId,
    );
    try {
      await _commit(changed.idToken, [
        _update(
          'users/$userId',
          {'wrappedKey': wrapped},
          mask: ['wrappedKey', 'wrappedNext'],
        ),
      ]);
    } on AccountFailure catch (failure) {
      _log.warning('The change of password is left halfway: $failure');
    }
    return AccountSession(
      userId: userId,
      email: session.email,
      refreshToken: changed.refreshToken,
      vaultKey: session.vaultKey,
    );
  }

  @override
  Future<void> delete(
    AccountSession session, {
    required String password,
  }) async {
    final keys = await _keysOf(session.email, password);
    final signedIn = await _signIn(
      'signInWithPassword',
      session.email,
      keys.signIn,
    );
    final user = 'users/${signedIn.userId}';
    await _commit(signedIn.idToken, [
      for (final part in PersonalPart.values)
        {'delete': '$_documents/$user/parts/${part.name}'},
      {'delete': '$_documents/$user'},
    ]);
    await _identity('delete', {'idToken': signedIn.idToken});
    _tokens.remove(signedIn.userId);
  }

  @override
  Future<AccountPairing> startPairing() async {
    final id = [
      for (final byte in _crypto.bytes(16))
        byte.toRadixString(16).padLeft(2, '0'),
    ].join();
    return AccountPairing(
      id: id,
      key: base64Url.encode(_crypto.bytes(32)).replaceAll('=', ''),
      code: await AccountCrypto.codeOf(id),
    );
  }

  @override
  Future<AccountSession?> paired(AccountPairing pairing) async {
    final path = 'pairings/${pairing.id}';
    final document = await _get(path, null);
    if (document == null) return null;
    final box = FirestoreValues.readBytes(document.fields['box']);
    final clear = box == null
        ? null
        : await AccountCrypto.open(
            box,
            key: base64Url.decode(base64Url.normalize(pairing.key)),
            use: 'screen-one/pairing/1:${pairing.id}',
          );
    if (clear == null) {
      throw const AccountFailure.unreadable('A pairing for another key');
    }
    final session = _sessionOf(clear);
    try {
      await _commit(await _token(session), [
        {'delete': '$_documents/$path'},
      ]);
    } on AccountFailure catch (failure) {
      // It can no longer be read once its ten minutes are over.
      _log.info('The pairing stays for now: $failure');
    }
    return session;
  }

  static AccountSession _sessionOf(List<int> clear) {
    try {
      if (jsonDecode(utf8.decode(clear)) case {
        'userId': final String userId,
        'email': final String email,
        'refreshToken': final String refreshToken,
        'vaultKey': final String vaultKey,
      }) {
        return AccountSession(
          userId: userId,
          email: email,
          refreshToken: refreshToken,
          vaultKey: vaultKey,
        );
      }
    } on FormatException {
      // Told below, without what it holds.
    }
    throw const AccountFailure.unreadable('Not a session');
  }

  @override
  Future<AccountState> read(AccountSession session) async {
    final document = await _get(
      'users/${session.userId}',
      await _token(session),
    );
    if (document == null) throw const AccountFailure.signedOut();
    final fields = document.fields;
    final vault = FirestoreValues.readBytes(fields['vault']);
    final clear = vault == null
        ? null
        : await AccountCrypto.open(
            vault,
            key: base64.decode(session.vaultKey),
            use: _vaultUse(session.userId),
          );
    // Closed with another key: the password was forgotten and given anew.
    if (vault != null && clear == null) throw const AccountFailure.signedOut();
    return AccountState(
      version: document.version,
      revisions: FirestoreValues.readNumbers(fields['revisions']),
      sources: FirestoreValues.readTexts(fields['sources']),
      secrets: clear == null ? null : utf8.decode(clear),
    );
  }

  @override
  Future<List<PersonalRow>> readPart(
    AccountSession session,
    PersonalPart part,
  ) async {
    final document = await _get(
      'users/${session.userId}/parts/${part.name}',
      await _token(session),
    );
    if (document == null) return const [];
    final rows = FirestoreValues.readBytes(document.fields['rows']);
    try {
      return await decodeRows(part, rows ?? const []);
    } on FormatException catch (error) {
      throw AccountFailure.unreadable('${part.name}: ${error.message}');
    }
  }

  @override
  Future<AccountState> write(
    AccountSession session,
    AccountState state, {
    Map<PersonalPart, List<PersonalRow>> parts = const {},
    String? secrets,
    List<String>? sources,
  }) async {
    final user = 'users/${session.userId}';
    final revisions = {
      ...state.revisions,
      for (final part in parts.keys)
        part.name: (state.revisions[part.name] ?? 0) + 1,
    };
    final version = await _commit(await _token(session), [
      _update(
        user,
        {
          'revisions': FirestoreValues.numbers(revisions),
          if (secrets != null)
            'vault': FirestoreValues.bytes(
              await _crypto.seal(
                utf8.encode(secrets),
                key: base64.decode(session.vaultKey),
                use: _vaultUse(session.userId),
              ),
            ),
          if (sources != null) 'sources': FirestoreValues.texts(sources),
        },
        mask: [
          'revisions',
          if (secrets != null) 'vault',
          if (sources != null) 'sources',
        ],
        version: state.version,
      ),
      for (final MapEntry(key: part, value: rows) in parts.entries)
        _update('$user/parts/${part.name}', {
          'rows': FirestoreValues.bytes(await encodeRows(rows)),
        }),
    ]);
    return AccountState(
      version: version,
      revisions: revisions,
      sources: sources ?? state.sources,
      secrets: secrets ?? state.secrets,
    );
  }

  /// Closes the network connections. The service cannot be used afterwards.
  void close() => _dio.close(force: true);

  static String _wrapUse(String userId) => 'screen-one/wrap/1:$userId';
  static String _vaultUse(String userId) => 'screen-one/vault/1:$userId';

  // ---------- Who is signed in.

  Future<_SignedIn> _signIn(String method, String email, String secret) async =>
      _signedIn(
        await _identity(method, {
          'email': AccountCrypto.normalized(email),
          'password': secret,
          'returnSecureToken': true,
        }),
      );

  _SignedIn _signedIn(_Json json, {String? userId}) {
    if (json case {
      'idToken': final String idToken,
      'refreshToken': final String refreshToken,
    }) {
      final id = userId ?? json['localId'];
      if (id is String) {
        _keepToken(id, idToken);
        return (userId: id, idToken: idToken, refreshToken: refreshToken);
      }
    }
    throw const AccountFailure.unreadable('No session in the answer');
  }

  // Ten minutes less than the hour it lasts.
  void _keepToken(String userId, String token) => _tokens[userId] = (
    token: token,
    until: _clock.now().add(const Duration(minutes: 50)),
  );

  Future<String> _token(AccountSession session) async {
    final kept = _tokens[session.userId];
    if (kept != null && _clock.now().isBefore(kept.until)) return kept.token;
    final (:status, :json) = await _send(
      'POST',
      Uri.https('securetoken.googleapis.com', '/v1/token', {'key': apiKey}),
      body: {
        'grant_type': 'refresh_token',
        'refresh_token': session.refreshToken,
      },
      contentType: Headers.formUrlEncodedContentType,
    );
    if (status != 200) throw _failure(status, json, refreshing: true);
    if (json['id_token'] case final String token) {
      _keepToken(session.userId, token);
      return token;
    }
    throw const AccountFailure.unreadable('No token in the answer');
  }

  Future<_Json> _identity(
    String method,
    _Json body, {
    Map<String, String> headers = const {},
  }) async {
    final (:status, :json) = await _send(
      'POST',
      Uri.https('identitytoolkit.googleapis.com', '/v1/accounts:$method', {
        'key': apiKey,
      }),
      body: body,
      headers: headers,
    );
    if (status != 200) throw _failure(status, json);
    return json;
  }

  // ---------- The documents.

  /// The document at [path]; null when there is none.
  Future<_Document?> _get(String path, String? token) async {
    final (:status, :json) = await _send(
      'GET',
      Uri.https('firestore.googleapis.com', '/v1/$_documents/$path', {
        'key': apiKey,
      }),
      token: token,
    );
    if (status == 404) return null;
    if (status != 200) throw _failure(status, json);
    return (
      fields: switch (json['fields']) {
        final _Json fields => fields,
        _ => const <String, Object?>{},
      },
      version: switch (json['updateTime']) {
        final String version => version,
        _ => null,
      },
    );
  }

  /// Writes [fields] at [path], only those of [mask] when given: one it
  /// names without a value is removed. With [version], only over that one.
  _Json _update(
    String path,
    _Json fields, {
    List<String>? mask,
    String? version,
  }) => {
    'update': {'name': '$_documents/$path', 'fields': fields},
    if (mask != null) 'updateMask': {'fieldPaths': mask},
    if (version != null) 'currentDocument': {'updateTime': version},
  };

  /// Writes all of [writes], or none; the version of the first one.
  Future<String?> _commit(String token, List<_Json> writes) async {
    final (:status, :json) = await _send(
      'POST',
      Uri.https('firestore.googleapis.com', '/v1/$_documents:commit', {
        'key': apiKey,
      }),
      body: {'writes': writes},
      token: token,
    );
    if (status != 200) throw _failure(status, json);
    return switch (json['writeResults']) {
      [{'updateTime': final String version}, ...] => version,
      _ => null,
    };
  }

  // ---------- The network.

  Future<({int status, _Json json})> _send(
    String method,
    Uri address, {
    _Json? body,
    String? token,
    String contentType = Headers.jsonContentType,
    Map<String, String> headers = const {},
  }) async {
    final Response<String> response;
    try {
      response = await _dio.requestUri<String>(
        address,
        data: body,
        options: Options(
          method: method,
          contentType: body == null ? null : contentType,
          headers: {
            ...headers,
            if (token != null) 'Authorization': 'Bearer $token',
          },
        ),
      );
    } on DioException catch (error) {
      // Never the error itself: it names the request, tokens included.
      _log.info(error.type.name);
      throw const AccountFailure.unreachable();
    }
    final status = response.statusCode ?? 0;
    try {
      final json = jsonDecode(response.data ?? '');
      return (
        status: status,
        json: json is _Json ? json : const <String, Object?>{},
      );
    } on FormatException {
      if (status == 200) {
        throw const AccountFailure.unreadable('Not valid JSON');
      }
      return (status: status, json: const <String, Object?>{});
    }
  }

  static AccountFailure _failure(
    int status,
    _Json json, {
    bool refreshing = false,
  }) {
    final (code, name) = switch (json['error']) {
      final _Json error => (
        // « TOO_MANY_ATTEMPTS_TRY_LATER : and why ».
        '${error['message'] ?? ''}'.split(' ').first,
        error['status'],
      ),
      _ => ('', null),
    };
    _log.info('HTTP $status $code');
    return switch ((status, code, name)) {
      (429, _, _) ||
      (_, 'TOO_MANY_ATTEMPTS_TRY_LATER', _) ||
      (_, 'QUOTA_EXCEEDED', _) ||
      (_, _, 'RESOURCE_EXHAUSTED') => const AccountFailure.tooManyRequests(),
      (>= 500, _, _) => const AccountFailure.unreachable(),
      (_, 'EMAIL_EXISTS', _) => const AccountFailure.emailTaken(),
      (_, 'INVALID_EMAIL' || 'MISSING_EMAIL', _) =>
        const AccountFailure.invalidEmail(),
      (
        _,
        'INVALID_LOGIN_CREDENTIALS' || 'INVALID_PASSWORD' || 'EMAIL_NOT_FOUND',
        _,
      ) =>
        const AccountFailure.wrongCredentials(),
      (409, _, _) ||
      (_, _, 'FAILED_PRECONDITION') => const AccountFailure.changedMeanwhile(),
      (401 || 403, _, _) ||
      (
        _,
        'TOKEN_EXPIRED' ||
            'INVALID_ID_TOKEN' ||
            'INVALID_REFRESH_TOKEN' ||
            'USER_NOT_FOUND' ||
            'USER_DISABLED',
        _,
      ) => const AccountFailure.signedOut(),
      _ when refreshing => const AccountFailure.signedOut(),
      _ => AccountFailure.unreadable('HTTP $status $code'),
    };
  }
}
