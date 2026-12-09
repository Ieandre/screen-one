import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one/first_launch/data/phone_form.dart';
import 'package:screen_one/l10n/app_localizations.dart';

import 'phone_client.dart';

void main() {
  final french = lookupAppLocalizations(const Locale('fr'));
  final english = lookupAppLocalizations(const Locale('en'));
  late PhoneForm form;
  late List<PhoneFormEvent> events;

  Future<PhoneForm> open({
    AppLocalizations? text,
    String? tvName = 'Salon',
    List<int> ports = const [0],
  }) async {
    final opened = await PhoneForm.open(
      text: text ?? french,
      tvName: tvName,
      ports: ports,
      host: InternetAddress.loopbackIPv4,
      bindAddress: InternetAddress.loopbackIPv4,
      random: Random(7),
    );
    return opened!;
  }

  setUp(() async {
    form = await open();
    events = [];
    form.events.listen(events.add);
  });

  tearDown(() => form.close());

  test('serves the form to the phone that scanned the QR code', () async {
    final page = await getPage(form.link);

    expect(page.status, HttpStatus.ok);
    expect(page.body, contains(french.phoneTitle));
    expect(page.body, contains('Pour la TV « Salon ».'));
    expect(page.body, contains('data-code="${form.code}"'));
    expect(page.body, isNot(contains(french.phoneCodeTitle)));
    expect(events, [isA<PhoneConnected>()]);
  });

  test('lets only its own style and script run, and keeps nothing', () async {
    final page = await getPage(form.link);
    final policy = page.headers.value('content-security-policy')!;
    final nonce = RegExp("'nonce-([^']+)'").firstMatch(policy)!.group(1);

    expect(policy, startsWith("default-src 'none'"));
    expect(page.body, contains('<style nonce="$nonce">'));
    expect(page.body, contains('<script nonce="$nonce">'));
    expect(page.headers.value('cache-control'), 'no-store');
  });

  test('asks for the code when opened without it', () async {
    final page = await getPage(form.address);

    expect(page.status, HttpStatus.ok);
    expect(page.body, contains(french.phoneCodeTitle));
    expect(page.body, isNot(contains(french.phoneCodeWrong)));
    expect(page.body, isNot(contains('<script')));
    expect(events, isEmpty);
  });

  test('says when the code typed is wrong', () async {
    final page = await getPage(form.address.replace(query: 'code=0000'));

    expect(page.body, contains(french.phoneCodeWrong));
    expect(events, isEmpty);
  });

  test('draws a new code after too many wrong ones', () async {
    final first = form.code;
    final wrong = first == '0000' ? '0001' : '0000';

    for (var i = 0; i < PhoneForm.wrongCodesAllowed; i++) {
      await getPage(form.address.replace(query: 'code=$wrong'));
    }

    expect(form.code, isNot(first));
    expect(events, [isA<PhoneCodeChanged>()]);
    expect((events.single as PhoneCodeChanged).code, form.code);
    expect((await getPage(form.link)).body, contains(french.phoneTitle));
  });

  test('receives credentials, without the spaces around them', () async {
    final status = await sendToForm(form, {
      'code': form.code,
      'kind': 'credentials',
      'server': ' http://tv.example.net:8080 ',
      'username': 'alice',
      'password': 's3cret\n',
    });

    expect(status, HttpStatus.noContent);
    final entry = (events.single as PhoneEntryReceived).entry;
    expect(entry, isA<EnteredCredentials>());
    entry as EnteredCredentials;
    expect(entry.server, 'http://tv.example.net:8080');
    expect(entry.username, 'alice');
    expect(entry.password, 's3cret');
    expect(entry.toString(), isNot(contains('s3cret')));
  });

  test('receives a playlist link, with or without its TV guide', () async {
    await sendToForm(form, {
      'code': form.code,
      'kind': 'link',
      'playlist': 'http://tv.example.net/get.php',
      'guide': 'http://tv.example.net/xmltv.php',
    });
    await sendToForm(form, {
      'code': form.code,
      'kind': 'link',
      'playlist': 'http://tv.example.net/get.php',
      'guide': '',
    });

    final links = [
      for (final event in events) (event as PhoneEntryReceived).entry,
    ].cast<EnteredLink>();
    expect(links.first.guide, 'http://tv.example.net/xmltv.php');
    expect(links.last.playlist, 'http://tv.example.net/get.php');
    expect(links.last.guide, isNull);
  });

  test('refuses what lacks a field, or is not a form', () async {
    for (final sent in <Object?>[
      {
        'code': form.code,
        'kind': 'credentials',
        'server': 'a',
        'username': 'b',
      },
      {
        'code': form.code,
        'kind': 'credentials',
        'server': 'a',
        'username': ' ',
        'password': 'c',
      },
      {'code': form.code, 'kind': 'link', 'playlist': ''},
      {'code': form.code, 'kind': 'other'},
    ]) {
      expect(
        await sendToForm(form, sent),
        HttpStatus.badRequest,
        reason: '$sent',
      );
    }
    expect(await sendBytesToForm(form, utf8.encode('{not json')), 400);
    expect(await sendBytesToForm(form, [0xC3, 0x28]), 400);
    expect(events, isEmpty);
  });

  test('refuses what comes without the code of the TV', () async {
    final status = await sendToForm(form, {
      'code': 'nope',
      'kind': 'link',
      'playlist': 'http://tv.example.net/get.php',
    });

    expect(status, HttpStatus.forbidden);
    expect(events, isEmpty);
  });

  test('refuses what is too long', () async {
    // The TV answers before the end of it, and cuts the connection: the
    // phone sees the answer, or the cut, depending on the timing.
    int? status;
    try {
      status = await sendBytesToForm(form, List.filled(17 * 1024, 32));
    } on IOException {
      status = null;
    }

    expect(status, anyOf(isNull, HttpStatus.requestEntityTooLarge));
    expect(events, isEmpty);
  });

  test('refuses what is sent to another name than its address', () async {
    final page = await getPage(form.link, host: 'tv.example.net');

    expect(page.status, HttpStatus.forbidden);
    expect(events, isEmpty);
  });

  test('answers nothing else', () async {
    expect((await getPage(form.address.replace(path: '/other'))).status, 404);
    expect((await getPage(form.address.replace(path: '/send'))).status, 404);
  });

  test(
    'speaks the language of the app, and escapes the name of the TV',
    () async {
      await form.close();
      form = await open(text: english, tvName: '<b>Den</b>');

      final page = (await getPage(form.link)).body;

      expect(page, contains('<html lang="en">'));
      expect(page, contains(english.phoneSend));
      expect(page, contains('&lt;b&gt;Den&lt;&#47;b&gt;'));
      expect(page, isNot(contains('<b>Den')));
    },
  );

  test('says it is sent on the TV, even when the TV has no name', () async {
    await form.close();
    form = await open(tvName: null);

    final page = (await getPage(form.link)).body;

    expect(page, contains(french.phoneNextOnTheTv));
    expect(page, isNot(contains('Pour la TV')));
  });

  test('takes the next port when one is taken, or none at all', () async {
    final taken = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(taken.close);

    final next = await open(ports: [taken.port, 0]);
    addTearDown(next.close);
    expect(next.address.port, isNot(taken.port));

    expect(
      await PhoneForm.open(
        text: french,
        ports: [taken.port],
        host: InternetAddress.loopbackIPv4,
        bindAddress: InternetAddress.loopbackIPv4,
      ),
      isNull,
    );
  });

  test('stops answering once closed', () async {
    final address = form.address;
    await form.close();

    await expectLater(getPage(address), throwsA(isA<SocketException>()));
  });

  group('the address of the TV', () {
    InternetAddress at(String address) => InternetAddress(address);

    test('is a private one of the home network first', () {
      expect(
        PhoneForm.pickLocalAddress([
          at('127.0.0.1'),
          at('169.254.3.4'),
          at('8.8.4.4'),
          at('172.20.1.2'),
        ]),
        at('172.20.1.2'),
      );
      expect(
        PhoneForm.pickLocalAddress([at('172.32.0.1'), at('10.0.0.5')]),
        at('10.0.0.5'),
      );
      expect(
        PhoneForm.pickLocalAddress([at('8.8.4.4'), at('192.168.1.42')]),
        at('192.168.1.42'),
      );
    });

    test('is any other one when none is private', () {
      expect(PhoneForm.pickLocalAddress([at('8.8.4.4')]), at('8.8.4.4'));
    });

    test('is missing without a network', () {
      expect(PhoneForm.pickLocalAddress([at('127.0.0.1'), at('::1')]), isNull);
    });
  });
}
