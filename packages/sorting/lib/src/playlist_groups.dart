import 'package:screen_one_sorting/src/text.dart';

final RegExp _bracketCode = pattern(r'^\s*\[([A-Z]{2})\]\s*');
final RegExp _remarks = pattern(
  r'\s*\[(?:not 24/7|geo-?blocked)\]',
  ignoreCase: true,
);
final RegExp _smallPicture = pattern(
  r'\((?:240|360|404|432|480|540|576)[pi]\)',
  ignoreCase: true,
);

/// [name], an entry of a playlist, as providers would write it: its country
/// first (« FR| TF1 »), a known quality (« TF1 (576p) »), and without the
/// remarks that public lists add in square brackets.
String entryNameOfPlaylist(String name) => name
    .replaceFirstMapped(_bracketCode, (match) => '${match[1]}| ')
    .replaceAll(_remarks, '')
    .replaceAll(_smallPicture, 'SD');
