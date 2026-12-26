import 'package:flutter/foundation.dart';
import 'package:screen_one/titles/state/title_source.dart';
import 'package:screen_one_core/screen_one_core.dart';

/// Files with the same timings, the one to try first at the head.
typedef SubtitleGroup = List<OnlineSubtitle>;

/// Where a search of subtitles is.
enum OnlineSearch {
  /// Not asked yet.
  none,

  /// Waiting for the service.
  searching,

  /// The service answered.
  done,

  /// The service could not be asked.
  failed,
}

/// The subtitles found online for the video played, and those shown.
@immutable
final class OnlineSubtitles {
  /// Nothing searched, unless told.
  const new({
    this.search = OnlineSearch.none,
    this.found = const {},
    this.languages = const {},
    this.asking,
    this.fetching,
    this.shown,
    this.timeline,
  });

  /// The search in the language of the viewer.
  final OnlineSearch search;

  /// What was found, by language (ISO 639-1), in the order asked: that of
  /// the viewer first.
  final Map<String, List<SubtitleGroup>> found;

  /// The languages the service has for the title.
  final Set<String> languages;

  /// The other language being searched, if any.
  final String? asking;

  /// The subtitles being fetched, if any.
  final OnlineSubtitle? fetching;

  /// The subtitles shown, in place of those of the video.
  final OnlineSubtitle? shown;

  /// What [shown] says, and when.
  final SubtitleTimeline? timeline;

  /// The languages still to ask, among those the app offers.
  List<String> get others => [
    for (final language in trackLanguages)
      if (languages.contains(language) && !found.containsKey(language))
        language,
  ];

  /// The same, with what is given changed; [asking] and [fetching] end
  /// unless given again.
  OnlineSubtitles copyWith({
    OnlineSearch? search,
    Map<String, List<SubtitleGroup>>? found,
    Set<String>? languages,
    String? asking,
    OnlineSubtitle? fetching,
  }) => OnlineSubtitles(
    search: search ?? this.search,
    found: found ?? this.found,
    languages: languages ?? this.languages,
    asking: asking,
    fetching: fetching,
    shown: shown,
    timeline: timeline,
  );

  /// The same, with [subtitle] shown as [timeline] says; none of them when
  /// null. Nothing is fetched any more.
  OnlineSubtitles showing(
    OnlineSubtitle? subtitle,
    SubtitleTimeline? timeline,
  ) => OnlineSubtitles(
    search: search,
    found: found,
    languages: languages,
    shown: subtitle,
    timeline: timeline,
  );
}
