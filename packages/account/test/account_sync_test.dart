import 'package:dio/dio.dart';
import 'package:screen_one_account/screen_one_account.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:test/test.dart';

import 'support/fake_firebase.dart';
import 'support/quick_keys.dart';

/// The personal data of a device, in memory.
final class _Rows implements PersonalRowRepository {
  final Map<PersonalPart, Map<String, PersonalRow>> kept = {
    for (final part in PersonalPart.values) part: <String, PersonalRow>{},
  };

  void keep(PersonalPart part, String key, int value, int at) =>
      kept[part]![key] = PersonalRow(
        part: part,
        key: [key],
        values: {'value': value},
        modifiedAt: at,
      );

  Object? valueOf(PersonalPart part, String key) =>
      kept[part]![key]?.values['value'];

  @override
  Future<List<PersonalRow>> rows(PersonalPart part) async => [
    ...kept[part]!.values,
  ];

  @override
  Future<bool> merge(Iterable<PersonalRow> rows) async {
    var changed = false;
    for (final row in rows) {
      final key = '${row.key.single}';
      final before = kept[row.part]![key];
      if (before != null && before.modifiedAt >= row.modifiedAt) continue;
      kept[row.part]![key] = row;
      changed = true;
    }
    return changed;
  }

  @override
  Future<void> joinSources(SourceId from, SourceId to) async {}

  @override
  Future<void> joinProfiles(
    ProfileId from,
    ProfileId to, {
    required DateTime at,
  }) async {}
}

/// A device of the account.
final class _Device {
  new(FakeFirebase firebase)
    : service = FirebaseAccountService(
        project: 'screen-one',
        apiKey: 'public',
        clock: const SystemClock(),
        keysOf: quickKeysOf,
        dio: Dio()..httpClientAdapter = firebase,
      );

  final FirebaseAccountService service;
  final rows = _Rows();
  Map<PersonalPart, SyncMark> marks = const {};

  Future<SyncResult> sync(AccountSession session) async {
    final result = await AccountSync(service, rows).run(session, marks: marks);
    marks = result.marks;
    return result;
  }
}

void main() {
  late FakeFirebase firebase;
  late _Device tv;
  late _Device mac;
  late AccountSession session;

  setUp(() async {
    firebase = FakeFirebase();
    tv = _Device(firebase);
    mac = _Device(firebase);
    session = await tv.service.create('camille@example.com', 'un mot de passe');
  });

  test('what a device keeps reaches the others', () async {
    tv.rows.keep(PersonalPart.progress, 'dune', 40, 1);
    expect((await tv.sync(session)).deviceChanged, isFalse);

    expect((await mac.sync(session)).deviceChanged, isTrue);
    expect(mac.rows.valueOf(PersonalPart.progress, 'dune'), 40);

    mac.rows.keep(PersonalPart.progress, 'dune', 65, 2);
    await mac.sync(session);
    await tv.sync(session);
    expect(tv.rows.valueOf(PersonalPart.progress, 'dune'), 65);
  });

  test('two devices that have each their own end with both', () async {
    tv.rows.keep(PersonalPart.myList, 'dune', 1, 1);
    mac.rows.keep(PersonalPart.myList, 'alien', 1, 1);

    await tv.sync(session);
    await mac.sync(session);
    await tv.sync(session);

    for (final device in [tv, mac]) {
      expect(device.rows.valueOf(PersonalPart.myList, 'dune'), 1);
      expect(device.rows.valueOf(PersonalPart.myList, 'alien'), 1);
    }
  });

  test('once they agree, one reading is enough and nothing is sent', () async {
    tv.rows.keep(PersonalPart.progress, 'dune', 40, 1);
    await tv.sync(session);
    await mac.sync(session);

    for (final device in [tv, mac, tv, mac]) {
      final before = firebase.received.length;
      await device.sync(session);
      expect(firebase.received, hasLength(before + 1));
    }
  });

  test('only the parts that changed are sent', () async {
    tv.rows
      ..keep(PersonalPart.progress, 'dune', 40, 1)
      ..keep(PersonalPart.myList, 'dune', 1, 1);
    await tv.sync(session);
    tv.rows.keep(PersonalPart.myList, 'alien', 1, 2);

    final state = (await tv.sync(session)).state;

    expect(state.revisions, {'progress': 1, 'myList': 2});
  });

  test('a device that wrote meanwhile loses nothing', () async {
    tv.rows.keep(PersonalPart.progress, 'dune', 40, 1);
    mac.rows.keep(PersonalPart.progress, 'alien', 10, 1);
    var meanwhile = false;
    firebase.instead = (request, _) async {
      if (request.uri.path.endsWith(':commit') && !meanwhile) {
        meanwhile = true;
        await mac.sync(session);
      }
      return null;
    };

    await tv.sync(session);
    await mac.sync(session);

    for (final device in [tv, mac]) {
      expect(device.rows.valueOf(PersonalPart.progress, 'dune'), 40);
      expect(device.rows.valueOf(PersonalPart.progress, 'alien'), 10);
    }
  });

  test('gives up when others never stop writing', () async {
    tv.rows.keep(PersonalPart.progress, 'dune', 40, 1);
    firebase.instead = (request, _) async =>
        request.uri.path.endsWith(':commit')
        ? FakeFirebase.failure('', name: 'FAILED_PRECONDITION')
        : null;

    await expectLater(
      tv.sync(session),
      throwsA(isA<AccountChangedMeanwhile>()),
    );
  });
}
