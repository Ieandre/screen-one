import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/navigation/go_back.dart';
import 'package:screen_one/navigation/paths.dart';
import 'package:screen_one/pictures/data/network_picture.dart';
import 'package:screen_one/titles/state/title_logic.dart';
import 'package:screen_one/titles/state/title_rows.dart';
import 'package:screen_one/titles/state/title_source.dart';
import 'package:screen_one/titles/ui/title_text.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

/// A row of a showcase, as its screen gives it.
@immutable
final class TitleShelf {
  /// The row [title] of [titles]; [id] keeps it selected while rows come
  /// and go.
  const new({
    required this.id,
    required this.title,
    required this.titles,
    this.onSeeAll,
  }) : isRead = true;

  /// The row [id], still being read: it shows nothing yet, and holds the
  /// rows under it for a moment.
  const new reading(this.id)
    : title = '',
      titles = const [],
      onSeeAll = null,
      isRead = false;

  /// What tells it from the other rows of its screen.
  final Object id;

  /// Whether its titles are read.
  final bool isRead;

  /// Its title: « Nouveautés films ».
  final String title;

  /// Its titles.
  final List<RowTitle> titles;

  /// Opens every title of the row: a card « Tout voir » ends it.
  final VoidCallback? onSeeAll;

  /// How many cards it shows.
  int get count => titles.length + (onSeeAll == null ? 0 : 1);
}

/// The row [id] as [value] gives it: still being read, left out if it could
/// not be read, else the row [shelf] makes of what was read.
TitleShelf? shelfOf<T>(
  Object id,
  AsyncValue<T> value,
  TitleShelf Function(T read) shelf,
) => value.hasValue
    ? shelf(value.requireValue)
    : (value.hasError ? null : TitleShelf.reading(id));

/// How long the rows already read wait for a row above them still being
/// read: a row that comes later above would move the one selected.
const Duration rowsPatience = Duration(milliseconds: 1500);

/// The keys that press what is selected.
final Set<LogicalKeyboardKey> _okKeys = {
  LogicalKeyboardKey.enter,
  LogicalKeyboardKey.numpadEnter,
  LogicalKeyboardKey.select,
  LogicalKeyboardKey.gameButtonA,
};

/// A page of the menu showing titles in rows (`DirectionB.dc.html`,
/// `Catalogue.dc.html`): the home, Films and Séries.
///
/// The title selected fills the screen behind its banner; its row is under
/// the banner, the next one below. With the remote:
/// - the arrows move through the rows; up from the first one goes to the
///   menu;
/// - OK opens the page of the title, or every title of the row from its
///   card « Tout voir »;
/// - Back goes back to the first row, then to the menu.
///
/// While the remote moves fast, the backdrop and the banner wait for it to
/// stop (CLAUDE.md, « Fond préparé »). While no row is shown yet and rows
/// are on their way, skeletons stand in for the banner and the rows.
class TitleShowcase extends ConsumerStatefulWidget {
  /// The showcase of [shelves]; [onReturn] is called each time the page is
  /// selected again, after another screen.
  const new({required this.shelves, this.onReturn, super.key});

  /// The rows, from the top; empty ones are left out. A row still being
  /// read holds the rows under it, for [rowsPatience] at most: rows do not
  /// come above the one selected.
  final List<TitleShelf> shelves;

  /// Called when the page is selected again: what was watched, and My
  /// list, may have changed.
  final VoidCallback? onReturn;

  @override
  ConsumerState<TitleShowcase> createState() => _TitleShowcaseState();
}

class _TitleShowcaseState extends ConsumerState<TitleShowcase> {
  /// The row selected, by its identifier.
  Object? _rowId;

  /// The card selected in each row, by the row's identifier.
  final _columns = <Object, int>{};

  /// The card whose title the banner and the backdrop show: the one
  /// selected once the remote stopped. Only the banner and the backdrop
  /// follow it: the rows are not built again when it changes (CLAUDE.md,
  /// « Performance »).
  final _shownAt = ValueNotifier<(Object, int)?>(null);

  Timer? _settle;

  /// The page has the selection, not the menu.
  var _inPage = true;

  /// The page had the selection once: the next time is a return.
  var _wasIn = false;

  /// The rows read wait for those above them, until it ends.
  Timer? _patience;

  /// Keeps the opening of the app until the rows are read, or the patience
  /// ends.
  CurtainHold? _opening;

  List<TitleShelf> get _shelves {
    final waiting = _patience?.isActive ?? true;
    return [
      for (final shelf in widget.shelves.takeWhile(
        (shelf) => shelf.isRead || !waiting,
      ))
        if (shelf.count > 0) shelf,
    ];
  }

  @override
  void initState() {
    super.initState();
    _patience = Timer(rowsPatience, () {
      _openingMayEnd();
      if (mounted) setState(() {});
    });
    _opening = LaunchCurtain.hold(context);
    _openingMayEnd();
  }

  @override
  void didUpdateWidget(TitleShowcase oldWidget) {
    super.didUpdateWidget(oldWidget);
    _openingMayEnd();
  }

  /// The rows are read, or are waited for no longer: the opening may end.
  void _openingMayEnd() {
    final waiting = _patience?.isActive ?? false;
    if (waiting && widget.shelves.any((shelf) => !shelf.isRead)) return;
    _opening?.release();
    _opening = null;
  }

  int _rowOf(List<TitleShelf> shelves) {
    final index = shelves.indexWhere((shelf) => shelf.id == _rowId);
    return index < 0 ? 0 : index;
  }

  int _columnOf(TitleShelf shelf) =>
      (_columns[shelf.id] ?? 0).clamp(0, shelf.count - 1);

  @override
  void dispose() {
    _opening?.release();
    _settle?.cancel();
    _patience?.cancel();
    _shownAt.dispose();
    super.dispose();
  }

  void _select(TitleShelf shelf, int column) {
    final shelves = _shelves;
    if (_shownAt.value == null && shelves.isNotEmpty) {
      // The banner keeps the title it shows until the selection stops.
      final current = shelves[_rowOf(shelves)];
      _shownAt.value = (current.id, _columnOf(current));
    }
    setState(() {
      _rowId = shelf.id;
      _columns[shelf.id] = column;
    });
    _settle?.cancel();
    _settle = Timer(ScreenOneMotion.backdropWait, () {
      if (mounted) _shownAt.value = (shelf.id, column);
    });
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final shelves = _shelves;
    if (shelves.isEmpty) return KeyEventResult.ignored;
    final row = _rowOf(shelves);
    final shelf = shelves[row];
    final column = _columnOf(shelf);
    final key = event.logicalKey;
    if (_okKeys.contains(key)) {
      if (event is KeyDownEvent) _press(shelf, column);
      return KeyEventResult.handled;
    }
    switch (key) {
      case LogicalKeyboardKey.arrowUp:
        // Up from the first row: the menu answers.
        if (row == 0) return KeyEventResult.ignored;
        final above = shelves[row - 1];
        _select(above, _columnOf(above));
      case LogicalKeyboardKey.arrowDown:
        if (row + 1 < shelves.length) {
          final below = shelves[row + 1];
          _select(below, _columnOf(below));
        }
      case LogicalKeyboardKey.arrowLeft:
        if (column > 0) _select(shelf, column - 1);
      case LogicalKeyboardKey.arrowRight:
        if (column + 1 < shelf.count) _select(shelf, column + 1);
      default:
        return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  /// Back: to the first row; from there, the menu answers.
  void _back() {
    final shelves = _shelves;
    if (shelves.isNotEmpty && _rowOf(shelves) > 0) {
      final first = shelves.first;
      _select(first, _columnOf(first));
      return;
    }
    Actions.maybeInvoke(context, const GoBackIntent());
  }

  void _press(TitleShelf shelf, int column) {
    if (column < shelf.titles.length) {
      final work = shelf.titles[column].work;
      unawaited(context.push(titleLocation(work.kind, work.key)));
    } else {
      shelf.onSeeAll?.call();
    }
  }

  void _tap(TitleShelf shelf, int column) {
    final shelves = _shelves;
    final selected =
        shelves.isNotEmpty &&
        shelves[_rowOf(shelves)].id == shelf.id &&
        _columnOf(shelf) == column;
    if (selected) {
      _press(shelf, column);
    } else {
      _select(shelf, column);
    }
  }

  void _focusChanged(bool inPage) {
    setState(() => _inPage = inPage);
    if (!inPage) return;
    if (_wasIn) widget.onReturn?.call();
    _wasIn = true;
  }

  /// The title the banner shows: the one of the card selected once the
  /// remote stopped, [shownAt]; the last title of its row for a card
  /// « Tout voir ».
  RowTitle? _shownTitle(List<TitleShelf> shelves, (Object, int)? shownAt) {
    if (shelves.isEmpty) return null;
    final at =
        shownAt ??
        (shelves[_rowOf(shelves)].id, _columnOf(shelves[_rowOf(shelves)]));
    final shelf = shelves.firstWhere(
      (shelf) => shelf.id == at.$1,
      orElse: () => shelves[_rowOf(shelves)],
    );
    if (shelf.titles.isEmpty) return null;
    return shelf.titles[at.$2.clamp(0, shelf.titles.length - 1)];
  }

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    final cache = ref.watch(pictureCacheProvider.future);
    ImageProvider? picture(Uri? url) =>
        url == null ? null : NetworkPicture(url, cache: cache);
    final shelves = _shelves;
    final row = _rowOf(shelves);
    final waiting =
        shelves.isEmpty && widget.shelves.any((shelf) => !shelf.isRead);
    return Actions(
      actions: {
        GoBackIntent: CallbackAction<GoBackIntent>(
          onInvoke: (_) {
            _back();
            return null;
          },
        ),
      },
      child: Focus(
        autofocus: true,
        onKeyEvent: _onKey,
        onFocusChange: _focusChanged,
        child: ShowcaseLayout(
          backdrop: ValueListenableBuilder(
            valueListenable: _shownAt,
            builder: (context, shownAt, _) => TitleBackdrop(
              image: picture(_shownTitle(shelves, shownAt)?.backdrop),
            ),
          ),
          logo: ScreenOneLogo.small(text.appTitle),
          hero: SkeletonSwitch(
            skeleton: const ShowcaseHeroSkeleton(),
            child: waiting
                ? null
                : ValueListenableBuilder(
                    valueListenable: _shownAt,
                    builder: (context, shownAt, _) {
                      final shown = _shownTitle(shelves, shownAt);
                      return shown == null
                          ? const SizedBox.shrink()
                          : ShowcaseHeroSwitch(
                              id: (shown.work.kind, shown.work.key),
                              child: _ShowcaseBanner(
                                title: shown,
                                text: text,
                                picture: picture,
                              ),
                            );
                    },
                  ),
          ),
          rows: SkeletonSwitch(
            skeleton: const ShowcaseRowsSkeleton(),
            child: waiting ? null : _rows(text, shelves, row, picture),
          ),
        ),
      ),
    );
  }

  Widget _rows(
    AppLocalizations text,
    List<TitleShelf> shelves,
    int row,
    ImageProvider? Function(Uri?) picture,
  ) => ShowcaseRows(
    selected: row,
    underMenu: !_inPage,
    rows: [
      for (final shelf in shelves)
        ShowcaseRow(
          title: shelf.title,
          count: shelf.count,
          column: _columnOf(shelf),
          card: (context, index, state) => GestureDetector(
            onTap: () => _tap(shelf, index),
            child: index < shelf.titles.length
                ? _ShowcaseTitleCard(
                    title: shelf.titles[index],
                    state: state,
                    picture: picture,
                  )
                : SeeAllCard(
                    label: text.catalogSeeAll,
                    posters: [
                      for (final title in shelf.titles.take(3))
                        picture(title.poster),
                    ],
                    state: state,
                  ),
          ),
        ),
    ],
  );
}

/// The banner of the title [title]: its logo once its details are had,
/// its rating, its line of details, its summary, and where it resumes.
class _ShowcaseBanner extends ConsumerWidget {
  const new({required this.title, required this.text, required this.picture});

  final RowTitle title;
  final AppLocalizations text;
  final ImageProvider? Function(Uri?) picture;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final work = title.work;
    final summary = title.title.metadata;
    final details = summary == null
        ? null
        : ref.watch(showcaseDetailsProvider(work.kind, summary.id)).value;
    final series = work.kind == CatalogKind.series;
    final versions = work.versions;
    final version = versions.isEmpty
        ? null
        : versions[recommendedAs(versions, ref.watch(versionChoiceProvider))];
    return ShowcaseHero(
      title: title.name,
      logo: picture(details?.logo),
      rating: text.ratingOf(summary),
      info: text.infoLine(
        year: work.year ?? summary?.releaseDate?.year,
        genres: [
          for (final genre
              in (details?.summary ?? summary)?.genres ?? <Genre>{})
            text.genreOf(genre),
        ],
        runtime: series ? null : details?.runtime,
        seasons: series
            ? details?.seasons.where((season) => season.number > 0).length
            : null,
      ),
      badges: version == null ? const [] : text.badgesOf(version.tags),
      overview: summary?.overview ?? '',
      progress: _progressOf(title),
      progressLabel: text.rowResumeLabel(title),
    );
  }
}

/// The card of [title] in a row: its backdrop, its logo when its details
/// were kept, and how far it was watched.
class _ShowcaseTitleCard extends ConsumerWidget {
  const new({required this.title, required this.state, required this.picture});

  final RowTitle title;
  final ShowcaseCardState state;
  final ImageProvider? Function(Uri?) picture;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = title.title.metadata;
    final logo = summary == null
        ? null
        : ref.watch(keptLogoProvider(title.work.kind, summary.id)).value;
    return ShowcaseCard(
      title: title.name,
      image: picture(title.backdrop),
      logo: picture(logo),
      progress: _progressOf(title),
      state: state,
    );
  }
}

/// How far [title] was watched, for its progress bar: none for the next
/// episode of a series, not started yet. Null without a bar.
double? _progressOf(RowTitle title) => switch (title) {
  RowTitle(next: _?) => 0,
  RowTitle(progress: final progress?) => shareWatched(progress),
  _ => null,
};
