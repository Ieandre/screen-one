import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// A request the fake service received: its path, and what it was sent.
typedef Received = ({String path, String body, String? token});

typedef _Document = ({Map<String, Object?> fields, int version});
typedef _User = ({String email, String password, int epoch});

/// A Firebase project in memory, as far as the account uses one.
final class FakeFirebase implements HttpClientAdapter {
  final _users = <String, _User>{};

  /// The documents, by their path.
  final documents = <String, _Document>{};

  /// Everything received, to check that no secret ever is.
  final received = <Received>[];

  /// Answers in place of the service, when it returns something.
  Future<ResponseBody?> Function(RequestOptions request, String body)? instead;

  var _version = 0;

  /// The accounts there are.
  int get accounts => _users.length;

  /// Gives a new password, as the link received by email does.
  void resetPassword(String email, String password) {
    final id = _idOf(email)!;
    _users[id] = (
      email: email,
      password: password,
      epoch: _users[id]!.epoch + 1,
    );
  }

  /// Writes a document, as a phone does.
  void put(String path, Map<String, Object?> fields) =>
      documents[path] = (fields: fields, version: ++_version);

  /// How many requests went to [path].
  int count(String path) => received.where((it) => it.path == path).length;

  String? _idOf(String email) => _users.entries
      .where((it) => it.value.email == email)
      .map((it) => it.key)
      .firstOrNull;

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final bytes = <int>[
      if (requestStream != null)
        await for (final chunk in requestStream) ...chunk,
    ];
    final body = utf8.decode(bytes);
    final token = (options.headers['Authorization'] as String?)?.substring(7);
    received.add((path: options.uri.path, body: body, token: token));
    return await instead?.call(options, body) ?? _answer(options, body, token);
  }

  ResponseBody _answer(RequestOptions options, String body, String? token) {
    final path = options.uri.path;
    if (path == '/v1/token') return _refresh(Uri.splitQueryString(body));
    final json = body.isEmpty
        ? const <String, Object?>{}
        : jsonDecode(body) as Map<String, Object?>;
    if (path.startsWith('/v1/accounts:')) {
      return _identity(path.substring('/v1/accounts:'.length), json);
    }
    if (path.endsWith(':commit')) {
      return _commit((json['writes']! as List).cast(), token);
    }
    return _read(path.split('/documents/').last, token);
  }

  ResponseBody _identity(String method, Map<String, Object?> json) {
    final email = json['email'] as String?;
    final id = switch (json['idToken']) {
      final String token => token.split('.').first,
      _ => email == null ? null : _idOf(email),
    };
    switch (method) {
      case 'signUp':
        if (!email!.contains('@')) return failure('INVALID_EMAIL');
        if (id != null) return failure('EMAIL_EXISTS');
        final made = 'user${_users.length + 1}';
        _users[made] = (
          email: email,
          password: json['password']! as String,
          epoch: 1,
        );
        return _signedIn(made);
      case 'signInWithPassword':
        if (id == null || _users[id]!.password != json['password']) {
          return failure('INVALID_LOGIN_CREDENTIALS');
        }
        return _signedIn(id);
      case 'update':
        resetPassword(_users[id]!.email, json['password']! as String);
        return _signedIn(id!, told: false);
      case 'delete':
        _users.remove(id);
        return answer(const {});
      case 'sendOobCode':
        return id == null ? failure('EMAIL_NOT_FOUND') : answer(const {});
    }
    throw UnsupportedError(method);
  }

  ResponseBody _signedIn(String id, {bool told = true}) => answer({
    if (told) 'localId': id,
    'idToken': '$id.${_users[id]!.epoch}',
    'refreshToken': 'refresh.$id.${_users[id]!.epoch}',
  });

  ResponseBody _refresh(Map<String, String> form) {
    final [_, id, epoch] = form['refresh_token']!.split('.');
    if ('${_users[id]?.epoch}' != epoch) return failure('TOKEN_EXPIRED');
    return answer({'id_token': '$id.$epoch'});
  }

  static bool _may(String path, String? token) =>
      path.startsWith('pairings/') ||
      (token != null && path.startsWith('users/${token.split('.').first}'));

  static ResponseBody get _refused =>
      failure('Missing or insufficient permissions.', status: 403);

  ResponseBody _read(String path, String? token) {
    if (!_may(path, token)) return _refused;
    final document = documents[path];
    if (document == null) return failure('Not found', status: 404);
    return answer({
      'fields': document.fields,
      'updateTime': 'v${document.version}',
    });
  }

  ResponseBody _commit(List<Map<String, Object?>> writes, String? token) {
    String pathOf(Object? name) => '$name'.split('/documents/').last;
    for (final write in writes) {
      final update = write['update'] as Map<String, Object?>?;
      final path = pathOf(write['delete'] ?? update!['name']);
      if (!_may(path, token)) return _refused;
      if (write['currentDocument'] case {'updateTime': final String version}) {
        if ('v${documents[path]?.version}' != version) {
          return failure('', name: 'FAILED_PRECONDITION');
        }
      }
    }
    final results = <Object?>[];
    for (final write in writes) {
      if (write['delete'] case final name?) {
        documents.remove(pathOf(name));
        results.add(const <String, Object?>{});
        continue;
      }
      final update = write['update']! as Map<String, Object?>;
      final path = pathOf(update['name']);
      final fields = (update['fields']! as Map).cast<String, Object?>();
      final mask = switch (write['updateMask']) {
        {'fieldPaths': final List<Object?> names} => names,
        _ => null,
      };
      put(path, {
        if (mask != null)
          for (final MapEntry(:key, :value)
              in (documents[path]?.fields ?? const {}).entries)
            if (!mask.contains(key)) key: value,
        ...fields,
      });
      results.add({'updateTime': 'v${documents[path]!.version}'});
    }
    return answer({'writeResults': results});
  }

  /// An answer of the service.
  static ResponseBody answer(Object? json, {int status = 200}) =>
      ResponseBody.fromString(jsonEncode(json), status);

  /// A refusal of the service.
  static ResponseBody failure(
    String message, {
    int status = 400,
    String? name,
  }) => answer({
    'error': {'code': status, 'message': message, 'status': name},
  }, status: status);
}
