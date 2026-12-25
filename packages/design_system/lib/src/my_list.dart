import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:screen_one_design_system/src/colors.dart';
import 'package:screen_one_design_system/src/design_canvas.dart';
import 'package:screen_one_design_system/src/icons/icons.dart';
import 'package:screen_one_design_system/src/menu_layout.dart';
import 'package:screen_one_design_system/src/missing_pictures.dart';
import 'package:screen_one_design_system/src/pictures.dart';
import 'package:screen_one_design_system/src/pointer.dart';
import 'package:screen_one_design_system/src/poster_grid.dart';
import 'package:screen_one_design_system/src/progress.dart';
import 'package:screen_one_design_system/src/selectable.dart';
import 'package:screen_one_design_system/src/shapes.dart';
import 'package:screen_one_design_system/src/showcase.dart';
import 'package:screen_one_design_system/src/skeleton.dart';
import 'package:screen_one_design_system/src/text.dart';

/// The places of « Ma liste » (`MaListe.dc.html`), on the canvas of
/// 1920 × 1080.
abstract final class MyListMetrics {
  /// The top of the title and of the tabs.
  static const titleTop = 124.0;

  /// The top of the buttons, in the single file and at the left of the wall.
  static const buttonsTop = 816.0;

  /// Between the two buttons.
  static const buttonGap = 16.0;

  // The single file.

  /// The top of the names of its parts: « À continuer ».
  static const partTop = 204.0;

  /// The top of the poster selected.
  static const fileTop = 266.0;

  /// A poster of the file at rest; selected, it is
  /// [ScreenOneScale.filePoster] times as large.
  static const filePoster = Size(300, 450);

  /// The poster selected, and what is said of it beside.
  static const fileOpen = 960.0;

  /// From the left of the poster selected to what is said of it.
  static const fileSheetLeft = 460.0;

  /// The room for what is said of it.
  static const fileSheet = Size(500, 526);

  /// Between two posters of the file.
  static const fileGap = 32.0;

  /// Added between two parts of it.
  static const filePartGap = 40.0;

  /// The least room the name of a part keeps, over its last poster.
  static const partRoom = 160.0;

  // The wall.

  /// The left of its posters.
  static const wallLeft = 620.0;

  /// The top of its first line.
  static const wallTop = 212.0;

  /// The posters pass under this line as the wall scrolls: right above the
  /// first line, where the poster selected fits, grown.
  static const wallEdge = 196.0;

  /// The height of the lines in view.
  static const wallView = 844.0;

  /// The room for what is said of the title selected.
  static const wallSheet = Size(440, 580);

  /// A poster of the wall and the gap around it, [columns] to a line.
  static ({Size poster, double gap}) wallOf(int columns) => columns <= 5
      ? (poster: const Size(212, 318), gap: 30)
      : (poster: const Size(175, 262), gap: 26);

  /// The columns of a wall of [columns] at 16:9, on a canvas [width] wide.
  static int columnsIn(double width, int columns) {
    final (:poster, :gap) = wallOf(columns);
    return columns +
        max(0, (width - DesignCanvas.width) ~/ (poster.width + gap));
  }

  /// How far down a wall of [count] posters, [columns] to a line, scrolls
  /// for its line [first] to be the first one in view, on a canvas [height]
  /// tall: it stops at its end.
  static double wallScroll({
    required int count,
    required int columns,
    required int first,
    double height = DesignCanvas.height,
  }) {
    final (:poster, :gap) = wallOf(columns);
    final step = poster.height + gap;
    final wall = (count / columns).ceil() * step - gap;
    final most = max<double>(0, wall - wallViewIn(height));
    return (first * step).clamp(0, most);
  }

  /// The height of the wall in view, on a canvas [height] tall.
  static double wallViewIn(double height) =>
      wallView + max(0, height - DesignCanvas.height);

  /// Where the posters of the single file hang, from the left of the
  /// screen, when the one at [selected] is open: each poster is in one of
  /// the [parts]. The names of the parts follow, in their order.
  static ({List<double> posters, List<double> names}) fileOf(
    List<int> parts,
    int selected, {
    double width = DesignCanvas.width,
  }) {
    final lefts = <double>[];
    final from = <int, double>{};
    final to = <int, double>{};
    var x = 0.0;
    for (final (index, part) in parts.indexed) {
      if (index > 0) {
        x += fileGap + (part == parts[index - 1] ? 0 : filePartGap);
      }
      from.putIfAbsent(part, () => x);
      lefts.add(x);
      x += index == selected ? fileOpen : filePoster.width;
      to[part] = x;
    }
    final scroll = parts.isEmpty
        ? 0.0
        : min(
            lefts[selected],
            max<double>(0, x - width + 2 * ScreenOneSpace.screenMargin),
          );
    double onScreen(double left) => ScreenOneSpace.screenMargin + left - scroll;
    return (
      posters: [for (final left in lefts) onScreen(left)],
      // The name of a part stays in view as long as one of its posters is.
      names: [
        for (final part in from.keys)
          onScreen(max(from[part]!, min(scroll, to[part]! - partRoom))),
      ],
    );
  }
}

/// A title of « Ma liste », as its poster shows it.
@immutable
final class MyListPoster {
  /// The poster of [title].
  const new({
    required this.id,
    required this.title,
    required this.image,
    required this.onPressed,
    this.onPoint,
    this.onMenu,
    this.detail = '',
    this.progress,
    this.part = 0,
    this.watched = false,
    this.removed = false,
  });

  /// What tells it from the others, whatever its place.
  final Object id;

  /// The title.
  final String title;

  /// Its picture; without it, its name over a dark color stands in.
  final ImageProvider? image;

  /// What pressing it does.
  final VoidCallback onPressed;

  /// The mouse is on it.
  final VoidCallback? onPoint;

  /// It is right clicked, at a place of the screen.
  final ValueChanged<Offset>? onMenu;

  /// Under its title, in the single file: « 2026 · Film ».
  final String detail;

  /// How much of it was watched, from 0 to 1, if it was started.
  final double? progress;

  /// The part of the single file it hangs in.
  final int part;

  /// Seen already: it steps back.
  final bool watched;

  /// Taken off the list: it stays, dark, until the selection leaves it.
  final bool removed;
}

/// The frame of « Ma liste »: its title, its [tabs], and its [body] over the
/// color of the poster selected.
class MyListLayout extends StatelessWidget {
  /// The screen [title], showing [body].
  const new({
    required this.title,
    required this.tabs,
    required this.body,
    this.ambient,
    this.notification,
    super.key,
  });

  /// Its title; none when the list is empty, which says it larger.
  final String? title;

  /// On the right: « Tout », « Films », « Séries ».
  final List<Widget> tabs;

  /// The posters: a [MyListFile], a [MyListWall], or a [MyListEmpty].
  final Widget body;

  /// The poster whose color fills the screen.
  final ImageProvider? ambient;

  /// A notification, at the bottom.
  final Widget? notification;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      // It repaints alone: the color changing does not draw the posters
      // again.
      RepaintBoundary(child: AmbientBackground(image: ambient)),
      if (title case final title?)
        Positioned(
          left: ScreenOneSpace.screenMargin,
          top: MyListMetrics.titleTop,
          child: Text(title, style: ScreenOneText.panelTitle),
        ),
      Positioned.fill(child: body),
      Positioned(
        right: ScreenOneSpace.screenMargin,
        top: MyListMetrics.titleTop,
        child: Row(spacing: PosterGridMetrics.tabGap, children: tabs),
      ),
      if (notification case final notification?)
        Positioned(
          left: 0,
          right: 0,
          bottom: ScreenOneSpace.notificationBottom,
          child: IgnorePointer(child: Center(child: notification)),
        ),
    ],
  );
}

/// A few titles, in a single file of large posters: the one [selected]
/// opens, with what is said of it beside, and the others make room.
class MyListFile extends StatelessWidget {
  /// The file of [posters]: one at least, else the list is a [MyListEmpty].
  const new({
    required this.posters,
    required this.partNames,
    required this.selected,
    required this.ringed,
    required this.sheet,
    required this.buttons,
    super.key,
  });

  /// The posters, those of a part side by side.
  final List<MyListPoster> posters;

  /// The names of the parts, by [MyListPoster.part]: they show when there
  /// is more than one.
  final Map<int, String> partNames;

  /// The poster open.
  final int selected;

  /// The poster open has the selection, rather than the buttons.
  final bool ringed;

  /// What is said of the poster open; null until the remote stops.
  final Widget? sheet;

  /// The buttons of the poster open.
  final Widget buttons;

  static const _captionGap = 20.0;
  static const _captionLines = 4.0;

  static const _look = PictureLook(
    brightness: 0.86,
    saturation: 1,
    edge: ScreenOneColors.edge,
  );
  static const _watched = PictureLook(
    brightness: 0.55,
    saturation: 1,
    edge: ScreenOneColors.edge,
  );
  static const _open = PictureLook(
    brightness: 1,
    saturation: 1,
    edge: ScreenOneColors.edgeSelected,
  );
  static const _removed = PictureLook(
    brightness: 0.35,
    saturation: 1,
    edge: ScreenOneColors.edge,
  );

  @override
  Widget build(BuildContext context) {
    final parts = [for (final poster in posters) poster.part];
    final places = MyListMetrics.fileOf(
      parts,
      selected,
      width: MediaQuery.sizeOf(context).width,
    );
    final shownParts = {...parts}.toList();
    final open = posters[selected];
    final sheetLeft = places.posters[selected] + MyListMetrics.fileSheetLeft;
    Widget placed(int index) => _Slide(
      key: ValueKey(posters[index].id),
      left: places.posters[index],
      top: MyListMetrics.fileTop,
      child: _poster(posters[index], isOpen: index == selected),
    );
    return Stack(
      fit: StackFit.expand,
      children: [
        // Under the posters: one that moves passes over it as it fades.
        Positioned.fill(
          top: MyListMetrics.fileTop,
          child: ShowcaseHeroSwitch(
            id: (sheet == null, open.id),
            child: Padding(
              padding: EdgeInsets.only(left: sheetLeft),
              child: _Fades(removed: open.removed, child: sheet),
            ),
          ),
        ),
        if (shownParts.length > 1)
          for (final (index, part) in shownParts.indexed)
            _Slide(
              key: ValueKey(('part', part)),
              left: places.names[index],
              top: MyListMetrics.partTop,
              child: Text(
                partNames[part] ?? '',
                maxLines: 1,
                style: ScreenOneMyListText.part,
              ),
            ),
        for (var index = 0; index < posters.length; index++)
          if (index != selected) placed(index),
        // In front of the others, as it grows.
        placed(selected),
        _Slide(
          key: const ValueKey('buttons'),
          left: sheetLeft,
          top: MyListMetrics.buttonsTop,
          child: buttons,
        ),
      ],
    );
  }

  Widget _poster(MyListPoster poster, {required bool isOpen}) {
    const size = MyListMetrics.filePoster;
    // As large as the poster open: a tap reaches all of it.
    final open = size * ScreenOneScale.filePoster;
    return SizedBox.fromSize(
      size: open,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Hovered(
            builder: (context, hovered) => _ListPoster(
              poster: poster,
              selected: isOpen,
              ringed: isOpen && ringed,
              size: size,
              room: open,
              radius: ScreenOneRadius.filePoster,
              scale: ScreenOneScale.filePoster,
              origin: Alignment.centerLeft,
              // The bar of the poster open is beside it, with its label.
              progress: isOpen ? null : poster.progress,
              look: poster.removed
                  ? _removed
                  : isOpen
                  ? _open
                  : hovered
                  ? _open
                  : poster.watched
                  ? _watched
                  : _look,
            ),
          ),
          Positioned(
            left: 0,
            top: (open.height + size.height) / 2 + _captionGap,
            width: size.width,
            child: IgnorePointer(
              child: ExcludeSemantics(
                child: AnimatedOpacity(
                  opacity: isOpen ? 0 : 1,
                  duration: ScreenOneMotion.color,
                  curve: ScreenOneMotion.ease,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: _captionLines,
                    children: [
                      Text(
                        poster.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: ScreenOneMyListText.caption,
                      ),
                      Text(
                        poster.detail,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: ScreenOneText.secondary,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Many titles, in a wall of posters, [columns] to a line, with what is
/// said of the one [selected] fixed at its left.
///
/// The wall scrolls to keep the line selected in view, with the one above
/// it; only the lines in view and around them are built.
class MyListWall extends StatelessWidget {
  /// The wall of [posters]: one at least, else the list is a [MyListEmpty].
  const new({
    required this.posters,
    required this.columns,
    required this.selected,
    required this.ringed,
    required this.sheet,
    required this.sheetId,
    required this.buttons,
    super.key,
  });

  /// The posters.
  final List<MyListPoster> posters;

  /// How many to a line: 5 or 6.
  final int columns;

  /// The poster selected.
  final int selected;

  /// The poster has the selection, rather than the buttons.
  final bool ringed;

  /// What is said of a title: the one selected, once the remote stops.
  final Widget sheet;

  /// The title [sheet] is about.
  final Object sheetId;

  /// The buttons of the poster selected.
  final Widget buttons;

  /// Room around the posters, inside the edges of the wall: for the shadow
  /// and the growth of those along them.
  static const _around = 30.0;

  /// The lines built above and below those in view.
  static const _linesAround = 1;

  static const _look = PictureLook(
    brightness: 0.86,
    saturation: 1,
    edge: ScreenOneColors.edge,
  );
  static const _watched = PictureLook(
    brightness: 0.45,
    saturation: 1,
    edge: ScreenOneColors.edge,
  );
  static const _selected = PictureLook(
    brightness: 1.03,
    saturation: 1,
    edge: ScreenOneColors.edgeSelected,
  );
  static const _removed = PictureLook(
    brightness: 0.3,
    saturation: 1,
    edge: ScreenOneColors.edge,
  );

  @override
  Widget build(BuildContext context) {
    final (poster: size, :gap) = MyListMetrics.wallOf(columns);
    final height = MediaQuery.sizeOf(context).height;
    final lines = (posters.length / columns).ceil();
    double scrollOf(int first) => MyListMetrics.wallScroll(
      count: posters.length,
      columns: columns,
      first: first,
      height: height,
    );
    return ItemScroll(
      wanted: max(0, selected ~/ columns - 1),
      most: (scrollOf(lines) / (size.height + gap)).ceil(),
      builder: (context, first) => _wallFrom(scrollOf(first), lines, height),
    );
  }

  Widget _wallFrom(double scroll, int lines, double height) {
    final (poster: size, :gap) = MyListMetrics.wallOf(columns);
    final step = size.height + gap;
    // The last scroll stops a little short of a line.
    final firstLine = (scroll / step).round();
    final inView = (MyListMetrics.wallViewIn(height) / step).ceil();
    final from = max(0, (firstLine - _linesAround) * columns);
    final to = min(
      posters.length,
      (firstLine + inView + _linesAround) * columns,
    );
    Widget placed(int index) => AnimatedPositioned(
      key: ValueKey(posters[index].id),
      left: _around + (index % columns) * (size.width + gap),
      top: (index ~/ columns) * step,
      duration: ScreenOneMotion.myListMove,
      curve: ScreenOneMotion.curve,
      // Those that scroll out of view fade before they reach the edge.
      child: AnimatedOpacity(
        opacity: index ~/ columns < firstLine ? 0 : 1,
        duration: ScreenOneMotion.fade,
        curve: ScreenOneMotion.ease,
        child: _poster(posters[index], size, isSelected: index == selected),
      ),
    );
    final wall = Stack(
      fit: StackFit.expand,
      children: [
        Positioned(
          left: ScreenOneSpace.screenMargin,
          top: MyListMetrics.wallTop,
          child: ShowcaseHeroSwitch(
            id: sheetId,
            child: _Fades(removed: posters[selected].removed, child: sheet),
          ),
        ),
        Positioned(
          left: MyListMetrics.wallLeft - _around,
          top: MyListMetrics.wallEdge,
          right: 0,
          bottom: 0,
          child: ClipRect(
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  left: 0,
                  right: 0,
                  top: MyListMetrics.wallTop - MyListMetrics.wallEdge,
                  // As tall as its posters: a tap reaches those scrolled
                  // into view.
                  height: lines * step,
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(end: -scroll),
                    duration: ScreenOneMotion.myListMove,
                    curve: ScreenOneMotion.curve,
                    builder: (context, shift, child) => Transform.translate(
                      offset: Offset(0, shift),
                      child: child,
                    ),
                    child: RepaintBoundary(
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          for (var index = from; index < to; index++)
                            if (index != selected) placed(index),
                          // In front of the others, as it grows.
                          placed(selected),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          left: ScreenOneSpace.screenMargin,
          top: MyListMetrics.buttonsTop,
          child: buttons,
        ),
      ],
    );
    // Scrolled down, the page no longer shows its top: the hint of the menu
    // hides.
    return PageTop(atTop: scroll == 0, child: wall);
  }

  Widget _poster(MyListPoster poster, Size size, {required bool isSelected}) =>
      _ListPoster(
        poster: poster,
        selected: isSelected,
        ringed: isSelected && ringed,
        size: size,
        radius: ScreenOneRadius.wallPoster,
        scale: ScreenOneScale.wallPoster,
        origin: Alignment.center,
        progress: poster.progress,
        look: poster.removed
            ? _removed
            : isSelected
            ? _selected
            : poster.watched
            ? _watched
            : _look,
      );
}

/// What is said of a title, fainter once it is [removed] from the list.
class _Fades extends StatelessWidget {
  const new({required this.removed, required this.child});

  final bool removed;
  final Widget? child;

  static const _removedOpacity = 0.45;

  @override
  Widget build(BuildContext context) => AnimatedOpacity(
    opacity: removed ? _removedOpacity : 1,
    duration: ScreenOneMotion.fade,
    curve: ScreenOneMotion.ease,
    child: child ?? const SizedBox.shrink(),
  );
}

/// A poster of the file or of the wall.
class _ListPoster extends StatelessWidget {
  const new({
    required this.poster,
    required this.selected,
    required this.ringed,
    required this.size,
    required this.radius,
    required this.scale,
    required this.origin,
    required this.progress,
    required this.look,
    this.room,
  });

  final MyListPoster poster;
  final bool selected;
  final bool ringed;
  final Size size;
  final double radius;
  final double scale;
  final Alignment origin;
  final double? progress;
  final PictureLook look;

  /// The room it takes, when it is more than its [size].
  final Size? room;

  /// The ring around the poster the remote is on, on the screen.
  static const _ring = 4.0;
  static const _nameInset = 14.0;

  @override
  Widget build(BuildContext context) => Pointed(
    onPoint: poster.onPoint,
    onMenu: poster.onMenu,
    child: Selectable(
      onPressed: poster.onPressed,
      label: poster.title,
      selected: ringed,
      builder: (context, _) => ExcludeSemantics(
        child: SizedBox.fromSize(
          size: room ?? size,
          child: Align(
            alignment: origin,
            child: PictureCard(
              image: poster.image,
              size: size,
              radius: radius,
              selected: selected,
              look: look,
              lift: 0,
              scale: scale,
              origin: origin,
              shadows: ScreenOneShadows.picture,
              selectedShadows: ScreenOneShadows.posterSelected,
              progress: progress,
              ground: TitleGround.of(poster.title),
              standIn: Padding(
                padding: const EdgeInsets.all(_nameInset),
                child: Align(
                  alignment: Alignment.bottomLeft,
                  child: TitleName(
                    poster.title,
                    place: TitleNamePlace.poster,
                    room: Size(
                      size.width - 2 * _nameInset,
                      size.height - 2 * _nameInset,
                    ),
                  ),
                ),
              ),
              // Always there: a poster selected does not start over.
              foreground: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(radius),
                  border: ringed
                      ? Border.all(
                          color: ScreenOneColors.selection,
                          // The ring grows with the poster.
                          width: _ring / scale,
                        )
                      : null,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// [child] at [left] and [top] of the screen: it slides there when [left]
/// changes, drawn once meanwhile.
class _Slide extends StatelessWidget {
  const new({
    required this.left,
    required this.top,
    required this.child,
    super.key,
  });

  final double left;
  final double top;
  final Widget child;

  @override
  Widget build(BuildContext context) => Positioned(
    left: 0,
    top: top,
    child: TweenAnimationBuilder<double>(
      tween: Tween(end: left),
      duration: ScreenOneMotion.myListMove,
      curve: ScreenOneMotion.curve,
      builder: (context, left, child) =>
          Transform.translate(offset: Offset(left, 0), child: child),
      child: RepaintBoundary(child: child),
    ),
  );
}

/// What « Ma liste » says of a title: its name, its rating, its year and its
/// length, its genres, its summary, and how far it was watched.
class MyListSheet extends StatelessWidget {
  /// Beside the poster open of the single file.
  const new file({
    required this.title,
    this.rating,
    this.info = '',
    this.genres = '',
    this.overview = '',
    this.progress,
    this.progressLabel = '',
    super.key,
  }) : _wall = false;

  /// At the left of the wall.
  const new wall({
    required this.title,
    this.rating,
    this.info = '',
    this.genres = '',
    this.overview = '',
    this.progress,
    this.progressLabel = '',
    super.key,
  }) : _wall = true;

  /// The whole name: « Dune : Troisième partie ».
  final String title;

  /// Its rating, if shown: « 8,5 ».
  final String? rating;

  /// « 2026 · 2 h 52 ».
  final String info;

  /// « Science-fiction, Aventure ».
  final String genres;

  /// Its summary: as many lines as there is room for.
  final String overview;

  /// How much of it was watched, from 0 to 1, if it was started.
  final double? progress;

  /// After the progress bar: « S3 · É2 · Il reste 41 min ».
  final String progressLabel;

  final bool _wall;

  static const _subtitleGap = 6.0;
  static const _infoGap = 16.0;
  static const _infoHeight = 34.0;
  static const _star = 24.0;
  static const _starGap = 8.0;
  static const _ratingGap = 22.0;
  static const _genresGap = 4.0;
  static const _overviewGap = 20.0;
  static const _barGap = 18.0;
  static const _wallBar = 140.0;
  static const _fileBar = 200.0;

  @override
  Widget build(BuildContext context) {
    final (name, subtitle) = TitleName.split(title);
    final rating = this.rating;
    final progress = this.progress;
    final bar = progress == null
        ? null
        : Row(
            spacing: _barGap,
            children: [
              SizedBox(
                width: _wall ? _wallBar : _fileBar,
                child: ProgressLine(progress),
              ),
              Flexible(
                child: Text(
                  progressLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: ScreenOneMyListText.progress,
                ),
              ),
            ],
          );
    return SizedBox.fromSize(
      size: _wall ? MyListMetrics.wallSheet : MyListMetrics.fileSheet,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            name,
            maxLines: _wall ? 3 : 2,
            overflow: TextOverflow.ellipsis,
            style: _wall
                ? ScreenOneMyListText.wallTitle
                : ScreenOneMyListText.fileTitle,
          ),
          if (subtitle.isNotEmpty) ...[
            const SizedBox(height: _subtitleGap),
            Text(
              subtitle,
              maxLines: _wall ? 2 : 1,
              overflow: TextOverflow.ellipsis,
              style: _wall
                  ? ScreenOneMyListText.wallSubtitle
                  : ScreenOneMyListText.fileSubtitle,
            ),
          ],
          const SizedBox(height: _infoGap),
          SizedBox(
            height: _infoHeight,
            child: Row(
              children: [
                if (rating != null) ...[
                  const ScreenOneIcon(
                    ScreenOneIcons.star,
                    size: _star,
                    color: ScreenOneColors.champagne,
                  ),
                  const SizedBox(width: _starGap),
                  Text(rating, style: ScreenOnePictureText.rating),
                  const SizedBox(width: _ratingGap),
                ],
                Flexible(
                  child: Text(
                    info,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: ScreenOneShowcaseText.heroInfo,
                  ),
                ),
              ],
            ),
          ),
          if (genres.isNotEmpty) ...[
            const SizedBox(height: _genresGap),
            Text(
              genres,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: ScreenOneMyListText.genres,
            ),
          ],
          if (_wall && bar != null) ...[const SizedBox(height: _infoGap), bar],
          const SizedBox(height: _overviewGap),
          Flexible(child: _Overview(overview, most: _wall ? 6 : 5)),
          if (!_wall && bar != null) ...[
            const SizedBox(height: _overviewGap),
            bar,
          ],
        ],
      ),
    );
  }
}

/// A summary on [most] lines, or on the whole lines there is room for.
class _Overview extends StatelessWidget {
  const new(this.text, {required this.most});

  final String text;
  final int most;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, room) {
      const style = ScreenOneMyListText.overview;
      final size = MediaQuery.textScalerOf(context).scale(style.fontSize!);
      final lines = min(most, room.maxHeight ~/ (size * style.height!));
      if (lines < 1 || text.isEmpty) return const SizedBox.shrink();
      return Text(
        text,
        maxLines: lines,
        overflow: TextOverflow.ellipsis,
        style: style,
      );
    },
  );
}

/// « Ma liste » with nothing in it: what it says, how to fill it, and a fan
/// of posters.
class MyListEmpty extends StatelessWidget {
  /// Says [title], then [text], with [button] under them.
  const new({
    required this.title,
    required this.text,
    required this.button,
    this.posters = const [],
    super.key,
  });

  /// « Ma liste est vide ».
  final String title;

  /// How to fill it.
  final String text;

  /// « Voir les films ».
  final Widget button;

  /// The posters of the fan: the one in front, then those at its sides. It
  /// shows when there are three.
  final List<ImageProvider> posters;

  static const _top = 392.0;
  static const _textGap = 18.0;
  static const _buttonGap = 48.0;

  /// The fan, on the screen: the one in front, larger, between two others.
  static const _front = Rect.fromLTWH(1274, 266, 352, 528);
  static const _left = Rect.fromLTWH(1120, 306, 320, 480);
  static const _right = Rect.fromLTWH(1460, 306, 320, 480);
  static const double _tilt = 8 * pi / 180;

  static const _sideLook = PictureLook(
    brightness: 0.42,
    saturation: 1,
    edge: ScreenOneColors.edge,
  );

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      if (posters case [final front, final left, final right, ...])
        for (final (place, image, tilt, look) in [
          (_left, left, -_tilt, _sideLook),
          (_right, right, _tilt, _sideLook),
          (_front, front, 0.0, PictureLook.thumbnail),
        ])
          Positioned.fromRect(
            rect: place,
            child: ExcludeSemantics(
              child: Transform.rotate(
                angle: tilt,
                child: PictureCard(
                  image: image,
                  size: place.size,
                  radius: ScreenOneRadius.emptyPoster,
                  selected: false,
                  look: look,
                  lift: 0,
                  scale: 1,
                  shadows: ScreenOneShadows.fanPosterFront,
                  selectedShadows: ScreenOneShadows.fanPosterFront,
                ),
              ),
            ),
          ),
      Positioned(
        left: ScreenOneSpace.screenMargin,
        top: _top,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: ScreenOneText.screenTitle),
            const SizedBox(height: _textGap),
            Text(text, style: ScreenOneText.body),
            const SizedBox(height: _buttonGap),
            button,
          ],
        ),
      ),
    ],
  );
}

/// What stands in for « Ma liste » while it is read: a wall.
class MyListSkeleton extends StatelessWidget {
  /// The wall, still on its way.
  const new({super.key});

  static const _columns = 6;
  static const _lines = 3;
  static const _gap = 24.0;

  @override
  Widget build(BuildContext context) {
    final (:poster, :gap) = MyListMetrics.wallOf(_columns);
    return Skeleton(
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            left: ScreenOneSpace.screenMargin,
            top: MyListMetrics.wallTop,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: _gap,
              children: [
                SkeletonText(
                  style: ScreenOneMyListText.wallTitle,
                  width: MyListMetrics.wallSheet.width,
                ),
                SkeletonText(
                  style: ScreenOneMyListText.overview,
                  width: MyListMetrics.wallSheet.width,
                  lines: 6,
                ),
              ],
            ),
          ),
          Positioned(
            left: MyListMetrics.wallLeft,
            top: MyListMetrics.wallTop,
            child: Column(
              spacing: gap,
              children: [
                for (var line = 0; line < _lines; line++)
                  SkeletonRow(
                    count: _columns,
                    step: poster.width + gap,
                    itemSize: poster,
                    item: SkeletonBox(
                      width: poster.width,
                      height: poster.height,
                      radius: ScreenOneRadius.wallPoster,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
