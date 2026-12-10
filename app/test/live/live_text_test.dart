import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/live/state/live_list.dart';
import 'package:screen_one/live/state/live_programs.dart';
import 'package:screen_one/live/state/live_session.dart';
import 'package:screen_one/live/ui/live_text.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_player/screen_one_player.dart';

import '../support/sorting.dart';

void main() {
  final en = lookupAppLocalizations(const Locale('en'));
  final fr = lookupAppLocalizations(const Locale('fr'));
  final start = DateTime(2026, 12, 10, 21, 10);

  // As the app does, with its localizations.
  setUpAll(initializeDateFormatting);

  TimedProgram timed(GuideProgram program, {Duration? length}) => (
    program: program,
    end: length == null ? null : program.start.add(length),
  );

  GuideProgram rugby({
    String? subtitle,
    List<String> categories = const [],
    int? year,
    String? rating,
    bool isNew = false,
  }) => GuideProgram(
    channelId: 'France2.fr',
    start: start,
    title: 'Rugby',
    subtitle: subtitle,
    categories: categories,
    year: year,
    rating: rating,
    isNew: isNew,
  );

  test('says durations to the minute', () {
    expect(fr.durationOf(const Duration(minutes: 42)), '42 min');
    expect(fr.durationOf(const Duration(hours: 1, minutes: 5)), '1 h 05');
    expect(en.durationOf(const Duration(hours: 2)), '2 h 00');
  });

  test('says when a programme runs', () {
    expect(
      fr.timesOf(timed(rugby(), length: const Duration(minutes: 95))),
      '21:10 – 22:45',
    );
    expect(fr.timesOf(timed(rugby())), '21:10');
    expect(
      fr.timesOf(timed(rugby(), length: const Duration(hours: 24))),
      fr.liveAllDay,
    );
  });

  test('names the lists', () {
    expect(fr.listName(const MineList()), 'Mes chaînes');
    expect(fr.listName(const RecentList()), 'Récentes');
  });

  group('the programme on air', () {
    test('gives its episode, or its genre and year, and its badges', () {
      final episode = fr.programOf(
        tf1,
        timed(
          rugby(subtitle: 'Toulouse – La Rochelle', rating: '-10', isNew: true),
          length: const Duration(minutes: 95),
        ),
      );
      expect(episode.title, 'Rugby');
      expect(episode.muted, isFalse);
      expect(episode.meta, 'Toulouse – La Rochelle');
      expect(episode.badges, ['-10', 'Inédit']);

      final film = fr.programOf(
        tf1,
        timed(rugby(categories: ['Sport', 'Rugby'], year: 2025)),
      );
      expect(film.meta, 'Sport · 2025');
      expect(film.badges, isEmpty);
    });

    test('is not listed without a guide', () {
      final none = fr.programOf(tf1, null);

      expect(none.title, fr.liveNoGuide);
      expect(none.time, fr.liveNoGuideLine);
      expect(none.muted, isTrue);
    });

    test('is the match an event channel announces', () {
      final soon = fr.programOf(uefa, null);
      expect(soon.title, 'À 21:00 · Lens – Lille');
      expect(soon.time, 'Ligue 1 · pas encore commencé');

      final unnamed = fr.programOf(
        uefa.copyWith(event: const ChannelEvent(title: 'Lens – Lille')),
        null,
      );
      expect(unnamed.title, 'Lens – Lille');
      expect(unnamed.time, fr.liveNotStarted);

      final none = fr.programOf(uefa.copyWith(event: null), null);
      expect(none.title, fr.liveNoEvent);
      expect(none.time, fr.liveEventChannel);
      expect(none.muted, isTrue);
    });
  });

  test('says where a channel is, and its country when foreign', () {
    expect(fr.placeOf((channel: tf1, number: 1), {'FR'}), 'n° 1');
    expect(fr.placeOf((channel: tf1, number: null), {'FR'}), 'Généralistes');
    expect(
      fr.placeOf((channel: uefa, number: null), {'FR'}),
      'Événements › Football · INT',
    );
  });

  test('tells what happened', () {
    const fullHd = ChannelVersion(streamId: 1, quality: ChannelQuality.fullHd);
    const backup = ChannelVersion(
      streamId: 2,
      quality: ChannelQuality.hd,
      backup: true,
    );
    expect(
      fr.noticeOf(const VersionSwitched(from: fullHd, to: backup)),
      'Version FHD indisponible · passage automatique en Secours',
    );
    expect(
      fr.noticeOf(const NumberMissing(42)),
      'Aucune chaîne n° 42 dans Mes chaînes',
    );
    expect(
      fr.noticeOf(const ChannelDown('TF1')),
      'TF1 ne répond pas pour le moment',
    );
    expect(
      fr.noticeOf(
        const VersionSwitched(from: fullHd, to: backup, manual: true),
      ),
      'Version FHD indisponible · Secours à la place',
    );
    expect(fr.noticeOf(const VersionChosen(null)), 'Version automatique');
    expect(
      fr.noticeOf(const VersionChosen(fullHd)),
      'Version FHD · choix manuel',
    );
    expect(
      fr.noticeOf(const SingleVersion()),
      'Une seule version pour cette chaîne',
    );
  });

  test('numbers the versions of the same quality', () {
    const versions = [
      ChannelVersion(streamId: 1, quality: ChannelQuality.fullHd),
      ChannelVersion(streamId: 2, quality: ChannelQuality.hd),
      ChannelVersion(streamId: 3, quality: ChannelQuality.hd),
      ChannelVersion(streamId: 4, quality: ChannelQuality.sd, backup: true),
    ];

    expect(fr.versionNames(versions), ['FHD', 'HD 1', 'HD 2', 'Secours']);
  });

  test('names the picture formats', () {
    expect(
      [for (final fit in PictureFit.values) fr.pictureFitName(fit)],
      ['Original', 'Remplir l’écran', 'Étirer'],
    );
  });

  group('a track', () {
    test('is named by its language, in the language of the app', () {
      expect(fr.languageOf('fr'), 'Français');
      expect(fr.languageOf('fre'), 'Français');
      expect(fr.languageOf('en-GB'), 'Anglais');
      expect(en.languageOf('ger'), 'German');
      expect(fr.languageOf('nob'), 'Norvégien');
      expect(fr.languageOf('xx'), isNull);
      expect(fr.languageOf(null), isNull);
    });

    test('else by the name the stream gives it, else by its number', () {
      expect(
        fr.trackName(
          const MediaTrack(id: '1', language: 'qaa', label: ' VO '),
          number: 1,
        ),
        'VO',
      );
      expect(fr.trackName(const MediaTrack(id: '2'), number: 2), 'Piste 2');
      expect(
        fr.trackName(const MediaTrack(id: '3', label: ''), number: 3),
        'Piste 3',
      );
    });

    test('says what it is when it is special', () {
      expect(
        fr.trackName(
          const MediaTrack(id: '1', language: 'fr', isAudioDescription: true),
          number: 1,
        ),
        'Français (audiodescription)',
      );
      expect(
        en.trackName(
          const MediaTrack(id: '2', language: 'fr', isForced: true),
          number: 2,
        ),
        'French (forced)',
      );
    });

    test('selected is named, when there is one', () {
      const tracks = [
        MediaTrack(id: '1', language: 'fr'),
        MediaTrack(id: '2', isSelected: true),
      ];

      expect(fr.selectedTrackName(tracks), 'Piste 2');
      expect(fr.selectedTrackName(const []), isNull);
    });
  });

  group('the technical information', () {
    const tf1 = SortedChannel(
      name: 'TF1',
      country: 'FR',
      genre: ChannelGenre.general,
      versions: [
        ChannelVersion(streamId: 11, quality: ChannelQuality.fullHd),
        ChannelVersion(streamId: 12, quality: ChannelQuality.hd),
      ],
    );
    LiveTuning tuning({int version = 0, bool manual = false}) => LiveTuning(
      list: const MineList(),
      channels: const [],
      channel: (channel: tf1, number: 1),
      version: version,
      manual: manual,
    );

    test('tells the version, the picture, the sound and the buffer', () {
      const playback = PlaybackState(
        buffered: Duration(milliseconds: 3460),
        video: VideoFormat(
          width: 1920,
          height: 1080,
          frameRate: 50,
          codec: 'video/avc',
        ),
        audioTracks: [
          MediaTrack(
            id: '1',
            language: 'fra',
            codec: 'audio/mp4a-latm',
            channels: 2,
            isSelected: true,
          ),
        ],
      );

      expect(fr.techOf(tuning(), playback), [
        (label: 'Version', value: 'FHD · 1 sur 2 · choix automatique'),
        (label: 'Vidéo', value: 'H.264 · 1920×1080 · 50 i/s'),
        (label: 'Audio', value: 'AAC 2.0 · Français'),
        (label: 'Mémoire tampon', value: '3,5 s'),
        (label: 'Source', value: 'Xtream Codes'),
      ]);
    });

    test('tells only what is known', () {
      expect(
        fr.techOf(tuning(version: 1, manual: true), const PlaybackState()),
        [
          (label: 'Version', value: 'HD · 2 sur 2 · choix manuel'),
          (label: 'Mémoire tampon', value: '0,0 s'),
          (label: 'Source', value: 'Xtream Codes'),
        ],
      );
    });

    test('names the formats it knows', () {
      expect(
        en.videoText(
          const VideoFormat(
            width: 3840,
            height: 2160,
            frameRate: 23.976,
            hdr: HdrFormat.hdr10,
            codec: 'video/hevc',
          ),
        ),
        'HEVC · 3840×2160 · 23.976 fps · HDR10',
      );
      expect(
        fr.videoText(const VideoFormat(width: 720, height: 576)),
        '720×576',
      );
      expect(
        fr.audioText(
          const MediaTrack(
            id: '1',
            language: 'en',
            codec: 'audio/eac3',
            channels: 6,
          ),
          number: 1,
        ),
        'E-AC-3 5.1 · Anglais',
      );
      expect(
        fr.audioText(
          const MediaTrack(id: '2', codec: 'audio/x-unknown', channels: 4),
          number: 2,
        ),
        '4 canaux · Piste 2',
      );
    });
  });
}
