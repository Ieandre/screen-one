import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/live/state/live_list.dart';
import 'package:screen_one/live/ui/live_showcase.dart';
import 'package:screen_one/navigation/go_back.dart';
import 'package:screen_one/navigation/paths.dart';
import 'package:screen_one/pictures/data/network_picture.dart';
import 'package:screen_one/titles/state/logo_queue.dart';
import 'package:screen_one/titles/state/title_logic.dart';
import 'package:screen_one/titles/state/title_rows.dart';
import 'package:screen_one/titles/state/title_services.dart';
import 'package:screen_one/titles/state/title_source.dart';
import 'package:screen_one/titles/ui/title_backdrop.dart';
import 'package:screen_one/titles/ui/title_menu.dart';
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
  }) : channels = const [],
       onWatch = null,
       isRead = true;

  /// The row [title] of [channels], with what they show now: OK watches
  /// one with [onWatch].
  const new channels({
    required this.id,
    required this.title,
    required this.channels,
    required ValueChanged<LiveChannel> this.onWatch,
  }) : titles = const [],
       onSeeAll = null,
       isRead = true;

  /// The row [id], still being read: it shows nothing yet, and holds the
  /// rows under it for a moment.
  const new reading(this.id)
    : title = '',
      titles = const [],
      channels = const [],
      onSeeAll = null,
      onWatch = null,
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

  /// Its channels, in a row of channels.
  final List<LiveChannel> channels;

  /// Watches a channel of the row.
  final ValueChanged<LiveChannel>? onWatch;

  /// How many cards it shows.
  int get count => channels.length + titles.length + (onSeeAll == null ? 0 : 1);

  /// The channel of the card [column], in a row of channels.
  LiveChannel? channelAt(int column) =>
      column >= 0 && column < channels.length ? channels[column] : null;

  /// The title of the card [column]; none for « Tout voir ».
  RowTitle? titleAt(int column) =>
      column >= 0 && column < titles.length ? titles[column] : null;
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

/// The details to ask ahead for the titles [around] a card: those matched
/// with the metadata source, by kind and identifier there.
Set<(CatalogKind, int)> lookedAhead(Iterable<RowTitle?> around) => {
  for (final title in around)
    if (title?.title.metadata?.id case final id?) (title!.work.kind, id),
};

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
///   card « Tout voir », or watches the channel;
/// - Back goes back to the first row, then to the menu.
///
/// While the remote moves fast, the backdrop and the banner wait for it to
/// stop (CLAUDE.md, « Fond préparé »). Once it stops, the details of the
/// titles around are asked ahead ([lookedAhead]): the banner shows all of
/// them at once when the remote gets there. Then come the logos the cards
/// in view miss, one at a time ([LogoQueue]). While no row is shown yet and
/// rows are on their way, skeletons stand in for the banner and the rows.
class TitleShowcase extends ConsumerStatefulWidget {
  /// The showcase of [shelves]; [onReturn] is called each time the page is
  /// selected again, after another screen.
  const new({required this.shelves, this.empty, this.onReturn, super.key});

  /// The rows, from the top; empty ones are left out. A row still being
  /// read holds the rows under it, for [rowsPatience] at most: rows do not
  /// come above the one selected.
  final List<TitleShelf> shelves;

  /// In place of the banner while there is no row to show: why. Without
  /// it, skeletons while the rows are read, then nothing.
  final Widget? empty;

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

  /// The details asked ahead, of the card shown and around it
  /// ([_lookAround]).
  final _ahead =
      <(CatalogKind, int), ProviderSubscription<AsyncValue<TitleDetails?>>>{};

  /// The logos the cards in view miss.
  late final _logos = LogoQueue(_keepLogo);

  /// The opening of the app covers the page: a logo coming then would make
  /// it last, or move under it.
  var _covered = false;

  /// The details around the first card are to be asked after this frame.
  var _firstLookAsked = false;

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
    _lookAroundFirst();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final covered = LaunchCurtain.isOpening(context);
    if (_covered && !covered) _resumeLogos();
    _covered = covered;
  }

  @override
  void didUpdateWidget(TitleShowcase oldWidget) {
    super.didUpdateWidget(oldWidget);
    _openingMayEnd();
    _lookAroundFirst();
  }

  /// Before the remote moves, asks ahead the details around the first card,
  /// once the rows of this frame are shown: rows keep coming meanwhile.
  void _lookAroundFirst() {
    if (_shownAt.value != null || _firstLookAsked) return;
    _firstLookAsked = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _firstLookAsked = false;
      final shelves = _shelves;
      if (!mounted || _shownAt.value != null || shelves.isEmpty) return;
      final shelf = shelves[_rowOf(shelves)];
      _lookAround(shelf, _columnOf(shelf));
    });
  }

  /// Has the details of [title] kept, its logo with them: its card then
  /// shows it.
  Future<void> _keepLogo(TitleId title) async {
    if (!mounted) return;
    final (kind, id) = title;
    final language = ref.read(metadataLanguageProvider);
    final pages = await ref.read(titlePagesProvider.future);
    await pages.details(kind, id, language);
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
    _logos.pause();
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
    _logos.pause();
    _settle?.cancel();
    _settle = Timer(ScreenOneMotion.backdropWait, () {
      if (!mounted) return;
      _shownAt.value = (shelf.id, column);
      _lookAround(shelf, column);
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
    if (shelf.channelAt(column) case final channel?) {
      shelf.onWatch?.call(channel);
    } else if (shelf.titleAt(column) case final title?) {
      final work = title.work;
      unawaited(context.push(titleLocation(work.kind, work.key)));
    } else {
      shelf.onSeeAll?.call();
    }
  }

  /// The mouse is on the card [column] of [shelf]: it is selected.
  void _point(TitleShelf shelf, int column) {
    final shelves = _shelves;
    if (shelves.isEmpty) return;
    final selected = shelves[_rowOf(shelves)];
    if (selected.id == shelf.id && _columnOf(shelf) == column) return;
    _select(shelf, column);
  }

  void _focusChanged(bool inPage) {
    setState(() => _inPage = inPage);
    if (!inPage) return;
    if (_wasIn) widget.onReturn?.call();
    _wasIn = true;
  }

  /// The card the banner shows, in its row: the one selected once the
  /// remote stopped, [shownAt].
  (TitleShelf, int)? _shownCard(
    List<TitleShelf> shelves,
    (Object, int)? shownAt,
  ) {
    if (shelves.isEmpty) return null;
    final at =
        shownAt ??
        (shelves[_rowOf(shelves)].id, _columnOf(shelves[_rowOf(shelves)]));
    final shelf = shelves.firstWhere(
      (shelf) => shelf.id == at.$1,
      orElse: () => shelves[_rowOf(shelves)],
    );
    return (shelf, at.$2);
  }

  /// The title the banner shows for the card [column] of [shelf]: the last
  /// title of its row for a card « Tout voir ».
  static RowTitle? _titleShown(TitleShelf shelf, int column) =>
      shelf.titles.isEmpty
      ? null
      : shelf.titles[column.clamp(0, shelf.titles.length - 1)];

  /// Asks the details of the title of the card [column] of [shelf], and
  /// ahead those of the titles beside it, above and below it, once the
  /// remote stopped there; lets go those asked before, now farther. The
  /// banner of the card keeps the ones it shows.
  void _lookAround(TitleShelf shelf, int column) {
    final shelves = _shelves;
    final row = shelves.indexWhere((one) => one.id == shelf.id);
    if (row < 0) return;
    final around = [
      shelf.titleAt(column),
      shelf.titleAt(column - 1),
      shelf.titleAt(column + 1),
      for (final other in [
        if (row > 0) shelves[row - 1],
        if (row + 1 < shelves.length) shelves[row + 1],
      ])
        other.titleAt(_columnOf(other)),
    ];
    final wanted = lookedAhead(around);
    for (final key in _ahead.keys.toList()) {
      if (!wanted.contains(key)) _ahead.remove(key)?.close();
    }
    for (final (kind, id) in wanted) {
      _ahead.putIfAbsent((
        kind,
        id,
      ), () => ref.listenManual(showcaseDetailsProvider(kind, id), (_, _) {}));
    }
    if (!_covered) _resumeLogos();
  }

  /// The remote rests: the logos the cards miss are asked, but those on
  /// their way with the details asked ahead.
  void _resumeLogos() => _logos.resume(asked: _ahead.keys.toSet());

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    final cache = ref.watch(pictureCacheProvider.future);
    ImageProvider? picture(Uri? url) =>
        url == null ? null : NetworkPicture(url, cache: cache);
    final shelves = _shelves;
    final row = _rowOf(shelves);
    // Only the banner and the backdrop follow the card shown: the rows are
    // not built again when it changes (CLAUDE.md, « Performance »).
    Widget followShown(
      Widget Function(LiveChannel? channel, RowTitle? title) builder,
    ) => ValueListenableBuilder(
      valueListenable: _shownAt,
      builder: (context, shownAt, _) {
        final card = _shownCard(shelves, shownAt);
        final channel = card?.$1.channelAt(card.$2);
        return builder(
          channel,
          card == null || channel != null
              ? null
              : _titleShown(card.$1, card.$2),
        );
      },
    );
    // Nothing to read yet, and the page knows why: no skeleton then.
    final empty = shelves.isEmpty ? widget.empty : null;
    final waiting =
        shelves.isEmpty &&
        empty == null &&
        widget.shelves.any((shelf) => !shelf.isRead);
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
          backdrop: followShown(
            (channel, title) => Consumer(
              builder: (context, ref, _) => channel != null
                  ? TitleBackdrop(
                      image: picture(onAirOf(ref, channel)?.program.image),
                    )
                  : TitleBackdrop(
                      image: backdropOf(
                        title?.backdrop,
                        poster: title?.screenPoster,
                        picture: picture,
                      ),
                      ground: title == null ? null : TitleGround.of(title.name),
                    ),
            ),
          ),
          logo: ScreenOneLogo.small(text.appTitle),
          hero: SkeletonSwitch(
            skeleton: const ShowcaseHeroSkeleton(),
            child: waiting
                ? null
                : empty ??
                      followShown(
                        (channel, title) => channel != null
                            ? ShowcaseHeroSwitch(
                                id: channel.channel.key,
                                child: LiveShowcaseBanner(live: channel),
                              )
                            : title == null
                            ? const SizedBox.shrink()
                            : ShowcaseHeroSwitch(
                                id: (title.work.kind, title.work.key),
                                child: _ShowcaseBanner(
                                  title: title,
                                  text: text,
                                  picture: picture,
                                ),
                              ),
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

  /// Whether the row [below] the one selected is in view, were it only cut
  /// at the bottom of the screen.
  bool _inView(int below) =>
      below >= 0 &&
      below <= ShowcaseRows.inView(MediaQuery.sizeOf(context).height);

  Widget _rows(
    AppLocalizations text,
    List<TitleShelf> shelves,
    int row,
    ImageProvider? Function(Uri?) picture,
  ) => ShowcaseRows(
    selected: row,
    underMenu: !_inPage,
    rows: [
      for (final (place, shelf) in shelves.indexed)
        ShowcaseRow(
          title: shelf.title,
          count: shelf.count,
          column: _columnOf(shelf),
          card: (context, index, state) => Pointed(
            onPoint: () => _point(shelf, index),
            onPressed: () {
              _point(shelf, index);
              _press(shelf, index);
            },
            onMenu: switch (shelf.titleAt(index)) {
              null => null,
              final title => (at) {
                _point(shelf, index);
                unawaited(
                  showTitleMenu(
                    this.context,
                    ref,
                    at: at,
                    kind: title.work.kind,
                    work: title.work.key,
                    open: () => _press(shelf, index),
                    onChanged: widget.onReturn,
                  ),
                );
              },
            },
            child: switch ((shelf.channelAt(index), shelf.titleAt(index))) {
              (final channel?, _) => LiveShowcaseCard(
                live: channel,
                state: state,
                picture: picture,
              ),
              (_, final title?) => _ShowcaseTitleCard(
                title: title,
                state: state,
                picture: picture,
                logos: _inView(place - row) ? _logos : null,
              ),
              _ => SeeAllCard(
                label: text.catalogSeeAll,
                posters: [
                  for (final title in shelf.titles.take(3))
                    picture(title.poster),
                ],
                state: state,
              ),
            },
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
      rating: text.ratingOf(summary, title.title.imdb),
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

/// The card of [title] in a row: its backdrop, its logo once its details
/// are kept, and how far it was watched. Until they are, it asks [logos]
/// for them, if given.
class _ShowcaseTitleCard extends ConsumerStatefulWidget {
  const new({
    required this.title,
    required this.state,
    required this.picture,
    required this.logos,
  });

  final RowTitle title;
  final ShowcaseCardState state;
  final ImageProvider? Function(Uri?) picture;
  final LogoQueue? logos;

  @override
  ConsumerState<_ShowcaseTitleCard> createState() => _ShowcaseTitleCardState();
}

class _ShowcaseTitleCardState extends ConsumerState<_ShowcaseTitleCard> {
  /// The title whose name the card showed, for want of its logo: the name
  /// stays until the logo is there to take its place.
  TitleId? _named;

  @override
  void didUpdateWidget(_ShowcaseTitleCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.logos != oldWidget.logos) oldWidget.logos?.drop(this);
  }

  @override
  void dispose() {
    widget.logos?.drop(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.title;
    final id = switch (title.title.metadata?.id) {
      final id? => (title.work.kind, id),
      null => null,
    };
    final kept = id == null
        ? null
        : ref.watch(keptLogoProvider(id.$1, id.$2)).value;
    if (id != null && kept != null && !kept.known) {
      _named = id;
      widget.logos?.want(
        this,
        id,
        first: widget.state != ShowcaseCardState.next,
      );
    } else {
      widget.logos?.drop(this);
    }
    return ShowcaseCard(
      title: title.name,
      image: widget.picture(title.backdrop),
      poster: widget.picture(title.poster),
      logo: widget.picture(kept?.logo),
      nameUntilLogo: id != null && _named == id,
      progress: _progressOf(title),
      state: widget.state,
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
