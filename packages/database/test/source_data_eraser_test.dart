import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_database/screen_one_database.dart';
import 'package:test/test.dart';

import 'support/catalog.dart';
import 'support/guide.dart';

const _other = SourceId('source-2');
const _profile = ProfileId('profile-1');
const _otherProfile = ProfileId('profile-2');
const _dune = WorkKey('dune|2021');
final DateTime _monday = DateTime.utc(2026, 12, 7, 20);

const SortingFigures _figures = (
  entries: 1,
  categories: 1,
  separators: 0,
  junk: 0,
  typos: 0,
);

const _channels = [
  SortedChannel(
    name: 'TF1',
    country: 'FR',
    genre: ChannelGenre.general,
    versions: [ChannelVersion(streamId: 101, quality: ChannelQuality.hd)],
  ),
];

const _work = Work(
  key: _dune,
  kind: CatalogKind.movie,
  title: 'Dune',
  titleKey: 'dune',
  versions: [WorkVersion(id: 201, tags: VersionTags(language: 'fr'))],
);

void main() {
  late ScreenOneDatabase database;

  setUp(() => database = ScreenOneDatabase.inMemory());
  tearDown(() => database.close());

  /// Stores a catalog, a guide, sorted channels, works and personal data
  /// for [of].
  Future<void> fill(SourceId of) async {
    await importAll(database, of: of);
    final guideImport = await GuideImport.begin(
      database,
      source: of,
      clock: ManualClock(monday(6)),
    );
    await guideImport.add(streamOf(guide));
    await guideImport.commit();
    await ChannelStore(database)
        .replace(of, _channels, figures: _figures, at: _monday);
    await WorkStore(database).replace(of, CatalogKind.movie, [_work]);
    await MyChannelsStore(database).keep(of, {'FR|TF1': 1}, at: _monday);
    await CountryChoiceStore(database).choose(of, {'FR'}, at: _monday);
    await RecentChannelsStore(
      database,
      profile: _profile,
    ).watched(of, 'FR|TF1', list: 'mine', at: _monday);
    await NoticeStore(database).given(of, 'ends-soon', at: _monday);
    await MyListStore(
      database,
      profile: _profile,
    ).add(of, CatalogKind.movie, _dune, at: _monday);
    await MyListStore(
      database,
      profile: _otherProfile,
    ).add(of, CatalogKind.movie, _dune, at: _monday);
    await WatchStore(database, profile: _profile).save(
      of,
      WatchProgress(
        key: const WatchKey(kind: CatalogKind.movie, work: _dune),
        position: const Duration(minutes: 3),
        duration: const Duration(minutes: 120),
        finished: false,
        modifiedAt: _monday,
      ),
    );
    await TitleChoiceStore(
      database,
      profile: _profile,
    ).chooseVersion(of, CatalogKind.movie, _dune, 201, at: _monday);
  }

  /// What is stored for [of], part by part.
  Future<Map<String, Object?>> storedFor(SourceId of) async {
    final catalog = CatalogStore(database);
    return {
      'catalog': await catalog.importedAt(of),
      'search': await catalog.search(of, 'dune', kind: CatalogKind.movie),
      'guide': await GuideStore(database)
          .programs(of, ['TF1.fr'], from: monday(0), until: monday(24)),
      'channels': await ChannelStore(database).channels(of),
      'works': await WorkStore(database)
          .unmatched(of, CatalogKind.movie, languages: const {}),
      'mine': await MyChannelsStore(database).numbers(of),
      'countries': await CountryChoiceStore(database).shown(of),
      'recent': await RecentChannelsStore(
        database,
        profile: _profile,
      ).recent(of),
      'notice': await NoticeStore(database).givenAt(of, 'ends-soon'),
      'list': await MyListStore(database, profile: _profile).entries(of),
      'other list': await MyListStore(
        database,
        profile: _otherProfile,
      ).entries(of),
      'progress': await WatchStore(database, profile: _profile).latest(of),
      'choice': await TitleChoiceStore(
        database,
        profile: _profile,
      ).choice(of, CatalogKind.movie, _dune),
    };
  }

  test('erases everything stored for a source, and only for it', () async {
    await fill(source);
    await fill(_other);
    final kept = await storedFor(_other);

    await SourceDataEraser(database).erase(source);

    expect(await storedFor(source), {
      'catalog': isEmpty,
      'search': isEmpty,
      'guide': anyOf(isEmpty, {'TF1.fr': isEmpty}),
      'channels': isEmpty,
      'works': isEmpty,
      'mine': isNull,
      'countries': isNull,
      'recent': isEmpty,
      'notice': isNull,
      'list': isEmpty,
      'other list': isEmpty,
      'progress': isEmpty,
      'choice': isNull,
    });
    expect((await storedFor(_other)).toString(), kept.toString());
    expect(await database.sourceKey(source), isNull);
  });

  test('erases the personal data of a source without a catalog', () async {
    await MyListStore(
      database,
      profile: _profile,
    ).add(source, CatalogKind.movie, _dune, at: _monday);

    await SourceDataEraser(database).erase(source);

    expect(
      await MyListStore(database, profile: _profile).entries(source),
      isEmpty,
    );
  });

  test('leaves a new import of another source searchable', () async {
    await fill(source);
    await SourceDataEraser(database).erase(source);

    await importAll(database, of: _other);

    expect(
      await CatalogStore(database)
          .search(_other, 'spider', kind: CatalogKind.movie),
      hasLength(2),
    );
  });
}
