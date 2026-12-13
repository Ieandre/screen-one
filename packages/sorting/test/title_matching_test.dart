import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_sorting/screen_one_sorting.dart';
import 'package:test/test.dart';

void main() {
  group('bestMatch', () {
    test('matches the same title and the same year with full confidence', () {
      final match = bestMatch(_work('Le Voyage', 2013), [
        _candidate(1, 'Autre Chose', 2013),
        _candidate(2, 'Le Voyage', 2013),
      ]);
      expect(match?.candidate.id, 2);
      expect(match?.confidence, 1);
      expect(match.toString(), 'TitleMatch(2, 1.0)');
    });

    test('compares the keys of the titles', () {
      final match = bestMatch(_work("L'Été", 2013), [
        _candidate(1, 'L ete', 2013),
      ]);
      expect(match?.candidate.id, 1);
    });

    test('matches the original title', () {
      final match = bestMatch(_work('The Journey', 2013), [
        _candidate(1, 'Le Voyage', 2013, original: 'The Journey'),
      ]);
      expect(match?.confidence, 1);
    });

    test('accepts one year apart, with less confidence', () {
      final match = bestMatch(_work('Le Voyage', 2013), [
        _candidate(1, 'Le Voyage', 2014),
      ]);
      expect(match?.confidence, closeTo(0.9, 1e-9));
    });

    test('refuses two years apart, or a candidate without a date', () {
      expect(
        bestMatch(_work('Le Voyage', 2013), [_candidate(1, 'Le Voyage', 2015)]),
        isNull,
      );
      expect(
        bestMatch(_work('Le Voyage', 2013), [_candidate(1, 'Le Voyage', null)]),
        isNull,
      );
    });

    test('accepts a nearly equal title of the same year', () {
      final match = bestMatch(_work('The Grand Adventure', 2013), [
        _candidate(1, 'The Grand Adventures', 2013),
      ]);
      expect(match?.candidate.id, 1);
      expect(match!.confidence, lessThan(1));
      expect(match.confidence, greaterThanOrEqualTo(minimumMatchConfidence));
    });

    test('refuses a title that is only close', () {
      expect(
        bestMatch(_work('The Grand Adventure', 2013), [
          _candidate(1, 'The Great Adventurer', 2013),
        ]),
        isNull,
      );
    });

    test('never matches another number', () {
      expect(
        bestMatch(_work('Le Voyage 2', 2013), [
          _candidate(1, 'Le Voyage 3', 2013),
        ]),
        isNull,
      );
      expect(
        bestMatch(_work('The Long Journey II', 2013), [
          _candidate(1, 'The Long Journey III', 2013),
        ]),
        isNull,
      );
      expect(
        bestMatch(_work('The Long Journeys', 2013), [
          _candidate(1, 'The Long Journey 2', 2013),
        ]),
        isNull,
      );
    });

    test('reads « v » and « x » alone as words', () {
      final match = bestMatch(_work('The Long Journey of x', 2013), [
        _candidate(1, 'The Long Journey of v', 2013),
      ]);
      expect(match?.candidate.id, 1);
    });

    test('needs the same title for a work without a year', () {
      final same = bestMatch(_work('Le Voyage', null), [
        _candidate(1, 'Le Voyage', 2013),
      ]);
      expect(same?.confidence, closeTo(0.85, 1e-9));
      expect(
        bestMatch(_work('The Grand Adventure', null), [
          _candidate(1, 'The Grand Adventures', 2013),
        ]),
        isNull,
      );
    });

    test('leaves out what came out after the work was added', () {
      // « Dragons 2 », without a year: not the remake of the same title.
      final work = _workAdded('Dragons 2', null, added: DateTime.utc(2025, 3));
      final match = bestMatch(work, [
        _candidate(1, 'Dragons 2', 2027, popularity: 90),
        _candidate(2, 'Dragons 2', 2014, popularity: 10),
      ]);
      expect(match?.candidate.id, 2);
      // Out a little after: the dates differ from one country to the next.
      expect(
        bestMatch(_workAdded('Le Voyage', 2025, added: DateTime.utc(2025, 5)), [
          _candidate(1, 'Le Voyage', 2025),
        ])?.candidate.id,
        1,
      );
    });

    test('leaves out the candidates of another kind', () {
      expect(
        bestMatch(_work('Le Voyage', 2013), [
          _candidate(1, 'Le Voyage', 2013, kind: CatalogKind.series),
        ]),
        isNull,
      );
      final series = bestMatch(_work('Le Voyage', 2013, CatalogKind.series), [
        _candidate(1, 'Le Voyage', 2013),
        _candidate(2, 'Le Voyage', 2013, kind: CatalogKind.series),
      ]);
      expect(series?.candidate.id, 2);
    });

    test('gives no match for a work without a title', () {
      expect(bestMatch(_work('', 2013), [_candidate(1, '', 2013)]), isNull);
      expect(bestMatch(_work('Le Voyage', 2013), []), isNull);
    });

    test('prefers the best confidence', () {
      final match = bestMatch(_work('Le Voyage', 2013), [
        _candidate(1, 'Le Voyage', 2014, popularity: 90),
        _candidate(2, 'Le Voyage', 2013, popularity: 1),
      ]);
      expect(match?.candidate.id, 2);
    });

    test('takes the far more popular of equal candidates', () {
      final match = bestMatch(_work('Le Voyage', null), [
        _candidate(1, 'Le Voyage', 1990, popularity: 3),
        _candidate(2, 'Le Voyage', 2013, popularity: 40),
      ]);
      expect(match?.candidate.id, 2);
    });

    test('gives no match between equal candidates of close popularity', () {
      expect(
        bestMatch(_work('Le Voyage', null), [
          _candidate(1, 'Le Voyage', 1990, popularity: 30),
          _candidate(2, 'Le Voyage', 2013, popularity: 40),
        ]),
        isNull,
      );
      expect(
        bestMatch(_work('Le Voyage', null), [
          _candidate(1, 'Le Voyage', 1990),
          _candidate(2, 'Le Voyage', 2013),
        ]),
        isNull,
      );
    });

    test('counts a candidate given twice once', () {
      final candidate = _candidate(1, 'Le Voyage', 2013, popularity: 5);
      expect(
        bestMatch(_work('Le Voyage', 2013), [
          candidate,
          candidate,
        ])?.candidate.id,
        1,
      );
    });
  });

  group('sameWork', () {
    test('compares the kind, the title and the year', () {
      final work = _work('Le Voyage', 2013);
      expect(sameWork(work, _candidate(1, 'Le Voyage', 2013)), isTrue);
      expect(sameWork(work, _candidate(1, 'LE VOYAGE', 2014)), isTrue);
      expect(sameWork(work, _candidate(1, 'Le Voyage', 2015)), isFalse);
      expect(sameWork(work, _candidate(1, 'Le Voyage', null)), isTrue);
      expect(
        sameWork(work, _candidate(1, 'Viaje', 2013, original: 'Le Voyage')),
        isTrue,
      );
      expect(sameWork(work, _candidate(1, 'Le Voyages', 2013)), isFalse);
      expect(
        sameWork(
          work,
          _candidate(1, 'Le Voyage', 2013, kind: CatalogKind.series),
        ),
        isFalse,
      );
    });

    test('takes any year for a work without one', () {
      expect(
        sameWork(_work('Le Voyage', null), _candidate(1, 'Le Voyage', 1950)),
        isTrue,
      );
    });

    test('is never a title out after the work was added', () {
      final work = _workAdded('Le Voyage', null, added: DateTime.utc(2025));
      expect(sameWork(work, _candidate(1, 'Le Voyage', 2027)), isFalse);
      expect(sameWork(work, _candidate(1, 'Le Voyage', 2024)), isTrue);
    });

    test('never matches a work without a title', () {
      expect(sameWork(_work('', null), _candidate(1, '', null)), isFalse);
    });
  });
}

Work _work(String title, int? year, [CatalogKind kind = CatalogKind.movie]) =>
    _workAdded(title, year, kind: kind);

Work _workAdded(
  String title,
  int? year, {
  CatalogKind kind = CatalogKind.movie,
  DateTime? added,
}) {
  final key = titleKeyOf(title);
  return Work(
    key: WorkKey('$key|${year ?? ''}'),
    kind: kind,
    title: title,
    titleKey: key,
    versions: const [WorkVersion(id: 1)],
    year: year,
    addedAt: added,
  );
}

TitleSummary _candidate(
  int id,
  String title,
  int? year, {
  String? original,
  CatalogKind kind = CatalogKind.movie,
  double popularity = 0,
}) => TitleSummary(
  id: id,
  kind: kind,
  title: title,
  originalTitle: original,
  releaseDate: year == null ? null : DateTime.utc(year, 6),
  popularity: popularity,
);
