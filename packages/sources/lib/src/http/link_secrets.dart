import 'package:screen_one_core/screen_one_core.dart';

/// Query parameters whose values are never credentials.
const _plainParameters = {'type', 'output', 'format', 'action'};

/// Folder names common to every provider, which are never credentials.
const _plainFolders = {
  'epg',
  'get',
  'iptv',
  'list',
  'lists',
  'live',
  'm3u',
  'movie',
  'movies',
  'playlist',
  'playlists',
  'series',
  'xmltv',
};

/// Registers in [redactor] the parts of [link] where providers put the
/// credentials: the server, the user info, the query values and the folders
/// of the path (`/<user>/<token>/playlist.m3u`).
///
/// Values shorter than 3 characters are left out, as they would hide too
/// much: the redactor still hides them inside addresses.
void addLinkSecrets(Redactor redactor, Uri link) {
  void add(String value) {
    if (value.length >= 3) redactor.addSecret(value);
  }

  add(link.host);
  link.userInfo.split(':').forEach(add);
  link.queryParametersAll.forEach((name, values) {
    if (!_plainParameters.contains(name.toLowerCase())) values.forEach(add);
  });
  final folders = link.path.split('/').where((s) => s.isNotEmpty).toList();
  if (folders.isNotEmpty) folders.removeLast(); // The file name.
  folders
      .where((folder) => !_plainFolders.contains(folder.toLowerCase()))
      .forEach(add);
}
