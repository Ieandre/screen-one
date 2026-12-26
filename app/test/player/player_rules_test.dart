import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one/player/state/player_rules.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_player/screen_one_player.dart';

void main() {
  const minute = Duration(minutes: 1);
  final at = DateTime(2026, 12, 11, 21);

  WatchProgress kept(Duration position, Duration duration, {bool? finished}) =>
      WatchProgress(
        key: const WatchKey(kind: CatalogKind.movie, work: WorkKey('w')),
        position: position,
        duration: duration,
        finished: finished ?? false,
        modifiedAt: at,
      );

  group('the segments of an episode', () {
    const intro = SkipSegment(
      kind: SkipKind.intro,
      start: minute,
      end: Duration(minutes: 2),
    );

    test('hold for a video of the same length, give or take 15 s', () {
      const segments = EpisodeSegments(duration: Duration(minutes: 40));
      bool hold(Duration duration) =>
          PlayerRules.segmentsHold(segments, duration);
      expect(hold(const Duration(minutes: 40, seconds: 15)), isTrue);
      expect(hold(const Duration(minutes: 39, seconds: 45)), isTrue);
      expect(hold(const Duration(minutes: 40, seconds: 16)), isFalse);
      expect(hold(const Duration(minutes: 39, seconds: 44)), isFalse);
      expect(
        PlayerRules.segmentsHold(const EpisodeSegments(), minute * 40),
        isFalse,
      );
    });

    test('are skipped from their start to just before their end', () {
      SkipSegment? at(Duration position) =>
          PlayerRules.skipAt(const [intro], position);
      expect(at(const Duration(seconds: 59)), isNull);
      expect(at(minute), intro);
      expect(at(const Duration(seconds: 118)), intro);
      expect(at(const Duration(seconds: 119)), isNull);
    });
  });

  group('the end of an episode shows', () {
    Duration? endingAt(Duration? credits, {Duration? lead = minute}) =>
        PlayerRules.endingAt(
          duration: minute * 40,
          lead: lead,
          credits: credits,
        );

    test('at its credits, or before its end when they are not known', () {
      expect(endingAt(minute * 38), minute * 38);
      expect(endingAt(null), minute * 39);
    });

    test('before its end when its credits make no sense', () {
      expect(endingAt(minute * 12), minute * 39);
      expect(endingAt(minute * 40), minute * 39);
    });

    test('never when the settings say so, or for a short video', () {
      expect(endingAt(minute * 38, lead: null), isNull);
      expect(PlayerRules.endingAt(duration: minute * 2, lead: minute), isNull);
    });
  });

  group('a video counts as watched', () {
    test('once its end was reached', () {
      expect(
        PlayerRules.isWatched(
          position: Duration.zero,
          duration: null,
          ended: true,
        ),
        isTrue,
      );
    });

    test('in the last 100 s of an episode, its credits', () {
      const episode = Duration(minutes: 30);
      bool watchedAt(Duration position) =>
          PlayerRules.isWatched(position: position, duration: episode);
      expect(watchedAt(episode - const Duration(seconds: 100)), isTrue);
      expect(watchedAt(episode - const Duration(seconds: 101)), isFalse);
    });

    test('in the last 5 % of a long movie', () {
      const movie = Duration(hours: 3);
      bool watchedAt(Duration position) =>
          PlayerRules.isWatched(position: position, duration: movie);
      expect(watchedAt(movie - const Duration(minutes: 9)), isTrue);
      expect(watchedAt(movie - const Duration(minutes: 10)), isFalse);
    });

    test('near the end of a short video only', () {
      const short = Duration(minutes: 4);
      bool watchedAt(Duration position) =>
          PlayerRules.isWatched(position: position, duration: short);
      expect(watchedAt(const Duration(minutes: 3)), isTrue);
      expect(watchedAt(const Duration(seconds: 179)), isFalse);
    });

    test('never when its length is not known', () {
      expect(PlayerRules.isWatched(position: minute, duration: null), isFalse);
      expect(
        PlayerRules.isWatched(position: minute, duration: Duration.zero),
        isFalse,
      );
    });
  });

  group('a video resumes', () {
    test('where it was left', () {
      expect(
        PlayerRules.resumeAt(kept(const Duration(minutes: 28), minute * 120)),
        const Duration(minutes: 28),
      );
    });

    test('from the beginning when asked, watched, or barely started', () {
      final half = kept(const Duration(minutes: 28), minute * 120);
      expect(PlayerRules.resumeAt(half, fromStart: true), isNull);
      expect(PlayerRules.resumeAt(null), isNull);
      expect(
        PlayerRules.resumeAt(
          kept(const Duration(minutes: 28), minute * 60, finished: true),
        ),
        isNull,
      );
      expect(
        PlayerRules.resumeAt(kept(const Duration(seconds: 9), minute * 60)),
        isNull,
      );
      expect(
        PlayerRules.resumeAt(kept(const Duration(minutes: 59), minute * 60)),
        isNull,
      );
    });

    test('where it was left when its length is not known', () {
      expect(
        PlayerRules.resumeAt(kept(const Duration(minutes: 3), Duration.zero)),
        const Duration(minutes: 3),
      );
    });
  });

  test('the speed goes round 1, 1.25, 1.5, 0.75', () {
    expect(PlayerRules.nextSpeed(1), 1.25);
    expect(PlayerRules.nextSpeed(1.25), 1.5);
    expect(PlayerRules.nextSpeed(1.5), 0.75);
    expect(PlayerRules.nextSpeed(0.75), 1);
    expect(PlayerRules.nextSpeed(2), 1);
  });

  test('the end takes the speed into account', () {
    expect(PlayerRules.endsAt(at, minute * 60, 1), at.add(minute * 60));
    expect(PlayerRules.endsAt(at, minute * 60, 1.5), at.add(minute * 40));
    expect(PlayerRules.endsAt(at, minute * 60, 0), at.add(minute * 60));
  });

  group('on the bar, each press', () {
    test('goes further while they follow each other the same way', () {
      final steps = SeekSteps();
      var now = at;
      final seconds = [
        for (var i = 0; i < 12; i++)
          steps.press(1, now = now.add(const Duration(milliseconds: 300))),
      ].map((step) => step.inSeconds);
      expect(seconds, [10, 10, 10, 30, 30, 60, 60, 120, 120, 300, 300, 300]);
    });

    test('starts again after a pause, a turn, or a reset', () {
      final steps = SeekSteps();
      for (var i = 0; i < 4; i++) {
        steps.press(1, at.add(Duration(milliseconds: 100 * i)));
      }
      expect(
        steps.press(1, at.add(const Duration(milliseconds: 400))).inSeconds,
        30,
      );
      expect(steps.press(1, at.add(const Duration(seconds: 2))).inSeconds, 10);
      steps.press(1, at.add(const Duration(milliseconds: 2100)));
      expect(
        steps.press(-1, at.add(const Duration(milliseconds: 2200))).inSeconds,
        10,
      );
      for (var i = 0; i < 5; i++) {
        steps.press(-1, at.add(Duration(milliseconds: 2300 + 100 * i)));
      }
      steps.reset();
      expect(
        steps.press(-1, at.add(const Duration(milliseconds: 2800))).inSeconds,
        10,
      );
    });
  });

  group('on the bar of the subtitles, each press', () {
    test('moves 0.1 s, then 0.5 s once held', () {
      final steps = SyncSteps();
      var tenths = 0;
      var now = at;
      final values = <int>[];
      for (var i = 0; i < 14; i++) {
        now = now.add(const Duration(milliseconds: 100));
        values.add(tenths = steps.press(tenths, 1, now));
      }
      expect(values.take(12), [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12]);
      expect(values.skip(12), [17, 22]);
      expect(steps.press(tenths, 1, now.add(const Duration(seconds: 1))), 23);
    });

    test('stops at 30 s each way', () {
      final steps = SyncSteps();
      expect(steps.press(300, 1, at), 300);
      expect(steps.press(-300, -1, at.add(const Duration(seconds: 1))), -300);
    });
  });

  group('the tracks chosen', () {
    MediaTrack track(
      String id,
      String? language, {
      bool selected = false,
      bool forced = false,
      bool description = false,
      bool supported = true,
      bool image = false,
    }) => MediaTrack(
      id: id,
      language: language,
      isSelected: selected,
      isForced: forced,
      isAudioDescription: description,
      isSupported: supported,
      isImage: image,
    );

    test('play the sound in the language, without its description', () {
      final choice = chooseTracks(
        audio: [
          track('en', 'en', selected: true),
          track('fr-ad', 'fr', description: true),
          track('fr', 'fr-FR'),
        ],
        subtitles: [track('s-fr', 'fr'), track('s-fr-f', 'fr', forced: true)],
        language: 'fr',
      );
      // The forced ones only: the sound is in French.
      expect(choice, (audio: 'fr', subtitles: 's-fr-f'));
    });

    test('keep the sound already played in the language', () {
      final choice = chooseTracks(
        audio: [track('fr', 'fr', selected: true)],
        subtitles: [track('s-fr', 'fr')],
        language: 'fr',
      );
      expect(choice, (audio: null, subtitles: null));
    });

    test('show the subtitles in the language when the sound is in another', () {
      final choice = chooseTracks(
        audio: [track('en', 'en', selected: true), track('de', 'de')],
        subtitles: [
          track('s-fr-f', 'fr', forced: true),
          track('s-fr', 'fr'),
          track('s-en', 'en'),
        ],
        language: 'fr',
      );
      expect(choice, (audio: null, subtitles: 's-fr'));
    });

    test('show forced ones, or none, without full subtitles', () {
      expect(
        chooseTracks(
          audio: [track('en', 'en', selected: true)],
          subtitles: [track('s-fr-f', 'fr', forced: true)],
          language: 'fr',
        ),
        (audio: null, subtitles: 's-fr-f'),
      );
      expect(
        chooseTracks(
          audio: [track('en', 'en', selected: true)],
          subtitles: [
            track('s-en', 'en'),
            track('s-fr-img', 'fr', image: true),
            track('s-fr-no', 'fr', supported: false),
          ],
          language: 'fr',
        ),
        (audio: null, subtitles: null),
      );
    });

    test('follow what the viewer chose in an episode before', () {
      final audio = [track('fr', 'fr', selected: true), track('en', 'en')];
      final subtitles = [track('s-fr', 'fr'), track('s-en', 'en')];
      expect(
        chooseTracks(
          audio: audio,
          subtitles: subtitles,
          language: 'fr',
          audioLanguage: 'en',
          subtitlesLanguage: 'en',
        ),
        (audio: 'en', subtitles: 's-en'),
      );
      expect(
        chooseTracks(
          audio: audio,
          subtitles: subtitles,
          language: 'fr',
          audioLanguage: 'en',
          subtitlesLanguage: '',
        ),
        (audio: 'en', subtitles: null),
      );
    });

    test('follow the settings: the sound, then the subtitles', () {
      final audio = [track('fr', 'fr', selected: true), track('en', 'en')];
      final subtitles = [
        track('s-fr', 'fr'),
        track('s-en', 'en'),
        track('s-en-f', 'en', forced: true),
      ];
      expect(
        chooseTracks(
          audio: audio,
          subtitles: subtitles,
          language: 'fr',
          soundLanguage: 'en',
        ),
        (audio: 'en', subtitles: 's-fr'),
      );
      // The original sound: the one the stream plays first.
      expect(
        chooseTracks(
          audio: audio,
          subtitles: subtitles,
          language: 'en',
          soundLanguage: originalAudio,
        ),
        (audio: null, subtitles: 's-en'),
      );
      // In another language than the interface's.
      expect(
        chooseTracks(
          audio: audio,
          subtitles: subtitles,
          language: 'fr',
          textLanguage: 'en',
        ),
        (audio: null, subtitles: 's-en'),
      );
      expect(
        chooseTracks(
          audio: audio,
          subtitles: subtitles,
          language: 'fr',
          subtitlesMode: SubtitlesMode.always,
        ),
        (audio: null, subtitles: 's-fr'),
      );
      expect(
        chooseTracks(
          audio: [track('en', 'en', selected: true)],
          subtitles: subtitles,
          language: 'fr',
          subtitlesMode: SubtitlesMode.never,
        ),
        (audio: null, subtitles: null),
      );
      // What the viewer chose in an episode before still wins.
      expect(
        chooseTracks(
          audio: audio,
          subtitles: subtitles,
          language: 'fr',
          subtitlesLanguage: '',
          subtitlesMode: SubtitlesMode.always,
        ),
        (audio: null, subtitles: null),
      );
    });

    test('keep what plays when nothing is in the language', () {
      expect(
        chooseTracks(
          audio: [track('en', 'en', selected: true), track('x', null)],
          subtitles: const [],
          language: 'fr',
        ),
        (audio: null, subtitles: null),
      );
    });

    test('read the language of a track by its two letters', () {
      expect(languageOfTrack(track('a', 'fr-FR')), 'fr');
      expect(languageOfTrack(track('a', 'EN_us')), 'en');
      expect(languageOfTrack(track('a', null)), isNull);
    });
  });
}
