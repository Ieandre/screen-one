import 'dart:async';

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:screen_one/account/state/device_account.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one_core/screen_one_core.dart';

/// The session of Camille's account, invented for the tests.
const AccountSession camilleSession = AccountSession(
  userId: 'camille',
  email: 'camille@example.com',
  refreshToken: 'a refresh token',
  vaultKey: 'a key',
);

/// The session, kept in memory, or failing as told.
final class MemorySessionVault implements AccountSessionVault {
  /// A vault holding [session].
  new([this.session]);

  /// The session kept.
  AccountSession? session;

  /// What [read] throws, if anything.
  VaultFailure? readFailure;

  /// What [keep] throws, if anything.
  VaultFailure? writeFailure;

  @override
  Future<AccountSession?> read() async {
    if (readFailure case final failure?) throw failure;
    return session;
  }

  @override
  Future<void> keep(AccountSession session) async {
    if (writeFailure case final failure?) throw failure;
    this.session = session;
  }

  @override
  Future<void> forget() async => session = null;
}

/// The personal data of a device, in memory: nothing of it is read by the
/// screens.
final class MemoryPersonalRows implements PersonalRowRepository {
  final _changes = StreamController<void>.broadcast();

  /// The rows kept, by part.
  final kept = <PersonalPart, List<PersonalRow>>{};

  /// How many times everything was erased.
  int erasures = 0;

  /// Keeps [row], as a screen does.
  void add(PersonalRow row) {
    (kept[row.part] ??= []).add(row);
    _changes.add(null);
  }

  @override
  Stream<void> get changes => _changes.stream;

  @override
  Future<List<PersonalRow>> rows(PersonalPart part) async => [...?kept[part]];

  @override
  Future<bool> merge(Iterable<PersonalRow> rows) async {
    for (final row in rows) {
      (kept[row.part] ??= [])
        ..removeWhere((it) => '${it.key}' == '${row.key}')
        ..add(row);
    }
    return rows.isNotEmpty;
  }

  @override
  Future<void> joinSources(SourceId from, SourceId to) async {}

  @override
  Future<void> joinProfiles(
    ProfileId from,
    ProfileId to, {
    required DateTime at,
  }) async {}

  @override
  Future<void> erase() async {
    kept.clear();
    erasures++;
  }
}

/// The service of the accounts, in memory: one account, Camille's.
final class FakeAccountService implements AccountService {
  /// What the account holds.
  AccountState account = const AccountState(
    version: '1',
    revisions: {},
    sources: [],
  );

  /// The rows of its parts.
  final parts = <PersonalPart, List<PersonalRow>>{};

  /// The password of the account.
  String password = 'un mot de passe';

  /// What every method throws, if anything.
  AccountFailure? failure;

  /// What [read] throws, if anything.
  AccountFailure? readFailure;

  /// The session a phone left for the TV.
  AccountSession? left;

  /// What was asked, in order.
  final asked = <String>[];

  Future<void> _ask(String what) async {
    asked.add(what);
    if (failure case final failure?) throw failure;
  }

  void _check(String typed) {
    if (typed != password) throw const AccountFailure.wrongCredentials();
  }

  @override
  Future<AccountSession> create(String email, String password) async {
    await _ask('create $email');
    this.password = password;
    return camilleSession;
  }

  @override
  Future<AccountSession> signIn(String email, String password) async {
    await _ask('signIn $email');
    _check(password);
    return camilleSession;
  }

  @override
  Future<void> sendPasswordLink(String email, {required String language}) =>
      _ask('link $email $language');

  @override
  Future<AccountSession> changePassword(
    AccountSession session, {
    required String current,
    required String next,
  }) async {
    await _ask('change');
    _check(current);
    password = next;
    return AccountSession(
      userId: session.userId,
      email: session.email,
      refreshToken: 'another refresh token',
      vaultKey: session.vaultKey,
    );
  }

  @override
  Future<void> delete(
    AccountSession session, {
    required String password,
  }) async {
    await _ask('delete');
    _check(password);
  }

  @override
  Future<AccountPairing> startPairing() async {
    asked.add('pair');
    return const AccountPairing(id: 'an-id', key: 'a-key', code: '4821');
  }

  @override
  Future<AccountSession?> paired(AccountPairing pairing) async {
    if (failure case final failure?) throw failure;
    if (left != null) asked.add('paired');
    return left;
  }

  @override
  Future<AccountState> read(AccountSession session) async {
    await _ask('read');
    if (readFailure case final failure?) throw failure;
    return account;
  }

  @override
  Future<List<PersonalRow>> readPart(
    AccountSession session,
    PersonalPart part,
  ) async => parts[part] ?? const [];

  @override
  Future<AccountState> write(
    AccountSession session,
    AccountState state, {
    Map<PersonalPart, List<PersonalRow>> parts = const {},
    String? secrets,
    List<String>? sources,
  }) async {
    await _ask('write');
    this.parts.addAll(parts);
    return account = AccountState(
      version: '${int.parse(state.version!) + 1}',
      revisions: {
        ...state.revisions,
        for (final part in parts.keys)
          part.name: (state.revisions[part.name] ?? 0) + 1,
      },
      sources: sources ?? state.sources,
      secrets: secrets ?? state.secrets,
    );
  }
}

/// The account of the device: none, unless [vault] holds a session; on
/// [service], with what the device keeps in [rows].
List<Override> accountOverrides({
  MemorySessionVault? vault,
  FakeAccountService? service,
  MemoryPersonalRows? rows,
}) => [
  accountSessionVaultProvider.overrideWithValue(vault ?? MemorySessionVault()),
  accountServiceProvider.overrideWithValue(service ?? FakeAccountService()),
  personalRowRepositoryProvider.overrideWith(
    (ref) async => rows ?? MemoryPersonalRows(),
  ),
];
