import 'dart:convert';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

/// What a password gives: what the service takes for the password, and what
/// closes the key of the subscriptions.
typedef AccountKeys = ({String signIn, List<int> wrap});

/// The encryption of the account (DECISIONS.md, point 7).
///
/// The site does the same in `site/src/account/crypto.ts`: every constant
/// here is part of what the accounts hold. Never change one.
final class AccountCrypto {
  /// The encryption, its keys drawn from [random] (a secure one by default).
  new({Random? random}) : _random = random ?? Random.secure();

  final Random _random;

  static final _cipher = AesGcm.with256bits();
  static const _nonceLength = 12;
  static const _macLength = 16;

  /// What [password] gives for [email]: what the service takes for the
  /// password, and what closes the key of the subscriptions. Neither leads
  /// back to the other.
  ///
  /// Slow on purpose, and away from the interface.
  static Future<AccountKeys> keysOf(String email, String password) =>
      Isolate.run(() => _keysOf(email, password));

  static Future<AccountKeys> _keysOf(String email, String password) async {
    final salt = await Sha256().hash(
      utf8.encode('screen-one/account/1:${normalized(email)}'),
    );
    final master =
        await Argon2id(
          memory: 65536,
          iterations: 3,
          parallelism: 1,
          hashLength: 32,
        ).deriveKey(
          secretKey: SecretKey(utf8.encode(password)),
          nonce: salt.bytes.sublist(0, 16),
        );
    Future<List<int>> derive(String use) async {
      final key = await Hkdf(
        hmac: Hmac.sha256(),
        outputLength: 32,
      ).deriveKey(secretKey: master, info: utf8.encode('screen-one/$use/1'));
      return await key.extractBytes();
    }

    return (
      signIn: base64Url.encode(await derive('sign-in')),
      wrap: await derive('wrap'),
    );
  }

  /// [email] as the service compares it.
  static String normalized(String email) => email.trim().toLowerCase();

  /// [length] random bytes.
  Uint8List bytes(int length) => Uint8List.fromList([
    for (var i = 0; i < length; i++) _random.nextInt(256),
  ]);

  /// Encrypts [clear] with [key], for [use] only: what is moved elsewhere no
  /// longer opens.
  Future<Uint8List> seal(
    List<int> clear, {
    required List<int> key,
    required String use,
  }) async {
    final box = await _cipher.encrypt(
      clear,
      secretKey: SecretKey(key),
      nonce: bytes(_nonceLength),
      aad: utf8.encode(use),
    );
    return box.concatenation();
  }

  /// Decrypts what [seal] made; null when [key] or [use] is not the one.
  static Future<List<int>?> open(
    List<int> sealed, {
    required List<int> key,
    required String use,
  }) async {
    if (sealed.length < _nonceLength + _macLength) return null;
    try {
      return await _cipher.decrypt(
        SecretBox.fromConcatenation(
          sealed,
          nonceLength: _nonceLength,
          macLength: _macLength,
        ),
        secretKey: SecretKey(key),
        aad: utf8.encode(use),
      );
    } on SecretBoxAuthenticationError {
      return null;
    }
  }

  /// The four digits both screens show for the pairing [id].
  static Future<String> codeOf(String id) async {
    final hash = await Sha256().hash(utf8.encode('screen-one/code/1:$id'));
    final number = (hash.bytes[0] << 16) | (hash.bytes[1] << 8) | hash.bytes[2];
    return '${number % 10000}'.padLeft(4, '0');
  }
}
