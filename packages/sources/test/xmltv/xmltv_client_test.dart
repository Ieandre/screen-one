import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:logging/logging.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_sources/screen_one_sources.dart';
import 'package:test/test.dart';

import '../support/fake_network.dart';

// Every value below is invented for the tests.
final Uri _main = Uri.parse(
  'http://tv.example.net:8080/xmltv.php?username=alice&password=s3cret',
);
final Uri _backup = Uri.parse(
  'https://backup.example.org/xmltv.php?username=alice&password=s3cret',
);

/// Noon on Wednesday 9 December 2026, local time: the guide keeps from
/// Tuesday 8 December at midnight to Sunday 13 December at midnight.
final _now = DateTime(2026, 12, 9, 12);

/// A program of channel `c1` starting [start] hours after Tuesday midnight,
/// local time.
String _programme(String title, int start) {
  String time(int hours) {
    final utc = DateTime(2026, 12, 8, hours).toUtc();
    String two(int value) => value.toString().padLeft(2, '0');
    return '${utc.year}${two(utc.month)}${two(utc.day)}'
        '${two(utc.hour)}${two(utc.minute)}00 +0000';
  }

  return '<programme channel="c1" start="${time(start)}" '
      'stop="${time(start + 1)}"><title>$title</title></programme>';
}

final _guide =
    '''
<?xml version="1.0" encoding="UTF-8"?>
<tv>
<channel id="c1"><display-name>TF1</display-name></channel>
<channel id="c2"><display-name>France 2</display-name></channel>
${_programme('Monday night', -2)}
${_programme('Tuesday', 20)}
${_programme('Saturday night', 5 * 24 - 2)}
${_programme('Sunday', 5 * 24 + 1)}
</tv>
''';

/// An answer made of [bytes], in chunks of 1000 bytes.
Future<ResponseBody> _bytesAnswer(List<int> bytes) async => ResponseBody(
  Stream.fromIterable([
    for (var i = 0; i < bytes.length; i += 1000)
      Uint8List.fromList(bytes.sublist(i, (i + 1000).clamp(0, bytes.length))),
  ]),
  200,
);

List<String> _names(List<GuideItem> items) => [
  for (final item in items)
    switch (item) {
      GuideChannel(:final names) => names.first,
      GuideProgram(:final title) => title,
    },
];

void main() {
  late FakeNetwork network;
  late Redactor redactor;

  XmltvClient client() => XmltvClient(
    redactor: redactor,
    clock: ManualClock(_now),
    userAgent: 'ScreenOne/0.1.0',
    dio: Dio()..httpClientAdapter = network,
  );

  setUp(() {
    network = FakeNetwork((request) => textAnswer(_guide, chunkSize: 13));
    redactor = Redactor();
  });

  test('guideWindow goes from yesterday to the end of D+3, local time', () {
    expect(guideWindow(DateTime(2026, 12, 9, 0, 5)), (
      from: DateTime(2026, 12, 8),
      until: DateTime(2026, 12, 13),
    ));
    expect(guideWindow(DateTime(2026, 3, 1, 23, 59)), (
      from: DateTime(2026, 2, 28),
      until: DateTime(2026, 3, 5),
    ));
  });

  test('downloads the guide, and keeps yesterday to D+3', () async {
    final items = await client().read([_main]).toList();

    expect(_names(items), ['TF1', 'France 2', 'Tuesday', 'Saturday night']);
    expect(network.requests.single.uri, _main);
    expect(network.requests.single.headers['User-Agent'], 'ScreenOne/0.1.0');
  });

  test('keeps only the channels asked for', () async {
    final items = await client().read([
      _main,
    ], keepChannel: (id) => id == 'c2').toList();

    expect(_names(items), ['France 2']);
  });

  test('reads a compressed guide', () async {
    network.answer = (request) =>
        _bytesAnswer(gzip.encode(utf8.encode(_guide)));

    final items = await client().read([_main]).toList();

    expect(_names(items), ['TF1', 'France 2', 'Tuesday', 'Saturday night']);
  });

  test('reads a guide whose first chunk holds a single byte', () async {
    network.answer = (request) async => ResponseBody(
      Stream.fromIterable([
        Uint8List.fromList([0x3c]),
        Uint8List.fromList(utf8.encode(_guide.trim().substring(1))),
      ]),
      200,
    );

    final items = await client().read([_main]).toList();

    expect(items, hasLength(4));
  });

  test('switches to the next link when one does not answer', () async {
    network.answer = (request) =>
        request.uri.host == _main.host ? noAnswer(request) : textAnswer(_guide);

    final items = await client().read([_main, _backup]).toList();

    expect(items, hasLength(4));
    expect(network.requests.map((r) => r.uri.host), [
      'tv.example.net',
      'backup.example.org',
    ]);
  });

  test('fails when no link answers', () async {
    network.answer = noAnswer;

    await expectLater(
      client().read([_main, _backup]).toList(),
      throwsA(isA<ServerUnreachable>()),
    );
  });

  test('fails when the answer is not a guide', () async {
    for (final answer in [
      () => textAnswer('<html>Expired</html>'),
      () => textAnswer(''),
      () => _bytesAnswer([0x1f, 0x8b, 1, 2, 3, 4]),
    ]) {
      network.answer = (request) => answer();

      await expectLater(
        client().read([_main]).toList(),
        throwsA(isA<UnexpectedResponse>()),
      );
    }
  });

  test('fails when the connection drops in the middle', () async {
    network.answer = (request) async => ResponseBody(
      Stream.fromIterable([Uint8List.fromList(utf8.encode('<tv><chan'))])
          .followedBy(
            Stream.error(
              DioException.connectionError(
                requestOptions: request,
                reason: 'Connection reset',
              ),
            ),
          ),
      200,
    );

    await expectLater(
      client().read([_main]).toList(),
      throwsA(isA<ServerUnreachable>()),
    );
  });

  test('gives a cancelled failure when cancelled', () async {
    await expectLater(
      client().read([_main], cancelToken: CancelToken()..cancel()).toList(),
      throwsA(isA<SourceRequestCancelled>()),
    );
  });

  test('logs the number of unreadable programs, without any address', () async {
    network.answer = (request) => textAnswer(
      '<tv><programme channel="c1" start="soon"><title>A</title></programme>'
      ' </tv>',
    );
    final records = <LogRecord>[];
    final subscription = Logger.root.onRecord.listen(records.add);
    addTearDown(subscription.cancel);

    await client().read([_main]).drain<void>();

    final warning = records.singleWhere((r) => r.level == Level.WARNING);
    expect(warning.message, 'guide: 1 programs skipped (unreadable).');
  });

  test('registers the secret parts of its links for redaction', () async {
    await client().read([_main, _backup]).drain<void>();

    expect(
      redactor.redact('tv.example.net alice s3cret backup.example.org'),
      '*** *** *** ***',
    );
  });

  test('a guide needs at least one link', () async {
    await expectLater(client().read([]).toList(), throwsArgumentError);
  });

  test('creates its own network access when none is given', () {
    XmltvClient(redactor: redactor, clock: ManualClock(_now)).close();
  });

  test('closes its network connections', () {
    client().close();

    expect(network.closed, isTrue);
  });
}

extension on Stream<Uint8List> {
  /// This stream, then [next].
  Stream<Uint8List> followedBy(Stream<Uint8List> next) async* {
    yield* this;
    yield* next;
  }
}
