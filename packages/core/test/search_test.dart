import 'package:screen_one_core/screen_one_core.dart';
import 'package:test/test.dart';

CatalogTitle _title(
  String name, {
  CatalogKind kind = CatalogKind.movie,
  String? metadata,
  String? original,
  int votes = 0,
  double popularity = 0,
}) => CatalogTitle(
  work: Work(
    key: WorkKey(name),
    kind: kind,
    title: name,
    titleKey: searchKeyOf(name),
    versions: const [],
  ),
  metadata:
      metadata == null && original == null && votes == 0 && popularity == 0
      ? null
      : TitleSummary(
          id: name.hashCode,
          kind: kind,
          title: metadata ?? name,
          originalTitle: original,
          voteCount: votes,
          popularity: popularity,
        ),
);

TitleCandidate _candidate(CatalogTitle title, [int id = 0]) => (
  id: id,
  title: title.work.title,
  metadataTitle: title.metadata?.title,
  originalTitle: title.metadata?.originalTitle,
  votes: title.metadata?.voteCount ?? 0,
  popularity: title.metadata?.popularity ?? 0,
);

List<TitleCandidate> _candidates(List<CatalogTitle> titles) => [
  for (final (index, title) in titles.indexed) _candidate(title, index),
];

SortedChannel _channel(
  String name, {
  String country = 'FR',
  ChannelGenre genre = ChannelGenre.general,
  ChannelEvent? event,
}) => SortedChannel(
  name: name,
  country: country,
  genre: genre,
  versions: const [],
  event: event,
);

int _score(String query, String name, {bool typos = false}) =>
    SearchScore.of(SearchText(query), SearchText(name), typos: typos);

final class _Index implements TitleSearchRepository {
  new(this.kept);

  final List<CatalogTitle> kept;
  final asked = <TitleQuery>[];

  /// The age limits each question was asked with.
  final agesAsked = <AgeLimit?>[];

  /// Left the catalog after they were found.
  final gone = <int>{};
  int vocabularyReads = 0;

  @override
  Future<List<TitleCandidate>> find(
    SourceId source,
    CatalogKind kind,
    TitleQuery query, {
    required Set<String> languages,
    required MetadataLanguage metadata,
    AgeLimit? ages,
    int limit = 40,
  }) async {
    asked.add(query);
    agesAsked.add(ages);
    bool holds(CatalogTitle title) {
      final names = titleNamesOf(_candidate(title));
      return switch (query) {
        TitleStart(:final key) => title.work.titleKey.startsWith(key),
        TitleTerms(:final clauses) => clauses.every(
          (clause) => clause.terms.any(
            (term) => names.any(
              (name) => switch (clause.column) {
                SearchColumn.joined =>
                  term.prefix
                      ? name.joined.startsWith(term.text)
                      : name.joined == term.text,
                SearchColumn.words => name.words.any(
                  (word) => term.prefix
                      ? word.startsWith(term.text)
                      : word == term.text,
                ),
              },
            ),
          ),
        ),
      };
    }

    return [
      for (final (index, title) in kept.indexed)
        if (title.work.kind == kind && holds(title)) _candidate(title, index),
    ].take(limit).toList();
  }

  @override
  Future<Map<int, CatalogTitle>> titles(
    SourceId source,
    CatalogKind kind,
    List<int> ids, {
    required MetadataLanguage metadata,
  }) async => {
    for (final id in ids)
      if (!gone.contains(id)) id: kept[id],
  };

  @override
  Future<List<CatalogTitle>> matched(
    SourceId source,
    CatalogKind kind,
    Set<int> ids, {
    required Set<String> languages,
    required MetadataLanguage metadata,
    AgeLimit? ages,
  }) async => const [];

  @override
  Future<List<String>> vocabulary() async {
    vocabularyReads++;
    return {
      for (final title in kept)
        for (final name in titleNamesOf(_candidate(title))) ...name.words,
    }.toList();
  }
}

void main() {
  group('searchWords', () {
    test('leaves out accents and case, and spells out ligatures', () {
      expect(searchWords("L'Odyssée"), ['l', 'odyssee']);
      expect(searchWords('Œuvre ÆON Straße Þór'), [
        'oeuvre',
        'aeon',
        'strasse',
        'thor',
      ]);
      expect(searchWords('Ça Ñandú Łódź'), ['ca', 'nandu', 'lodz']);
    });

    test('cuts at every sign, and says « + » and « & »', () {
      expect(searchWords('Spider-Man : Brand New Day'), [
        'spider',
        'man',
        'brand',
        'new',
        'day',
      ]);
      expect(searchWords('Canal+ Sport'), ['canal', 'plus', 'sport']);
      expect(searchWords('Fast & Furious'), ['fast', 'et', 'furious']);
      expect(searchWords('  '), isEmpty);
    });

    test('keeps the letters of other alphabets, and combining accents go', () {
      expect(searchWords('قناة الجزيرة'), ['قناة', 'الجزيرة']);
      // Only the accents of the Latin alphabet go.
      expect(searchWords('Ελλάδα'), ['ελλάδα']);
      expect(searchWords('Café 2'), ['cafe', '2']);
    });

    test('gives the key the index compares', () {
      expect(searchKeyOf('Le Bureau des Légendes'), 'le bureau des legendes');
    });
  });

  group('SearchText', () {
    test('joins its words', () {
      final text = SearchText('Spider-Man');
      expect(text.words, ['spider', 'man']);
      expect(text.joined, 'spiderman');
      expect(text.isEmpty, isFalse);
      expect(SearchText('...').isEmpty, isTrue);
      expect(text.toString(), 'SearchText(spider man)');
    });

    test('equals the same words', () {
      expect(SearchText('Dune'), SearchText('dune'));
      expect(SearchText('Dune').hashCode, SearchText('DUNE').hashCode);
      expect(SearchText('a b'), isNot(SearchText('ab')));
      expect(SearchText('a b'), isNot(SearchText('a c')));
    });
  });

  group('SearchScore', () {
    test('ranks the name, its beginning, the beginnings of its words', () {
      expect(_score('dune', 'Dune'), SearchScore.exact);
      expect(_score('spiderman', 'Spider-Man : Brand New Day'), 92);
      expect(_score('lodys', "L'Odyssée"), SearchScore.start);
      expect(_score('lord rings', 'The Lord of the Rings'), 78);
      expect(_score('the rings', 'The Lord of the Rings'), 85);
      expect(_score('ssee', "L'Odyssée"), SearchScore.insideWord);
      expect(_score('sse', "L'Odyssée"), 0);
      expect(_score('', 'Dune'), 0);
    });

    test('allows typing errors only when asked, from four letters', () {
      expect(_score('brking bad', 'Breaking Bad'), 0);
      expect(_score('brking bad', 'Breaking Bad', typos: true), 42);
      expect(_score('stranjer', 'Stranger Things', typos: true), 46);
      expect(_score('dnue', 'Dune', typos: true), 46);
      expect(_score('dnu', 'Dune', typos: true), 0);
      expect(_score('xyzt', 'Dune', typos: true), 0);
    });

    test('allows them in the words joined, at last', () {
      expect(_score('spidrman', 'Spider-Man', typos: true), 36);
      expect(_score('spidrman', 'Batman', typos: true), 0);
    });

    test('counts short words as they are', () {
      expect(_score('the brking', 'The Breaking', typos: true), 42);
      expect(_score('teh brking', 'The Breaking', typos: true), 0);
    });

    test('keeps the best name, the others a little lower', () {
      final query = SearchText('odyssey');
      expect(
        SearchScore.best(query, [
          SearchText("L'Odyssée"),
          SearchText('The Odyssey'),
        ], typos: false),
        SearchScore.firstWord - SearchScore.otherName - 7,
      );
      expect(SearchScore.best(query, [SearchText('Dune')], typos: false), 0);
    });
  });

  group('typing errors', () {
    test('count letters changed, added, left out or swapped', () {
      expect(typoDistance('dune', 'dune'), 0);
      expect(typoDistance('dnue', 'dune'), 1);
      expect(typoDistance('dun', 'dune'), 1);
      expect(typoDistance('duune', 'dune'), 1);
      expect(typoDistance('dine', 'dune'), 1);
      expect(typoDistance('abcd', 'wxyz'), 3);
      expect(typoDistance('a', 'abcdef'), 3);
    });

    test('compare with the beginning of words', () {
      expect(prefixErrors('brekin', 'breaking'), 1);
      expect(prefixErrors('brkin', 'breaking'), 3);
      expect(prefixErrors('stranjer', 'stranger'), 1);
      expect(wordErrors('brk', ['breaking']), 3);
      expect(wordErrors('bre', ['breaking']), 0);
      expect(wordErrors('breaking', ['breaking']), 0);
      expect(typoTolerance(3), 0);
      expect(typoTolerance(5), 1);
      expect(typoTolerance(6), 2);
    });
  });

  group('SearchVocabulary', () {
    final vocabulary = SearchVocabulary([
      'odyssee',
      'breaking',
      'bad',
      'stranger',
      'strange',
      'things',
      'beaking',
      'قناة',
    ]);

    test('finds the words that hold a part inside', () {
      expect(vocabulary.length, 8);
      expect(vocabulary.inside('ssee'), ['odyssee']);
      expect(vocabulary.inside('rang'), ['strange', 'stranger']);
      expect(vocabulary.inside('stra'), isEmpty);
      expect(vocabulary.inside('ran'), isEmpty);
      expect(vocabulary.inside('rang', limit: 1), ['strange']);
    });

    test('finds the words matched with typing errors', () {
      expect(vocabulary.near('brking'), ['beaking', 'breaking']);
      expect(vocabulary.near('stranjer'), ['stranger', 'strange']);
      expect(vocabulary.near('bad'), isEmpty);
      expect(vocabulary.near('zzzzzz'), isEmpty);
    });

    test('keeps the letters of each word', () {
      expect(SearchVocabulary.lettersOf('ab'), 3);
      expect(SearchVocabulary.lettersOf('0'), 1 << 26);
      expect(SearchVocabulary.lettersOf('ق'), isNonZero);
    });
  });

  group('titleQueriesFor', () {
    final vocabulary = SearchVocabulary(['odyssee', 'breaking', 'bad']);

    List<SearchClause> clausesOf(TitleQuestion question) =>
        (question.query as TitleTerms).clauses;

    test('asks for the beginning of names for one or two letters', () {
      final [start] = titleQueriesFor(SearchText('D'), typos: false);
      expect((start.query as TitleStart).key, 'd');
      expect(start.ceiling, SearchScore.exact);
      final [joined] = titleQueriesFor(SearchText('D u'), typos: false);
      final clause = clausesOf(joined).single;
      expect(clause.column, SearchColumn.joined);
      expect(clause.terms, [(text: 'du', prefix: true)]);
      expect(titleQueriesFor(SearchText(''), typos: false), isEmpty);
    });

    test('asks for names and words from three letters', () {
      final [joined, words] = titleQueriesFor(SearchText('ssee'), typos: false);
      expect(clausesOf(joined).single.column, SearchColumn.joined);
      expect(clausesOf(joined).single.terms.single, (
        text: 'ssee',
        prefix: true,
      ));
      expect(clausesOf(words).single.terms.single, (
        text: 'ssee',
        prefix: true,
      ));
      expect(words.ceiling, SearchScore.firstWord);
      final inside = insideQuestionFor(SearchText('ssee'), vocabulary)!;
      expect(clausesOf(inside).single.terms.single, (
        text: 'odyssee',
        prefix: false,
      ));
      expect(inside.ceiling, SearchScore.insideWord);
      expect(insideQuestionFor(SearchText('zzzz'), vocabulary), isNull);
      // A word of one letter is left to the score.
      final short = titleQueriesFor(SearchText('a bc'), typos: false);
      expect(clausesOf(short.last).single.terms.single, (
        text: 'bc',
        prefix: true,
      ));
      expect(titleQueriesFor(SearchText('a b c'), typos: false), hasLength(1));
    });

    test('asks for the words near each word typed, with typos', () {
      final questions = titleQueriesFor(
        SearchText('brking bad x'),
        typos: true,
        vocabulary: vocabulary,
      );
      final clauses = clausesOf(questions.first);
      expect(clauses.first.terms.single, (text: 'breaking', prefix: false));
      expect(clauses.last.terms.single, (text: 'bad', prefix: true));
      expect(questions.first.ceiling, SearchScore.typos);
      final joined = clausesOf(questions.last).single;
      expect(joined.terms.single, (text: 'brk', prefix: true));
      expect(questions.last.ceiling, SearchScore.joinedTypos);
      expect(titleQueriesFor(SearchText('zzzzzz'), typos: true), hasLength(1));
      expect(titleQueriesFor(SearchText('abc'), typos: true), isEmpty);
    });
  });

  group('rankTitles', () {
    test('puts the best first, then the most voted for', () {
      final titles = _candidates([
        _title('Dune : Deuxième partie', votes: 9000),
        _title('Dune', votes: 100),
        _title('Dune : Prophecy', votes: 900, kind: CatalogKind.series),
        _title('Batman'),
        _title('Dunes', popularity: 3),
        _title('Dunes 2', popularity: 5),
      ]);
      final found = rankTitles(SearchText('dune'), [
        ...titles,
        titles[1],
      ], typos: false);
      expect(
        [for (final f in found) f.candidate.title],
        [
          'Dune',
          'Dune : Deuxième partie',
          'Dune : Prophecy',
          'Dunes 2',
          'Dunes',
        ],
      );
      expect(found.first.score, SearchScore.exact);
    });

    test('knows the titles of the metadata source', () {
      final found = rankTitles(
        SearchText('the odyssey'),
        _candidates([_title("L'Odyssée", original: 'The Odyssey')]),
        typos: false,
      );
      expect(found.single.score, SearchScore.exact - SearchScore.otherName);
    });

    test('keeps the order between equals, and the limit', () {
      final found = rankTitles(
        SearchText('a'),
        _candidates([_title('Ab'), _title('Ac'), _title('Ad')]),
        typos: false,
        limit: 2,
      );
      expect([for (final f in found) f.candidate.title], ['Ab', 'Ac']);
    });
  });

  group('rankChannels', () {
    final channels = [
      SearchChannel(_channel('TF1 Séries Films')),
      SearchChannel(_channel('TF1')),
      SearchChannel(_channel('TF1 HD', country: 'BE')),
      SearchChannel(_channel('TF1 Adult', genre: ChannelGenre.adult)),
      SearchChannel(_channel('France 2')),
      SearchChannel(_channel('TF1 Info', country: 'CH')),
    ];

    test('puts « Mes chaînes » first, then the countries shown', () {
      final found = rankChannels(
        SearchText('tf1'),
        channels,
        typos: false,
        numbers: {'FR/TF1 Séries Films': 11},
        countries: {'FR', 'CH'},
      );
      expect(
        [for (final f in found) f.channel.name],
        ['TF1', 'TF1 Séries Films', 'TF1 Info', 'TF1 HD'],
      );
    });

    test('finds a channel by its number in « Mes chaînes »', () {
      final found = rankChannels(
        SearchText('2'),
        channels,
        typos: false,
        numbers: {'FR/France 2': 2, 'FR/TF1': 1},
        countries: {'FR'},
      );
      expect(found.first.channel.name, 'France 2');
      expect(found.first.score, SearchScore.number);
    });
  });

  group('tonight', () {
    final now = DateTime(2026, 12, 13, 21);
    final until = DateTime(2026, 12, 14, 9);
    GuideProgram program(String title, int hour, [int? endHour]) =>
        GuideProgram(
          channelId: 'tf1.fr',
          title: title,
          start: DateTime(2026, 12, 13, hour),
          end: endHour == null ? null : DateTime(2026, 12, 13, endHour),
        );

    test('keeps the programmes not over, each title once', () {
      final tonight = tonightOf(
        _channel('TF1'),
        [
          program('Le journal', 19, 20),
          program('Koh-Lanta', 20),
          program('Esprits criminels', 22, 23),
          program('Esprits criminels', 23),
        ],
        now: now,
        until: until,
      );
      expect(
        [for (final p in tonight) p.title],
        ['Koh-Lanta', 'Esprits criminels'],
      );
      expect(tonight.first.end, DateTime(2026, 12, 13, 22));
      expect(tonight.first.isLiveAt(now), isTrue);
      expect(tonight.last.isLiveAt(now), isFalse);
    });

    test('stops at the end of tonight', () {
      final late = tonightOf(
        _channel('TF1'),
        [program('Tard', 22), program('Demain', 23)],
        now: now,
        until: DateTime(2026, 12, 13, 23),
      );
      expect([for (final p in late) p.title], ['Tard']);
    });

    test('leaves out 24/7 and adult channels', () {
      for (final genre in [ChannelGenre.nonStop, ChannelGenre.adult]) {
        expect(
          tonightOf(
            _channel('X', genre: genre),
            [program('Y', 20)],
            now: now,
            until: until,
          ),
          isEmpty,
        );
      }
    });

    test('gives the match of an event channel', () {
      ChannelEvent event({DateTime? start, DateTime? end}) => ChannelEvent(
        title: 'Lens – Lille',
        competition: 'Ligue 1',
        start: start,
        end: end,
      );
      List<TonightProgram> of(ChannelEvent? announced) => tonightOf(
        _channel('Ligue 1 1', genre: ChannelGenre.events, event: announced),
        const [],
        now: now,
        until: until,
      );
      final match = of(event(start: DateTime(2026, 12, 13, 21)));
      expect(match.single.title, 'Lens – Lille');
      expect(match.single.words.words, contains('ligue'));
      expect(of(null), isEmpty);
      expect(of(event()), isEmpty);
      expect(of(event(start: DateTime(2026, 12, 14, 12))), isEmpty);
      expect(
        of(
          event(
            start: DateTime(2026, 12, 13, 18),
            end: DateTime(2026, 12, 13, 20),
          ),
        ),
        isEmpty,
      );
    });

    test('ranks them: on air first, then the soonest', () {
      final channel = _channel('TF1');
      final programs = [
        TonightProgram(
          channel: channel,
          title: 'Esprits criminels',
          start: DateTime(2026, 12, 13, 23),
        ),
        TonightProgram(
          channel: channel,
          title: 'Esprits criminels',
          start: DateTime(2026, 12, 13, 22),
        ),
        TonightProgram(
          channel: channel,
          title: 'Esprits criminels',
          start: DateTime(2026, 12, 13, 20),
        ),
        TonightProgram(
          channel: channel,
          title: 'Les Esprits',
          start: DateTime(2026, 12, 13, 19),
        ),
        TonightProgram(
          channel: channel,
          title: 'Dune',
          start: DateTime(2026, 12, 13, 19),
        ),
      ];
      final found = rankPrograms(
        SearchText('esprits'),
        programs,
        typos: false,
        now: now,
      );
      expect([for (final f in found) f.program.start.hour], [20, 22, 23, 19]);
      expect(
        rankPrograms(SearchText('es'), programs, typos: false, now: now),
        isEmpty,
      );
    });
  });

  group('rankCountries', () {
    const names = {
      'BE': 'Belgique',
      'BR': 'Brésil',
      'FR': 'France',
      'BG': 'Bulgarie',
    };

    test('finds the countries not shown, the biggest first', () {
      final found = rankCountries(
        SearchText('b'),
        names,
        typos: false,
        shown: const {},
        channels: const {},
      );
      expect(found, isEmpty);
      final b = rankCountries(
        SearchText('br'),
        names,
        typos: false,
        shown: const {'FR'},
        channels: const {},
      );
      expect([for (final f in b) f.country], ['BR']);
      final all = rankCountries(
        SearchText('ir'),
        {...names, 'IE': 'Irlande', 'IT': 'Italie'},
        typos: false,
        shown: const {'FR'},
        channels: const {'IT': 40, 'IE': 30},
      );
      expect([for (final f in all) f.country], ['IE']);
      final inside = rankCountries(
        SearchText('ique'),
        names,
        typos: false,
        shown: const {},
        channels: const {},
      );
      expect(inside.single.country, 'BE');
    });

    test('shows four at most, those with most channels first', () {
      final found = rankCountries(
        SearchText('pays'),
        {for (var i = 0; i < 6; i++) 'P$i': 'Pays $i'},
        typos: false,
        shown: const {},
        channels: const {'P5': 10, 'P4': 10},
      );
      expect([for (final f in found) f.country], ['P4', 'P5', 'P0', 'P1']);
    });
  });

  group('rankPeople', () {
    PersonSummary person(int id, String name) => (
      id: id,
      name: name,
      photo: null,
      gender: PersonGender.unknown,
      popularity: 1,
    );

    test('keeps those with titles, the best and the busiest first', () {
      final found = rankPeople(
        SearchText('nolan'),
        [
          person(1, 'Christopher Nolan'),
          person(2, 'Jonathan Nolan'),
          person(3, 'Nolan North'),
          person(4, 'Someone Else'),
          person(5, 'Nolan Gould'),
        ],
        titles: {1: 12, 2: 4, 3: 1, 4: 3},
      );
      expect([for (final f in found) f.person.id], [3, 1, 2]);
      expect(found.first.titles, 1);
    });
  });

  group('orderSearchGroups', () {
    test('puts the best row first, then in their order', () {
      expect(
        orderSearchGroups({
          SearchGroup.channels: 100,
          SearchGroup.films: 92,
          SearchGroup.series: 100,
          SearchGroup.countries: 0,
        }),
        [SearchGroup.series, SearchGroup.channels, SearchGroup.films],
      );
    });

    test('from the TV guide, puts the live channels first', () {
      expect(
        orderSearchGroups(liveFirst: true, {
          SearchGroup.films: 100,
          SearchGroup.people: 95,
          SearchGroup.channels: 50,
          SearchGroup.programs: 60,
          SearchGroup.countries: 40,
          SearchGroup.series: 0,
        }),
        [
          SearchGroup.programs,
          SearchGroup.channels,
          SearchGroup.countries,
          SearchGroup.films,
          SearchGroup.people,
        ],
      );
    });
  });

  group('LocalSearch', () {
    const source = SourceId('source');
    final titles = [
      _title('Breaking Bad', kind: CatalogKind.series, votes: 1000),
      _title('Dune', votes: 900),
      _title("L'Odyssée", original: 'The Odyssey', votes: 800),
    ];
    final scope = SearchScope(
      now: DateTime(2026, 12, 13, 21),
      source: source,
      countryNames: const {'BE': 'Belgique'},
    );

    test('finds the titles, the channels and the countries', () async {
      final index = _Index(titles);
      final search = LocalSearch(
        titles: index,
        vocabulary: () async => SearchVocabulary(await index.vocabulary()),
      );
      final found = await search.find(
        SearchText('odyssee'),
        scope,
        channels: [SearchChannel(_channel('Odyssée TV'))],
      );
      expect(found.typos, isFalse);
      expect(found.films.single.title.work.title, "L'Odyssée");
      expect(found.series, isEmpty);
      expect(found.channels.single.channel.name, 'Odyssée TV');
      expect(found.best, {SearchGroup.films: 78, SearchGroup.channels: 92});
      final country = await search.find(SearchText('belg'), scope);
      expect(country.countries.single.country, 'BE');
      expect(country.best.keys, [SearchGroup.countries]);
      expect(index.vocabularyReads, 1);
    });

    test('allows typing errors when nothing answers', () async {
      final index = _Index(titles);
      final search = LocalSearch(
        titles: index,
        vocabulary: () async => SearchVocabulary(await index.vocabulary()),
      );
      final found = await search.find(SearchText('brking bad'), scope);
      expect(found.typos, isTrue);
      expect(found.series.single.title.work.title, 'Breaking Bad');
      expect(found.isEmpty, isFalse);
      final programs = await search.find(
        SearchText('esprits'),
        scope,
        programs: [
          TonightProgram(
            channel: _channel('TF1'),
            title: 'Esprits criminels',
            start: DateTime(2026, 12, 13, 21),
          ),
        ],
      );
      expect(programs.programs.single.score, SearchScore.start);
      expect(programs.best, {SearchGroup.programs: SearchScore.start});
    });

    test('asks no more once enough titles answer better', () async {
      final index = _Index([
        for (var i = 0; i < 14; i++) _title('Dune $i', votes: i),
        _title('Les Dunes'),
      ]);
      final search = LocalSearch(
        titles: index,
        vocabulary: () async => SearchVocabulary(await index.vocabulary()),
      );
      final found = await search.find(SearchText('dune'), scope);
      expect(found.films, hasLength(searchRowLength));
      expect(found.films.first.title.work.title, 'Dune 13');
      // For the movies, the names that begin with « dune » only: those
      // where it begins another word could not come before. For the
      // series, which have none, every question.
      expect(index.asked, hasLength(1 + 2));
      expect(index.vocabularyReads, 1);
    });

    test('finds nothing without a word, a source or an answer', () async {
      final index = _Index(titles);
      final search = LocalSearch(
        titles: index,
        vocabulary: () async => SearchVocabulary(await index.vocabulary()),
      );
      expect((await search.find(SearchText(''), scope)).isEmpty, isTrue);
      final none = await search.find(
        SearchText('dune'),
        SearchScope(now: scope.now),
      );
      expect(none.isEmpty, isTrue);
      expect(none.typos, isTrue);
      final short = await search.find(SearchText('z'), scope);
      expect(short.isEmpty, isTrue);
      expect(short.typos, isFalse);
      expect(index.asked.last, isA<TitleStart>());
      // Found, then gone from the catalog before it was read.
      index.gone.add(1);
      expect((await search.find(SearchText('dune'), scope)).films, isEmpty);
    });

    test('asks for the titles a child may see', () async {
      final index = _Index(titles);
      final search = LocalSearch(
        titles: index,
        vocabulary: () async => SearchVocabulary(await index.vocabulary()),
      );
      const ages = AgeLimit(maxAge: 10, country: 'FR');
      await search.find(
        SearchText('dune'),
        SearchScope(now: scope.now, source: source, ages: ages),
      );
      expect(index.agesAsked, isNotEmpty);
      expect(index.agesAsked, everyElement(ages));
    });

    test('finds only the channels of Jeunesse for a child up to 10, and no '
        'country', () async {
      final index = _Index(titles);
      final search = LocalSearch(
        titles: index,
        vocabulary: () async => SearchVocabulary(await index.vocabulary()),
      );
      final kids = _channel('Belle Jeunesse', genre: ChannelGenre.kids);
      final news = _channel('Belle Info', genre: ChannelGenre.news);
      final kidsOnly = SearchScope(
        now: scope.now,
        source: source,
        countryNames: const {'BE': 'Belgique'},
        kidsOnly: true,
      );
      final found = await search.find(
        SearchText('belle'),
        kidsOnly,
        channels: [SearchChannel(kids), SearchChannel(news)],
        programs: [
          for (final channel in [kids, news])
            TonightProgram(
              channel: channel,
              title: 'Belle histoire',
              start: DateTime(2026, 12, 13, 21),
            ),
        ],
      );
      expect(
        [for (final c in found.channels) c.channel.name],
        ['Belle Jeunesse'],
      );
      expect(
        [for (final p in found.programs) p.program.channel.name],
        ['Belle Jeunesse'],
      );
      final country = await search.find(SearchText('belg'), kidsOnly);
      expect(country.countries, isEmpty);
    });
  });
}
