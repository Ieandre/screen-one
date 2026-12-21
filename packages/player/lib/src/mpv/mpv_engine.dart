import 'package:flutter/widgets.dart';
import 'package:screen_one_player/src/media_player.dart';

/// A message of mpv: `prefix` names the part that wrote it (`ffmpeg`,
/// `cplayer`…), `level` its weight (`error`, `warn`…).
///
/// Its `text` may hold the address of the stream: it is read, never kept.
typedef MpvMessage = ({String prefix, String level, String text});

/// What the player of computers uses of mpv: media_kit in the app, a
/// stand-in in the tests.
abstract interface class MpvEngine {
  /// mpv's messages, from warnings up: the failures are read in them.
  Stream<MpvMessage> get messages;

  /// Calls [listener] with the value of [property], as text, each time it
  /// may have changed. A property mpv cannot give, such as the position
  /// when nothing plays, is not passed on.
  Future<void> observe(String property, void Function(String value) listener);

  /// The value of [property] now, as text.
  Future<String> getProperty(String property);

  /// Sets [property] to [value], written as on mpv's command line.
  Future<void> setProperty(String property, String value);

  /// Runs an mpv command, such as `stop`; done once mpv has taken it.
  Future<void> command(List<String> arguments);

  /// The picture, laid out as [fit] says.
  Widget view(PictureFit fit);

  /// Frees mpv.
  Future<void> dispose();
}
