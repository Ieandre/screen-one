import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/titles/state/catalog_rows.dart';
import 'package:screen_one/titles/ui/title_text.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

const _work = WorkKey('les voisins|2025');

WatchProgress _progress({
  int seconds = 4 * 60,
  bool finished = false,
  Duration duration = const Duration(minutes: 45),
}) => WatchProgress(
  key: const WatchKey(
    kind: CatalogKind.series,
    work: _work,
    season: 3,
    episode: 2,
  ),
  position: Duration(seconds: seconds),
  duration: duration,
  finished: finished,
  modifiedAt: DateTime.utc(2026, 12, 11),
);

TitleSummary _summary({double? score = 8.04, int votes = 5903}) => TitleSummary(
  id: 1,
  kind: CatalogKind.movie,
  title: 'Le Grand Voyage',
  voteAverage: score,
  voteCount: votes,
);

void main() {
  final en = lookupAppLocalizations(const Locale('en'));
  final fr = lookupAppLocalizations(const Locale('fr'));

  // As the app does, with its localizations.
  setUpAll(initializeDateFormatting);

  test('names the rows of the themes, the decade of the day', () {
    expect(
      fr.themeRowOf(CatalogKind.movie, CatalogTheme.french, 0),
      'Cinéma français',
    );
    expect(
      fr.themeRowOf(CatalogKind.series, CatalogTheme.french, 0),
      'Séries françaises',
    );
    expect(
      en.themeRowOf(CatalogKind.series, CatalogTheme.korean, 0),
      'Korean series',
    );
    // Decades 1980, 1990, 2000, one each day.
    expect(
      fr.themeRowOf(CatalogKind.movie, CatalogTheme.decade, 1),
      'Les années 90',
    );
    expect(
      fr.themeRowOf(CatalogKind.movie, CatalogTheme.decade, 2),
      'Les années 2000',
    );
    expect(en.themeRowOf(CatalogKind.movie, CatalogTheme.decade, 0), 'The 80s');
    for (final theme in CatalogTheme.values) {
      expect(fr.themeRowOf(CatalogKind.movie, theme, 0), isNotEmpty);
    }
  });

  group('the versions', () {
    const uhd = VersionTags(language: 'fr', uhd: true, hdr: true);
    const subtitled = VersionTags(
      language: 'en',
      audio: AudioVersion.subtitled,
      subtitles: 'fr',
    );

    test('have badges', () {
      expect(fr.badgesOf(uhd), ['4K', 'HDR', 'FR']);
      expect(fr.badgesOf(subtitled), ['VOSTFR']);
      expect(fr.badgesOf(const VersionTags(audio: AudioVersion.multi)), [
        'MULTI',
      ]);
      expect(
        fr.badgesOf(
          const VersionTags(
            language: 'de',
            recording: RecordingQuality.telesync,
          ),
        ),
        ['DE', 'TS'],
      );
      expect(fr.badgesOf(const VersionTags()), isEmpty);
    });

    test('have names', () {
      expect(fr.versionName(uhd, number: 1), '4K HDR · FR');
      expect(
        fr.versionName(
          const VersionTags(
            audio: AudioVersion.original,
            recording: RecordingQuality.camera,
          ),
          number: 2,
        ),
        'VO · CAM',
      );
      expect(fr.versionName(const VersionTags(), number: 3), 'Version 3');
    });

    test('say what they hold', () {
      expect(fr.versionDetail(uhd), 'Audio : Français');
      expect(
        fr.versionDetail(subtitled),
        'Audio : Version originale · Sous-titres : Français (incrustés)',
      );
      expect(
        en.versionDetail(
          const VersionTags(
            language: 'fr',
            subtitles: 'en',
            recording: RecordingQuality.camera,
          ),
        ),
        'Audio: French · Subtitles: English · Recorded in a theater',
      );
      expect(fr.versionDetail(const VersionTags()), '');
      expect(
        fr.soundOf(const VersionTags(audio: AudioVersion.multi)),
        'Plusieurs langues',
      );
      expect(fr.subtitlesOf(uhd), isNull);
    });

    test('tell their sound with its channels', () {
      const media = MediaDetails(audioChannels: 6);

      expect(fr.soundWithChannels(uhd, media), 'Français 5.1');
      expect(
        fr.soundWithChannels(uhd, const MediaDetails(audioChannels: 3)),
        'Français 3 canaux',
      );
      expect(fr.soundWithChannels(uhd, null), 'Français');
      expect(fr.soundWithChannels(const VersionTags(), media), isNull);
    });
  });

  group('the rating', () {
    const imdb = ImdbRating(average: 8.3, votes: 642854);

    test('shows with enough votes', () {
      expect(fr.ratingOf(_summary(), null), '8,0');
      expect(en.ratingOf(_summary(), null), '8.0');
    });

    test('hides with too few votes', () {
      expect(fr.ratingOf(_summary(votes: 49), null), isNull);
      expect(fr.ratingOf(_summary(score: null), null), isNull);
      expect(fr.ratingOf(null, null), isNull);
    });

    test('is that of IMDb when it has enough votes', () {
      expect(fr.ratingOf(_summary(), imdb), '8,3');
      expect(fr.ratingOf(null, imdb), '8,3');
      expect(
        fr.ratingOf(_summary(), const ImdbRating(average: 9.8, votes: 49)),
        '8,0',
      );
    });

    List<(RatingBrand, String)> shown(
      AppLocalizations text,
      PressRatings press, {
      ImdbRating? imdb,
    }) => [
      for (final rating in text.ratingsOf(_summary(), imdb: imdb, press: press))
        (rating.brand, rating.score.replaceAll(RegExp(r'\s'), ' ')),
    ];

    test('each keeps its own scale', () {
      const press = PressRatings(rottenTomatoes: 94, metacritic: 88);
      expect(shown(fr, press, imdb: imdb), [
        (RatingBrand.imdb, '8,3'),
        (RatingBrand.freshTomato, '94 %'),
        (RatingBrand.metacritic, '88'),
        (RatingBrand.tmdb, '8,0'),
      ]);
      expect(shown(en, press).first, (RatingBrand.freshTomato, '94%'));
    });

    test('under 60 %, the splat stands in for the tomato', () {
      RatingBrand brand(int score) =>
          shown(fr, PressRatings(rottenTomatoes: score)).first.$1;
      expect(brand(60), RatingBrand.freshTomato);
      expect(brand(59), RatingBrand.rottenTomato);
    });
  });

  group('the certification', () {
    test('shows on a chip and in full', () {
      expect(fr.certificationChip('12'), '12+');
      expect(fr.certificationText('12'), 'Déconseillé aux moins de 12 ans');
      expect(fr.certificationChip('U'), 'Tous publics');
      expect(en.certificationText('TP'), 'All ages');
      expect(fr.certificationChip('PG-13'), 'PG-13');
      expect(fr.certificationText('R'), 'R');
      expect(fr.certificationChip(null), isNull);
      expect(fr.certificationText(''), isNull);
    });
  });

  group('the details', () {
    test('make one line', () {
      expect(
        fr.infoLine(
          year: 2024,
          genres: const ['Aventure', 'Drame', 'Action', 'Comédie'],
          runtime: const Duration(minutes: 136),
        ),
        '2024 · Aventure, Drame, Action · 2 h 16',
      );
      expect(fr.infoLine(year: 2025, seasons: 2), '2025 · 2 saisons');
      expect(en.infoLine(seasons: 1, runtime: Duration.zero), '1 season');
      expect(fr.infoLine(), '');
    });
  });

  group('the progress', () {
    const episode = ProviderEpisode(id: 1, season: 3, number: 2);

    test('tells what is left', () {
      expect(fr.remainingText(_progress()), 'Il reste 41 min');
      expect(en.remainingText(_progress(seconds: 4 * 60 + 30)), '41 min left');
      expect(fr.remainingText(_progress(duration: Duration.zero)), '');
    });

    test('tells where the series resumes', () {
      expect(
        fr.resumeDetail(episode, _progress()),
        'S3 · É2 · Il reste 41 min',
      );
      expect(en.resumeDetail(episode, null), 'S3 · E2');
      expect(fr.resumeDetail(episode, _progress(finished: true)), 'S3 · É2');
    });

    test('labels the episodes', () {
      expect(
        fr.episodeLabel(2, const Duration(minutes: 59), null),
        'Épisode 2 · 59 min',
      );
      expect(
        fr.episodeLabel(2, const Duration(minutes: 45), _progress()),
        'Épisode 2 · Il reste 41 min',
      );
      expect(fr.episodeLabel(3, null, null), 'Épisode 3');
    });
  });

  group('the seasons', () {
    test('have names', () {
      expect(fr.seasonName(3), 'Saison 3');
      expect(en.seasonName(0), 'Specials');
    });

    test('tell what was watched', () {
      expect(
        fr.seasonInfo(episodes: 8, watched: 1, started: 1),
        '8 épisodes · 1 vu, 1 en cours',
      );
      expect(
        fr.seasonInfo(episodes: 8, watched: 2, started: 0),
        '8 épisodes · 2 vus',
      );
      expect(
        en.seasonInfo(episodes: 1, watched: 1, started: 0),
        '1 episode · season finished',
      );
      expect(fr.seasonInfo(episodes: 3, watched: 0, started: 0), '3 épisodes');
      expect(fr.seasonInfo(episodes: 0, watched: 0, started: 0), '');
    });
  });

  group('the technical information', () {
    test('tells the picture, the sound, the bit rate and the file', () {
      const media = MediaDetails(
        width: 1920,
        height: 1080,
        videoCodec: 'h264',
        audioCodec: 'dca',
        audioChannels: 8,
        audioLanguage: 'fre',
        bitrate: 2850,
      );

      expect(fr.techOf(media, extension: 'mkv'), [
        (label: 'Vidéo', value: 'H.264 · 1920×1080'),
        (label: 'Audio', value: 'DTS 7.1 · Français'),
        (label: 'Débit', value: '2,9 Mb/s'),
        (label: 'Format', value: 'MKV'),
      ]);
    });

    test('says nothing it does not know', () {
      expect(fr.techOf(const MediaDetails()), isEmpty);
      expect(
        fr.techOf(const MediaDetails(videoCodec: 'theora', audioChannels: 3)),
        [(label: 'Audio', value: '3 canaux')],
      );
    });
  });
}
