import 'dart:io';

import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_database/screen_one_database.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:test/test.dart';

import 'support/guide.dart';
import 'support/versions.dart';

const _source = SourceId('source-1');
const _other = SourceId('source-2');

void main() {
  late ScreenOneDatabase database;
  late GuideStore store;
  final clock = ManualClock(DateTime.utc(2026, 12, 7, 6));

  setUp(() {
    database = ScreenOneDatabase.inMemory();
    store = GuideStore(database);
  });
  tearDown(() => database.close());

  Future<void> importGuide(
    Iterable<GuideItem> items, {
    SourceId source = _source,
  }) async {
    final import = await GuideImport.begin(
      database,
      source: source,
      clock: clock,
    );
    await import.add(streamOf(items));
    await import.commit();
  }

  /// The titles of each channel between [from] and [until].
  Future<Map<String, List<String>>> titles(
    List<String> channels, {
    DateTime? from,
    DateTime? until,
    SourceId source = _source,
  }) async => {
    for (final MapEntry(:key, :value) in (await store.programs(
      source,
      channels,
      from: from ?? monday(0),
      until: until ?? monday(24),
    )).entries)
      key: [for (final program in value) program.title],
  };

  /// The rows of the guide tables, every guide stored together.
  Future<(int, int)> storedRows() async => (
    (await database.select(database.guidePrograms).get()).length,
    (await database.select(database.guideChannels).get()).length,
  );

  Future<Map<String, List<String>>> onNow(
    DateTime at, {
    int next = 2,
    List<String> channels = const ['TF1.fr', 'France2.fr'],
  }) async => {
    for (final MapEntry(:key, :value) in (await store.onNow(
      _source,
      channels,
      at: at,
      next: next,
    )).entries)
      key: [for (final program in value) program.title],
  };

  group('an import', () {
    test('stores the programs of each channel, in order', () async {
      await importGuide(guide);

      expect(await titles(['TF1.fr', 'France2.fr']), {
        'TF1.fr': [
          'Le journal',
          'Météo',
          'Les Revenants',
          'Grand reportage',
          'Dernière minute',
        ],
        'France2.fr': ['Le 20 heures', 'Envoyé spécial'],
      });
    });

    test('keeps every detail of a program', () async {
      await importGuide(guide);

      final programs = await store.programs(
        _source,
        ['TF1.fr'],
        from: monday(19),
        until: monday(20),
      );
      expect(programs['TF1.fr'], [guide[2]]);
    });

    test('ends a program without an end when the next one starts', () async {
      await importGuide(guide);

      final programs = (await store.programs(
        _source,
        ['TF1.fr'],
        from: monday(20, 10),
        until: monday(24),
      ))['TF1.fr']!;
      expect(programs.first.title, 'Les Revenants');
      expect(programs.first.end, monday(22));
      expect(programs.last.title, 'Dernière minute');
      expect(programs.last.end, null);
    });

    test('stores the channels of the guide', () async {
      await importGuide(guide);

      final rows = await database.select(database.guideChannels).get();
      expect(
        [for (final row in rows) (row.channelKey, row.channelId, row.names)],
        [
          ('tf1.fr', 'TF1.fr', 'TF1\nTF1 HD'),
          ('france2.fr', 'France2.fr', 'France 2'),
        ],
      );
      expect(rows.first.logo, 'http://img.example.net/tf1.png');
    });

    test('keeps the first of two programs that start together', () async {
      final import = await GuideImport.begin(
        database,
        source: _source,
        clock: clock,
      );
      await import.add(
        streamOf([
          program('TF1.fr', monday(20), 'First'),
          program('tf1.fr', monday(20), 'Twice in one guide'),
        ]),
      );
      await import.add(streamOf([program('TF1.fr', monday(20), 'Second')]));
      await import.commit();

      expect(await titles(['TF1.fr']), {
        'TF1.fr': ['First'],
      });
    });

    test('counts the programs of each guide, and tells the progress', () async {
      final progress = <int>[];
      final import = await GuideImport.begin(
        database,
        source: _source,
        clock: clock,
      );
      final many = [
        for (var i = 0; i < 2500; i++)
          program('TF1.fr', monday(0).add(Duration(minutes: i)), 'P$i'),
      ];

      expect(await import.add(streamOf(guide), onProgress: progress.add), 7);
      expect(await import.add(streamOf(many), onProgress: progress.add), 2500);
      await import.commit();

      expect(progress, [7, 2007, 2507]);
    });

    test('records when the guide was stored, and what it covers', () async {
      expect(await store.coverage(_source), null);

      await importGuide(guide);

      expect(await store.coverage(_source), (
        importedAt: clock.time,
        programs: 7,
        from: monday(19),
        until: monday(23),
      ));
    });

    test('replaces the guide of its source only', () async {
      await importGuide(guide);
      await importGuide([
        program('TF1.fr', monday(21), 'Other source'),
      ], source: _other);

      await importGuide([program('TF1.fr', monday(21), 'New guide')]);

      expect(await titles(['TF1.fr', 'France2.fr']), {
        'TF1.fr': ['New guide'],
        'France2.fr': <String>[],
      });
      expect(await titles(['TF1.fr'], source: _other), {
        'TF1.fr': ['Other source'],
      });
      expect((await store.coverage(_source))!.programs, 1);
    });

    test('changes nothing until the commit', () async {
      await importGuide(guide);
      final import = await GuideImport.begin(
        database,
        source: _source,
        clock: clock,
      );
      await import.add(streamOf([program('TF1.fr', monday(21), 'New')]));

      expect((await titles(['TF1.fr']))['TF1.fr'], hasLength(5));
      await import.abandon();
      expect((await titles(['TF1.fr']))['TF1.fr'], hasLength(5));
    });

    test('lets the stream fail, and then the import be abandoned', () async {
      final import = await GuideImport.begin(
        database,
        source: _source,
        clock: clock,
      );
      Stream<GuideItem> failing() async* {
        yield guide.first;
        throw const SourceFailure.serverUnreachable();
      }

      await expectLater(import.add(failing()), throwsA(isA<SourceFailure>()));
      await import.abandon();

      expect(await store.coverage(_source), null);
      expect(await storedRows(), (0, 0));
    });

    test('deletes the previous guide once the new one is in use', () async {
      await importGuide(guide);
      await importGuide(guide.take(3));

      expect(await storedRows(), (1, 2));
    });

    test('deletes what an interrupted import left', () async {
      await importGuide(guide);
      final interrupted = await GuideImport.begin(
        database,
        source: _source,
        clock: clock,
      );
      await interrupted.add(streamOf(guide));

      final next = await GuideImport.begin(
        database,
        source: _source,
        clock: clock,
      );
      expect(await storedRows(), (7, 2));
      await next.add(streamOf(guide.take(3)));
      await next.commit();

      expect(await storedRows(), (1, 2));
    });

    test('fills the missing ends of many channels', () async {
      await importGuide([
        for (var c = 0; c < 450; c++) ...[
          program('C$c', monday(20), 'Evening'),
          program('C$c', monday(21, c % 60), 'Night'),
        ],
      ]);

      final programs = await store.programs(
        _source,
        ['C0', 'C201', 'C449'],
        from: monday(0),
        until: monday(24),
      );
      expect(
        [for (final p in programs.values) p.first.end],
        [monday(21), monday(21, 21), monday(21, 29)],
      );
    });

    test('is over once committed or abandoned', () async {
      final import = await GuideImport.begin(
        database,
        source: _source,
        clock: clock,
      );
      await import.commit();

      expect(() => import.add(streamOf(guide)), throwsStateError);
      expect(import.commit, throwsStateError);
      await import.abandon();
    });
  });

  group('programs', () {
    setUp(() => importGuide(guide));

    test('gives the programs on between two times', () async {
      expect(
        await titles(
          ['TF1.fr', 'France2.fr'],
          from: monday(20, 5),
          until: monday(21),
        ),
        {
          'TF1.fr': ['Météo', 'Les Revenants'],
          'France2.fr': ['Le 20 heures'],
        },
      );
    });

    test(
      'gives the last program, whose end is unknown, once started',
      () async {
        expect(
          await titles(['TF1.fr'], from: monday(23, 30), until: monday(24)),
          {
            'TF1.fr': ['Dernière minute'],
          },
        );
      },
    );

    test('compares channel identifiers without case', () async {
      final programs = await store.programs(
        _source,
        ['tf1.FR', 'TF1.fr'],
        from: monday(19),
        until: monday(19, 30),
      );

      expect(programs.keys, ['tf1.FR', 'TF1.fr']);
      expect(programs['tf1.FR']!.single.channelId, 'tf1.FR');
      expect(programs['TF1.fr']!.single.title, 'Le journal');
    });

    test('gives no program for a channel or a source without guide', () async {
      expect(await titles(['M6.fr']), {'M6.fr': <String>[]});
      expect(await titles(['TF1.fr'], source: _other), {'TF1.fr': <String>[]});
      expect(await titles([]), isEmpty);
    });
  });

  group('onNow', () {
    setUp(() => importGuide(guide));

    test('gives the program on now, then the next ones', () async {
      expect(await onNow(monday(20, 30)), {
        'TF1.fr': ['Les Revenants', 'Grand reportage', 'Dernière minute'],
        'France2.fr': ['Le 20 heures', 'Envoyé spécial'],
      });
      expect(await onNow(monday(20, 30), next: 1), {
        'TF1.fr': ['Les Revenants', 'Grand reportage'],
        'France2.fr': ['Le 20 heures', 'Envoyé spécial'],
      });
    });

    test('gives only the next ones between two programs', () async {
      expect(await onNow(monday(18)), {
        'TF1.fr': ['Le journal', 'Météo'],
        'France2.fr': ['Le 20 heures', 'Envoyé spécial'],
      });
      expect(await onNow(monday(20, 50), next: 1), {
        'TF1.fr': ['Les Revenants', 'Grand reportage'],
        'France2.fr': ['Envoyé spécial'],
      });
    });

    test('gives the last program, whose end is unknown, as on now', () async {
      expect(await onNow(monday(23, 30)), {
        'TF1.fr': ['Dernière minute'],
        'France2.fr': <String>[],
      });
    });

    test('gives nothing for a source without guide', () async {
      final programs = await store.onNow(_other, ['TF1.fr'], at: monday(20));
      expect(programs, {'TF1.fr': <GuideProgram>[]});
    });
  });

  group('in a file', () {
    late Directory folder;
    late File file;

    setUp(() async {
      folder = await Directory.systemTemp.createTemp('screen_one_');
      file = File('${folder.path}/screen_one.sqlite');
    });
    tearDown(() => folder.delete(recursive: true));

    test('adds the guide to a database of the first version', () async {
      final first = ScreenOneDatabase.openHere(file);
      await first.sourceKey(_source); // Creates the file.
      await first.close();
      final old = sqlite3.open(file.path)
        ..execute('DROP TABLE guide_programs')
        ..execute('DROP TABLE guide_channels')
        ..execute('DROP TABLE guide_imports')
        // Nor the tables of the versions after.
        ..execute('DROP TABLE sorted_channels')
        ..execute('DROP TABLE channel_sortings')
        ..execute('DROP TABLE picture_files')
        ..execute('DROP TABLE shown_countries')
        ..execute('DROP TABLE my_channels')
        ..execute('DROP TABLE recent_channels');
      dropTablesOfVersion10.forEach(old.execute);
      old
        ..execute('PRAGMA user_version = 1')
        ..close();

      final upgraded = ScreenOneDatabase.openHere(file);
      addTearDown(upgraded.close);
      final import = await GuideImport.begin(
        upgraded,
        source: _source,
        clock: clock,
      );
      await import.add(streamOf(guide));
      await import.commit();

      expect((await GuideStore(upgraded).coverage(_source))!.programs, 7);
    });
  });
}
