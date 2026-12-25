import 'package:intl/intl.dart';
import 'package:screen_one/first_sorting/ui/channel_text.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/live/state/live_list.dart';
import 'package:screen_one/live/state/live_programs.dart';
import 'package:screen_one/live/state/live_session.dart';
import 'package:screen_one/live/ui/trouble_text.dart';
import 'package:screen_one/subscriptions/ui/source_text.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';
import 'package:screen_one_player/screen_one_player.dart';

/// What the banner says of the programme on air (`Direct.dc.html`).
typedef LiveProgramText = ({
  String time,
  String title,
  bool muted,
  String meta,
  List<String> badges,
});

/// What the live screens say: times, durations, programmes.
extension LiveWording on AppLocalizations {
  /// A programme longer than this runs around the clock.
  static const allDay = Duration(hours: 10);

  /// [time] on the device: « 21:47 ».
  String clockOf(DateTime time) =>
      DateFormat.Hm(localeName).format(time.toLocal());

  /// [duration], to the minute: « 42 min », « 1 h 05 ».
  String durationOf(Duration duration) {
    final minutes = duration.inMinutes;
    if (minutes < Duration.minutesPerHour) return durationMinutes(minutes);
    return durationHours(
      minutes ~/ Duration.minutesPerHour,
      '${minutes % Duration.minutesPerHour}'.padLeft(2, '0'),
    );
  }

  /// The name of [list]: « Mes chaînes ».
  String listName(LiveList list) => switch (list) {
    MineList() => liveListMine,
    RecentList() => liveListRecent,
    GenreList(:final genre, :final subgroup, :final others) => switch ((
      subgroup,
      others,
    )) {
      (final subgroup?, _) => genrePath(
        genreName(genre),
        subgroupName(subgroup),
      ),
      (null, true) => genrePath(genreName(genre), genreOther),
      (null, false) => genreName(genre),
    },
    ProviderList(:final name) => name,
  };

  /// When [program] runs: « 21:10 – 22:45 ».
  String timesOf(TimedProgram program) {
    final start = program.program.start;
    final end = program.end;
    if (end == null) return clockOf(start);
    if (end.difference(start) > allDay) return liveAllDay;
    return liveTimes(clockOf(start), clockOf(end));
  }

  /// How far [program] is at [now], from 0 to 1; null when it has no end,
  /// or runs around the clock.
  double? progressOf(TimedProgram? program, DateTime now) {
    final end = program?.end;
    if (program == null || end == null) return null;
    final start = program.program.start;
    final length = end.difference(start);
    if (length > allDay || length <= Duration.zero) return null;
    return (now.difference(start).inSeconds / length.inSeconds).clamp(0, 1);
  }

  /// What is left of [program] at [now]: « Il reste 58 min »; nothing when
  /// it has no [progressOf].
  String remainingOf(TimedProgram? program, DateTime now) {
    final end = program?.end;
    if (program == null || end == null) return '';
    if (progressOf(program, now) == null) return '';
    final length = end.difference(program.program.start);
    final minutes = (end.difference(now).inSeconds / Duration.secondsPerMinute)
        .ceil();
    return liveRemaining(
      durationOf(Duration(minutes: minutes.clamp(0, length.inMinutes))),
    );
  }

  /// What the banner says of [channel], showing [program], or what it
  /// announces without one.
  LiveProgramText programOf(SortedChannel channel, TimedProgram? program) {
    if (program != null) {
      final guide = program.program;
      final year = guide.year;
      return (
        time: timesOf(program),
        title: guide.title,
        muted: false,
        meta:
            guide.subtitle ??
            [
              ?guide.categories.firstOrNull,
              if (year != null) '$year',
            ].join(' · '),
        badges: [?guide.rating, if (guide.isNew) liveNew],
      );
    }
    final event = channel.event;
    if (channel.genre == ChannelGenre.events) {
      if (event == null) {
        return (
          time: liveEventChannel,
          title: liveNoEvent,
          muted: true,
          meta: '',
          badges: const [],
        );
      }
      final start = event.start;
      final competition = event.competition;
      return (
        time: competition == null
            ? liveNotStarted
            : liveEventNotStarted(competition),
        title: start == null
            ? event.title
            : liveEventSoon(clockOf(start), event.title),
        muted: false,
        meta: '',
        badges: const [],
      );
    }
    return (
      time: liveNoGuideLine,
      title: liveNoGuide,
      muted: true,
      meta: '',
      badges: const [],
    );
  }

  /// Under the logo of the channel of [live]: its number in « Mes
  /// chaînes », or where it is sorted; with its country when it is not one
  /// of [countries].
  String placeOf(LiveChannel live, Set<String> countries) {
    final (:channel, :number) = live;
    final place = number == null ? channelPath(channel) : liveNumber(number);
    return countries.contains(channel.country)
        ? place
        : liveWithCountry(place, channel.country);
  }

  /// What a [notice] tells; null when it tells nothing.
  String? noticeOf(LiveNotice notice) => switch (notice) {
    VersionSwitched(:final from, :final to, manual: false) =>
      liveVersionSwitched(versionName(from), versionName(to)),
    VersionSwitched(:final from, :final to, manual: true) =>
      liveVersionReplaced(versionName(from), versionName(to)),
    VersionChosen(version: null) => liveVersionAuto,
    VersionChosen(:final version?) => liveVersionManual(versionName(version)),
    SingleVersion() => liveVersionSingle,
    NumberMissing(:final number) => liveNumberMissing(number),
    TroubleRemains() || TroubleEnded() => troubleNoticeOf(notice),
  };

  /// The name of [version]: « FHD », « Secours ».
  String versionName(ChannelVersion version) =>
      version.backup ? qualityBackup : qualityName(version.quality);

  /// The names of [versions], numbered when two have the same: « HD 1 »,
  /// « HD 2 ».
  List<String> versionNames(List<ChannelVersion> versions) {
    final names = [for (final version in versions) versionName(version)];
    final counts = <String, int>{};
    for (final name in names) {
      counts[name] = (counts[name] ?? 0) + 1;
    }
    final numbers = <String, int>{};
    return [
      for (final name in names)
        if (counts[name]! > 1)
          liveVersionNumbered(name, numbers[name] = (numbers[name] ?? 0) + 1)
        else
          name,
    ];
  }

  /// How [fit] fills the screen: « Remplir l’écran ».
  String pictureFitName(PictureFit fit) => switch (fit) {
    PictureFit.original => livePictureOriginal,
    PictureFit.fill => livePictureFill,
    PictureFit.stretch => livePictureStretch,
  };

  /// The name of the language of ISO 639 [code] (`fr`, `fre`, `fr-CA`):
  /// « Français »; null when it is not known.
  String? languageOf(String? code) {
    if (code == null) return null;
    final base = code.split(RegExp('[-_]')).first.toLowerCase();
    final name = trackLanguage(_languageCodes[base] ?? base);
    return name.isEmpty ? null : name;
  }

  /// The name of [track], the [number]th of its kind: its language, else
  /// the name the stream gives it, else its number; then what it is, when
  /// it is special: « Français (audiodescription) ».
  String trackName(MediaTrack track, {required int number}) {
    final label = track.label?.trim();
    final name =
        languageOf(track.language) ??
        (label == null || label.isEmpty ? null : label) ??
        trackNumbered(number);
    if (track.isAudioDescription) {
      return trackVariant(name, trackAudioDescription);
    }
    if (track.isForced) return trackVariant(name, trackForced);
    return name;
  }

  /// The name of the track selected among [tracks]; null when none is.
  String? selectedTrackName(List<MediaTrack> tracks) {
    for (final (index, track) in tracks.indexed) {
      if (track.isSelected) return trackName(track, number: index + 1);
    }
    return null;
  }

  /// The technical information of the stream of [tuning], as [playback]
  /// tells it: the version, the picture, the sound, the data received
  /// ahead, and the kind of [source]. Never its address.
  List<LiveTechLine> techOf(
    LiveTuning tuning,
    PlaybackState playback,
    Subscription? source,
  ) {
    final versions = tuning.channel.channel.versions;
    final version = versionNames(versions)[tuning.version];
    final position = tuning.version + 1;
    final video = playback.video;
    final audio = playback.audioTracks.indexed
        .where((track) => track.$2.isSelected)
        .firstOrNull;
    final buffered =
        playback.buffered.inMilliseconds / Duration.millisecondsPerSecond;
    return [
      (
        label: liveTechVersion,
        value: tuning.manual
            ? liveTechVersionManual(version, position, versions.length)
            : liveTechVersionAuto(version, position, versions.length),
      ),
      if (video != null) (label: liveTechVideo, value: videoText(video)),
      if (audio case (final index, final track))
        (label: liveTechAudio, value: audioText(track, number: index + 1)),
      (label: liveTechBuffer, value: liveTechSeconds(buffered)),
      (label: liveTechSource, value: sourceKindOf(source)),
    ];
  }

  /// What a picture is made of: « H.264 · 1920×1080 · 50 i/s · HDR10 ».
  String videoText(VideoFormat video) {
    final frameRate = video.frameRate;
    return [
      videoCodecName(_videoCodecs[video.codec] ?? ''),
      liveTechSize(video.width, video.height),
      if (frameRate != null && frameRate > 0) liveTechFrameRate(frameRate),
      hdrName(video.hdr.name),
    ].where((part) => part.isNotEmpty).join(' · ');
  }

  /// What an audio track is made of: « AAC 2.0 · Français ».
  String audioText(MediaTrack track, {required int number}) => [
    audioFormatOf(track),
    trackName(track, number: number),
  ].where((part) => part.isNotEmpty).join(' · ');

  /// The format of an audio track: « Dolby Digital 5.1 »; empty when the
  /// stream does not tell.
  String audioFormatOf(MediaTrack track) {
    final channels = track.channels;
    final layout = switch (channels) {
      null => '',
      _ => switch (_audioLayouts[channels]) {
        final layout? => audioLayout(layout),
        null => audioChannels(channels),
      },
    };
    return [
      audioCodecName(_audioCodecs[track.codec] ?? ''),
      layout,
    ].where((part) => part.isNotEmpty).join(' ');
  }

  /// ISO 639-2 codes, and the other codes of Norwegian, by the ISO 639-1
  /// code that [trackLanguage] names.
  static const _languageCodes = {
    'fre': 'fr',
    'fra': 'fr',
    'eng': 'en',
    'ger': 'de',
    'deu': 'de',
    'spa': 'es',
    'ita': 'it',
    'por': 'pt',
    'dut': 'nl',
    'nld': 'nl',
    'ltz': 'lb',
    'ara': 'ar',
    'tur': 'tr',
    'pol': 'pl',
    'rus': 'ru',
    'rum': 'ro',
    'ron': 'ro',
    'gre': 'el',
    'ell': 'el',
    'swe': 'sv',
    'dan': 'da',
    'nor': 'no',
    'nob': 'no',
    'nno': 'no',
    'nb': 'no',
    'nn': 'no',
    'fin': 'fi',
    'jpn': 'ja',
    'chi': 'zh',
    'zho': 'zh',
    'kor': 'ko',
    'hin': 'hi',
    'heb': 'he',
    'hun': 'hu',
    'cze': 'cs',
    'ces': 'cs',
    'ukr': 'uk',
    'per': 'fa',
    'fas': 'fa',
    'alb': 'sq',
    'sqi': 'sq',
    'hrv': 'hr',
    'srp': 'sr',
    'bul': 'bg',
    'cat': 'ca',
  };

  /// The video codecs that [videoCodecName] names, by their MIME type.
  static const _videoCodecs = {
    'video/avc': 'avc',
    'video/hevc': 'hevc',
    'video/av01': 'av1',
    'video/x-vnd.on2.vp9': 'vp9',
    'video/mpeg2': 'mpeg2',
    'video/mp4v-es': 'mpeg4',
    'video/dolby-vision': 'dolbyVision',
  };

  /// The audio codecs that [audioCodecName] names, by their MIME type.
  static const _audioCodecs = {
    'audio/mp4a-latm': 'aac',
    'audio/ac3': 'ac3',
    'audio/eac3': 'eac3',
    'audio/eac3-joc': 'eac3',
    'audio/ac4': 'ac4',
    'audio/mpeg': 'mp3',
    'audio/mpeg-L2': 'mp2',
    'audio/opus': 'opus',
    'audio/vnd.dts': 'dts',
    'audio/vnd.dts.hd': 'dts',
    'audio/true-hd': 'truehd',
    'audio/flac': 'flac',
  };

  /// The layouts that [audioLayout] names, by their number of channels.
  static const _audioLayouts = {
    1: 'mono',
    2: 'stereo',
    6: 'surround',
    8: 'wide',
  };
}
