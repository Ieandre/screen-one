import 'dart:async';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one/first_launch/data/phone_form.dart';
import 'package:screen_one/first_launch/state/phone_pairing.dart';
import 'package:screen_one/l10n/app_localizations.dart';

import 'phone_client.dart';

void main() {
  const french = Locale('fr');
  final pairing = phonePairingProvider(french);
  late List<PhoneForm> opened;
  late List<Uri> links;

  /// Opens the form on the loopback, as the TV does on the home network.
  Future<PhoneForm?> loopback(AppLocalizations text) async {
    final form = await PhoneForm.open(
      text: text,
      ports: const [0],
      host: InternetAddress.loopbackIPv4,
      bindAddress: InternetAddress.loopbackIPv4,
    );
    opened.add(form!);
    links.add(form.link);
    return form;
  }

  setUp(() {
    opened = [];
    links = [];
  });
  tearDown(() async {
    for (final form in opened) {
      await form.close();
    }
  });

  ProviderContainer containerWith(PhoneFormOpener open) =>
      ProviderContainer.test(
        overrides: [phoneFormOpenerProvider.overrideWithValue(open)],
      );

  /// A screen that shows the pairing as long as the test runs.
  ProviderContainer showing(PhoneFormOpener open) =>
      containerWith(open)..listen(pairing, (_, _) {});

  /// The pairing, once it is [done].
  Future<Pairing> until(
    ProviderContainer container,
    bool Function(Pairing pairing) done,
  ) {
    final reached = Completer<Pairing>();
    final watch = container.listen(pairing, (_, next) {
      final now = next.value;
      if (now != null && done(now) && !reached.isCompleted) {
        reached.complete(now);
      }
    }, fireImmediately: true);
    return reached.future
        .timeout(const Duration(seconds: 5))
        .whenComplete(watch.close);
  }

  Future<Pairing> opening(ProviderContainer container) =>
      until(container, (_) => true);

  /// Whether the form still answers.
  Future<bool> answers(Uri link) async {
    try {
      await getPage(link);
      return true;
    } on SocketException {
      return false;
    }
  }

  test('opens the form, waiting for the phone', () async {
    final now = await opening(showing(loopback));

    expect(now.progress, PhoneProgress.waiting);
    expect(now.entry, isNull);
    expect(now.code, opened.single.code);
    expect(now.link, opened.single.link);
    expect(now.address, opened.single.address);
    expect((await getPage(now.link)).status, HttpStatus.ok);
  });

  test('opens the form in the language of the screen', () async {
    final languages = <String>[];
    const english = Locale('en');
    final container = containerWith((text) {
      languages.add(text.localeName);
      return loopback(text);
    })..listen(phonePairingProvider(english), (_, _) {});

    await container.read(phonePairingProvider(english).future);

    expect(languages, ['en']);
  });

  test('follows the phone: connected, then what it sent', () async {
    final container = showing(loopback);
    final waiting = await opening(container);

    await getPage(waiting.link);
    await until(container, (it) => it.progress == PhoneProgress.connected);
    await sendToForm(opened.single, {
      'code': waiting.code,
      'kind': 'credentials',
      'server': 'http://tv.example.net:8080',
      'username': 'alice',
      'password': 's3cret',
    });
    final received = await until(
      container,
      (it) => it.progress == PhoneProgress.received,
    );

    expect(
      received.entry,
      isA<EnteredCredentials>()
          .having((it) => it.server, 'server', 'http://tv.example.net:8080')
          .having((it) => it.username, 'username', 'alice')
          .having((it) => it.password, 'password', 's3cret'),
    );
  });

  test('keeps what was sent when the phone opens the form again', () async {
    final container = showing(loopback);
    final waiting = await opening(container);
    await sendToForm(opened.single, {
      'code': waiting.code,
      'kind': 'link',
      'playlist': 'http://tv.example.net/get.php',
    });
    await until(container, (it) => it.progress == PhoneProgress.received);

    await getPage(waiting.link);
    await pumpEventQueue();

    final now = container.read(pairing).value!;
    expect(now.progress, PhoneProgress.received);
    expect(now.entry, isA<EnteredLink>());
  });

  test('shows the new code drawn after too many wrong ones', () async {
    final container = showing(loopback);
    final first = await opening(container);

    for (var i = 0; i < PhoneForm.wrongCodesAllowed; i++) {
      await getPage(first.address.replace(query: 'code=wrong'));
    }
    final now = await until(container, (it) => it.code != first.code);

    expect(now.code, opened.single.code);
    expect(now.link.queryParameters['code'], now.code);
  });

  test('is null when the TV has no home network', () async {
    final container = showing((_) async => null);

    expect(await container.read(pairing.future), isNull);
  });

  test('closes the form once no screen shows it', () async {
    final container = containerWith(loopback);
    final screen = container.listen(pairing, (_, _) {});
    await container.read(pairing.future);

    screen.close();
    await pumpEventQueue();

    expect(await answers(links.single), isFalse);
  });

  test('closes a form that opens after the screen left', () async {
    final slow = Completer<void>();
    final container = containerWith((text) async {
      await slow.future;
      return await loopback(text);
    });
    final screen = container.listen(pairing, (_, _) {});
    await pumpEventQueue();

    screen.close();
    await pumpEventQueue();
    slow.complete();
    await pumpEventQueue(times: 100);

    expect(links, hasLength(1));
    expect(await answers(links.single), isFalse);
  });
}
