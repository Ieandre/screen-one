import 'dart:convert';

import 'package:screen_one_account/screen_one_account.dart';
import 'package:test/test.dart';

void main() {
  final crypto = AccountCrypto();
  final key = List.filled(32, 7);

  test('the same password gives the same keys, whatever the case of the '
      'email', () async {
    final one = await AccountCrypto.keysOf('Camille@example.com ', 'un secret');
    final two = await AccountCrypto.keysOf('camille@example.com', 'un secret');
    final other = await AccountCrypto.keysOf('sam@example.com', 'un secret');

    expect(one.signIn, two.signIn);
    expect(one.wrap, two.wrap);
    expect(one.signIn, isNot(other.signIn));
    expect(base64Url.decode(one.signIn), isNot(one.wrap));
  });

  test(
    'the keys never change: the accounts and the site rely on them',
    () async {
      // Made by hash-wasm and Web Crypto, as in a browser: not by this code.
      final keys = await AccountCrypto.keysOf(
        'camille@example.com',
        'un secret',
      );

      expect(keys.signIn, 'ukkeEqIRzbznuMR_1_EXQgmj1cDyRxsxy1uBjuBj59k=');
      expect(
        base64Url.encode(keys.wrap),
        'SGrp8Dviw0bNZWTHs13HJCxvTbVluS4ig805m3uEcxY=',
      );
      expect(await AccountCrypto.codeOf('0' * 32), '0263');
      final sealed = base64.decode(
        'CQkJCQkJCQkJCQkJJoeHBm5FoRdNt2tu6S1ZYlUyfQ==',
      );
      expect(await AccountCrypto.open(sealed, key: key, use: 'a'), [1, 2, 3]);
    },
  );

  test('only its key and its use open what was sealed', () async {
    final sealed = await crypto.seal([1, 2, 3], key: key, use: 'a');

    expect(await AccountCrypto.open(sealed, key: key, use: 'a'), [1, 2, 3]);
    expect(await AccountCrypto.open(sealed, key: key, use: 'b'), isNull);
    expect(
      await AccountCrypto.open(sealed, key: List.filled(32, 8), use: 'a'),
      isNull,
    );
    expect(await AccountCrypto.open(const [1], key: key, use: 'a'), isNull);
    expect(await crypto.seal([1, 2, 3], key: key, use: 'a'), isNot(sealed));
  });
}
