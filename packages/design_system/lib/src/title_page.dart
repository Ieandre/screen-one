import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:screen_one_design_system/src/badges.dart';
import 'package:screen_one_design_system/src/colors.dart';
import 'package:screen_one_design_system/src/design_canvas.dart';
import 'package:screen_one_design_system/src/effects.dart';
import 'package:screen_one_design_system/src/glass.dart';
import 'package:screen_one_design_system/src/icons/icons.dart';
import 'package:screen_one_design_system/src/missing_pictures.dart';
import 'package:screen_one_design_system/src/pictures.dart';
import 'package:screen_one_design_system/src/pointer.dart';
import 'package:screen_one_design_system/src/ratings.dart';
import 'package:screen_one_design_system/src/selectable.dart';
import 'package:screen_one_design_system/src/shapes.dart';
import 'package:screen_one_design_system/src/skeleton.dart';
import 'package:screen_one_design_system/src/text.dart';

/// The page of a movie or of a series (`FicheFilm.dc.html`,
/// `FicheSerie.dc.html`): its header over its backdrop, then, further down,
/// the seasons and the episodes of a series, the cast, the similar titles
/// of a movie, and the information.
abstract final class TitlePageMetrics {
  /// From the left of the screen to the header and the sections.
  static const double left = ScreenOneSpace.screenMargin;

  /// From the top of the screen to the header.
  static const headerTop = 130.0;

  /// The room of the logo of the title, in the header.
  static const logo = Size(1040, 160);

  /// The area of the logo in the header, so that a wide logo and a square
  /// one weigh the same.
  static const logoArea = 88000.0;

  /// Between the logo and the tagline.
  static const taglineGap = 24.0;

  /// Between the tagline and the line of details.
  static const infoAfterTagline = 22.0;

  /// Between the logo and the line of details, without a tagline.
  static const infoGap = 24.0;

  /// The height of the line of details.
  static const infoHeight = 36.0;

  /// Between the parts of the line of details.
  static const infoSpacing = 14.0;

  /// Between the line of details and the ratings.
  static const ratingsGap = 16.0;

  /// Between the ratings, or the line of details, and the summary.
  static const overviewGap = 24.0;

  /// The width of the summary.
  static const overviewWidth = 880.0;

  /// The height of the summary: three lines, so that the buttons never
  /// move.
  static const overviewHeight = 108.0;

  /// Between the summary and the buttons.
  static const buttonsGap = 44.0;

  /// Between two buttons.
  static const buttonGap = 20.0;

  /// The height of the buttons.
  static const buttonsHeight = 80.0;

  /// From the top of the screen to the small logo, once the page went down.
  static const compactLogoTop = 84.0;

  /// The room of the small logo.
  static const compactLogo = Size(480, 60);

  /// The area of the small logo.
  static const compactLogoArea = 16000.0;

  /// How far below its place the small logo starts.
  static const compactLogoRise = 12.0;

  /// From the top of the page to the tabs of the seasons.
  static const seasonsTop = 790.0;

  /// From the top of the page to the episodes.
  static const episodesTop = 880.0;

  /// From the top of the page to the cast: of a movie, of a series.
  static const movieCastTop = 850.0;

  /// See [movieCastTop].
  static const seriesCastTop = 1340.0;

  /// From the top of the page to the similar titles of a movie.
  static const similarTop = 1180.0;

  /// From the top of the page to the information: of a movie, of a series.
  static const movieInfoTop = 1550.0;

  /// See [movieInfoTop].
  static const seriesInfoTop = 1670.0;

  /// How far up the page goes, to show the cast of a movie.
  static const movieCastShift = 600.0;

  /// How far up the page goes, to show the similar titles of a movie.
  static const similarShift = 790.0;

  /// How far up the page goes, to show the seasons and the episodes.
  static const episodesShift = 580.0;

  /// How far up the page goes, to show the cast of a series.
  static const seriesCastShift = 1000.0;

  /// How dark the backdrop gets, once the page went down.
  static const dimmed = 0.6;

  /// How much a section shows when the one next to it is in use.
  static const nearShown = 0.45;

  /// How much the cast of a movie shows under its header.
  static const movieCastPeek = 0.5;

  /// How much the tabs and the episodes of a series show under its header.
  static const tabsPeek = 0.7;

  /// See [tabsPeek].
  static const episodesPeek = 0.55;

  /// Between the title of a section and what it holds.
  static const sectionGap = 24.0;

  /// From one episode to the next.
  static const double episodeStep = EpisodeCard.width + 28;

  /// From one member of the cast to the next.
  static const double castStep = CastCard.width + 40;

  /// The members of the cast shown before the row slides.
  static const castInView = 6;

  /// From one similar title to the next.
  static const similarStep = 476.0;

  /// The size of a similar title.
  static const similarCard = Size(448, 252);

  /// The most tabs of seasons shown at once.
  static const tabsInView = 8;

  /// Between two tabs of seasons.
  static const tabGap = 12.0;

  /// Between the tabs and what the season holds.
  static const seasonInfoGap = 18.0;

  /// The width of a column of the information.
  static const infoColumn = 400.0;

  /// Between the columns and the lines of the information.
  static const infoGridGap = 26.0;

  /// From the bottom of the screen to a notification.
  static const notificationBottom = 72.0;
}

/// How the page of a title moves (`FicheFilm.dc.html`).
abstract final class TitlePageMotion {
  /// The page going up or down, and the backdrop getting darker or
  /// clearer, with [ScreenOneMotion.curve].
  static const slide = Duration(milliseconds: 640);

  /// A section fading in or out, with [ScreenOneMotion.ease].
  static const fade = Duration(milliseconds: 420);

  /// The small logo moving into place, with [ScreenOneMotion.curve].
  static const compactLogo = Duration(milliseconds: 520);

  /// A row sliding left or right, with [ScreenOneMotion.curve].
  static const row = Duration(milliseconds: 560);

  /// A member of the cast or an episode growing, with
  /// [ScreenOneMotion.curve].
  static const grow = Duration(milliseconds: 420);

  /// The play sign of an episode appearing, with [ScreenOneMotion.ease].
  static const playSign = Duration(milliseconds: 320);
}

/// Text of the page of a title.
abstract final class ScreenOneTitlePageText {
  static const _package = 'screen_one_design_system';

  /// The tagline, in champagne: « Défiez les dieux. ».
  static const tagline = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.titles,
    fontWeight: FontWeight.w600,
    fontSize: 26,
    height: 32 / 26,
    letterSpacing: 26 * 0.01,
    color: ScreenOneColors.champagne,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// The summary, on three lines.
  static const overview = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w400,
    fontSize: 23,
    height: 36 / 23,
    color: Color(0xFFD4D4D8),
    shadows: [
      Shadow(color: Color(0x8C000000), offset: Offset(0, 2), blurRadius: 14),
    ],
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// The certification, on its chip: « 12+ ».
  static const certification = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w700,
    fontSize: 17,
    height: 21 / 17,
    color: ScreenOneColors.text,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// The name of a member of the cast.
  static const castName = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w600,
    fontSize: 21,
    height: 28 / 21,
    color: ScreenOneColors.text,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// The character a member of the cast plays.
  static const castRole = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w400,
    fontSize: 18,
    height: 24 / 18,
    color: Color(0x85F5F5F7),
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// The summary of an episode, on three lines.
  static const episodeOverview = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w400,
    fontSize: 19,
    height: 28 / 19,
    color: ScreenOneColors.textMenu,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// What a season holds, beside its tabs: « 8 épisodes · 1 vu ».
  static const seasonInfo = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w400,
    fontSize: 20,
    height: 26 / 20,
    color: Color(0x94F5F5F7),
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// The name of a line of the information: « Genres ».
  static const infoLabel = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w600,
    fontSize: 18,
    height: 22 / 18,
    color: Color(0x75F5F5F7),
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// What a line of the information says.
  static const infoValue = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w400,
    fontSize: 21,
    height: 30 / 21,
    color: Color(0xFFE4E4E7),
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// The title of a panel of the page: « Versions ».
  static const panelTitle = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.titles,
    fontWeight: FontWeight.w600,
    fontSize: 42,
    height: 50 / 42,
    letterSpacing: 42 * -0.02,
    color: ScreenOneColors.text,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// The label of a row of a panel: « 4K HDR · FR ».
  static const panelLabel = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w600,
    fontSize: 25,
    height: 32 / 25,
    color: ScreenOneColors.text,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// Under the label of a row of a panel: « Audio : français 5.1 ».
  static const panelSub = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w400,
    fontSize: 19,
    height: 26 / 19,
    color: Color(0x94F5F5F7),
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// The chip beside the label of a row of a panel: « Recommandée ».
  static const panelChip = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w600,
    fontSize: 17,
    height: 20 / 17,
    color: ScreenOneColors.onSelection,
    leadingDistribution: TextLeadingDistribution.even,
  );
}

/// Where the selection is on the page of a title: it says how far down the
/// page went, and which sections show.
enum TitlePageZone {
  /// The buttons of the header: the page is at the top.
  buttons,

  /// The tabs of the seasons of a series.
  seasons,

  /// The episodes of a series.
  episodes,

  /// The cast; under it, for a series, the information.
  cast,

  /// The similar titles of a movie, and the information under them.
  similar,
}

/// The page of a title, laid out: [backdrop] on the whole screen, [header]
/// at the top, the sections further down. The page goes up as the selection
/// goes down, the backdrop gets darker, and [compactLogo] stays at the top
/// left.
///
/// Only the sections near [zone] show: a section that shows little keeps
/// its place, dimmed. Each section is drawn on its own: a selection that
/// moves in one of them redraws it alone.
class TitlePageLayout extends StatelessWidget {
  /// The page of a movie, or of a series when [series], at [zone].
  const new({
    required this.zone,
    required this.series,
    required this.backdrop,
    required this.compactLogo,
    required this.header,
    this.seasons,
    this.episodes,
    this.cast,
    this.similar,
    this.info,
    this.panel,
    this.notification,
    super.key,
  });

  /// Where the selection is.
  final TitlePageZone zone;

  /// The page of a series: its sections are not those of a movie.
  final bool series;

  /// On the whole screen, under everything: a `TitleBackdrop`.
  final Widget backdrop;

  /// The small logo, at the top left once the page went down.
  final Widget compactLogo;

  /// The header: a [TitleHeader].
  final Widget header;

  /// The tabs of the seasons of a series: [SeasonTabs].
  final Widget? seasons;

  /// The episodes of the season shown: [TitleRow] of [EpisodeCard]s.
  final Widget? episodes;

  /// The cast: a [TitleSection] of [CastCard]s.
  final Widget? cast;

  /// The similar titles of a movie: a [TitleSection] of cards.
  final Widget? similar;

  /// The information: a [TitleSection] of a [TitleInfoGrid].
  final Widget? info;

  /// Over everything: a `SlidingPanel`.
  final Widget? panel;

  /// At the bottom, over the page: a `NotificationToast`.
  final Widget? notification;

  double _shiftOf(TitlePageZone zone) => switch (zone) {
    TitlePageZone.buttons => 0,
    TitlePageZone.seasons ||
    TitlePageZone.episodes => TitlePageMetrics.episodesShift,
    TitlePageZone.cast =>
      series
          ? TitlePageMetrics.seriesCastShift
          : TitlePageMetrics.movieCastShift,
    TitlePageZone.similar => TitlePageMetrics.similarShift,
  };

  /// How much of a section must fit in the screen for it to show there.
  static const _sectionPeek = 280.0;

  /// Where the page stops as it scrolls: the first zone of each place.
  List<TitlePageZone> get _stops => [
    TitlePageZone.buttons,
    if (series && (seasons != null || episodes != null)) TitlePageZone.seasons,
    if (cast != null) TitlePageZone.cast,
    if (similar != null) TitlePageZone.similar,
  ];

  @override
  Widget build(BuildContext context) {
    final stops = _stops;
    final stop = stops.indexWhere((stop) => _shiftOf(stop) == _shiftOf(zone));
    return ItemScroll(
      wanted: max(0, stop),
      most: stops.length - 1,
      builder: (context, at) => _pageAt(context, stops[at]),
    );
  }

  /// The page, scrolled to [zone].
  Widget _pageAt(BuildContext context, TitlePageZone zone) {
    final height = MediaQuery.sizeOf(context).height;
    // In a window taller than 16:9, what fits under the zone shows too.
    double shownIn(double top, double shown) {
      if (height <= DesignCanvas.height) return shown;
      final place = top - _shiftOf(zone);
      return place >= 0 && place + _sectionPeek <= height ? 1 : shown;
    }

    final top = zone == TitlePageZone.buttons;
    final nearEpisodes =
        zone == TitlePageZone.seasons || zone == TitlePageZone.episodes;
    final seasons = this.seasons;
    final episodes = this.episodes;
    final cast = this.cast;
    final similar = this.similar;
    final info = this.info;
    final panel = this.panel;
    final notification = this.notification;
    final castShown = series
        ? switch (zone) {
            TitlePageZone.cast => 1.0,
            TitlePageZone.seasons ||
            TitlePageZone.episodes => TitlePageMetrics.nearShown,
            _ => 0.0,
          }
        : switch (zone) {
            TitlePageZone.cast => 1.0,
            TitlePageZone.buttons => TitlePageMetrics.movieCastPeek,
            _ => 0.0,
          };
    return Stack(
      fit: StackFit.expand,
      children: [
        backdrop,
        IgnorePointer(
          child: AnimatedOpacity(
            opacity: top ? 0 : TitlePageMetrics.dimmed,
            duration: TitlePageMotion.slide,
            curve: ScreenOneMotion.ease,
            child: const ColoredBox(color: ScreenOneColors.background),
          ),
        ),
        TweenAnimationBuilder<double>(
          tween: Tween(end: -_shiftOf(zone)),
          duration: TitlePageMotion.slide,
          curve: ScreenOneMotion.curve,
          builder: (context, shift, page) =>
              Transform.translate(offset: Offset(0, shift), child: page),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: TitlePageMetrics.left,
                top: TitlePageMetrics.headerTop,
                child: _Section(shown: top ? 1 : 0, child: header),
              ),
              if (seasons != null)
                Positioned(
                  left: TitlePageMetrics.left,
                  top: TitlePageMetrics.seasonsTop,
                  child: _Section(
                    shown: shownIn(TitlePageMetrics.seasonsTop, switch (zone) {
                      TitlePageZone.buttons => TitlePageMetrics.tabsPeek,
                      TitlePageZone.seasons || TitlePageZone.episodes => 1,
                      _ => 0,
                    }),
                    child: seasons,
                  ),
                ),
              if (episodes != null)
                Positioned(
                  left: TitlePageMetrics.left,
                  top: TitlePageMetrics.episodesTop,
                  child: _Section(
                    shown: shownIn(
                      TitlePageMetrics.episodesTop,
                      top
                          ? TitlePageMetrics.episodesPeek
                          : nearEpisodes
                          ? 1
                          : 0,
                    ),
                    child: episodes,
                  ),
                ),
              if (cast != null)
                Positioned(
                  left: TitlePageMetrics.left,
                  top: series
                      ? TitlePageMetrics.seriesCastTop
                      : TitlePageMetrics.movieCastTop,
                  child: _Section(
                    shown: shownIn(
                      series
                          ? TitlePageMetrics.seriesCastTop
                          : TitlePageMetrics.movieCastTop,
                      castShown,
                    ),
                    child: cast,
                  ),
                ),
              if (similar != null)
                Positioned(
                  left: TitlePageMetrics.left,
                  top: TitlePageMetrics.similarTop,
                  child: _Section(
                    shown: shownIn(TitlePageMetrics.similarTop, switch (zone) {
                      TitlePageZone.similar => 1,
                      TitlePageZone.cast => TitlePageMetrics.nearShown,
                      _ => 0,
                    }),
                    child: similar,
                  ),
                ),
              if (info != null)
                Positioned(
                  left: TitlePageMetrics.left,
                  top: series
                      ? TitlePageMetrics.seriesInfoTop
                      : TitlePageMetrics.movieInfoTop,
                  child: _Section(
                    shown: shownIn(
                      series
                          ? TitlePageMetrics.seriesInfoTop
                          : TitlePageMetrics.movieInfoTop,
                      zone ==
                              (series
                                  ? TitlePageZone.cast
                                  : TitlePageZone.similar)
                          ? 1
                          : 0,
                    ),
                    child: info,
                  ),
                ),
            ],
          ),
        ),
        Positioned(
          left: TitlePageMetrics.left,
          top: TitlePageMetrics.compactLogoTop,
          height: TitlePageMetrics.compactLogo.height,
          child: IgnorePointer(
            child: AnimatedOpacity(
              opacity: top ? 0 : 1,
              duration: TitlePageMotion.fade,
              curve: ScreenOneMotion.ease,
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: top ? TitlePageMetrics.compactLogoRise : 0),
                duration: TitlePageMotion.compactLogo,
                curve: ScreenOneMotion.curve,
                builder: (context, rise, logo) =>
                    Transform.translate(offset: Offset(0, rise), child: logo),
                child: compactLogo,
              ),
            ),
          ),
        ),
        if (notification != null)
          Positioned(
            left: 0,
            right: 0,
            bottom: TitlePageMetrics.notificationBottom,
            child: IgnorePointer(child: Center(child: notification)),
          ),
        ?panel,
      ],
    );
  }
}

/// A section of the page, [shown] from 0 (gone) to 1, on its own layer.
class _Section extends StatelessWidget {
  const new({required this.shown, required this.child});

  final double shown;
  final Widget child;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    ignoring: shown < TitlePageMetrics.nearShown,
    child: AnimatedOpacity(
      opacity: shown,
      duration: TitlePageMotion.fade,
      curve: ScreenOneMotion.ease,
      child: RepaintBoundary(child: child),
    ),
  );
}

/// The logo of a title, or its name when it has none: in the header, or
/// small at the top left once the page went down.
class TitleLogo extends StatelessWidget {
  /// The logo of [title], in the header.
  const new({required this.title, required this.logo, super.key})
    : _compact = false;

  /// The small logo of [title], at the top left.
  const new compact({required this.title, required this.logo, super.key})
    : _compact = true;

  /// The name of the title, in place of its logo.
  final String title;

  /// The logo; null for none.
  final ImageProvider? logo;

  final bool _compact;

  @override
  Widget build(BuildContext context) {
    final bounds = _compact
        ? TitlePageMetrics.compactLogo
        : TitlePageMetrics.logo;
    return SizedBox(
      width: bounds.width,
      height: bounds.height,
      child: Align(
        alignment: Alignment.bottomLeft,
        child: EvenLogo(
          logo: logo,
          bounds: bounds,
          overDark: true,
          area: _compact
              ? TitlePageMetrics.compactLogoArea
              : TitlePageMetrics.logoArea,
          fallback: _compact
              ? Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: ScreenOneText.panelTitle,
                )
              : TitleName(title, place: TitleNamePlace.hero, room: bounds),
        ),
      ),
    );
  }
}

/// The header of the page of a title: its logo, its tagline, its line of
/// details, its summary and its buttons.
class TitleHeader extends StatelessWidget {
  /// The header of [title].
  const new({
    required this.title,
    required this.buttons,
    this.logo,
    this.tagline,
    this.info = const TitleInfoLine(),
    this.ratings = const [],
    this.ratingsWaiting = false,
    this.overview = '',
    this.overviewWaiting = false,
    super.key,
  });

  /// The name of the title, in place of its logo.
  final String title;

  /// Its logo, if any.
  final ImageProvider? logo;

  /// Its tagline, in champagne, under the logo: « Défiez les dieux. ».
  final String? tagline;

  /// Its line of details.
  final TitleInfoLine info;

  /// Its ratings, under the line of details.
  final List<TitleRating> ratings;

  /// Its ratings are still on their way: while [ratings] is empty, their
  /// place is kept.
  final bool ratingsWaiting;

  /// Its summary, on three lines at most.
  final String overview;

  /// Its summary is still on its way: while [overview] is empty, a skeleton
  /// stands in for it.
  final bool overviewWaiting;

  /// « Lecture », then the round buttons.
  final List<Widget> buttons;

  @override
  Widget build(BuildContext context) {
    final tagline = this.tagline;
    final hasTagline = tagline != null && tagline.isNotEmpty;
    return SizedBox(
      width: TitlePageMetrics.logo.width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          TitleLogo(title: title, logo: logo),
          if (hasTagline) ...[
            const SizedBox(height: TitlePageMetrics.taglineGap),
            Text(
              tagline,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: ScreenOneTitlePageText.tagline,
            ),
          ],
          SizedBox(
            height: hasTagline
                ? TitlePageMetrics.infoAfterTagline
                : TitlePageMetrics.infoGap,
          ),
          SizedBox(height: TitlePageMetrics.infoHeight, child: info),
          if (ratings.isNotEmpty || ratingsWaiting) ...[
            const SizedBox(height: TitlePageMetrics.ratingsGap),
            RatingsLine(ratings),
          ],
          const SizedBox(height: TitlePageMetrics.overviewGap),
          SizedBox(
            width: TitlePageMetrics.overviewWidth,
            height: TitlePageMetrics.overviewHeight,
            child: SkeletonSwitch(
              skeleton: const Skeleton(
                child: SkeletonText(
                  style: ScreenOneTitlePageText.overview,
                  width: TitlePageMetrics.overviewWidth,
                  lines: 3,
                ),
              ),
              child: overview.isEmpty && overviewWaiting
                  ? null
                  : Text(
                      overview,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: ScreenOneTitlePageText.overview,
                    ),
            ),
          ),
          const SizedBox(height: TitlePageMetrics.buttonsGap),
          SizedBox(
            height: TitlePageMetrics.buttonsHeight,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: TitlePageMetrics.buttonGap,
              children: buttons,
            ),
          ),
        ],
      ),
    );
  }
}

/// The line of details of a title: « 2026 · Aventure · 2 h 52 », its
/// certification, and the badges of its version.
class TitleInfoLine extends StatelessWidget {
  /// The line of details.
  const new({
    this.info = '',
    this.certification,
    this.badges = const [],
    super.key,
  });

  /// The year, the genres, the length.
  final String info;

  /// The certification: « 12+ ».
  final String? certification;

  /// The badges of the version: « 4K », « FR ».
  final List<String> badges;

  static const _chip = Color(0x2EF5F5F7);
  static const _chipPadding = EdgeInsets.symmetric(horizontal: 10, vertical: 2);

  @override
  Widget build(BuildContext context) {
    final certification = this.certification;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: TitlePageMetrics.infoSpacing,
      children: [
        if (info.isNotEmpty)
          Flexible(
            child: Text(
              info,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: ScreenOneShowcaseText.heroInfo,
            ),
          ),
        if (certification != null && certification.isNotEmpty)
          Container(
            padding: _chipPadding,
            decoration: BoxDecoration(
              color: _chip,
              borderRadius: BorderRadius.circular(ScreenOneRadius.badge),
            ),
            child: Text(
              certification,
              style: ScreenOneTitlePageText.certification,
            ),
          ),
        if (badges.isNotEmpty) VersionBadges(badges),
      ],
    );
  }
}

/// A section of the page, under its [title]: « Distribution ».
class TitleSection extends StatelessWidget {
  /// The section [title]d, holding [child].
  const new({required this.title, required this.child, super.key});

  /// What it is.
  final String title;

  /// What it holds.
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: ScreenOneText.rowTitle,
      ),
      const SizedBox(height: TitlePageMetrics.sectionGap),
      child,
    ],
  );
}

/// A row of the page that slides to keep [first] at its start: the cast,
/// the episodes, the similar titles. Only the items near it are built.
class TitleRow extends StatelessWidget {
  /// A row of [count] items, [itemSize] large, [step] apart, built by
  /// [item].
  const new({
    required this.count,
    required this.first,
    required this.step,
    required this.itemSize,
    required this.item,
    this.after = 6,
    super.key,
  });

  /// How many items it holds.
  final int count;

  /// The item at its start.
  final int first;

  /// From one item to the next.
  final double step;

  /// The size of an item, at rest.
  final Size itemSize;

  /// Builds the item at an index.
  final IndexedWidgetBuilder item;

  /// The items built after [first]: those in view, and a few more for the
  /// row to slide into view.
  final int after;

  /// The items built before [first], for the row to slide out of view.
  /// How many items [step] apart show whole on a canvas [width] wide.
  static int inViewIn(double width, double step) =>
      max(1, (width - 2 * TitlePageMetrics.left) ~/ step);

  static const _before = 2;

  /// From the ends of the row to its arrows.
  static const _arrowEdge = 12.0;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final inView = inViewIn(width, step);
    return ItemScroll.row(
      wanted: first,
      most: max(first, count - inView),
      page: max(1, inView - 1),
      arrowsEdge: _arrowEdge,
      builder: (context, first) => SizedBox(
        width: width - TitlePageMetrics.left,
        height: itemSize.height,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(left: 0, top: 0, child: _from(context, first, width)),
          ],
        ),
      ),
    );
  }

  Widget _from(BuildContext context, int first, double width) {
    final from = max(0, first - _before);
    // On a screen wider than 16:9, more show.
    final wider = max(0, ((width - DesignCanvas.width) / step).ceil());
    final to = min(count, first + after + wider + 1);
    return TweenAnimationBuilder<double>(
      tween: Tween(end: -first * step),
      duration: TitlePageMotion.row,
      curve: ScreenOneMotion.curve,
      builder: (context, shift, row) =>
          Transform.translate(offset: Offset(shift, 0), child: row),
      child: SizedBox(
        width: max(count, 1) * step,
        height: itemSize.height,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            for (var index = from; index < to; index++)
              Positioned(
                key: ValueKey(index),
                left: index * step,
                top: 0,
                width: itemSize.width,
                height: itemSize.height,
                child: item(context, index),
              ),
          ],
        ),
      ),
    );
  }
}

/// A member of the cast: their round photo, their name and the character
/// they play. Selected, the photo grows, in a white ring.
class CastCard extends StatelessWidget {
  /// The card of [name].
  const new({
    required this.name,
    this.role,
    this.photo,
    this.selected = false,
    this.near = true,
    this.onPressed,
    super.key,
  });

  /// The name of the actor.
  final String name;

  /// The character played: « Odysseus ».
  final String? role;

  /// The photo; without it, the circle stays dark.
  final ImageProvider? photo;

  /// Selected with the remote.
  final bool selected;

  /// In the section in use: the photos are a little clearer.
  final bool near;

  /// What a tap does.
  final VoidCallback? onPressed;

  /// Its width.
  static const width = 190.0;

  /// The size of the photo.
  static const photoSize = 150.0;

  /// Its height.
  static const double height = _top + photoSize + _nameGap + 28 + _roleGap + 24;

  static const _top = 8.0;
  static const _nameGap = 20.0;
  static const _roleGap = 2.0;
  static const _scale = 1.1;
  static const _ring = 4.0;
  static const _missing = Color(0xFF1A1A1F);
  static const _nameRest = Color(0xC7F5F5F7);

  /// The photo is framed a little above its middle: the faces.
  static const _framing = Alignment(0, -0.56);

  static const _restEdge = BoxShadow(color: Color(0x1FFFFFFF), spreadRadius: 1);
  static const _selectedEdge = BoxShadow(
    color: ScreenOneColors.selection,
    spreadRadius: _ring,
  );
  static final List<BoxShadow> _restShadow = [
    ScreenOneShadows.css(const Color(0x59000000), y: 10, blur: 24),
  ];
  static final List<BoxShadow> _selectedShadow = [
    ScreenOneShadows.css(const Color(0x8C000000), y: 22, blur: 44),
  ];

  /// How dark a photo is: clear when selected, a little less in the
  /// section in use.
  static const _selectedTint = Color(0xFFFFFFFF);
  static const _nearTint = Color(0xFFD1D1D1);
  static const _farTint = Color(0xFFB3B3B3);

  @override
  Widget build(BuildContext context) {
    final full = Effects.of(context) == EffectsLevel.full;
    final ratio = MediaQuery.devicePixelRatioOf(context);
    final photo = this.photo;
    final role = this.role;
    final decoded = (photoSize * _scale * ratio).ceil();
    return Pointed(
      onPressed: onPressed,
      child: SizedBox(
        width: width,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: _top),
            SmoothScale(
              scale: selected ? _scale : 1,
              duration: TitlePageMotion.grow,
              curve: ScreenOneMotion.curve,
              child: AnimatedContainer(
                duration: TitlePageMotion.grow,
                curve: ScreenOneMotion.ease,
                width: photoSize,
                height: photoSize,
                decoration: BoxDecoration(
                  color: _missing,
                  shape: BoxShape.circle,
                  boxShadow: [
                    if (selected) _selectedEdge else _restEdge,
                    if (full) ...selected ? _selectedShadow : _restShadow,
                  ],
                ),
                child: photo == null
                    ? null
                    : ClipOval(
                        child: Image(
                          image: ResizeImage(
                            photo,
                            width: decoded,
                            policy: ResizeImagePolicy.fit,
                          ),
                          width: photoSize,
                          height: photoSize,
                          fit: BoxFit.cover,
                          alignment: _framing,
                          color: selected
                              ? _selectedTint
                              : near
                              ? _nearTint
                              : _farTint,
                          colorBlendMode: BlendMode.modulate,
                          errorBuilder: (context, error, stack) =>
                              const SizedBox.shrink(),
                        ),
                      ),
              ),
            ),
            const SizedBox(height: _nameGap),
            Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: ScreenOneTitlePageText.castName.copyWith(
                color: selected ? ScreenOneColors.text : _nameRest,
              ),
            ),
            const SizedBox(height: _roleGap),
            Text(
              role ?? '',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: ScreenOneTitlePageText.castRole,
            ),
          ],
        ),
      ),
    );
  }
}

/// The tabs of the seasons of a series, and what the season shown holds:
/// « 8 épisodes · 1 vu, 1 en cours ». The season shown is lit, the one
/// selected is white; a long series shows its tabs a few at a time.
class SeasonTabs extends StatelessWidget {
  /// The tabs of [labels], the one at [current] shown.
  const new({
    required this.labels,
    required this.current,
    this.selected = false,
    this.info = '',
    this.onPressed,
    super.key,
  });

  /// The names of the seasons: « Saison 1 ».
  final List<String> labels;

  /// The season shown.
  final int current;

  /// The tab of the season shown is selected with the remote.
  final bool selected;

  /// What the season shown holds.
  final String info;

  /// What a tap on a tab does.
  final ValueChanged<int>? onPressed;

  @override
  Widget build(BuildContext context) {
    const inView = TitlePageMetrics.tabsInView;
    final first = labels.length <= inView
        ? 0
        : (current - inView ~/ 2).clamp(0, labels.length - inView);
    final last = min(labels.length, first + inView);
    final onPressed = this.onPressed;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: TitlePageMetrics.tabGap,
      children: [
        for (var index = first; index < last; index++)
          Hovered(
            key: ValueKey(index),
            builder: (context, hovered) => SeasonTab(
              label: labels[index],
              current: index == current,
              selected: hovered || (selected && index == current),
              onPressed: onPressed == null ? null : () => onPressed(index),
            ),
          ),
        if (info.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(
              left: TitlePageMetrics.seasonInfoGap,
            ),
            child: Text(
              info,
              maxLines: 1,
              style: ScreenOneTitlePageText.seasonInfo,
            ),
          ),
      ],
    );
  }
}

/// The tab of a season: lit when it is the season shown, white when
/// selected.
class SeasonTab extends StatelessWidget {
  /// The tab that says [label].
  const new({
    required this.label,
    this.current = false,
    this.selected = false,
    this.onPressed,
    super.key,
  });

  /// « Saison 3 ».
  final String label;

  /// The season shown.
  final bool current;

  /// Selected with the remote.
  final bool selected;

  /// What a tap does.
  final VoidCallback? onPressed;

  static const _height = 56.0;
  static const _padding = 28.0;
  static const _lit = Color(0x24FFFFFF);
  static const _rest = Color(0x99F5F5F7);
  static final List<BoxShadow> _shadow = [
    ScreenOneShadows.css(const Color(0x73000000), y: 14, blur: 34),
  ];

  @override
  Widget build(BuildContext context) {
    final full = Effects.of(context) == EffectsLevel.full;
    return Pointed(
      onPressed: onPressed,
      child: SmoothScale(
        scale: selected ? ScreenOneScale.mainButton : 1,
        duration: ScreenOneMotion.grow,
        curve: ScreenOneMotion.curve,
        child: AnimatedContainer(
          duration: ScreenOneMotion.color,
          curve: ScreenOneMotion.ease,
          height: _height,
          padding: const EdgeInsets.symmetric(horizontal: _padding),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected
                ? ScreenOneColors.selection
                : current
                ? _lit
                : ScreenOneColors.clear,
            borderRadius: BorderRadius.circular(_height / 2),
            border: Border.all(
              color: current && !selected ? _lit : ScreenOneColors.clear,
            ),
            boxShadow: selected && full ? _shadow : null,
          ),
          child: Text(
            label,
            maxLines: 1,
            softWrap: false,
            style: ScreenOneText.choice.copyWith(
              color: selected
                  ? ScreenOneColors.onSelection
                  : current
                  ? ScreenOneColors.text
                  : _rest,
            ),
          ),
        ),
      ),
    );
  }
}

/// The tabs of the seasons of a series, while its seasons are on their way.
class SeasonTabsSkeleton extends StatelessWidget {
  /// The skeleton of [SeasonTabs].
  const new({super.key});

  static const _tabs = 3;
  static const _tabWidth = 150.0;

  @override
  Widget build(BuildContext context) => Skeleton(
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: TitlePageMetrics.tabGap,
      children: [
        for (var index = 0; index < _tabs; index++)
          const SkeletonBox(
            width: _tabWidth,
            height: SeasonTab._height,
            radius: SeasonTab._height / 2,
          ),
      ],
    ),
  );
}

/// The episodes of a series, while they are on their way: a row of
/// [EpisodeCard]s, their still, their number, their title and their
/// summary.
class EpisodeRowSkeleton extends StatelessWidget {
  /// The skeleton of the row of episodes.
  const new({super.key});

  /// The cards that fill the width of the screen.
  static const _cards = 5;
  static const _labelWidth = 150.0;
  static const _titleWidth = 270.0;

  @override
  Widget build(BuildContext context) => const Skeleton(
    child: SkeletonRow(
      count: _cards,
      step: TitlePageMetrics.episodeStep,
      itemSize: Size(EpisodeCard.width, EpisodeCard.height),
      item: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          SkeletonBox(
            width: EpisodeCard.width,
            height: EpisodeCard.pictureHeight,
            radius: ScreenOneRadius.thumbnail,
          ),
          SizedBox(height: EpisodeCard._labelGap),
          SkeletonText(
            style: ScreenOnePictureText.thumbnailLabel,
            width: _labelWidth,
          ),
          SizedBox(height: EpisodeCard._titleGap),
          SkeletonText(
            style: ScreenOnePictureText.thumbnailTitle,
            width: _titleWidth,
          ),
          SizedBox(height: EpisodeCard._overviewGap),
          SkeletonText(
            style: ScreenOneTitlePageText.episodeOverview,
            width: EpisodeCard.width,
            lines: 3,
          ),
        ],
      ),
    ),
  );
}

/// The cast, while it is on its way: a row of [CastCard]s, their round
/// photo, their name and their role.
class CastRowSkeleton extends StatelessWidget {
  /// The skeleton of the row of the cast, under its title.
  const new({super.key});

  /// The cards that fill the width of the screen.
  static const int _cards = TitlePageMetrics.castInView + 2;
  static const _nameWidth = 130.0;
  static const _roleWidth = 96.0;

  @override
  Widget build(BuildContext context) => const Skeleton(
    child: SkeletonRow(
      count: _cards,
      step: TitlePageMetrics.castStep,
      itemSize: Size(CastCard.width, CastCard.height),
      item: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(height: CastCard._top),
          SkeletonBox.round(diameter: CastCard.photoSize),
          SizedBox(height: CastCard._nameGap),
          SkeletonText(
            style: ScreenOneTitlePageText.castName,
            width: _nameWidth,
            alignment: CrossAxisAlignment.center,
          ),
          SizedBox(height: CastCard._roleGap),
          SkeletonText(
            style: ScreenOneTitlePageText.castRole,
            width: _roleWidth,
            alignment: CrossAxisAlignment.center,
          ),
        ],
      ),
    ),
  );
}

/// The titles like a movie, while they are on their way: a row of cards in
/// 16:9.
class SimilarRowSkeleton extends StatelessWidget {
  /// The skeleton of the row of the similar titles, under its title.
  const new({super.key});

  /// The cards that fill the width of the screen.
  static const _cards = 4;

  @override
  Widget build(BuildContext context) => Skeleton(
    child: SkeletonRow(
      count: _cards,
      step: TitlePageMetrics.similarStep,
      itemSize: TitlePageMetrics.similarCard,
      item: SkeletonBox(
        width: TitlePageMetrics.similarCard.width,
        height: TitlePageMetrics.similarCard.height,
        radius: ScreenOneRadius.card,
      ),
    ),
  );
}

/// An episode: its still, with « Vu » when it was watched and how far it
/// was, then its number, its title and its summary. Selected, it steps
/// forward and shows a play sign.
class EpisodeCard extends StatelessWidget {
  /// The card of the episode [title].
  const new({
    required this.label,
    required this.title,
    required this.image,
    this.overview = '',
    this.progress,
    this.watched,
    this.selected = false,
    this.near = true,
    this.onPressed,
    super.key,
  });

  /// Above the title: « Épisode 2 · Il reste 41 min ».
  final String label;

  /// The title of the episode.
  final String title;

  /// Its still; without it, the card stays dark.
  final ImageProvider? image;

  /// Its summary, on three lines at most.
  final String overview;

  /// How far it was watched, from 0 to 1, if started.
  final double? progress;

  /// When it was watched, what its chip says: « Vu ».
  final String? watched;

  /// Selected with the remote.
  final bool selected;

  /// In the section in use: the stills are a little clearer.
  final bool near;

  /// What a tap does.
  final VoidCallback? onPressed;

  /// Its width.
  static const width = 400.0;

  /// The height of its still.
  static const pictureHeight = 225.0;

  /// Its height.
  static const double height =
      pictureHeight + _labelGap + 22 + _titleGap + 30 + _overviewGap + 3 * 28;

  static const _labelGap = 20.0;
  static const _titleGap = 6.0;
  static const _overviewGap = 8.0;
  static const _lift = 8.0;
  static const _titleRest = Color(0xCCF5F5F7);
  static const _overviewRest = Color(0x7AF5F5F7);

  @override
  Widget build(BuildContext context) {
    final watched = this.watched;
    return Pointed(
      onPressed: onPressed,
      child: SizedBox(
        width: width,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            PictureCard(
              image: image,
              size: const Size(width, pictureHeight),
              radius: ScreenOneRadius.thumbnail,
              selected: selected,
              look: selected
                  ? PictureLook.selectedThumbnail
                  : near
                  ? PictureLook.thumbnail
                  : PictureLook.dimmedPoster,
              lift: _lift,
              scale: ScreenOneScale.thumbnail,
              origin: Alignment.bottomCenter,
              shadows: ScreenOneShadows.picture,
              selectedShadows: ScreenOneShadows.thumbnailSelected,
              progress: progress,
              shaded: true,
              foreground: Stack(
                children: [
                  if (watched != null)
                    Positioned(left: 14, top: 14, child: WatchedChip(watched)),
                  Center(child: _PlaySign(shown: selected)),
                ],
              ),
            ),
            const SizedBox(height: _labelGap),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: ScreenOnePictureText.thumbnailLabel.copyWith(
                color: selected
                    ? ScreenOneColors.champagne
                    : ScreenOneColors.textHint,
              ),
            ),
            const SizedBox(height: _titleGap),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: ScreenOnePictureText.thumbnailTitle.copyWith(
                color: selected ? ScreenOneColors.text : _titleRest,
              ),
            ),
            const SizedBox(height: _overviewGap),
            Text(
              overview,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: ScreenOneTitlePageText.episodeOverview.copyWith(
                color: selected
                    ? ScreenOneTitlePageText.episodeOverview.color
                    : _overviewRest,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// « Vu », on the still of an episode watched.
class WatchedChip extends StatelessWidget {
  /// The chip that says [label].
  const new(this.label, {super.key});

  /// « Vu ».
  final String label;

  static const _tint = Color(0xB80A0A0C);
  static const _padding = EdgeInsets.fromLTRB(9, 4, 12, 4);
  static const _radius = 16.0;
  static const _tick = 16.0;

  @override
  Widget build(BuildContext context) => Container(
    padding: _padding,
    decoration: BoxDecoration(
      color: _tint,
      borderRadius: BorderRadius.circular(_radius),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 6,
      children: [
        const ScreenOneIcon(
          ScreenOneIcons.tick,
          size: _tick,
          color: ScreenOneColors.champagne,
        ),
        Text(
          label,
          style: ScreenOneText.caption.copyWith(color: ScreenOneColors.text),
        ),
      ],
    ),
  );
}

/// The play sign in the middle of the selected episode.
class _PlaySign extends StatelessWidget {
  const new({required this.shown});

  final bool shown;

  static const _size = 68.0;
  static const _icon = 28.0;
  static const _disc = Color(0xEBF5F5F7);
  static const _hiddenScale = 0.8;

  @override
  Widget build(BuildContext context) => AnimatedOpacity(
    opacity: shown ? 1 : 0,
    duration: TitlePageMotion.playSign,
    curve: ScreenOneMotion.ease,
    child: AnimatedScale(
      scale: shown ? 1 : _hiddenScale,
      duration: TitlePageMotion.grow,
      curve: ScreenOneMotion.curve,
      child: Container(
        width: _size,
        height: _size,
        alignment: Alignment.center,
        decoration: const BoxDecoration(color: _disc, shape: BoxShape.circle),
        child: const ScreenOneIcon(
          ScreenOneIcons.play,
          size: _icon,
          color: ScreenOneColors.onSelection,
        ),
      ),
    ),
  );
}

/// A line of the information: « Genres », « Aventure, Action ».
typedef TitleInfoItem = ({String label, String value});

/// The information of a title, in four columns.
class TitleInfoGrid extends StatelessWidget {
  /// The information in [items].
  const new(this.items, {super.key});

  /// What is known, in order.
  final List<TitleInfoItem> items;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 4 * TitlePageMetrics.infoColumn + 3 * TitlePageMetrics.infoGridGap,
    child: Wrap(
      spacing: TitlePageMetrics.infoGridGap,
      runSpacing: TitlePageMetrics.infoGridGap,
      children: [
        for (final item in items)
          SizedBox(
            width: TitlePageMetrics.infoColumn,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 6,
              children: [
                Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: ScreenOneTitlePageText.infoLabel,
                ),
                Text(
                  item.value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: ScreenOneTitlePageText.infoValue,
                ),
              ],
            ),
          ),
      ],
    ),
  );
}

/// A panel of the page of a title, in glass, on the right: « Versions »,
/// « Options ». Its rows scroll to keep the one at [selected] in view.
class TitlePanel extends StatefulWidget {
  /// The panel [title]d, of [rows].
  const new({
    required this.title,
    required this.rows,
    this.selected,
    super.key,
  });

  /// « Versions ».
  final String title;

  /// [TitlePanelRow]s or [TitlePanelLine]s.
  final List<Widget> rows;

  /// The row selected, kept in view.
  final int? selected;

  /// Its width.
  static const width = 760.0;

  @override
  State<TitlePanel> createState() => _TitlePanelState();
}

class _TitlePanelState extends State<TitlePanel> {
  final _rows = <GlobalKey>[];

  static const _padding = EdgeInsets.fromLTRB(72, 132, 72, 72);
  static const _titleGap = 40.0;
  static const _rowGap = 10.0;
  static const _tint = Color(0xD1121216);

  @override
  void initState() {
    super.initState();
    _keepInView();
  }

  @override
  void didUpdateWidget(TitlePanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selected != oldWidget.selected) _keepInView();
  }

  void _keepInView() {
    final selected = widget.selected;
    if (selected == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || selected >= _rows.length) return;
      // A mouse scrolls it itself: the rows do not slide under it.
      if (PointerWatch.inUse(context)) return;
      final row = _rows[selected].currentContext;
      if (row == null) return;
      Scrollable.ensureVisible(
        row,
        alignment: 0.5,
        duration: ScreenOneMotion.grow,
        curve: ScreenOneMotion.curve,
      ).ignore();
    });
  }

  @override
  Widget build(BuildContext context) {
    while (_rows.length < widget.rows.length) {
      _rows.add(GlobalKey());
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        boxShadow: Effects.of(context) == EffectsLevel.full
            ? ScreenOneShadows.panel
            : null,
      ),
      child: Glass(
        borderRadius: BorderRadius.zero,
        tint: _tint,
        child: SingleChildScrollView(
          padding: _padding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: ScreenOneTitlePageText.panelTitle,
              ),
              const SizedBox(height: _titleGap),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: _rowGap,
                children: [
                  for (final (index, row) in widget.rows.indexed)
                    KeyedSubtree(key: _rows[index], child: row),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A row of a [TitlePanel]: a version, an option, a title found. Its
/// [label], a [chip] beside it, what it holds ([sub]), a check when it is
/// the one [checked]. Selected, it turns white and grows a little.
class TitlePanelRow extends StatelessWidget {
  /// The row [label].
  const new({
    required this.label,
    this.sub,
    this.chip,
    this.checked = false,
    this.selected = false,
    this.leading,
    this.onPressed,
    super.key,
  });

  /// « 4K HDR · FR ».
  final String label;

  /// Under the label: « Audio : français 5.1 · Sous-titres : français ».
  final String? sub;

  /// Beside the label, in champagne: « Recommandée ».
  final String? chip;

  /// The choice made: a check on the right.
  final bool checked;

  /// Selected with the remote.
  final bool selected;

  /// Before the label: the poster of a title found.
  final Widget? leading;

  /// What a tap does.
  final VoidCallback? onPressed;

  static const _padding = EdgeInsets.symmetric(horizontal: 26, vertical: 20);
  static const _gap = 20.0;
  static const _chipGap = 12.0;
  static const _subGap = 6.0;
  static const _rest = Color(0x0FFFFFFF);
  static const _subOnSelection = Color(0x9E0B0B0E);
  static const _checkOnSelection = Color(0xFF9A7433);
  static const _chipPadding = EdgeInsets.symmetric(horizontal: 10, vertical: 3);

  @override
  Widget build(BuildContext context) {
    final sub = this.sub;
    final chip = this.chip;
    final leading = this.leading;
    return Pointed(
      onPressed: onPressed,
      child: SmoothScale(
        scale: selected ? ScreenOneScale.option : 1,
        duration: ScreenOneMotion.grow,
        curve: ScreenOneMotion.curve,
        child: AnimatedContainer(
          duration: ScreenOneMotion.color,
          curve: ScreenOneMotion.ease,
          padding: _padding,
          decoration: BoxDecoration(
            color: selected ? ScreenOneColors.selection : _rest,
            borderRadius: BorderRadius.circular(ScreenOneRadius.button),
          ),
          child: Row(
            spacing: _gap,
            children: [
              ?leading,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: _subGap,
                  children: [
                    Row(
                      spacing: _chipGap,
                      children: [
                        Flexible(
                          child: Text(
                            label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: ScreenOneTitlePageText.panelLabel.copyWith(
                              color: selected
                                  ? ScreenOneColors.onSelection
                                  : ScreenOneColors.text,
                            ),
                          ),
                        ),
                        if (chip != null)
                          Container(
                            padding: _chipPadding,
                            decoration: BoxDecoration(
                              color: ScreenOneColors.champagne,
                              borderRadius: BorderRadius.circular(
                                ScreenOneRadius.badge,
                              ),
                            ),
                            child: Text(
                              chip,
                              style: ScreenOneTitlePageText.panelChip,
                            ),
                          ),
                      ],
                    ),
                    if (sub != null && sub.isNotEmpty)
                      Text(
                        sub,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: ScreenOneTitlePageText.panelSub.copyWith(
                          color: selected ? _subOnSelection : null,
                        ),
                      ),
                  ],
                ),
              ),
              if (checked)
                ScreenOneIcon(
                  ScreenOneIcons.check,
                  color: selected
                      ? _checkOnSelection
                      : ScreenOneColors.champagne,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A line of a [TitlePanel] that cannot be chosen: « Vidéo »,
/// « HEVC · 3840×2160 ».
class TitlePanelLine extends StatelessWidget {
  /// The line that says [value], under its [label] if any.
  const new({required this.value, this.label, super.key});

  /// « Vidéo ».
  final String? label;

  /// « HEVC · 3840×2160 ».
  final String value;

  static const _padding = EdgeInsets.symmetric(horizontal: 26, vertical: 14);

  @override
  Widget build(BuildContext context) {
    final label = this.label;
    return Padding(
      padding: _padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 6,
        children: [
          if (label != null)
            Text(label, style: ScreenOneTitlePageText.infoLabel),
          Text(value, style: ScreenOneTitlePageText.panelLabel),
        ],
      ),
    );
  }
}

/// The poster of a title found, small, before its row in a [TitlePanel].
class PanelPoster extends StatelessWidget {
  /// The poster [image].
  const new(this.image, {super.key});

  /// The poster; without it, the place stays dark.
  final ImageProvider? image;

  /// Its size.
  static const size = Size(60, 90);

  @override
  Widget build(BuildContext context) {
    final image = this.image;
    final ratio = MediaQuery.devicePixelRatioOf(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(ScreenOneRadius.badge),
      child: Container(
        width: size.width,
        height: size.height,
        color: ScreenOneColors.missingImage,
        child: image == null
            ? null
            : Image(
                image: ResizeImage(
                  image,
                  width: (size.width * ratio).ceil(),
                  policy: ResizeImagePolicy.fit,
                ),
                fit: BoxFit.cover,
                errorBuilder: (context, error, stack) =>
                    const SizedBox.shrink(),
              ),
      ),
    );
  }
}
