import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_player/screen_one_player.dart';
import 'package:screen_one_player/src/mpv/mpv_reading.dart';

void main() {
  final address = Uri.parse('http://example.test/live/1.ts');

  group('loadOptions', () {
    test('turns subtitles off unless asked for', () {
      expect(loadOptions(MediaRequest(address)), 'sid=%2%no');
    });

    test('writes each value with its length in bytes', () {
      final options = loadOptions(
        MediaRequest(
          address,
          format: StreamFormat.hls,
          userAgent: 'Lecteur/1.0 (é)',
          startAt: const Duration(minutes: 1, milliseconds: 500),
          audioLanguages: const ['fr', 'en'],
          subtitleLanguages: const ['fr'],
        ),
      );

      expect(
        options,
        [
          'demuxer-lavf-format=%3%hls',
          'user-agent=%16%Lecteur/1.0 (é)',
          'start=%6%60.500',
          'alang=%5%fr,en',
          'slang=%2%fr',
          'sid=%4%auto',
        ].join(','),
      );
    });

    test('escapes the commas of the headers', () {
      final options = loadOptions(
        MediaRequest(
          address,
          headers: const {'Referer': 'http://a.test', 'X-List': 'a,b'},
        ),
      );
      const fields = r'Referer: http://a.test,X-List: a\,b';

      expect(
        options,
        'http-header-fields=%${utf8.encode(fields).length}%$fields,sid=%2%no',
      );
    });
  });

  test('durationOf reads seconds, and nothing else', () {
    expect(durationOf('12.500000'), const Duration(milliseconds: 12500));
    expect(durationOf('0'), Duration.zero);
    expect(durationOf('-1'), isNull);
    expect(durationOf('inf'), isNull);
    expect(durationOf('soon'), isNull);
  });

  test('secondsOf writes milliseconds', () {
    expect(secondsOf(const Duration(minutes: 40)), '2400.000');
    expect(secondsOf(const Duration(microseconds: 1500)), '0.002');
  });

  group('trackListOf', () {
    final list = jsonEncode([
      {
        'id': 1,
        'type': 'video',
        'selected': true,
        'codec': 'hevc',
        'demux-fps': 23.976,
      },
      {
        'id': 2,
        'type': 'video',
        'selected': false,
        'codec': 'mjpeg',
        'image': true,
      },
      {
        'id': 1,
        'type': 'audio',
        'selected': true,
        'lang': 'fre',
        'title': 'Français',
        'codec': 'eac3',
        'demux-channel-count': 6,
      },
      {
        'id': 2,
        'type': 'audio',
        'lang': 'eng',
        'title': 'Audio description',
        'codec': 'aac',
        'audio-channels': 2,
        'visual-impaired': true,
      },
      {'id': 3, 'type': 'audio', 'codec': 'wavpack', 'demux-channel-count': 0},
      {
        'id': 1,
        'type': 'sub',
        'lang': 'fr-FR',
        'codec': 'subrip',
        'forced': true,
      },
      {'id': 2, 'type': 'sub', 'lang': 'und', 'codec': 'hdmv_pgs_subtitle'},
    ]);

    test('reads the sound tracks', () {
      expect(trackListOf(list).audio, const [
        MediaTrack(
          id: '1',
          language: 'fr',
          label: 'Français',
          codec: 'audio/eac3',
          channels: 6,
          isSelected: true,
        ),
        MediaTrack(
          id: '2',
          language: 'en',
          label: 'Audio description',
          codec: 'audio/mp4a-latm',
          channels: 2,
          isAudioDescription: true,
        ),
        MediaTrack(id: '3'),
      ]);
    });

    test('reads the subtitle tracks, pictures or text', () {
      expect(trackListOf(list).subtitles, const [
        MediaTrack(
          id: '1',
          language: 'fr',
          codec: 'application/x-subrip',
          isForced: true,
        ),
        MediaTrack(id: '2', codec: 'application/pgs', isImage: true),
      ]);
    });

    test('reads the picture played', () {
      final tracks = trackListOf(list);

      expect(tracks.videoCodec, 'video/hevc');
      expect(tracks.frameRate, 23.976);
    });

    test('tells no picture when none plays', () {
      final tracks = trackListOf('[]');

      expect(tracks.videoCodec, isNull);
      expect(tracks.frameRate, isNull);
      expect(tracks.audio, isEmpty);
    });
  });

  test('languageOf gives two letters when there are', () {
    expect(languageOf('fre'), 'fr');
    expect(languageOf('FRA'), 'fr');
    expect(languageOf('ger'), 'de');
    expect(languageOf('pt_BR'), 'pt');
    expect(languageOf('en'), 'en');
    expect(languageOf('fil'), 'fil');
    expect(languageOf('und'), isNull);
    expect(languageOf(' '), isNull);
    expect(languageOf(null), isNull);
  });

  group('videoOf', () {
    test('reads the shown size, and the HDR', () {
      final video = videoOf(
        jsonEncode({
          'w': 1440,
          'h': 1080,
          'dw': 1920,
          'dh': 1080,
          'gamma': 'pq',
        }),
        codec: 'video/hevc',
        frameRate: 25,
      );

      expect(
        video,
        const VideoFormat(
          width: 1920,
          height: 1080,
          frameRate: 25,
          hdr: HdrFormat.hdr10,
          codec: 'video/hevc',
        ),
      );
    });

    test('reads HLG, and SDR', () {
      expect(
        videoOf(jsonEncode({'w': 3840, 'h': 2160, 'gamma': 'hlg'}))?.hdr,
        HdrFormat.hlg,
      );
      expect(
        videoOf(jsonEncode({'w': 1280, 'h': 720, 'gamma': 'bt.1886'}))?.hdr,
        HdrFormat.none,
      );
    });

    test('tells nothing before the picture is known', () {
      expect(videoOf('{}'), isNull);
      expect(videoOf(jsonEncode({'w': 0, 'h': 0})), isNull);
      expect(videoOf('null'), isNull);
    });
  });

  test('linesOf keeps the lines with text', () {
    expect(linesOf('Bonjour.\n  Ça va ?  \n\n'), ['Bonjour.', 'Ça va ?']);
    expect(linesOf(''), isEmpty);
  });

  test('isRequest reads the requests curl and FFmpeg make', () {
    bool request(String prefix, String text) =>
        isRequest((prefix: prefix, level: 'v', text: text));

    expect(request('curl', 'Opening https://tv.example.net/a.m3u8'), isTrue);
    expect(
      request(
        'ffmpeg/demuxer',
        "hls: Opening 'https://tv.example.net/a/720p.m3u8' for reading",
      ),
      isTrue,
    );
    expect(
      request('cplayer', 'Opening done: https://tv.example.net/'),
      isFalse,
    );
    // The stream itself, which mpv opens: not a request of a playlist.
    expect(request('ffmpeg', 'Opening https://tv.example.net/a.m3u8'), isFalse);
    expect(request('curl', 'HTTP/1.1 200 OK'), isFalse);
  });

  group('failureOfMessage', () {
    PlaybackFailure? failure(String text, {String level = 'warn'}) =>
        failureOfMessage((prefix: 'ffmpeg', level: level, text: text));

    test('reads the answer of the server', () {
      expect(
        failure('http: HTTP error 404 Not Found'),
        const PlaybackFailure.notFound(),
      );
      expect(
        failure('http: HTTP error 410 Gone'),
        const PlaybackFailure.notFound(),
      );
      expect(
        failure('http: HTTP error 403 Forbidden'),
        const PlaybackFailure.refused(status: 403),
      );
      expect(
        failure('http: HTTP error 503 Service Unavailable', level: 'error'),
        const PlaybackFailure.unreachable(detail: 'HTTP 503'),
      );
    });

    test('reads a failed connection', () {
      expect(
        failure('tcp: Connection to tcp://example.test:80 failed: Error'),
        const PlaybackFailure.unreachable(),
      );
      expect(
        failure(
          'Connection to tcp://example.test:80 failed: Error number -10061',
        ),
        const PlaybackFailure.unreachable(),
      );
      expect(
        failure('http: Error reading HTTP response: Error number -138'),
        const PlaybackFailure.unreachable(),
      );
      for (final words in [
        'error: Could not connect to server',
        'error: Could not resolve hostname',
        'error: SSL peer certificate or SSH remote key was not OK',
      ]) {
        expect(
          failure(words, level: 'error'),
          const PlaybackFailure.unreachable(),
          reason: words,
        );
      }
      expect(
        failure('Failed to resolve hostname example.test', level: 'error'),
        const PlaybackFailure.unreachable(),
      );
    });

    test('reads a stream it cannot play', () {
      expect(
        failure('Failed to recognize file format.', level: 'fatal'),
        const PlaybackFailure.unplayable(),
      );
    });

    test('ignores light messages, and those that tell nothing', () {
      expect(failure('http: HTTP error 404 Not Found', level: 'info'), isNull);
      expect(failure('Opening done: http://example.test/1.ts'), isNull);
    });
  });
}
