import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:screen_one_account/screen_one_account.dart';

/// Keys made at once: the true ones take a second each, and have their own
/// test.
Future<AccountKeys> quickKeysOf(String email, String password) async {
  Future<List<int>> hash(String use) async => (await Sha256().hash(
    utf8.encode('$use ${AccountCrypto.normalized(email)} $password'),
  )).bytes;
  return (
    signIn: base64Url.encode(await hash('sign')),
    wrap: await hash('wrap'),
  );
}
