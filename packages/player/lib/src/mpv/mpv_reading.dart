import 'dart:convert';

import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_player/src/media_player.dart';
import 'package:screen_one_player/src/mpv/mpv_engine.dart';
import 'package:screen_one_player/src/playback_state.dart';

/// The options mpv plays [request] with, for its `loadfile` command: they
/// apply to this stream only.
///
/// Each value is written `%length%value`, so that no character in it, a
/// comma in a header for instance, is read as the end of the value; within
/// the list of headers, a comma is escaped.
String loadOptions(MediaRequest request) {
  final options = <String, String>{
    if (request.format == StreamFormat.hls) 'demuxer-lavf-format': 'hls',
    'user-agent': ?request.userAgent,
    if (request.headers.isNotEmpty)
      'http-header-fields': [
        for (final MapEntry(:key, :value) in request.headers.entries)
          '$key: $value'.replaceAll(',', r'\,'),
      ].join(','),
    if (request.startAt case final start?) 'start': secondsOf(start),
    if (request.audioLanguages.isNotEmpty)
      'alang': request.audioLanguages.join(','),
    if (request.subtitleLanguages.isNotEmpty)
      'slang': request.subtitleLanguages.join(','),
    // No subtitles unless asked for; then those of a language asked for,
    // or those the stream forces.
    'sid': request.subtitleLanguages.isEmpty ? 'no' : 'auto',
  };
  return [
    for (final MapEntry(:key, :value) in options.entries)
      '$key=%${utf8.encode(value).length}%$value',
  ].join(',');
}

/// The options of mpv for [setup].
///
/// - Decoding: by the chip of the computer when it can (`auto`), else by
///   the processor.
/// - Reserve: how many seconds are received before a stream plays, at its
///   start and after it waited for data.
Map<String, String> setupOptions(PlaybackSetup setup) => {
  'hwdec': setup.hardwareDecoding ? 'auto' : 'no',
  ...switch (setup.reserve) {
    PlaybackReserve.short => {
      'cache-pause-initial': 'no',
      'cache-pause-wait': '0.5',
    },
    PlaybackReserve.normal => {
      'cache-pause-initial': 'no',
      'cache-pause-wait': '1',
    },
    PlaybackReserve.long => {
      'cache-pause-initial': 'yes',
      'cache-pause-wait': '5',
    },
  },
};

/// [duration] in seconds, as mpv reads it.
String secondsOf(Duration duration) =>
    (duration.inMicroseconds / Duration.microsecondsPerSecond).toStringAsFixed(
      3,
    );

/// The duration mpv writes as [value], in seconds; null when it is not a
/// number.
Duration? durationOf(String value) => switch (double.tryParse(value)) {
  final double seconds when seconds.isFinite && seconds >= 0 => Duration(
    microseconds: (seconds * Duration.microsecondsPerSecond).round(),
  ),
  _ => null,
};

/// What mpv's `track-list`, in JSON, tells: the sound and subtitle tracks,
/// and the codec and frame rate of the picture played.
typedef TrackList = ({
  List<MediaTrack> audio,
  List<MediaTrack> subtitles,
  String? videoCodec,
  double? frameRate,
});

/// Reads mpv's `track-list`, written in JSON.
TrackList trackListOf(String json) {
  final tracks = (jsonDecode(json) as List<Object?>)
      .cast<Map<String, Object?>>();
  final video = tracks
      .where((track) => track['type'] == 'video' && track['selected'] == true)
      .firstOrNull;
  return (
    audio: [
      for (final track in tracks.where((track) => track['type'] == 'audio'))
        _track(track),
    ],
    subtitles: [
      for (final track in tracks.where((track) => track['type'] == 'sub'))
        _track(track),
    ],
    videoCodec: _mimeType(video?['codec']),
    frameRate: switch (video?['demux-fps']) {
      final num rate when rate > 0 => rate.toDouble(),
      _ => null,
    },
  );
}

MediaTrack _track(Map<String, Object?> track) {
  final codec = track['codec'];
  return MediaTrack(
    id: '${track['id']}',
    language: languageOf(track['lang'] as String?),
    label: track['title'] as String?,
    codec: _mimeType(codec),
    channels: switch (track['demux-channel-count'] ?? track['audio-channels']) {
      final int channels when channels > 0 => channels,
      _ => null,
    },
    isSelected: track['selected'] == true,
    isForced: track['forced'] == true,
    isAudioDescription: track['visual-impaired'] == true,
    isImage: _pictureSubtitles.contains(codec),
  );
}

/// The subtitles drawn as pictures, by their name in FFmpeg.
const _pictureSubtitles = {
  'hdmv_pgs_subtitle',
  'dvb_subtitle',
  'dvd_subtitle',
  'xsub',
};

/// The MIME type of a codec, from its name in FFmpeg, as ExoPlayer gives
/// it; null when it is not known.
String? _mimeType(Object? codec) => switch (codec) {
  'h264' => 'video/avc',
  'hevc' => 'video/hevc',
  'av1' => 'video/av01',
  'vp9' => 'video/x-vnd.on2.vp9',
  'mpeg2video' => 'video/mpeg2',
  'aac' => 'audio/mp4a-latm',
  'ac3' => 'audio/ac3',
  'eac3' => 'audio/eac3',
  'mp3' => 'audio/mpeg',
  'mp2' => 'audio/mpeg-L2',
  'opus' => 'audio/opus',
  'dts' => 'audio/vnd.dts',
  'truehd' => 'audio/true-hd',
  'flac' => 'audio/flac',
  'subrip' => 'application/x-subrip',
  'webvtt' => 'text/vtt',
  'ass' || 'ssa' => 'text/x-ssa',
  'mov_text' => 'application/x-quicktime-tx3g',
  'dvb_subtitle' => 'application/dvbsubs',
  'hdmv_pgs_subtitle' => 'application/pgs',
  'dvd_subtitle' => 'application/vobsub',
  'dvb_teletext' => 'application/dvbtxt',
  _ => null,
};

/// The two-letter code of a language (`fr`), as ExoPlayer gives it, from
/// what a stream writes (`fre`, `fra`, `fr-FR`); null when it does not tell.
///
/// A three-letter code without a two-letter one (`fil`) stays as it is.
String? languageOf(String? tag) {
  final language = tag?.trim().toLowerCase().split(RegExp('[-_]')).first;
  if (language == null || _unknown.contains(language)) return null;
  return _twoLetters[language] ?? language;
}

const _unknown = {'', 'und', 'unk', 'mis', 'mul', 'zxx', 'qaa'};

/// ISO 639-2 codes, both forms when there are two, and their ISO 639-1
/// code.
const _twoLetters = {
  'afr': 'af', 'alb': 'sq', 'amh': 'am', 'ara': 'ar', 'arm': 'hy', //
  'aze': 'az', 'baq': 'eu', 'bel': 'be', 'ben': 'bn', 'bos': 'bs',
  'bre': 'br', 'bul': 'bg', 'bur': 'my', 'cat': 'ca', 'ces': 'cs',
  'chi': 'zh', 'cos': 'co', 'cym': 'cy', 'cze': 'cs', 'dan': 'da',
  'deu': 'de', 'dut': 'nl', 'ell': 'el', 'eng': 'en', 'est': 'et',
  'eus': 'eu', 'fas': 'fa', 'fin': 'fi', 'fra': 'fr', 'fre': 'fr',
  'geo': 'ka', 'ger': 'de', 'gle': 'ga', 'glg': 'gl', 'gre': 'el',
  'hau': 'ha', 'heb': 'he', 'hin': 'hi', 'hrv': 'hr', 'hun': 'hu',
  'hye': 'hy', 'ibo': 'ig', 'ice': 'is', 'ind': 'id', 'isl': 'is',
  'ita': 'it', 'jpn': 'ja', 'kat': 'ka', 'kaz': 'kk', 'khm': 'km',
  'kor': 'ko', 'kur': 'ku', 'lao': 'lo', 'lav': 'lv', 'lit': 'lt',
  'ltz': 'lb', 'mac': 'mk', 'may': 'ms', 'mkd': 'mk', 'mlt': 'mt',
  'mon': 'mn', 'msa': 'ms', 'mya': 'my', 'nep': 'ne', 'nld': 'nl',
  'nno': 'nn', 'nob': 'nb', 'nor': 'no', 'oci': 'oc', 'pan': 'pa',
  'per': 'fa', 'pol': 'pl', 'por': 'pt', 'pus': 'ps', 'ron': 'ro',
  'rum': 'ro', 'rus': 'ru', 'sin': 'si', 'slk': 'sk', 'slo': 'sk',
  'slv': 'sl', 'som': 'so', 'spa': 'es', 'sqi': 'sq', 'srp': 'sr',
  'swa': 'sw', 'swe': 'sv', 'tam': 'ta', 'tat': 'tt', 'tel': 'te',
  'tgl': 'tl', 'tha': 'th', 'tur': 'tr', 'ukr': 'uk', 'urd': 'ur',
  'uzb': 'uz', 'vie': 'vi', 'wel': 'cy', 'xho': 'xh', 'yor': 'yo',
  'zho': 'zh', 'zul': 'zu',
};

/// The format of the picture from mpv's `video-params`, in JSON, with the
/// [codec] and [frameRate] of its track; null before the picture is known.
VideoFormat? videoOf(String json, {String? codec, double? frameRate}) {
  final params = jsonDecode(json);
  if (params is! Map<String, Object?>) return null;
  final width = params['dw'] ?? params['w'];
  final height = params['dh'] ?? params['h'];
  if (width is! int || height is! int || width <= 0 || height <= 0) {
    return null;
  }
  return VideoFormat(
    width: width,
    height: height,
    frameRate: frameRate,
    hdr: switch (params['gamma']) {
      'pq' => HdrFormat.hdr10,
      'hlg' => HdrFormat.hlg,
      _ => HdrFormat.none,
    },
    codec: codec,
  );
}

/// The lines of the subtitle mpv shows, from its `sub-text`.
List<String> linesOf(String text) => [
  for (final line in text.split('\n'))
    if (line.trim().isNotEmpty) line.trim(),
];

/// Whether [message] tells of a new request to the server, once it answered
/// the one before: curl says so as it opens each one (Windows), and FFmpeg
/// as a playlist opens its parts (macOS, where FFmpeg reads HTTP).
bool isRequest(MpvMessage message) =>
    (message.prefix == 'curl' && message.text.startsWith('Opening ')) ||
    (message.prefix.startsWith('ffmpeg') && _partOpened.hasMatch(message.text));

/// FFmpeg opens a part of a stream, such as a playlist of HLS or one of its
/// segments: `hls: Opening '<address>' for reading`.
final _partOpened = RegExp(r"^\w+: Opening '[^']*' for reading$");

/// The failure [message] tells of, if any: its kind only, never its text,
/// which may hold the address of the stream.
PlaybackFailure? failureOfMessage(MpvMessage message) {
  if (!_serious.contains(message.level)) return null;
  final text = message.text;
  if (_httpStatus.firstMatch(text) case final match?) {
    final status = int.parse(match[1]!);
    return switch (status) {
      404 || 410 => const PlaybackFailure.notFound(),
      >= 500 => PlaybackFailure.unreachable(detail: 'HTTP $status'),
      _ => PlaybackFailure.refused(status: status),
    };
  }
  if (_network.hasMatch(text)) return const PlaybackFailure.unreachable();
  if (_unplayable.hasMatch(text)) return const PlaybackFailure.unplayable();
  return null;
}

const _serious = {'fatal', 'error', 'warn'};

final _httpStatus = RegExp(r'HTTP error (\d{3})\b');

/// The connection failed, as curl, which reads HTTP, or FFmpeg's network
/// layers (`tcp:` and the like, which name themselves first) tell it.
final _network = RegExp(
  '^(tcp|udp|tls|rtp): |Connection to [^ ]+ failed'
  '|Error reading HTTP response|Failed to resolve hostname|Connection refused'
  // curl's words.
  '|Could not connect to server|Could not resolve (host|proxy)'
  '|Timeout was reached|Server returned nothing'
  '|SSL connect error|SSL peer certificate|SSL certificate problem'
  '|Connection timed out|Network is unreachable|No route to host',
  caseSensitive: false,
);

final _unplayable = RegExp(
  'Failed to recognize file format|No video or audio streams'
  '|Could not open codec|Failed to initialize a decoder'
  '|Invalid data found when processing input',
  caseSensitive: false,
);
