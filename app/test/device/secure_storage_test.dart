import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one/device/data/secure_storage.dart';

void main() {
  const plugin = MethodChannel('plugins.it_nomads.com/flutter_secure_storage');
  const channel = MethodChannel('org.screenone.app/keychain');
  final messenger =
      TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;

  /// The items of the keychain, and the build that made each.
  late Map<String, ({String value, String build})> items;

  /// The build that runs, the item in use, and the accounts asked for.
  late String build;
  late String? current;
  late Set<Object?> accounts;

  /// The items macOS asked the password of the Mac for, and the answer.
  late List<String> questions;
  late bool allowed;
  late bool locked;

  void put(String name, String value) =>
      items[name] = (value: value, build: items[name]?.build ?? build);

  Future<Object?> onPlugin(MethodCall call) async {
    if (locked) throw PlatformException(code: 'locked');
    final arguments = (call.arguments as Map).cast<String, Object?>();
    accounts.add((arguments['options']! as Map)['accountName']);
    final key = arguments['key']! as String;
    switch (call.method) {
      case 'read':
        final item = items[key];
        if (item != null && item.build != build) {
          questions.add(key);
          if (!allowed) throw PlatformException(code: 'refused');
        }
        return item?.value;
      case 'write':
        put(key, arguments['value']! as String);
        return null;
      default:
        fail('${call.method} is not for the keychain');
    }
  }

  Future<Object?> onChannel(MethodCall call) async {
    final arguments = (call.arguments as Map).cast<String, Object?>();
    accounts.add(arguments['account']);
    switch (call.method) {
      case 'find':
        return {
          'build': build,
          'current': current,
          'names': items.keys.toList(),
        };
      case 'use':
        current = arguments['name']! as String;
      case 'empty':
        for (final name in arguments['names']! as List<Object?>) {
          put(name! as String, '');
        }
    }
    return null;
  }

  /// Opens the app again, as the build [as].
  void open({required String as}) {
    GatheredSecureStorage.reopen();
    build = as;
    questions = [];
  }

  /// What 0.3.0 left: an item to each secret, and the list of their names.
  void leaveOldItems() {
    build = 'old';
    put('names', 'a\nb');
    put('a', '1');
    put('b', '2');
  }

  setUp(() {
    items = {};
    current = null;
    accounts = {};
    allowed = true;
    locked = false;
    open(as: 'one');
    messenger
      ..setMockMethodCallHandler(plugin, onPlugin)
      ..setMockMethodCallHandler(channel, onChannel);
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
  });

  tearDown(() {
    messenger
      ..setMockMethodCallHandler(plugin, null)
      ..setMockMethodCallHandler(channel, null);
    debugDefaultTargetPlatformOverride = null;
  });

  test('on macOS, gathers the secrets in one item', () async {
    expect(await systemSecureStorage.readAll(), isEmpty);
    expect(items, isEmpty);

    await systemSecureStorage.write(key: 'a', value: '1');
    await systemSecureStorage.write(key: 'b', value: '2');
    await systemSecureStorage.write(key: 'a', value: '3');
    expect(items.keys, ['secrets.one']);
    expect(accounts, {'org.screenone.app'});

    open(as: 'one');
    expect(await systemSecureStorage.readAll(), {'a': '3', 'b': '2'});
    expect(await systemSecureStorage.read(key: 'a'), '3');
    expect(await systemSecureStorage.containsKey(key: 'b'), isTrue);
    expect(await systemSecureStorage.containsKey(key: 'c'), isFalse);
    expect(questions, isEmpty);
  });

  test('on macOS, keeps every one of the secrets written at once', () async {
    await Future.wait([
      for (var i = 0; i < 5; i++)
        systemSecureStorage.write(key: 'k$i', value: '$i'),
    ]);

    open(as: 'one');
    expect(await systemSecureStorage.readAll(), hasLength(5));
  });

  test('on macOS, forgets one secret, or all of them', () async {
    for (final key in ['a', 'b', 'c']) {
      await systemSecureStorage.write(key: key, value: key);
    }

    await systemSecureStorage.delete(key: 'a');
    expect(await systemSecureStorage.readAll(), {'b': 'b', 'c': 'c'});

    await systemSecureStorage.write(key: 'b', value: null);
    expect(await systemSecureStorage.readAll(), {'c': 'c'});

    await systemSecureStorage.deleteAll();
    expect(await systemSecureStorage.readAll(), isEmpty);
    expect(items['secrets.one']!.value, '{}');
  });

  test('on macOS, asks once after an update, then no more', () async {
    await systemSecureStorage.write(key: 'a', value: '1');
    await systemSecureStorage.write(key: 'b', value: '2');

    open(as: 'two');
    final read = await Future.wait([
      systemSecureStorage.readAll(),
      systemSecureStorage.readAll(),
    ]);
    expect(read, everyElement({'a': '1', 'b': '2'}));
    expect(questions, ['secrets.one']);
    expect(items['secrets.one']!.value, isEmpty);

    open(as: 'two');
    expect(await systemSecureStorage.readAll(), {'a': '1', 'b': '2'});
    expect(questions, isEmpty);

    open(as: 'three');
    expect(await systemSecureStorage.readAll(), {'a': '1', 'b': '2'});
    expect(questions, ['secrets.two']);
  });

  test('on macOS, takes over what 0.3.0 kept, once', () async {
    leaveOldItems();

    open(as: 'new');
    expect(await systemSecureStorage.readAll(), {'a': '1', 'b': '2'});
    expect(questions, ['a', 'b']);
    expect(items['a']!.value, isEmpty);
    expect(items['names']!.value, isEmpty);

    open(as: 'new');
    expect(await systemSecureStorage.readAll(), {'a': '1', 'b': '2'});
    expect(questions, isEmpty);
  });

  test(
    'on macOS, a refusal is asked once, and leads to a fresh start',
    () async {
      leaveOldItems();
      allowed = false;

      open(as: 'new');
      for (var i = 0; i < 2; i++) {
        await expectLater(
          systemSecureStorage.readAll(),
          throwsA(isA<PlatformException>()),
        );
      }
      await expectLater(
        systemSecureStorage.write(key: 'c', value: '3'),
        throwsA(isA<PlatformException>()),
      );
      expect(questions, ['a']);

      await systemSecureStorage.deleteAll();
      expect(items['a']!.value, isEmpty);
      expect(items['b']!.value, isEmpty);
      await systemSecureStorage.write(key: 'c', value: '3');

      open(as: 'new');
      expect(await systemSecureStorage.readAll(), {'c': '3'});
      expect(questions, isEmpty);
    },
  );

  test('on macOS, asks nothing once the data of the app is erased', () async {
    await systemSecureStorage.write(key: 'a', value: '1');
    current = null;

    open(as: 'two');
    expect(await systemSecureStorage.readAll(), isEmpty);
    expect(questions, isEmpty);
  });

  test(
    'on macOS, gives what it read even when it cannot be taken over',
    () async {
      await systemSecureStorage.write(key: 'a', value: '1');
      messenger.setMockMethodCallHandler(
        channel,
        (call) => call.method == 'use'
            ? throw PlatformException(code: 'locked')
            : onChannel(call),
      );

      open(as: 'two');
      expect(await systemSecureStorage.readAll(), {'a': '1'});
      expect(items['secrets.one']!.value, isNotEmpty);
    },
  );

  test('on macOS, says an item is damaged', () async {
    await systemSecureStorage.write(key: 'a', value: '1');
    put('secrets.one', 'not json');

    open(as: 'one');
    await expectLater(
      systemSecureStorage.readAll(),
      throwsA(isA<PlatformException>()),
    );
  });

  test('on macOS, says a failure, and goes on after it', () async {
    expect(await systemSecureStorage.readAll(), isEmpty);
    locked = true;
    await expectLater(
      systemSecureStorage.write(key: 'a', value: '1'),
      throwsA(isA<PlatformException>()),
    );
    expect(await systemSecureStorage.readAll(), isEmpty);

    locked = false;
    await systemSecureStorage.write(key: 'a', value: '1');
    expect(jsonDecode(items['secrets.one']!.value), {'a': '1'});
  });

  test('elsewhere, leaves each secret to the system', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    final calls = <String>[];
    messenger.setMockMethodCallHandler(plugin, (call) async {
      calls.add(call.method);
      return switch (call.method) {
        'readAll' => <String, String>{},
        'containsKey' => false,
        _ => null,
      };
    });

    await systemSecureStorage.write(key: 'a', value: '1');
    await systemSecureStorage.read(key: 'a');
    await systemSecureStorage.containsKey(key: 'a');
    await systemSecureStorage.readAll();
    await systemSecureStorage.delete(key: 'a');
    await systemSecureStorage.deleteAll();

    expect(calls, [
      'write',
      'read',
      'containsKey',
      'readAll',
      'delete',
      'deleteAll',
    ]);
  });
}
