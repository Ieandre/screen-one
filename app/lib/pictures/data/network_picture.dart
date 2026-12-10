import 'dart:async';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:screen_one/pictures/data/picture_cache.dart';

/// A picture of the web, a logo or a poster, had through the cache of the
/// app: downloaded once, then read from the disk.
///
/// Decoded at the size it is shown when wrapped in a [ResizeImage], as the
/// components of the design system do.
@immutable
final class NetworkPicture extends ImageProvider<NetworkPicture> {
  /// The picture of [url], had through the cache of the app.
  const new(this.url, {required this._cache});

  /// Its address.
  final Uri url;

  final Future<PictureCache> _cache;

  @override
  Future<NetworkPicture> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(
    NetworkPicture key,
    ImageDecoderCallback decode,
  ) => MultiFrameImageStreamCompleter(codec: _decode(decode), scale: 1);

  Future<Codec> _decode(ImageDecoderCallback decode) async {
    final bytes = await (await _cache).bytes(url);
    final codec = await decode(await ImmutableBuffer.fromUint8List(bytes));
    return codec;
  }

  @override
  bool operator ==(Object other) => other is NetworkPicture && other.url == url;

  @override
  int get hashCode => url.hashCode;

  /// Without its address: it may name the provider's server, and this is
  /// shown in error reports.
  @override
  String toString() => 'NetworkPicture';
}
