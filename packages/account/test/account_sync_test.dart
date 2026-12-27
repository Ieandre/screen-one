import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:screen_one_account/screen_one_account.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:test/test.dart';

import 'support/fake_firebase.dart';
import 'support/quick_keys.dart';

/// The personal data of a device, in memory.
final class _Rows implements PersonalRowRepository {
  final joinedSources = <(SourceId, SourceId)>[];
  final joinedProfiles = <(ProfileId, ProfileId)>[];

  @override
  Stream<void> get changes => const Stream.empty();

  @override
  Future<void> erase() async {}

  void keepProfile(String id, String name) =>
      kept[PersonalPart.profiles]![id] = PersonalRow(
        part: PersonalPart.profiles,
        key: [id],
        values: {'name': name},
        modifiedAt: 1,
      );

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
  Future<void> joinSources(SourceId from, SourceId to) async =>
      joinedSources.add((from, to));

  @override
  Future<void> joinProfiles(
    ProfileId from,
    ProfileId to, {
    required DateTime at,
  }) async {
    joinedProfiles.add((from, to));
    kept[PersonalPart.profiles]!.remove(from.value);
  }
}

/// The subscriptions of a device, in memory.
final class _Subscriptions implements DeviceSubscriptions {
  final kept = <SourceId, Subscription>{};

  void add(
    String id, {
    String server = 'http://tv.example.net:8080',
    String username = 'camille',
    String password = 'un secret',
    int at = 1,
  }) => kept[SourceId(id)] = Subscription.xtream(
    XtreamSource(
      id: SourceId(id),
      servers: [Uri.parse(server)],
      username: username,
      password: password,
    ),
    modifiedAt: DateTime.fromMillisecondsSinceEpoch(at, isUtc: true),
  );

  Set<String> get ids => {for (final id in kept.keys) id.value};

  @override
  Future<List<Subscription>> read() async => [...kept.values];

  @override
  Future<void> apply(SubscriptionChanges changes) async {
    for (final it in changes.kept) {
      kept[it.id] = it;
    }
    kept.removeWhere(
      (id, _) =>
          changes.forgotten.contains(id) || changes.joined.containsKey(id),
    );
  }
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
  final subscriptions = _Subscriptions();
  SyncMemory memory = const SyncMemory();

  Future<SyncResult> sync(AccountSession session) async {
    final result = await AccountSync(
      service,
      rows,
      subscriptions,
      const SystemClock(),
    ).run(session, memory: memory);
    // Kept between two launches of the app.
    memory = SyncMemory.fromJson(jsonDecode(jsonEncode(result.memory)));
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

  test('thousands of episodes travel too', () async {
    for (var i = 0; i < 3000; i++) {
      tv.rows.keep(PersonalPart.progress, 'episode $i', i, 1);
    }
    await tv.sync(session);
    await mac.sync(session);

    expect(mac.rows.kept[PersonalPart.progress], hasLength(3000));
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

    await tv.sync(session);

    expect((await tv.service.read(session)).revisions, {
      'progress': 1,
      'myList': 2,
    });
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

  group('the subscriptions', () {
    test('reach the other devices, encrypted', () async {
      tv.subscriptions.add('one');
      await tv.sync(session);

      expect((await mac.sync(session)).deviceChanged, isTrue);

      expect(mac.subscriptions.kept, tv.subscriptions.kept);
      final sent = firebase.received.map((it) => it.body).join();
      expect(sent, isNot(contains('example.net')));
      expect(sent, isNot(contains('un secret')));
    });

    test('changed on one device, change on the others', () async {
      tv.subscriptions.add('one');
      await tv.sync(session);
      await mac.sync(session);
      mac.subscriptions.add('one', server: 'http://new.example.net', at: 2);
      await mac.sync(session);

      await tv.sync(session);

      expect(tv.subscriptions.kept, mac.subscriptions.kept);
    });

    test('deleted on one device, leave the others', () async {
      tv.subscriptions
        ..add('one')
        ..add('two', username: 'sam');
      await tv.sync(session);
      await mac.sync(session);
      mac.subscriptions.kept.remove(const SourceId('one'));
      await mac.sync(session);

      await tv.sync(session);

      expect(tv.subscriptions.ids, {'two'});
      expect((await tv.service.read(session)).sources, ['two']);
    });

    test('added on two devices, become one, with what each kept', () async {
      tv.subscriptions.add('one');
      await tv.sync(session);
      mac.subscriptions
        ..add('other', at: 2)
        ..add('mine', username: 'sam');

      await mac.sync(session);
      await tv.sync(session);

      expect(mac.subscriptions.ids, {'one', 'mine'});
      expect(tv.subscriptions.ids, {'one', 'mine'});
      expect(mac.rows.joinedSources, [
        (const SourceId('other'), const SourceId('one')),
      ]);
    });

    test('lost with the password, are known to be typed again', () async {
      tv.subscriptions.add('one');
      await tv.sync(session);
      firebase.resetPassword(
        'camille@example.com',
        (await quickKeysOf('camille@example.com', 'un nouveau mot')).signIn,
      );
      final again = await mac.service.signIn(
        'camille@example.com',
        'un nouveau mot',
      );

      final lost = (await mac.sync(again)).memory;
      expect(lost.lost, ['one']);
      expect(mac.subscriptions.kept, isEmpty);

      mac.subscriptions.add(lost.lost.first, at: 5);
      expect((await mac.sync(again)).memory.lost, isEmpty);
      final state = await mac.service.read(again);
      expect(state.sources, ['one']);
      expect(state.secrets, isNotNull);
    });

    test('a device that still has them brings them back', () async {
      tv.subscriptions.add('one');
      await tv.sync(session);
      firebase.resetPassword(
        'camille@example.com',
        (await quickKeysOf('camille@example.com', 'un nouveau mot')).signIn,
      );
      final again = await tv.service.signIn(
        'camille@example.com',
        'un nouveau mot',
      );
      tv.memory = const SyncMemory();
      await tv.sync(again);

      await mac.sync(again);

      expect(mac.subscriptions.kept, tv.subscriptions.kept);
    });

    test('written by a later version are left as they are', () async {
      final state = await tv.service.read(session);
      await tv.service.write(
        session,
        state,
        secrets: '{"format":2}',
        sources: ['one'],
      );
      mac.subscriptions.add('two');

      await expectLater(mac.sync(session), throwsA(isA<AccountUnreadable>()));

      expect((await tv.service.read(session)).secrets, '{"format":2}');
    });

    test('given as playlists are recognized by their link', () {
      Subscription list(String id, int at) => Subscription.playlist(
        PlaylistSource(
          id: SourceId(id),
          playlists: [Uri.parse('https://lists.example.org/fr.m3u')],
        ),
        modifiedAt: DateTime.fromMillisecondsSinceEpoch(at, isUtc: true),
      );

      final merged = MergedSubscriptions.of(
        here: [list('here', 2)],
        there: [list('there', 1)],
      );

      expect(merged.all, [list('there', 2)]);
      expect(merged.changes.joined, {
        const SourceId('here'): const SourceId('there'),
      });
    });
  });

  test('the first time, profiles of the same name become one', () async {
    tv.rows
      ..keepProfile('a', 'Camille')
      ..keepProfile('b', 'Sam');
    await tv.sync(session);
    mac.rows
      ..keepProfile('c', ' camille')
      ..keepProfile('d', 'Léo');

    await mac.sync(session);

    expect(mac.rows.joinedProfiles, [
      (const ProfileId('c'), const ProfileId('a')),
    ]);
    expect(mac.rows.kept[PersonalPart.profiles]!.keys, {'a', 'b', 'd'});

    // Later, two people may have the same name.
    mac.rows.keepProfile('e', 'Sam');
    await mac.sync(session);
    expect(mac.rows.joinedProfiles, hasLength(1));
  });

  test('what is remembered is read again, or forgotten', () {
    expect(SyncMemory.fromJson('something else').isEmpty, isTrue);
    expect(
      SyncMemory.fromJson(const {
        'marks': {'later': 1, 'progress': 'x'},
        'subscriptions': {'one': 'x'},
        'lost': [1],
      }).toJson(),
      const SyncMemory().toJson(),
    );
  });
}
