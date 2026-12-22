import 'package:flutter/widgets.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

/// The picture behind a title, on the whole screen, had through [picture]:
/// its [backdrop], else a scene made of its [poster], else none.
ImageProvider? backdropOf(
  Uri? backdrop, {
  required Uri? poster,
  required ImageProvider? Function(Uri?) picture,
}) {
  if (picture(backdrop) case final image?) return image;
  final image = picture(poster);
  return image == null ? null : PosterScene.backdrop(image);
}
