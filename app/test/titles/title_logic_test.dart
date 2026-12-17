import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one/titles/state/catalog_rows.dart';
import 'package:screen_one/titles/state/title_logic.dart';
import 'package:screen_one_core/screen_one_core.dart';

const _work = WorkKey('les voisins|2025');

WorkVersion _version(int id, VersionTags tags) =>
    WorkVersion(id: id, tags: tags);

ProviderEpisode _episode(int season, int number) =>
    ProviderEpisode(id: season * 100 + number, season: season, number: number);

WatchProgress _progress(
  int season,
  int episode, {
  int minutes = 10,
  bool finished = false,
  int at = 0,
}) => WatchProgress(
  key: WatchKey(
    kind: CatalogKind.series,
    work: _work,
    season: season,
    episode: episode,
  ),
  position: Duration(minutes: minutes),
  duration: const Duration(minutes: 45),
  finished: finished,
  modifiedAt: DateTime.utc(2026, 12, 11, 20, at),
);

CatalogTitle _title(String name, int? id) => CatalogTitle(
  work: Work(
    key: WorkKey(name),
    kind: CatalogKind.movie,
    title: name,
    titleKey: name,
    versions: const [WorkVersion(id: 1)],
  ),
  metadata: id == null
      ? null
      : TitleSummary(id: id, kind: CatalogKind.movie, title: name),
);

void main() {
  test('withoutRepeats keeps one work for each title', () {
    // The provider lists a movie twice, under two names.
    final titles = [
      _title('Demon Slayer', 7),
      _title('Inconnu', null),
      _title('Demon Slayer : le film', 7),
      _title('Autre', null),
      _title('Odyssée', 9),
    ];

    expect(
      [for (final title in withoutRepeats(titles, (t) => t)) title.work.title],
      ['Demon Slayer', 'Inconnu', 'Autre', 'Odyssée'],
    );
  });

  group('recommendedVersion', () {
    const dubbed = VersionTags(language: 'fr');
    const subtitled = VersionTags(
      language: 'fr',
      audio: AudioVersion.subtitled,
      subtitles: 'fr',
    );
    const english = VersionTags(language: 'en', audio: AudioVersion.original);
    const filmed = VersionTags(
      language: 'fr',
      recording: RecordingQuality.camera,
    );

    test('prefers the language the user speaks', () {
      final versions = [
        _version(1, english),
        _version(2, subtitled),
        _version(3, dubbed),
      ];

      expect(recommendedVersion(versions, 'fr'), 2);
    });

    test('takes subtitles in that language, else', () {
      final versions = [_version(1, english), _version(2, subtitled)];

      expect(recommendedVersion(versions, 'fr'), 1);
    });

    test('keeps the best version among equals', () {
      final versions = [_version(1, dubbed), _version(2, dubbed)];

      expect(recommendedVersion(versions, 'fr'), 0);
    });

    test('puts a copy filmed in a cinema last', () {
      final versions = [_version(1, filmed), _version(2, english)];

      expect(recommendedVersion(versions, 'fr'), 1);
    });

    test('takes the first version when none fits', () {
      final versions = [_version(1, english), _version(2, english)];

      expect(recommendedVersion(versions, 'de'), 0);
    });

    test('counts a version in several languages as spoken', () {
      final versions = [
        _version(1, subtitled),
        _version(2, const VersionTags(language: 'fr', audio: .multi)),
      ];

      expect(recommendedVersion(versions, 'fr'), 1);
    });

    test('prefers the original sound when the settings ask it', () {
      final versions = [
        _version(1, dubbed),
        _version(2, english),
        _version(3, subtitled),
      ];

      expect(recommendedVersion(versions, 'fr', original: true), 2);
      expect(
        recommendedVersion(
          [_version(1, dubbed), _version(2, english)],
          'fr',
          original: true,
        ),
        1,
      );
    });

    test('puts 4K copies after the others under a capped quality', () {
      final versions = [
        _version(1, const VersionTags(language: 'fr', uhd: true)),
        _version(2, dubbed),
      ];

      expect(recommendedVersion(versions, 'fr'), 0);
      expect(recommendedVersion(versions, 'fr', avoided4k: true), 1);
    });
  });

  group('the seasons', () {
    test('come in order, the specials last', () {
      final series = SeriesInfo(
        seriesId: 1,
        episodes: [
          _episode(2, 1),
          _episode(0, 1),
          _episode(1, 2),
          _episode(1, 1),
        ],
      );

      final episodes = episodesInOrder(series);

      expect(
        [for (final episode in episodes) (episode.season, episode.number)],
        [(1, 1), (1, 2), (2, 1), (0, 1)],
      );
      expect(seasonsOf(episodes), [1, 2, 0]);
      expect(compareSeasons(3, 3), 0);
    });
  });

  group('resumeEpisode', () {
    final episodes = [_episode(1, 1), _episode(1, 2), _episode(2, 1)];

    test('starts with the first episode', () {
      expect(resumeEpisode(episodes, const []), 0);
      expect(resumeEpisode(const [], const []), 0);
    });

    test('resumes the episode in progress', () {
      final kept = [_progress(1, 1, finished: true), _progress(1, 2, at: 1)];

      expect(resumeEpisode(episodes, kept), 1);
    });

    test('goes on after the last episode finished', () {
      final kept = [_progress(1, 1, at: 2), _progress(1, 2, finished: true)];

      expect(resumeEpisode(episodes, kept), 0);
      expect(resumeEpisode(episodes, [_progress(1, 2, finished: true)]), 2);
    });

    test('starts again once the last episode is finished', () {
      final kept = [_progress(2, 1, finished: true)];

      expect(resumeEpisode(episodes, kept), 0);
    });

    test('ignores an episode opened but not watched', () {
      final kept = [
        _progress(1, 1, finished: true),
        _progress(2, 1, minutes: 0, at: 5),
      ];

      expect(resumeEpisode(episodes, kept), 1);
    });

    test('goes on after a season marked as watched', () {
      // Marked at the same time, given in any order.
      final kept = [
        _progress(1, 2, finished: true),
        _progress(1, 1, finished: true),
      ];

      expect(resumeEpisode(episodes, kept), 2);
    });
  });

  group('episodeAfterLast', () {
    const episodes = [(1, 1), (1, 2), (2, 1)];

    test('is the episode after the last one finished', () {
      final kept = [_progress(1, 1, finished: true)];

      expect(episodeAfterLast(episodes, kept), (1, 2));
      expect(episodeAfterLast(episodes, [_progress(1, 2, finished: true)]), (
        2,
        1,
      ));
    });

    test('follows the episode watched last, not the furthest', () {
      final kept = [
        _progress(2, 1, finished: true),
        _progress(1, 1, finished: true, at: 5),
      ];

      expect(episodeAfterLast(episodes, kept), (1, 2));
    });

    test('is none while an episode is in progress, or when nothing was '
        'watched', () {
      final kept = [_progress(1, 1, finished: true), _progress(1, 2, at: 5)];

      expect(episodeAfterLast(episodes, kept), isNull);
      expect(episodeAfterLast(episodes, const []), isNull);
      expect(episodeAfterLast(const [], kept), isNull);
    });

    test('is none once the last episode is finished', () {
      final kept = [_progress(2, 1, finished: true)];

      expect(episodeAfterLast(episodes, kept), isNull);
    });

    test('takes the episodes in the order they are watched', () {
      expect(placesInOrder(const [(0, 1), (2, 1), (1, 2), (1, 1)]), const [
        (1, 1),
        (1, 2),
        (2, 1),
        (0, 1),
      ]);
      expect(placesOf([_episode(2, 1), _episode(1, 3)]), const [
        (2, 1),
        (1, 3),
      ]);
    });
  });

  group('the progress', () {
    test('is found by episode', () {
      final kept = progressByEpisode([_progress(1, 2)]);

      expect(progressOf(kept, _episode(1, 2))?.position.inMinutes, 10);
      expect(progressOf(kept, _episode(1, 1)), isNull);
      expect(episodeKey(_work, _episode(1, 2)), _progress(1, 2).key);
    });

    test('tells what is left', () {
      final progress = _progress(1, 1, minutes: 4);

      expect(resumable(progress), isTrue);
      expect(resumable(null), isFalse);
      expect(resumable(_progress(1, 1, finished: true)), isFalse);
      expect(shareWatched(progress), closeTo(4 / 45, 0.001));
      expect(shareWatched(_progress(1, 1, finished: true)), 1);
      expect(remainingOf(progress), const Duration(minutes: 41));
      expect(remainingOf(_progress(1, 1, minutes: 50)), Duration.zero);
    });

    test('knows nothing of a length it was not told', () {
      final progress = _progress(1, 1).copyWith(duration: Duration.zero);

      expect(shareWatched(progress), isNull);
      expect(remainingOf(progress), isNull);
      expect(watchedAtAll(progress), isTrue);
    });
  });

  group('episodeTitleOf', () {
    test('keeps the title after the number of the episode', () {
      expect(episodeTitleOf('FR| Les Voisins - S01E02 - La Fête'), 'La Fête');
      expect(episodeTitleOf('Les Voisins S1 E2: La Fête'), 'La Fête');
      expect(episodeTitleOf('La Fête'), 'La Fête');
    });

    test('gives nothing when there is no title', () {
      expect(episodeTitleOf('FR| Les Voisins - S01E02'), isNull);
      expect(episodeTitleOf('  '), isNull);
      expect(episodeTitleOf(null), isNull);
    });
  });

  group('Certification.of', () {
    test('reads a minimum age', () {
      expect(Certification.of('12+'), isA<MinimumAge>());
      expect((Certification.of('-16')! as MinimumAge).age, 16);
    });

    test('reads every age', () {
      for (final text in ['U', 'TP', 'Tous publics', '0', 'G']) {
        expect(Certification.of(text), isA<EveryAge>(), reason: text);
      }
    });

    test('keeps another certification as it is', () {
      final certification = Certification.of(' PG-13 ');

      expect((certification! as OtherCertification).text, 'PG-13');
      expect(Certification.of(''), isNull);
      expect(Certification.of(null), isNull);
    });
  });
}
