import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

/// How large subtitles of [size] are drawn.
SubtitleSize subtitleSizeOf(SubtitlesSize size) => switch (size) {
  SubtitlesSize.small => SubtitleSize.small,
  SubtitlesSize.medium => SubtitleSize.medium,
  SubtitlesSize.large => SubtitleSize.large,
};
