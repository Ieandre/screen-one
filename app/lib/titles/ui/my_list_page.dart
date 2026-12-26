import 'dart:async';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/navigation/go_back.dart';
import 'package:screen_one/navigation/menu_page.dart';
import 'package:screen_one/navigation/paths.dart';
import 'package:screen_one/pictures/data/network_picture.dart';
import 'package:screen_one/player/state/playback_plan.dart';
import 'package:screen_one/titles/state/my_list.dart';
import 'package:screen_one/titles/state/resume_plan.dart';
import 'package:screen_one/titles/state/title_logic.dart';
import 'package:screen_one/titles/state/title_page_state.dart' hide titleWork;
import 'package:screen_one/titles/state/title_rows.dart';
import 'package:screen_one/titles/ui/title_menu.dart';
import 'package:screen_one/titles/ui/title_text.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

/// The keys that press what is selected.
final Set<LogicalKeyboardKey> _okKeys = {
  LogicalKeyboardKey.enter,
  LogicalKeyboardKey.numpadEnter,
  LogicalKeyboardKey.select,
  LogicalKeyboardKey.gameButtonA,
};

/// Where the selection is on the page.
enum _Zone { posters, buttons, tabs }

/// The buttons of the title selected, from the left.
enum _Button { play, list }

/// « Ma liste » (`MaListe.dc.html`): the movies and series added with + on
/// their page, those to go on with first, those seen already last. What is
/// known of the one selected shows beside, with what plays it and what takes
/// it off the list.
///
/// Up to six titles hang in a single file of large posters; more make a
/// wall ([MyListLayoutKind]). The whole list decides, tabs aside, and only
/// when the page is selected: it keeps its shape while titles are taken off.
///
/// With the remote:
/// - in the file, left and right move, down goes to the buttons and up to
///   the tabs;
/// - on the wall, the arrows move from poster to poster; left of the first
///   column are the buttons, above the first line the tabs;
/// - OK on a poster opens the page of its title;
/// - up from the tabs, or Back from the first poster, the menu answers.
///
/// It is read again each time it is selected, as a title may have been
/// added, or watched, meanwhile.
class MyListPage extends ConsumerStatefulWidget {
  /// « Ma liste ».
  const new({super.key});

  /// The kinds of the tabs, from the left: all, the movies, the series.
  static const kinds = <CatalogKind?>[
    null,
    CatalogKind.movie,
    CatalogKind.series,
  ];

  @override
  ConsumerState<MyListPage> createState() => _MyListPageState();
}

class _MyListPageState extends ConsumerState<MyListPage> {
  _Zone _zone = _Zone.posters;
  _Button _button = _Button.play;

  /// The tab in use, and the one selected while the tabs are.
  var _kind = 0;
  var _tab = 0;

  /// The title selected, and its place when it was: the title that took it
  /// is selected once it left the list.
  Object? _id;
  var _index = 0;

  /// The title whose sheet shows: the one selected once the remote stopped.
  Object? _said;
  Timer? _settle;

  /// The poster under the mouse, selected if it stays there.
  Timer? _pointed;
  int? _pointedAt;

  /// The title taken off the list, still shown until the selection leaves
  /// it.
  MyListTitle? _removed;

  /// How the titles are shown; decided once the list is read, each time the
  /// page is selected.
  MyListLayoutKind? _layout;
  var _layoutDue = true;

  /// The page has the selection, not the menu.
  var _inPage = true;

  /// The page had the selection once: the next time is a return.
  var _wasIn = false;

  /// What plays the title is being worked out: a second press waits.
  var _starting = false;

  var _message = '';
  var _messageShown = false;
  Timer? _hideMessage;

  /// What the page shows, read at its last build: the keys act on it.
  List<MyListTitle> _titles = const [];
  var _isEmpty = false;

  @override
  void dispose() {
    _settle?.cancel();
    _pointed?.cancel();
    _hideMessage?.cancel();
    super.dispose();
  }

  /// The place of the title selected among the [_titles].
  int get _selected {
    final index = _titles.indexWhere((title) => title.id == _id);
    return index < 0 ? min(_index, max(0, _titles.length - 1)) : index;
  }

  int get _columns {
    final columns = _layout?.columns ?? 0;
    return columns == 0
        ? 0
        : MyListMetrics.columnsIn(MediaQuery.sizeOf(context).width, columns);
  }

  static List<MyListTitle> _ofKind(List<MyListTitle> titles, int tab) {
    final kind = MyListPage.kinds[tab];
    return [
      for (final title in titles)
        if (kind == null || title.work.kind == kind) title,
    ];
  }

  // The keys.

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    final ok = _okKeys.contains(key);
    // OK waits for each press; the arrows go on when held down.
    if (ok && event is! KeyDownEvent) return KeyEventResult.handled;
    if (_isEmpty) {
      if (!ok) return KeyEventResult.ignored;
      _toMovies();
      return KeyEventResult.handled;
    }
    if (_titles.isEmpty) return KeyEventResult.ignored;
    final action = switch (_zone) {
      _Zone.tabs => _tabsKey(key, ok: ok),
      _Zone.buttons => _buttonsKey(key, ok: ok),
      _Zone.posters => _postersKey(key, ok: ok),
    };
    if (action == null) return KeyEventResult.ignored;
    action();
    return KeyEventResult.handled;
  }

  /// What [key] does in the tabs; null when the menu answers.
  VoidCallback? _tabsKey(LogicalKeyboardKey key, {required bool ok}) =>
      switch (key) {
        LogicalKeyboardKey.arrowLeft => () => _moveTab(-1),
        LogicalKeyboardKey.arrowRight => () => _moveTab(1),
        LogicalKeyboardKey.arrowDown => () => _to(_Zone.posters),
        _ when ok => () => _choose(_tab),
        _ => null,
      };

  VoidCallback? _buttonsKey(LogicalKeyboardKey key, {required bool ok}) {
    final wall = _columns > 0;
    return switch (key) {
      LogicalKeyboardKey.arrowLeft => () => _toButton(_Button.play),
      LogicalKeyboardKey.arrowRight when wall && _button == _Button.list =>
        () => _to(_Zone.posters),
      LogicalKeyboardKey.arrowRight => () => _toButton(_Button.list),
      LogicalKeyboardKey.arrowUp => wall ? _toTabs : () => _to(_Zone.posters),
      LogicalKeyboardKey.arrowDown => () {},
      _ when ok => () => _pressButton(_button),
      _ => null,
    };
  }

  VoidCallback? _postersKey(LogicalKeyboardKey key, {required bool ok}) {
    final index = _selected;
    final last = _titles.length - 1;
    final columns = _columns;
    if (ok) return () => _open(_titles[index]);
    if (columns == 0) {
      return switch (key) {
        LogicalKeyboardKey.arrowLeft => () => _select(max(0, index - 1)),
        LogicalKeyboardKey.arrowRight => () => _select(min(last, index + 1)),
        LogicalKeyboardKey.arrowDown => () => _toButton(_Button.play),
        LogicalKeyboardKey.arrowUp => _toTabs,
        _ => null,
      };
    }
    final column = index % columns;
    return switch (key) {
      LogicalKeyboardKey.arrowLeft =>
        column == 0 ? () => _toButton(_Button.play) : () => _select(index - 1),
      LogicalKeyboardKey.arrowRight => () {
        if (column < columns - 1 && index < last) _select(index + 1);
      },
      LogicalKeyboardKey.arrowDown => () {
        // The last line may not be full: to its last poster.
        if (index ~/ columns < last ~/ columns) {
          _select(min(last, index + columns));
        }
      },
      LogicalKeyboardKey.arrowUp =>
        index < columns ? _toTabs : () => _select(index - columns),
      _ => null,
    };
  }

  /// Back: from the buttons to the poster; from a poster to the first one;
  /// from there, and from the tabs, the menu answers.
  void _back() {
    if (!_isEmpty && _titles.isNotEmpty) {
      if (_zone == _Zone.buttons) {
        _to(_Zone.posters);
        return;
      }
      if (_zone == _Zone.posters && _selected > 0) {
        _select(0);
        return;
      }
    }
    Actions.maybeInvoke(context, const GoBackIntent());
  }

  // Moving.

  void _to(_Zone zone) => setState(() => _zone = zone);

  void _toTabs() => setState(() {
    _zone = _Zone.tabs;
    _tab = _kind;
  });

  void _toButton(_Button button) {
    _keepSelected();
    setState(() {
      _zone = _Zone.buttons;
      _button = button;
    });
  }

  /// The title selected stays so if the list is read again in another
  /// order: once it was watched, it changes part.
  void _keepSelected() {
    _index = _selected;
    _id = _titles[_index].id;
  }

  void _moveTab(int step) => setState(
    () => _tab = (_tab + step).clamp(0, MyListPage.kinds.length - 1),
  );

  void _select(int index) {
    final id = _titles[index].id;
    // The sheet keeps the title it shows until the remote stops.
    _said ??= _titles[_selected].id;
    setState(() {
      _zone = _Zone.posters;
      _id = id;
      _index = index;
    });
    if (_removed case final removed? when removed.id != id) {
      final place = _titles.indexWhere((title) => title.id == removed.id);
      if (place >= 0 && place < index) _index--;
      _forgetRemoved();
    }
    _settle?.cancel();
    _settle = Timer(ScreenOneMotion.myListWait, () {
      if (mounted) setState(() => _said = id);
    });
  }

  /// The title taken off the list leaves the screen: the selection left it.
  void _forgetRemoved() {
    final removed = _removed;
    if (removed == null) return;
    _removed = null;
    ref.read(myListProvider.notifier).forget(removed);
  }

  void _choose(int tab) {
    final text = AppLocalizations.of(context);
    final left = [
      for (final title in ref.read(myListProvider).value ?? <MyListTitle>[])
        if (title.id != _removed?.id) title,
    ];
    if (left.isNotEmpty && _ofKind(left, tab).isEmpty) {
      _say(tab == 1 ? text.myListNoMovie : text.myListNoSeries);
      return;
    }
    _settle?.cancel();
    setState(() {
      _zone = _Zone.tabs;
      _kind = tab;
      _tab = tab;
      _id = null;
      _index = 0;
      _said = null;
    });
    _forgetRemoved();
  }

  void _say(String message) {
    setState(() {
      _message = message;
      _messageShown = true;
    });
    _hideMessage?.cancel();
    _hideMessage = Timer(ScreenOneMotion.notification, () {
      if (mounted) setState(() => _messageShown = false);
    });
  }

  // What is pressed.

  void _open(MyListTitle title) {
    _keepSelected();
    unawaited(context.push(titleLocation(title.work.kind, title.work.key)));
  }

  void _toMovies() => context.go(MenuPage.films.path);

  /// The wheel over the single file: to the next poster.
  void _wheel(int step) {
    final to = (_selected + step).clamp(0, _titles.length - 1);
    if (to != _selected) _select(to);
  }

  /// A poster of the wall is pressed: its title opens. In the single file,
  /// the poster opens in its place first, and moves the others.
  void _tapPoster(int index) {
    if (_columns > 0 || _zone == _Zone.posters && index == _selected) {
      _pointed?.cancel();
      _select(index);
      _open(_titles[index]);
    } else {
      _select(index);
    }
  }

  /// The mouse is on the poster at [index] of the wall: it is selected if
  /// it stays there. On its way to the buttons, it only passes over it.
  void _point(int index) {
    if (_columns == 0) return;
    if (index == _pointedAt && (_pointed?.isActive ?? false)) return;
    _pointedAt = index;
    _pointed?.cancel();
    if (_zone == _Zone.posters && index == _selected) return;
    _pointed = Timer(ScreenOneMotion.pointed, () {
      if (mounted && index < _titles.length) _select(index);
    });
  }

  /// The mouse is on a button: what it passed over is not selected.
  void _pointButton(_Button button) {
    _pointed?.cancel();
    if (_zone != _Zone.buttons || _button != button) _toButton(button);
  }

  void _pressButton(_Button button) {
    _toButton(button);
    final title = _titles[_selected];
    switch (button) {
      case _Button.play:
        unawaited(_play(title));
      case _Button.list:
        unawaited(_toggle(title));
    }
  }

  Future<void> _toggle(MyListTitle title) async {
    final list = ref.read(myListProvider.notifier);
    if (_removed?.id == title.id) {
      setState(() => _removed = null);
      await list.putBack(title);
    } else {
      setState(() => _removed = title);
      await list.remove(title);
    }
  }

  /// Plays [title] from where it was left; opens its page when it cannot be
  /// played from here.
  Future<void> _play(MyListTitle title) async {
    if (_starting) return;
    _starting = true;
    final work = title.work;
    // Kept while it is worked out, whatever the page shows meanwhile.
    final playing = ref.listenManual(
      resumePlanProvider(work.kind, work.key).future,
      (_, _) {},
    );
    try {
      final plan = await playing.read();
      if (!mounted) return;
      if (plan == null) {
        _open(title);
        return;
      }
      ref.read(playerQueueProvider.notifier).play(plan);
      await context.push(playerPath);
    } finally {
      playing.close();
      _starting = false;
    }
    // Back from the player: the next time goes on from there.
    if (mounted) ref.invalidate(titleProgressProvider(work.kind, work.key));
  }

  void _focusChanged(bool inPage) {
    setState(() => _inPage = inPage);
    if (!inPage) return;
    if (_wasIn) {
      _removed = null;
      _layoutDue = true;
      ref.invalidate(myListProvider);
    }
    _wasIn = true;
  }

  // The page.

  /// Takes what was read into account: how the titles are shown, once, and
  /// the tab in use, which gives way when nothing is left in it.
  void _follow(AsyncValue<List<MyListTitle>> read) {
    final all = read.value;
    if (all == null) return;
    if (_layoutDue && !read.isLoading) {
      _layout = MyListLayoutKind.of(all.length);
      _layoutDue = false;
    }
    _isEmpty = all.isEmpty;
    _titles = _ofKind(all, _kind);
    if (_titles.isEmpty && all.isNotEmpty) {
      _kind = _tab = 0;
      _titles = all;
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    final cache = ref.watch(pictureCacheProvider.future);
    ImageProvider? picture(Uri? url) =>
        url == null ? null : NetworkPicture(url, cache: cache);
    final read = ref.watch(myListProvider);
    _follow(read);
    final titles = _titles;
    if (titles.isNotEmpty && _zone == _Zone.buttons) {
      // Worked out as the button is reached: pressing it plays at once.
      final work = titles[_selected].work;
      ref.watch(resumePlanProvider(work.kind, work.key));
    }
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
        child: titles.isEmpty
            ? _noTitle(text, picture, waiting: !read.hasValue)
            : _list(text, titles, picture),
      ),
    );
  }

  /// The list still on its way, or empty.
  Widget _noTitle(
    AppLocalizations text,
    ImageProvider? Function(Uri?) picture, {
    required bool waiting,
  }) {
    final posters = !_isEmpty
        ? const <ImageProvider>[]
        : [
            for (final url
                in ref.watch(myListEmptyPostersProvider).value ?? const <Uri>[])
              ?picture(url),
          ];
    return MyListLayout(
      title: _isEmpty ? null : text.menuMyList,
      tabs: const [],
      ambient: posters.firstOrNull,
      body: SkeletonSwitch(
        skeleton: const MyListSkeleton(),
        child: waiting
            ? null
            : _isEmpty
            ? MyListEmpty(
                title: text.myListEmpty,
                text: text.myListEmptyHint,
                posters: posters,
                button: PrimaryButton(
                  label: text.myListSeeMovies,
                  icon: null,
                  selected: _inPage,
                  onPressed: _toMovies,
                ),
              )
            : const SizedBox.shrink(),
      ),
    );
  }

  Widget _list(
    AppLocalizations text,
    List<MyListTitle> titles,
    ImageProvider? Function(Uri?) picture,
  ) {
    final selected = _selected;
    final title = titles[selected];
    final columns = _columns;
    final ringed = _inPage && _zone == _Zone.posters;
    final posters = [
      for (final (index, one) in titles.indexed)
        MyListPoster(
          id: one.id,
          title: one.row.name,
          // Large in the single file.
          image: picture(columns == 0 ? one.row.screenPoster : one.row.poster),
          detail: _detailOf(text, one),
          progress: _progressOf(one),
          part: one.part.index,
          watched: one.part == MyListPart.watched,
          removed: one.id == _removed?.id,
          onPressed: () => _tapPoster(index),
          onPoint: () => _point(index),
          onMenu: (at) => unawaited(
            showTitleMenu(
              context,
              ref,
              at: at,
              kind: one.work.kind,
              work: one.work.key,
              open: () => _open(one),
            ),
          ),
        ),
    ];
    final said = titles.firstWhere(
      (one) => one.id == _said,
      orElse: () => title,
    );
    return MyListLayout(
      title: text.menuMyList,
      tabs: [
        for (final (index, label) in [
          text.myListAll,
          text.myListMovies,
          text.myListSeries,
        ].indexed)
          Pointed(
            onPoint: () => setState(() {
              _zone = _Zone.tabs;
              _tab = index;
            }),
            child: ChoiceTab(
              label: label,
              current: index == _kind,
              selected: _inPage && _zone == _Zone.tabs && index == _tab,
              onPressed: () => _choose(index),
            ),
          ),
      ],
      ambient: picture(title.row.poster),
      notification: NotificationToast(_message, visible: _messageShown),
      body: columns == 0
          ? WheelSteps(
              onVertical: _wheel,
              onHorizontal: _wheel,
              child: MyListFile(
                posters: posters,
                partNames: {
                  MyListPart.started.index: text.myListStarted,
                  MyListPart.toWatch.index: text.myListToWatch,
                  MyListPart.watched.index: text.myListWatchedPart,
                },
                selected: selected,
                ringed: ringed,
                sheet: said.id == title.id
                    ? _Sheet(title: title, wall: false)
                    : null,
                buttons: _buttons(text, title),
              ),
            )
          : MyListWall(
              posters: posters,
              columns: columns,
              selected: selected,
              ringed: ringed,
              sheetId: said.id,
              sheet: _Sheet(title: said, wall: true),
              buttons: _buttons(text, title),
            ),
    );
  }

  Widget _buttons(AppLocalizations text, MyListTitle title) {
    final removed = title.id == _removed?.id;
    bool isOn(_Button button) =>
        _inPage && _zone == _Zone.buttons && _button == button;
    return Row(
      spacing: MyListMetrics.buttonGap,
      children: [
        Pointed(
          onPoint: () => _pointButton(_Button.play),
          child: _playButton(text, title, selected: isOn(_Button.play)),
        ),
        Pointed(
          onPoint: () => _pointButton(_Button.list),
          child: RoundButton(
            icon: removed ? ScreenOneIcons.add : ScreenOneIcons.check,
            label: removed ? text.myListPutBack : text.myListRemove,
            spoken: removed
                ? text.myListPutBackSpoken
                : text.myListRemoveSpoken,
            selected: isOn(_Button.list),
            onPressed: () => _pressButton(_Button.list),
          ),
        ),
      ],
    );
  }

  Widget _playButton(
    AppLocalizations text,
    MyListTitle title, {
    required bool selected,
  }) {
    final row = title.row;
    final label = switch (title.part) {
      MyListPart.watched => text.myListWatchAgain,
      MyListPart.started when row.progress != null => text.titleResume,
      _ => text.titlePlay,
    };
    void press() => _pressButton(_Button.play);
    final episode = row.next ?? row.progress?.key;
    if (episode == null || episode.kind != CatalogKind.series) {
      return PrimaryButton(label: label, selected: selected, onPressed: press);
    }
    return PrimaryButton.detailed(
      label: label,
      detail: text.titleEpisodeShort(episode.season, episode.episode),
      selected: selected,
      onPressed: press,
    );
  }

  /// Under a poster of the file: « 2026 · Film ».
  String _detailOf(AppLocalizations text, MyListTitle title) => [
    if (_yearOf(title) case final year?) '$year',
    if (title.work.kind == CatalogKind.series)
      text.myListOneSeries
    else
      text.myListMovie,
  ].join(' · ');
}

int? _yearOf(MyListTitle title) =>
    title.work.year ?? title.row.title.metadata?.releaseDate?.year;

/// How far [title] was watched, for its bar: none for the next episode of a
/// series, not started yet.
double? _progressOf(MyListTitle title) => switch (title.row.progress) {
  final progress? => shareWatched(progress),
  null => null,
};

/// What is said of [title], with its length once its details are had.
class _Sheet extends ConsumerWidget {
  const new({required this.title, required this.wall});

  final MyListTitle title;

  /// At the left of the wall, rather than beside the poster open.
  final bool wall;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = AppLocalizations.of(context);
    final work = title.work;
    final kept = title.row.title.metadata;
    final details = kept == null
        ? null
        : ref.watch(showcaseDetailsProvider(work.kind, kept.id)).value;
    final summary = details?.summary ?? kept;
    final series = work.kind == CatalogKind.series;
    final info = text.infoLine(
      year: _yearOf(title),
      runtime: series ? null : details?.runtime,
      seasons: series
          ? details?.seasons.where((season) => season.number > 0).length
          : null,
    );
    final genres = [
      for (final genre in summary?.genres ?? const <Genre>{})
        text.genreOf(genre),
    ].take(3).join(', ');
    final progress = _progressOf(title);
    final sheet = wall ? MyListSheet.wall : MyListSheet.file;
    return sheet(
      title: title.row.name,
      rating: text.ratingOf(summary, title.row.title.imdb),
      info: [
        if (info.isNotEmpty) info,
        // The file says it above its posters.
        if (wall && title.part == MyListPart.watched) text.myListWatched,
      ].join(' · '),
      genres: genres,
      overview: summary?.overview ?? work.plot ?? '',
      progress: progress,
      progressLabel: progress == null ? '' : text.rowResumeLabel(title.row),
    );
  }
}
