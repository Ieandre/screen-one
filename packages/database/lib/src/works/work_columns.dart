import 'dart:convert';

import 'package:screen_one_core/screen_one_core.dart';

/// [versions] as `Works.versions` keeps them: what the page of a title
/// reads of each, its number, extension and tags, in a JSON list each,
/// without names nor default values. The catalog keeps the rest.
///
/// A work holds up to dozens of versions, and the catalog over a hundred
/// thousand works: written as objects, they took 55 MB on a device.
String encodeVersions(List<WorkVersion> versions) => jsonEncode([
  for (final version in versions)
    [
      version.id,
      version.extension,
      version.tags.language,
      if (version.tags.audio == AudioVersion.dubbed)
        null
      else
        version.tags.audio.name,
      version.tags.subtitles,
      if (version.tags.uhd) 1 else 0,
      if (version.tags.hdr) 1 else 0,
      if (version.tags.recording == RecordingQuality.normal)
        null
      else
        version.tags.recording.name,
    ],
]);

/// The versions written by [encodeVersions].
List<WorkVersion> decodeVersions(String text) => [
  for (final version in jsonDecode(text) as List<Object?>)
    _decodeVersion(version),
];

WorkVersion _decodeVersion(Object? version) => switch (version) {
  [
    final int id,
    final String? extension,
    final String? language,
    final String? audio,
    final String? subtitles,
    final int uhd,
    final int hdr,
    final String? recording,
  ] =>
    WorkVersion(
      id: id,
      extension: extension,
      tags: VersionTags(
        language: language,
        audio: audio == null
            ? AudioVersion.dubbed
            : AudioVersion.values.byName(audio),
        subtitles: subtitles,
        uhd: uhd == 1,
        hdr: hdr == 1,
        recording: recording == null
            ? RecordingQuality.normal
            : RecordingQuality.values.byName(recording),
      ),
    ),
  _ => throw const FormatException('A version of a work cannot be read'),
};

/// [names], each between commas (`,fr,en,`): one is found with
/// `LIKE '%,fr,%'`.
String joinNames(Iterable<String> names) =>
    names.isEmpty ? ',' : ',${names.join(',')},';

/// The names joined by [joinNames].
Set<String> splitNames(String text) => {
  for (final name in text.split(','))
    if (name.isNotEmpty) name,
};

/// The genres joined by [joinNames]; unknown names are skipped.
Set<Genre> genresOf(String text) => {
  for (final name in splitNames(text)) ?Genre.values.asNameMap()[name],
};
