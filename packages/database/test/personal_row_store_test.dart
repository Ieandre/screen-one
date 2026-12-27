import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_database/screen_one_database.dart';
import 'package:test/test.dart';

const _source = SourceId('source-1');
const _twin = SourceId('source-2');
const _camille = ProfileId('camille');
const _sam = ProfileId('sam');
const _film = WatchKey(kind: CatalogKind.movie, work: WorkKey('dune|2021'));
final DateTime _monday = DateTime.utc(2026, 12, 7, 20);
final DateTime _tuesday = DateTime.utc(2026, 12, 8, 21);
final DateTime _wednesday = DateTime.utc(2026, 12, 9, 22);

Profile _profile(ProfileId id, String name, {DateTime? at}) => Profile(
  id: id,
  name: name,
  color: 2,
  createdAt: _monday,
  modifiedAt: at ?? _monday,
);

/// A device, with its own database.
final class _Device {
  final database = ScreenOneDatabase.inMemory();

  late final rows = PersonalRowStore(database);
  late final profiles = ProfileStore(database);
  late final myChannels = MyChannelsStore(database);
  late final countries = CountryChoiceStore(database);

  WatchStore watched([ProfileId profile = _camille]) =>
      WatchStore(database, profile: profile);
  MyListStore myList([ProfileId profile = _camille]) =>
      MyListStore(database, profile: profile);
  TitleChoiceStore choices([ProfileId profile = _camille]) =>
      TitleChoiceStore(database, profile: profile);

  Future<void> watch(
    Duration position,
    DateTime at, {
    ProfileId profile = _camille,
    SourceId source = _source,
  }) => watched(profile).save(
    source,
    WatchProgress(
      key: _film,
      position: position,
      duration: const Duration(hours: 2),
      finished: false,
      modifiedAt: at,
    ),
  );

  Future<Duration?> position({
    ProfileId profile = _camille,
    SourceId source = _source,
  }) async => (await watched(profile).progress(source, _film))?.position;

  Future<List<PersonalRow>> all() async => [
    for (final part in PersonalPart.values) ...await rows.rows(part),
  ];
}

void main() {
  late _Device tv;
  late _Device mac;

  setUp(() {
    tv = _Device();
    mac = _Device();
  });
  tearDown(() async {
    await tv.database.close();
    await mac.database.close();
  });

  test('a new device receives everything another keeps', () async {
    await tv.profiles.save(_profile(_camille, 'Camille'));
    await tv.watch(const Duration(minutes: 40), _monday);
    await tv.myList().add(_source, _film.kind, _film.work, at: _monday);
    await tv.choices().chooseVersion(
      _source,
      _film.kind,
      _film.work,
      12,
      at: _monday,
    );
    await tv.countries.choose(_source, {'FR', 'INT'}, at: _monday);
    await tv.myChannels.keep(_source, {'FR/TF1': 1}, at: _monday);

    expect(await mac.rows.merge(await tv.all()), isTrue);

    expect(await mac.profiles.profiles(), [_profile(_camille, 'Camille')]);
    expect(await mac.position(), const Duration(minutes: 40));
    expect(
      await mac.myList().contains(_source, _film.kind, _film.work),
      isTrue,
    );
    final choice = await mac.choices().choice(_source, _film.kind, _film.work);
    expect(choice?.version, 12);
    expect(await mac.countries.shown(_source), {'FR', 'INT'});
    expect(await mac.myChannels.numbers(_source), {'FR/TF1': 1});
  });

  test('the most recent wins, whichever way it travels', () async {
    await tv.watch(const Duration(minutes: 40), _monday);
    await mac.watch(const Duration(minutes: 65), _tuesday);

    expect(await mac.rows.merge(await tv.all()), isFalse);
    expect(await tv.rows.merge(await mac.all()), isTrue);

    expect(await mac.position(), const Duration(minutes: 65));
    expect(await tv.position(), const Duration(minutes: 65));
  });

  test('merging the same again changes nothing', () async {
    await tv.watch(const Duration(minutes: 40), _monday);
    await mac.rows.merge(await tv.all());

    expect(await mac.rows.merge(await tv.all()), isFalse);
  });

  test('at the same second, what arrives wins', () async {
    await tv.watch(const Duration(minutes: 40), _monday);
    await mac.watch(const Duration(minutes: 41), _monday);

    await mac.rows.merge(await tv.all());

    expect(await mac.position(), const Duration(minutes: 40));
  });

  test('a work removed from « Ma liste » does not come back', () async {
    await tv.myList().add(_source, _film.kind, _film.work, at: _monday);
    await mac.rows.merge(await tv.all());
    await mac.myList().remove(_source, _film.kind, _film.work, at: _tuesday);

    await mac.rows.merge(await tv.all());
    await tv.rows.merge(await mac.all());

    expect(await mac.myList().entries(_source), isEmpty);
    expect(await tv.myList().entries(_source), isEmpty);
  });

  test('a profile deleted does not come back, nor what it kept', () async {
    await tv.profiles.save(_profile(_camille, 'Camille'));
    await tv.watch(const Duration(minutes: 40), _monday);
    await mac.rows.merge(await tv.all());
    await mac.profiles.delete(_camille, at: _tuesday);
    // Changed on the TV since: deleting it still wins.
    await tv.profiles.save(_profile(_camille, 'Cam', at: _wednesday));
    await tv.watch(const Duration(minutes: 90), _wednesday);

    await mac.rows.merge(await tv.all());
    await tv.rows.merge(await mac.all());

    for (final device in [mac, tv]) {
      expect(await device.profiles.profiles(), isEmpty);
      expect(await device.position(), isNull);
    }
    expect(await tv.rows.merge(await mac.all()), isFalse);
  });

  test('the profile last chosen stays that of each device', () async {
    await tv.profiles.save(_profile(_camille, 'Camille'));
    await mac.rows.merge(await tv.all());
    await mac.profiles.chosen(_camille, at: _tuesday);
    await tv.profiles.save(_profile(_camille, 'Cam', at: _wednesday));

    await mac.rows.merge(await tv.all());

    final profile = (await mac.profiles.profiles()).single;
    expect(profile.name, 'Cam');
    expect(profile.chosenAt, _tuesday);
  });

  test('what cannot be read is left out, and the rest kept', () async {
    PersonalRow row(
      PersonalPart part,
      List<Object> key,
      Map<String, Object?> values,
    ) => PersonalRow(part: part, key: key, values: values, modifiedAt: 10);

    final changed = await mac.rows.merge([
      row(PersonalPart.countries, ['source-1'], {'shown': 1}),
      row(PersonalPart.countries, ['source-1', 'FR'], {'shown': 'yes'}),
      row(PersonalPart.countries, ['source-1', 'BE'], const {}),
      row(PersonalPart.profiles, const [], {'deleted': 1}),
      row(
        PersonalPart.profiles,
        ['x'],
        {'name': 'X', 'color': 1, 'kid': 99, 'created_at': 1},
      ),
      row(PersonalPart.countries, ['source-1', 'CH'], {'shown': 1, 'new': 2}),
    ]);

    expect(changed, isTrue);
    expect(await mac.countries.shown(_source), {'CH'});
    expect(await mac.profiles.profiles(), isEmpty);
  });

  test('the same subscription added twice becomes one', () async {
    await tv.watch(const Duration(minutes: 40), _monday);
    await tv.watch(const Duration(minutes: 65), _tuesday, source: _twin);
    await tv.myChannels.keep(_twin, {'FR/TF1': 1}, at: _monday);
    await RecentChannelsStore(
      tv.database,
      profile: _camille,
    ).watched(_twin, 'FR/TF1', list: 'mine', at: _monday);

    await tv.rows.joinSources(_twin, _source);

    expect(await tv.position(), const Duration(minutes: 65));
    expect(await tv.position(source: _twin), isNull);
    expect(await tv.myChannels.numbers(_source), {'FR/TF1': 1});
    expect(await tv.myChannels.numbers(_twin), isNull);
    final recent = await tv.database
        .customSelect('SELECT source_id FROM recent_channels')
        .get();
    expect(recent.single.read<String>('source_id'), _source.value);
  });

  test('joining a source to itself loses nothing', () async {
    await tv.watch(const Duration(minutes: 40), _monday);

    await tv.rows.joinSources(_source, _source);

    expect(await tv.position(), const Duration(minutes: 40));
  });

  test('two profiles of one person become one', () async {
    await tv.profiles.save(_profile(_camille, 'Camille'));
    await tv.profiles.save(_profile(_sam, 'Camille'));
    await tv.watch(const Duration(minutes: 65), _tuesday);
    await tv.watch(const Duration(minutes: 40), _monday, profile: _sam);
    await tv.myList(_sam).add(_source, _film.kind, _film.work, at: _monday);
    await RecentSearchesStore(
      tv.database,
      profile: _sam,
    ).searched('dune', at: _monday);

    await tv.rows.joinProfiles(_sam, _camille, at: _wednesday);

    expect((await tv.profiles.profiles()).single.id, _camille);
    expect(await tv.position(), const Duration(minutes: 65));
    expect(await tv.myList().entries(_source), hasLength(1));
    final searches = await tv.database
        .customSelect('SELECT profile_id FROM recent_searches')
        .get();
    expect(searches.single.read<String>('profile_id'), _camille.value);
    // The other devices are told.
    final told = await tv.rows.rows(PersonalPart.profiles);
    expect(told.where((row) => row.values['deleted'] == 1).single.key, ['sam']);
  });

  test('tells when something of it changed', () async {
    var told = 0;
    final listening = tv.rows.changes.listen((_) => told++);

    await tv.watch(const Duration(minutes: 40), _monday);
    await pumpEventQueue();
    expect(told, 1);

    // The settings are not shared.
    await SettingsStore(tv.database)
        .write({'interface.language': 'fr'}, at: _monday);
    await pumpEventQueue();
    expect(told, 1);
    await listening.cancel();
  });

  test('once erased, nothing is left, nor what was deleted', () async {
    await tv.profiles.save(_profile(_camille, 'Camille'));
    await tv.profiles.save(_profile(_sam, 'Sam'));
    await tv.profiles.delete(_sam, at: _tuesday);
    await tv.watch(const Duration(minutes: 40), _monday);
    await tv.myChannels.keep(_source, const {'tf1': 1}, at: _monday);
    await SettingsStore(tv.database)
        .write({'interface.language': 'fr'}, at: _monday);

    await tv.rows.erase();

    expect(await tv.all(), isEmpty);
    expect(await SettingsStore(tv.database).read(), {
      'interface.language': 'fr',
    });
  });
}
