import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one/search/data/search_engine.dart';
import 'package:screen_one/search/data/search_worker.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_database/screen_one_database.dart';

import '../support/live.dart';
import '../support/sorting.dart';

const _source = SourceId('source-1');

/// 20:40 on the device: the programmes of tonight run until 08:30.
final DateTime _now = DateTime(2026, 12, 13, 20, 40);

Work _work(String title, {CatalogKind kind = CatalogKind.movie}) => Work(
  key: WorkKey(title.toLowerCase()),
  kind: kind,
  title: title,
  titleKey: searchKeyOf(title),
  languages: const {'fr'},
  versions: const [WorkVersion(id: 1)],
);

SortedChannel _channel(
  String name, {
  String country = 'FR',
  ChannelGenre genre = ChannelGenre.general,
}) => SortedChannel(
  name: name,
  country: country,
  genre: genre,
  guideIds: ['$name.guide'],
  versions: const [ChannelVersion(streamId: 1, quality: ChannelQuality.hd)],
);

GuideProgram _program(
  String channel,
  String title, {
  required int from,
  required int minutes,
}) => GuideProgram(
  channelId: '$channel.guide',
  title: title,
  start: _now.add(Duration(minutes: from)),
  end: _now.add(Duration(minutes: from + minutes)),
);

void main() {
  late ScreenOneDatabase database;
  late MemoryGuide guide;
  late SearchEngine engine;
  final journal = _channel('Journal TV');
  final brazil = _channel('Canal Brasil', country: 'BR');
  final mine = _channel('Mon Canal', country: 'IT');
  final adult = _channel('Journal Rose', genre: ChannelGenre.adult);

  SearchRequest request(
    String typed, {
    int revision = 0,
    DateTime? at,
    SourceId? source = _source,
  }) => (
    query: SearchText(typed),
    revision: revision,
    scope: SearchScope(
      now: at ?? _now,
      source: source,
      numbers: {mine.key: 1},
      countries: const {'FR'},
      countryNames: const {'FR': 'France', 'BR': 'Brésil', 'IT': 'Italie'},
      countryChannels: const {'FR': 2, 'BR': 1, 'IT': 1},
    ),
  );

  setUp(() async {
    database = ScreenOneDatabase.inMemory();
    await WorkStore(database).replace(_source, CatalogKind.movie, [
      _work('Dune'),
      _work('Journal intime'),
    ]);
    guide = MemoryGuide();
    guide.kept
      ..['Journal TV.guide'] = [
        _program('Journal TV', 'Le Journal du soir', from: -10, minutes: 30),
        _program('Journal TV', 'Journal de la nuit', from: 200, minutes: 30),
        // Over before now.
        _program('Journal TV', 'Journal de midi', from: -500, minutes: 30),
      ]
      ..['Canal Brasil.guide'] = [
        _program('Canal Brasil', 'Journal do Brasil', from: 0, minutes: 30),
      ]
      ..['Mon Canal.guide'] = [
        _program('Mon Canal', 'Journal italien', from: 30, minutes: 30),
      ];
    engine = SearchEngine(
      titles: TitleSearchStore(database),
      channels: SortedSource(sortedChannels: [journal, brazil, mine, adult]),
      guide: guide,
    );
  });

  tearDown(() async {
    await engine.close();
    await database.close();
  });

  test('finds the titles, the channels, the programmes of tonight and the '
      'countries', () async {
    final found = (await engine.find(request('journal')))!;

    expect(
      [for (final title in found.films) title.title.work.title],
      ['Journal intime'],
    );
    // Channels for adults are left out.
    expect(
      [for (final found in found.channels) found.channel.name],
      ['Journal TV'],
    );
    // Tonight: on the channels of the countries shown, and of « Mes
    // chaînes ».
    expect(
      [for (final found in found.programs) found.program.title],
      unorderedEquals([
        'Le Journal du soir',
        'Journal italien',
        'Journal de la nuit',
      ]),
    );
    expect(guide.periods, [(_now, halfHourOf(_now).add(tonightSpan))]);

    final brasil = (await engine.find(request('bré')))!;
    expect([for (final found in brasil.countries) found.country], ['BR']);
  });

  test('reads the programmes again when the half hour changes, and all '
      'again with a new import', () async {
    await engine.find(request('journal'));
    await engine.find(request('dune'));
    expect(guide.periods, hasLength(1));

    final later = _now.add(const Duration(minutes: 30));
    final found = (await engine.find(request('journal', at: later)))!;
    expect(guide.periods, hasLength(2));
    // The first programme is over.
    expect(found.programs.first.program.title, 'Journal italien');

    await engine.prepare(request('', at: later, revision: 1));
    expect(guide.periods, hasLength(3));
  });

  test('finds no channel nor programme without a source', () async {
    final found = (await engine.find(request('journal', source: null)))!;

    expect(found.isEmpty, isTrue);
    expect(guide.periods, isEmpty);
  });

  test('the half hour of a time', () {
    expect(
      halfHourOf(DateTime(2026, 12, 13, 21, 47)),
      DateTime(2026, 12, 13, 21, 30),
    );
    expect(
      halfHourOf(DateTime(2026, 12, 13, 21, 5)),
      DateTime(2026, 12, 13, 21),
    );
  });

  test('says what failed', () {
    expect('${const SearchStopped('boom')}', 'SearchStopped: boom');
  });

  group('on an isolate of its own', () {
    late Directory folder;

    setUp(() async {
      folder = await Directory.systemTemp.createTemp('search_worker');
      final stored = ScreenOneDatabase.openHere(File('${folder.path}/s.db'));
      await WorkStore(stored).replace(_source, CatalogKind.movie, [
        _work('Dune'),
        _work('Dune : Deuxième partie'),
      ]);
      await stored.close();
    });

    tearDown(() => folder.delete(recursive: true));

    test('finds the titles, the last word typed only', () async {
      final worker = await SearchWorker.start(File('${folder.path}/s.db'));
      addTearDown(worker.close);

      // Typed while the search gets ready, as on opening the search: the
      // letters reach the isolate while it reads the database, and wait
      // behind it. Typed once it is ready, the first letter could be
      // searched before the next one reaches the isolate, on a slow
      // machine.
      final ready = worker.prepare(request(''));
      final answers = await Future.wait([
        worker.find(request('d')),
        worker.find(request('du')),
        worker.find(request('dune')),
      ]);
      await ready;

      // Typed fast: the first letters are not searched.
      expect(answers.take(2), [null, null]);
      expect(
        [for (final title in answers.last!.films) title.title.work.title],
        ['Dune', 'Dune : Deuxième partie'],
      );
    });

    test('finds nothing in a catalog the device does not hold', () async {
      final worker = await SearchWorker.start(File('${folder.path}/s.db'));
      addTearDown(worker.close);
      final found = await worker.find(
        request('dune', source: const SourceId('elsewhere')),
      );

      expect(found!.isEmpty, isTrue);
    });
  });
}
