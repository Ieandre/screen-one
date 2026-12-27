import 'package:intl/intl.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/live/ui/live_text.dart';
import 'package:screen_one/titles/state/catalog_rows.dart';
import 'package:screen_one/titles/state/title_logic.dart';
import 'package:screen_one/titles/state/title_rows.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

/// What the pages of the movies and the series say.
extension TitleWording on AppLocalizations {
  /// The badges of a version: « 4K », « HDR », « FR ».
  List<String> badgesOf(VersionTags tags) => [
    if (tags.uhd) titleBadgeUhd,
    if (tags.hdr) titleBadgeHdr,
    ?_soundBadge(tags),
    ?_recordingBadge(tags.recording),
  ];

  /// The name of a version: « 4K HDR · FR »; « Version 2 », the [number]th
  /// version, when its tags say nothing.
  String versionName(VersionTags tags, {required int number}) {
    final quality = [
      if (tags.uhd) titleBadgeUhd,
      if (tags.hdr) titleBadgeHdr,
    ].join(' ');
    final name = [
      if (quality.isNotEmpty) quality,
      ?_soundBadge(tags),
      ?_recordingBadge(tags.recording),
    ].join(' · ');
    return name.isEmpty ? titleVersionNumbered(number) : name;
  }

  /// What a version holds, under its name: « Audio : Français ·
  /// Sous-titres : Français (incrustés) », and « Enregistrement en salle »
  /// for a copy filmed in a cinema.
  String versionDetail(VersionTags tags) {
    final audio = soundOf(tags);
    final subtitles = subtitlesOf(tags);
    return [
      if (audio != null) titleVersionAudio(audio),
      if (subtitles != null) titleVersionSubtitles(subtitles),
      if (tags.recording != RecordingQuality.normal) titleVersionRecorded,
    ].join(' · ');
  }

  /// The sound of a version: « Français », « Plusieurs langues »; null when
  /// it is not known.
  String? soundOf(VersionTags tags) => switch (tags.audio) {
    AudioVersion.dubbed => languageOf(tags.language),
    AudioVersion.multi => titleAudioMulti,
    AudioVersion.original || AudioVersion.subtitled => titleAudioOriginal,
  };

  /// The subtitles of a version: « Français (incrustés) »; null when the
  /// provider tells of none, though the file may hold some.
  String? subtitlesOf(VersionTags tags) {
    final language = languageOf(
      tags.subtitles ??
          (tags.audio == AudioVersion.subtitled ? tags.language : null),
    );
    if (language == null) return null;
    return tags.audio == AudioVersion.subtitled
        ? titleSubtitlesBurnedIn(language)
        : language;
  }

  String? _soundBadge(VersionTags tags) => switch (tags.audio) {
    AudioVersion.multi => titleBadgeMulti,
    AudioVersion.original => titleBadgeOriginal,
    AudioVersion.subtitled => titleBadgeSubtitled(
      (tags.subtitles ?? tags.language ?? '').toUpperCase(),
    ),
    // The language of the list, never « VF »: such a file often holds the
    // original sound too, and the provider does not tell.
    AudioVersion.dubbed => tags.language?.toUpperCase(),
  };

  String? _recordingBadge(RecordingQuality recording) => switch (recording) {
    RecordingQuality.normal => null,
    RecordingQuality.camera => titleBadgeCamera,
    RecordingQuality.telesync => titleBadgeTelesync,
  };

  /// The one rating of a card: that of IMDb when it has enough votes, else
  /// that of the metadata source (DECISIONS.md, point 6): « 8,3 ».
  String? ratingOf(TitleSummary? summary, ImdbRating? imdb) =>
      _scoreOf(imdb?.average, imdb?.votes) ??
      _scoreOf(summary?.voteAverage, summary?.voteCount);

  String? _scoreOf(double? average, int? votes) {
    if (average == null || (votes ?? 0) < minimumVotes) return null;
    return NumberFormat.decimalPatternDigits(
      locale: localeName,
      decimalDigits: 1,
    ).format(average);
  }

  /// Every rating known of a title, each in its own scale: no average is
  /// made of them (DECISIONS.md, point 6).
  List<TitleRating> ratingsOf(
    TitleSummary? summary, {
    ImdbRating? imdb,
    PressRatings press = const PressRatings(),
  }) => [
    if (_scoreOf(imdb?.average, imdb?.votes) case final score?)
      (brand: RatingBrand.imdb, name: titleRatingImdb, score: score),
    if (press.rottenTomatoes case final score?)
      (
        brand: score >= freshTomatoes
            ? RatingBrand.freshTomato
            : RatingBrand.rottenTomato,
        name: titleRatingRottenTomatoes,
        score: NumberFormat.percentPattern(localeName).format(score / 100),
      ),
    if (press.metacritic case final score?)
      (
        brand: RatingBrand.metacritic,
        name: titleRatingMetacritic,
        score: '$score',
      ),
    if (_scoreOf(summary?.voteAverage, summary?.voteCount) case final score?)
      (brand: RatingBrand.tmdb, name: titleRatingTmdb, score: score),
  ];

  /// The certification on its chip: « 12+ ».
  String? certificationChip(String? certification) =>
      switch (Certification.of(certification)) {
        MinimumAge(:final age) => titleCertificationAge(age),
        EveryAge() => titleCertificationEveryAge,
        OtherCertification(:final text) => text,
        null => null,
      };

  /// The certification in full: « Déconseillé aux moins de 12 ans ».
  String? certificationText(String? certification) =>
      switch (Certification.of(certification)) {
        MinimumAge(:final age) => titleCertificationMinimum(age),
        EveryAge() => titleCertificationEveryAge,
        OtherCertification(:final text) => text,
        null => null,
      };

  /// The line of details of a title: « 2026 · Aventure, Action · 2 h 52 ».
  String infoLine({
    int? year,
    List<String> genres = const [],
    Duration? runtime,
    int? seasons,
  }) => [
    if (year != null) '$year',
    if (genres.isNotEmpty) genres.take(3).join(', '),
    if (runtime != null && runtime > Duration.zero) durationOf(runtime),
    if (seasons != null && seasons > 0) titleSeasonCount(seasons),
  ].join(' · ');

  /// The name of [genre]: « Science-fiction ».
  String genreOf(Genre genre) => titleGenre(genre.name);

  /// The title of the row, and of the grid, of [genre] on the page of
  /// [kind]: « Action »; « Science-fiction et fantastique » for the series,
  /// as the metadata source puts them together.
  String genreRowOf(CatalogKind kind, Genre genre) =>
      kind == CatalogKind.series && genre == Genre.scienceFiction
      ? catalogSciFiFantasy
      : genreOf(genre);

  /// The title of the row of [theme] on the page of [kind], the day [day]
  /// (as [dayOf] counts): « Les incontournables », « Les années 90 ».
  String themeRowOf(CatalogKind kind, CatalogTheme theme, int day) =>
      switch (theme) {
        CatalogTheme.classics => catalogClassics,
        CatalogTheme.gems => catalogGems,
        CatalogTheme.french =>
          kind == CatalogKind.series
              ? catalogFrenchSeries
              : catalogFrenchMovies,
        CatalogTheme.korean => catalogKoreanSeries,
        CatalogTheme.anime => catalogAnime,
        CatalogTheme.decade => switch (decadeOn(day)) {
          final year when year < 2000 => catalogDecade('${year % 100}'),
          final year => catalogDecade('$year'),
        },
        CatalogTheme.uhd => catalogUhd,
      };

  /// Where [progress] resumes, after the progress bar of a banner:
  /// « S2 · É4 · Il reste 23 min » for an episode, « Il reste 38 min » for
  /// a movie.
  String resumeLabel(WatchProgress progress) => [
    if (progress.key.kind == CatalogKind.series)
      titleEpisodeShort(progress.key.season, progress.key.episode),
    remainingText(progress),
  ].where((part) => part.isNotEmpty).join(' · ');

  /// Where [title] resumes, after the progress bar of the banner: as
  /// [resumeLabel] says, or « S2 · É5 » for the next episode of a series.
  String rowResumeLabel(RowTitle title) => switch (title) {
    RowTitle(next: final next?) => titleEpisodeShort(next.season, next.episode),
    RowTitle(progress: final progress?) => resumeLabel(progress),
    _ => '',
  };

  /// What is left of [progress]: « Il reste 41 min »; nothing when its
  /// length is not known.
  String remainingText(WatchProgress progress) {
    final left = remainingOf(progress);
    if (left == null) return '';
    final minutes = (left.inSeconds / Duration.secondsPerMinute).ceil();
    return titleRemaining(durationOf(Duration(minutes: minutes)));
  }

  /// Where a series resumes: « S3 · É2 · Il reste 41 min ».
  String resumeDetail(ProviderEpisode episode, WatchProgress? progress) => [
    titleEpisodeShort(episode.season, episode.number),
    if (resumable(progress)) remainingText(progress!),
  ].where((part) => part.isNotEmpty).join(' · ');

  /// The tab of [season]: « Saison 3 », or the specials.
  String seasonName(int season) =>
      season == 0 ? titleSpecials : titleSeason(season);

  /// What the season shown holds: « 8 épisodes · 1 vu, 1 en cours ».
  String seasonInfo({
    required int episodes,
    required int watched,
    required int started,
  }) {
    if (episodes == 0) return '';
    if (watched >= episodes) {
      return [titleEpisodeCount(episodes), titleSeasonFinished].join(' · ');
    }
    final seen = [
      if (watched > 0) titleSeasonWatched(watched),
      if (started > 0) titleSeasonStarted(started),
    ].join(', ');
    return [titleEpisodeCount(episodes), if (seen.isNotEmpty) seen].join(' · ');
  }

  /// Above the title of an episode: « Épisode 2 · Il reste 41 min »,
  /// « Épisode 3 · 59 min ».
  String episodeLabel(int number, Duration? length, WatchProgress? progress) {
    final detail = resumable(progress)
        ? remainingText(progress!)
        : length == null || length <= Duration.zero
        ? ''
        : durationMinutes(length.inMinutes);
    return [titleEpisode(number), if (detail.isNotEmpty) detail].join(' · ');
  }

  /// The technical information of a version, as the provider gives it: its
  /// picture, its sound, its bit rate, its kind of file. Never its address.
  List<TitleInfoItem> techOf(MediaDetails media, {String? extension}) {
    final width = media.width;
    final height = media.height;
    final bitrate = media.bitrate;
    final video = [
      videoCodecName(_videoCodecs[media.videoCodec] ?? ''),
      if (width != null && height != null) liveTechSize(width, height),
    ].where((part) => part.isNotEmpty).join(' · ');
    final channels = media.audioChannels;
    final format = [
      audioCodecName(_audioCodecs[media.audioCodec] ?? ''),
      if (channels != null)
        switch (_audioLayouts[channels]) {
          final layout? => audioLayout(layout),
          null => audioChannels(channels),
        },
    ].where((part) => part.isNotEmpty).join(' ');
    final audio = [
      format,
      ?languageOf(media.audioLanguage),
    ].where((part) => part.isNotEmpty).join(' · ');
    return [
      if (video.isNotEmpty) (label: liveTechVideo, value: video),
      if (audio.isNotEmpty) (label: liveTechAudio, value: audio),
      if (bitrate != null && bitrate > 0)
        (
          label: titleTechBitrate,
          value: titleTechBitrateValue(
            (bitrate / _kilobitsPerMegabit * 10).round() / 10,
          ),
        ),
      if (extension != null && extension.isNotEmpty)
        (label: titleTechFormat, value: extension.toUpperCase()),
    ];
  }

  /// The sound of a version, with its channels when the provider says them:
  /// « Français 5.1 ».
  String? soundWithChannels(VersionTags tags, MediaDetails? media) {
    final sound = soundOf(tags);
    final channels = media?.audioChannels;
    if (sound == null || channels == null) return sound;
    final layout = switch (_audioLayouts[channels]) {
      final layout? => audioLayout(layout),
      null => audioChannels(channels),
    };
    return layout.isEmpty ? sound : '$sound $layout';
  }

  static const _kilobitsPerMegabit = 1000;

  /// The video codecs that [videoCodecName] names, by the names the
  /// provider gives.
  static const _videoCodecs = {
    'h264': 'avc',
    'avc': 'avc',
    'avc1': 'avc',
    'hevc': 'hevc',
    'h265': 'hevc',
    'hvc1': 'hevc',
    'hev1': 'hevc',
    'av1': 'av1',
    'vp9': 'vp9',
    'mpeg2video': 'mpeg2',
    'mpeg4': 'mpeg4',
  };

  /// The audio codecs that [audioCodecName] names, by the names the
  /// provider gives.
  static const _audioCodecs = {
    'aac': 'aac',
    'ac3': 'ac3',
    'eac3': 'eac3',
    'mp3': 'mp3',
    'mp2': 'mp2',
    'opus': 'opus',
    'dts': 'dts',
    'dca': 'dts',
    'truehd': 'truehd',
    'flac': 'flac',
  };

  /// The layouts that [audioLayout] names, by their number of channels.
  static const _audioLayouts = {
    1: 'mono',
    2: 'stereo',
    6: 'surround',
    8: 'wide',
  };
}
