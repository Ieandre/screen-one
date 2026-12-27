import 'package:freezed_annotation/freezed_annotation.dart';

part 'clean_title.freezed.dart';
part 'clean_title.g.dart';

/// How the sound of a version is given.
enum AudioVersion {
  /// Dubbed in the language of the list (« VF » in a French list).
  dubbed,

  /// In the original language, without subtitles (« VO »).
  original,

  /// In the original language, with subtitles burnt in (« VOSTFR »).
  subtitled,

  /// Several audio tracks (« MULTI »).
  multi,
}

/// How the provider says a version was recorded.
enum RecordingQuality {
  /// A normal copy.
  normal,

  /// Filmed in a cinema (« CAM », « HDCAM »): poor picture and sound.
  camera,

  /// Recorded from a cinema's sound and picture feed (« TS », « HDTS »):
  /// poor quality.
  telesync,
}

/// What the name and the category of an entry say about its version.
@freezed
abstract class VersionTags with _$VersionTags {
  /// Creates the tags of a version.
  const factory({
    /// ISO 639-1 code of the language of the provider's list (`fr` for
    /// « FR| » or « `[FR]` »), `null` when the list has none or several.
    String? language,

    /// How the sound is given.
    @Default(AudioVersion.dubbed) AudioVersion audio,

    /// ISO 639-1 code of the language of the subtitles burnt in, for a
    /// subtitled version (`fr` for « VOSTFR », `en` for « VOSTENG »).
    String? subtitles,

    /// Whether the provider says the picture is 4K.
    @Default(false) bool uhd,

    /// Whether the provider says the picture is HDR.
    @Default(false) bool hdr,

    /// How the provider says it was recorded.
    @Default(RecordingQuality.normal) RecordingQuality recording,
  }) = _VersionTags;

  /// Reads the JSON written by [VersionTags.toJson].
  factory fromJson(Map<String, Object?> json) => _$VersionTagsFromJson(json);
}

/// The name of a movie or a series without the provider's tags.
@freezed
abstract class CleanTitle with _$CleanTitle {
  /// Creates a clean title.
  const factory({
    /// The title to show, without prefixes, tags or year
    /// (« `FR| Iron Man 3 - 2013 [VOSTFR]` » gives « Iron Man 3 »).
    required String title,

    /// The title reduced to its letters and digits, without accents, in
    /// lower case and separated by single spaces: to compare titles
    /// (« L'Odyssée » gives « l odyssee »).
    required String key,

    /// The year the name gives, if any.
    int? year,

    /// What the name and the category say about the version.
    @Default(VersionTags()) VersionTags tags,
  }) = _CleanTitle;
}

/// Orders the versions of a title, the best first: a normal copy before a
/// telesync, then a camera recording; 4K first; then dubbed or with several
/// tracks, then subtitled, then original.
int compareVersionTags(VersionTags a, VersionTags b) {
  final recording = _recordingRank(a).compareTo(_recordingRank(b));
  if (recording != 0) return recording;
  if (a.uhd != b.uhd) return a.uhd ? -1 : 1;
  return _audioRank(a).compareTo(_audioRank(b));
}

int _recordingRank(VersionTags tags) => switch (tags.recording) {
  RecordingQuality.normal => 0,
  RecordingQuality.telesync => 1,
  RecordingQuality.camera => 2,
};

int _audioRank(VersionTags tags) => switch (tags.audio) {
  AudioVersion.dubbed || AudioVersion.multi => 0,
  AudioVersion.subtitled => 1,
  AudioVersion.original => 2,
};
