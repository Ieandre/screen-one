import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:screen_one_player/src/media_player.dart';
import 'package:screen_one_player/src/mpv/macos_graphics.dart';
import 'package:screen_one_player/src/mpv/mpv_engine.dart';

/// mpv through media_kit.
///
/// Only mpv's own interface is used, never media_kit's `open`: it writes
/// the addresses to a file on disk, and an address holds the credentials
/// of the source.
final class MediaKitEngine implements MpvEngine {
  /// Starts mpv, and the picture that shows it.
  factory() {
    MediaKit.ensureInitialized();
    final player = Player(
      configuration: const PlayerConfiguration(
        title: 'Screen One',
        // Down to `v`: curl tells each request it makes, which shows the
        // server answers while a stream opens (a few lines a second).
        logLevel: MPVLogLevel.v,
        // Only the network: a stream never reads a file of the computer.
        protocolWhitelist: [
          'tcp',
          'udp',
          'rtp',
          'tls',
          'http',
          'https',
          'crypto',
        ],
      ),
    );
    return MediaKitEngine._(
      player,
      VideoController(
        player,
        configuration: VideoControllerConfiguration(
          // On the graphics chip, unless a Mac has no OpenGL there.
          enableHardwareAcceleration:
              !Platform.isMacOS || macOSHasAcceleratedOpenGL(),
        ),
      ),
    );
  }

  new _(this._player, this._video);

  final Player _player;
  final VideoController _video;

  NativePlayer get _mpv => _player.platform! as NativePlayer;

  @override
  Stream<MpvMessage> get messages => _player.stream.log.map(
    (log) => (prefix: log.prefix, level: log.level, text: log.text),
  );

  @override
  Future<void> observe(String property, void Function(String value) listener) =>
      _mpv.observeProperty(property, (value) async => listener(value));

  @override
  Future<String> getProperty(String property) => _mpv.getProperty(property);

  @override
  Future<void> setProperty(String property, String value) =>
      _mpv.setProperty(property, value);

  @override
  Future<void> command(List<String> arguments) => _mpv.command(arguments);

  @override
  Widget view(PictureFit fit) => Video(
    controller: _video,
    fit: switch (fit) {
      PictureFit.original => BoxFit.contain,
      PictureFit.fill => BoxFit.cover,
      PictureFit.stretch => BoxFit.fill,
    },
    // No controls of media_kit: the app draws its own.
    controls: null,
    // Around the picture, what lies under it: the app paints the
    // background, as on Android, where the picture is under the app.
    fill: const Color(0x00000000),
    // The app draws the subtitles itself, in its own style.
    subtitleViewConfiguration: const SubtitleViewConfiguration(visible: false),
    // The app decides what happens when it goes to the background.
    pauseUponEnteringBackgroundMode: false,
  );

  @override
  Future<void> dispose() => _player.dispose();
}
