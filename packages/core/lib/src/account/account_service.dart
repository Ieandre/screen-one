import 'package:screen_one_core/src/account/personal_rows.dart';
import 'package:screen_one_core/src/errors/account_failure.dart';

/// The fewest characters in the password of an account: it protects the
/// subscription, and a short one can be guessed.
const int accountPasswordMinLength = 10;

/// A device signed in to an account.
final class AccountSession {
  /// The session of the account [userId].
  const new({
    required this.userId,
    required this.email,
    required this.refreshToken,
    required this.vaultKey,
  });

  /// The identifier of the account.
  final String userId;

  /// The email of the account.
  final String email;

  /// What lets the device go on without the password. Secret.
  final String refreshToken;

  /// The key of the subscriptions, in base64. Secret: it never leaves the
  /// devices of the account in the clear.
  final String vaultKey;

  @override
  String toString() => 'AccountSession(***)';
}

/// Where the session is kept, encrypted by the system.
abstract interface class AccountSessionVault {
  /// The session kept, if the device is signed in.
  Future<AccountSession?> read();

  /// Keeps [session], in place of the one before.
  Future<void> keep(AccountSession session);

  /// Forgets the session.
  Future<void> forget();
}

/// A TV waiting for a phone to sign it in.
final class AccountPairing {
  /// A TV that waits under [id], for what is encrypted with [key].
  const new({required this.id, required this.key, required this.code});

  /// Where the phone leaves the session.
  final String id;

  /// What the phone encrypts it with, in base64url. Secret: only the QR code
  /// holds it, in the part of the address no server receives.
  final String key;

  /// The digits both screens show: the phone signs in this TV, not another.
  final String code;

  @override
  String toString() => 'AccountPairing(***)';
}

/// What an account holds, but the rows of its parts.
final class AccountState {
  /// The state of an account.
  const new({
    required this.version,
    required this.revisions,
    required this.sources,
    this.secrets,
  });

  /// What tells whether another device changed the account since.
  final String? version;

  /// How many times each part changed, by the name of its
  /// [PersonalPart].
  final Map<String, int> revisions;

  /// The identifiers of the subscriptions, known even when [secrets] is
  /// lost: one typed again takes its place back.
  final List<String> sources;

  /// The subscriptions, decrypted; null when there is none, or when a
  /// forgotten password lost them.
  final String? secrets;

  @override
  String toString() => 'AccountState($revisions)';
}

/// The account: a sign-in, and what its devices share (DECISIONS.md,
/// point 7). Every method may throw an [AccountFailure].
///
/// The service never receives the password itself, nor anything that opens
/// the subscriptions.
abstract interface class AccountService {
  /// Creates an account.
  Future<AccountSession> create(String email, String password);

  /// Signs in. After a forgotten password, the subscriptions of the account
  /// are lost, and the session has a new key.
  Future<AccountSession> signIn(String email, String password);

  /// Sends the link that gives a new password, in [language] (ISO 639-1).
  /// Says nothing when no account has [email].
  Future<void> sendPasswordLink(String email, {required String language});

  /// Changes the password; the other devices have to sign in again.
  Future<AccountSession> changePassword(
    AccountSession session, {
    required String current,
    required String next,
  });

  /// Deletes the account and all it holds.
  Future<void> delete(AccountSession session, {required String password});

  /// Starts to wait for a phone.
  Future<AccountPairing> startPairing();

  /// The session a phone left for [pairing]; null while there is none.
  Future<AccountSession?> paired(AccountPairing pairing);

  /// Reads the account.
  Future<AccountState> read(AccountSession session);

  /// The rows of [part].
  Future<List<PersonalRow>> readPart(AccountSession session, PersonalPart part);

  /// Writes [parts], and the subscriptions when [secrets] is given with
  /// their identifiers [sources], over the account read as [state].
  ///
  /// Throws [AccountFailure.changedMeanwhile] when another device wrote
  /// first: nothing is then written.
  Future<AccountState> write(
    AccountSession session,
    AccountState state, {
    Map<PersonalPart, List<PersonalRow>> parts = const {},
    String? secrets,
    List<String>? sources,
  });
}
