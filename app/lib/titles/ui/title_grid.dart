import 'dart:async';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/navigation/go_back.dart';
import 'package:screen_one/navigation/paths.dart';
import 'package:screen_one/pictures/data/network_picture.dart';
import 'package:screen_one/titles/state/title_rows.dart';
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

/// A page of the menu showing titles in a grid, eight to a line, under its
/// tabs (`Catalogue.dc.html`): the grid of a genre, « Ma liste ».
///
/// With the remote:
/// - in the grid, the arrows move from poster to poster, and up from the
///   first line goes to the tabs;
/// - in the tabs, left and right move, OK chooses, down goes back to the
///   grid, and up goes to the menu;
/// - OK on a poster opens the page of its title;
/// - Back does what [onBack] does, or the menu answers.
class TitleGrid extends ConsumerStatefulWidget {
  /// The grid [title] of [titles], under [tabs].
  const new({
    required this.title,
    required this.tabs,
    required this.currentTab,
    required this.onTab,
    required this.titles,
    this.onReach,
    this.onBack,
    this.onReturn,
    this.empty,
    this.waiting = false,
    this.withKind = false,
    super.key,
  });

  /// Its title: « Action », « Ma liste ».
  final String title;

  /// What the tabs say: the orders, or the kinds of « Ma liste ».
  final List<String> tabs;

  /// The tab in use.
  final int currentTab;

  /// Uses the tab at an index.
  final ValueChanged<int> onTab;

  /// The titles, as far as they are read.
  final List<RowTitle> titles;

  /// Called as the selection moves down, with how many titles the grid
  /// wants read: the lines in view, and some ahead.
  final ValueChanged<int>? onReach;

  /// Back, from the grid or its tabs; without it, the menu answers.
  final VoidCallback? onBack;

  /// Called when the page is selected again, after another screen.
  final VoidCallback? onReturn;

  /// What shows when there is nothing in the grid.
  final Widget? empty;

  /// The first titles are on their way: while there are none, a skeleton
  /// stands in for them.
  final bool waiting;

  /// Each poster says whether it is a movie or a series, after its year.
  final bool withKind;

  /// The lines read ahead of the one selected.
  static const linesAhead = 4;

  @override
  ConsumerState<TitleGrid> createState() => _TitleGridState();
}

class _TitleGridState extends ConsumerState<TitleGrid> {
  /// The tabs are selected, not a poster.
  var _inTabs = false;

  /// The tab selected, while the tabs are.
  var _tab = 0;

  /// The poster selected, while the grid is.
  var _index = 0;

  /// The page has the selection, not the menu.
  var _inPage = true;

  /// The page had the selection once: the next time is a return.
  var _wasIn = false;

  bool get _tabsSelected => _inTabs || widget.titles.isEmpty;

  int get _selected => min(_index, max(0, widget.titles.length - 1));

  void _select(int index) {
    setState(() {
      _inTabs = false;
      _index = index;
    });
    const columns = PosterGridMetrics.columns;
    widget.onReach?.call((index ~/ columns + TitleGrid.linesAhead) * columns);
  }

  void _toTabs() => setState(() {
    _inTabs = true;
    _tab = widget.currentTab;
  });

  void _choose(int tab) {
    setState(() {
      _inTabs = true;
      _tab = tab;
      _index = 0;
    });
    widget.onTab(tab);
  }

  void _open(RowTitle title) =>
      unawaited(context.push(titleLocation(title.work.kind, title.work.key)));

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    final ok = _okKeys.contains(key);
    final count = widget.titles.length;
    if (_tabsSelected) {
      if (ok) {
        if (event is KeyDownEvent && _tab < widget.tabs.length) _choose(_tab);
        return KeyEventResult.handled;
      }
      switch (key) {
        case LogicalKeyboardKey.arrowLeft:
          if (_tab > 0) setState(() => _tab--);
        case LogicalKeyboardKey.arrowRight:
          if (_tab + 1 < widget.tabs.length) setState(() => _tab++);
        case LogicalKeyboardKey.arrowDown:
          if (count > 0) _select(_selected);
        default:
          // Up: the menu answers.
          return KeyEventResult.ignored;
      }
      return KeyEventResult.handled;
    }
    final index = _selected;
    if (ok) {
      if (event is KeyDownEvent) _open(widget.titles[index]);
      return KeyEventResult.handled;
    }
    const columns = PosterGridMetrics.columns;
    switch (key) {
      case LogicalKeyboardKey.arrowRight:
        if (index % columns < columns - 1 && index + 1 < count) {
          _select(index + 1);
        }
      case LogicalKeyboardKey.arrowLeft:
        if (index % columns > 0) _select(index - 1);
      case LogicalKeyboardKey.arrowDown:
        if (index + columns < count) {
          _select(index + columns);
        } else if (index ~/ columns < (count - 1) ~/ columns) {
          // The last line is not full: to its last poster.
          _select(count - 1);
        }
      case LogicalKeyboardKey.arrowUp:
        if (index < columns) {
          _toTabs();
        } else {
          _select(index - columns);
        }
      default:
        return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  void _tapPoster(int index) {
    if (!_tabsSelected && index == _selected) {
      _open(widget.titles[index]);
    } else {
      _select(index);
    }
  }

  void _focusChanged(bool inPage) {
    setState(() => _inPage = inPage);
    if (!inPage) return;
    if (_wasIn) widget.onReturn?.call();
    _wasIn = true;
  }

  /// After the rating, under a poster: its year, and whether it is a movie
  /// or a series when the grid holds both.
  String? _detailOf(AppLocalizations text, RowTitle title) {
    final year = title.work.year ?? title.title.metadata?.releaseDate?.year;
    final detail = [
      if (year != null) '$year',
      if (widget.withKind && title.work.kind == CatalogKind.series)
        text.myListOneSeries
      else if (widget.withKind)
        text.myListMovie,
    ].join(' · ');
    return detail.isEmpty ? null : detail;
  }

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    final cache = ref.watch(pictureCacheProvider.future);
    ImageProvider? picture(Uri? url) =>
        url == null ? null : NetworkPicture(url, cache: cache);
    final titles = widget.titles;
    final inTabs = _tabsSelected;
    final selected = _selected;
    final grid = PosterGrid(
      title: widget.title,
      tabs: [
        for (final (index, label) in widget.tabs.indexed)
          ChoiceTab(
            label: label,
            current: index == widget.currentTab,
            selected: _inPage && inTabs && index == _tab,
            onPressed: () => _choose(index),
          ),
      ],
      count: titles.length,
      selected: _inPage && !inTabs ? selected : null,
      keyOf: (index) => (titles[index].work.kind, titles[index].work.key),
      poster: (context, index, selected) {
        final title = titles[index];
        return Poster(
          title: title.name,
          image: picture(title.poster),
          rating: text.ratingOf(title.title.metadata),
          detail: _detailOf(text, title),
          selected: selected,
          inGrid: true,
          onPressed: () => _tapPoster(index),
        );
      },
      // The color of the poster selected, or of the first one.
      ambient: titles.isEmpty
          ? null
          : picture(titles[_inPage && !inTabs ? selected : 0].poster),
      empty: widget.empty,
      waiting: widget.waiting,
    );
    final onBack = widget.onBack;
    return Actions(
      actions: {
        if (onBack != null)
          GoBackIntent: CallbackAction<GoBackIntent>(
            onInvoke: (_) {
              onBack();
              return null;
            },
          ),
      },
      child: Focus(
        autofocus: true,
        onKeyEvent: _onKey,
        onFocusChange: _focusChanged,
        child: grid,
      ),
    );
  }
}
