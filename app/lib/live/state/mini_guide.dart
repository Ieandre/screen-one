import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:screen_one/live/state/guide_lists.dart';
import 'package:screen_one/live/state/live_channels.dart';
import 'package:screen_one/live/state/live_list.dart';
import 'package:screen_one/live/state/read_once.dart';
import 'package:screen_one_core/screen_one_core.dart';

part 'mini_guide.g.dart';

/// Where the remote is in the mini-guide (`Direct.dc.html`): on a [row] of
/// the channels of [list], or on its star; or, while [listsOpen], on an
/// [item] of the left column, which shows the genres or the lists of the
/// genre [opened].
@immutable
final class MiniGuideFocus {
  /// The mini-guide, showing [list].
  const new({
    required this.list,
    this.row = 0,
    this.onStar = false,
    this.listsOpen = false,
    this.opened,
    this.item = 0,
  });

  /// The channels shown.
  final LiveList list;

  /// The channel selected.
  final int row;

  /// Whether the remote is on the star of [row]: OK adds the channel to
  /// « Mes chaînes », or takes it out.
  final bool onStar;

  /// Whether the left column is open.
  final bool listsOpen;

  /// The genre whose lists the left column shows; the genres without one.
  final ChannelGenre? opened;

  /// The list selected in the left column.
  final int item;

  /// The lists of the left column, made of [shelf].
  List<ShelfPill> itemsOf(GuideShelf shelf) => pillsOf(shelf, opened: opened);

  MiniGuideFocus _with({
    LiveList? list,
    int? row,
    bool? onStar,
    bool? listsOpen,
    Object? opened = _keep,
    int? item,
  }) => MiniGuideFocus(
    list: list ?? this.list,
    row: row ?? this.row,
    onStar: onStar ?? this.onStar,
    listsOpen: listsOpen ?? this.listsOpen,
    opened: identical(opened, _keep) ? this.opened : opened as ChannelGenre?,
    item: item ?? this.item,
  );

  static const _keep = Object();

  @override
  bool operator ==(Object other) =>
      other is MiniGuideFocus &&
      other.list == list &&
      other.row == row &&
      other.onStar == onStar &&
      other.listsOpen == listsOpen &&
      other.opened == opened &&
      other.item == item;

  @override
  int get hashCode => Object.hash(list, row, onStar, listsOpen, opened, item);
}

/// The genre whose lists ← opens from [list], in [shelf]: that of [list]
/// when it is a genre with subgroups, or one of them; none for the
/// genres.
ChannelGenre? genreOpenedFrom(LiveList list, GuideShelf shelf) {
  if (list is! GenreList) return null;
  final genre = shelf.genres.where((g) => g.genre == list.genre).firstOrNull;
  return genre != null && genre.lists.length > 1 ? list.genre : null;
}

/// The mini-guide over the live channel: null while it is closed.
@riverpod
class MiniGuide extends _$MiniGuide {
  @override
  MiniGuideFocus? build() => null;

  /// Opens the mini-guide on [list], on its channel [watching].
  Future<void> open(LiveList list, {required String watching}) async {
    final channels = await ref.once(liveChannelsProvider(list).future);
    if (!ref.mounted) return;
    state = MiniGuideFocus(list: list, row: _rowOf(channels, watching));
  }

  /// Closes the mini-guide.
  void close() => state = null;

  /// Adds [channel] to « Mes chaînes », after the last number, or takes it
  /// out.
  Future<MineChange?> toggleMine(SortedChannel channel) =>
      toggleMineOf(ref, channel);

  // ---------- The channels

  /// ↑ ↓, PageUp PageDown: [step] rows further, among [rows], off the star.
  void step(int step, {required int rows}) {
    final focus = state;
    if (focus == null || rows == 0) return;
    final row = min(focus.row, rows - 1);
    state = focus._with(row: min(max(row + step, 0), rows - 1), onStar: false);
  }

  /// →: to the star of the channel selected, if there is one among [rows].
  void toStar({required int rows}) {
    final focus = state;
    if (focus == null || rows == 0) return;
    state = focus._with(onStar: true);
  }

  /// ←: off the star; else opens the left column on the list shown, among
  /// the lists of its genre when it has some, else among the genres.
  void left(GuideShelf shelf) {
    final focus = state;
    if (focus == null) return;
    if (focus.onStar) {
      state = focus._with(onStar: false);
      return;
    }
    final opened = genreOpenedFrom(focus.list, shelf);
    final items = pillsOf(shelf, opened: opened);
    final item = chosenPill(items, focus.list);
    state = focus._with(
      listsOpen: true,
      opened: opened,
      // Within a genre, not on « back ».
      item: opened == null ? item : max(1, item),
    );
  }

  /// The mouse is on the channel at [row], or on its star.
  void point(int row, {bool onStar = false}) {
    final focus = state;
    if (focus == null || focus.listsOpen) return;
    if (row != focus.row || onStar != focus.onStar) {
      state = focus._with(row: row, onStar: onStar);
    }
  }

  // ---------- The left column

  /// The mouse is on the item at [index].
  void pointItem(int index) {
    final focus = state;
    if (focus != null && index != focus.item) {
      state = focus._with(item: index);
    }
  }

  /// ↑ ↓: [step] lists further, among those of [shelf].
  void itemStep(int step, GuideShelf shelf) {
    final focus = state;
    if (focus == null) return;
    final last = focus.itemsOf(shelf).length - 1;
    state = focus._with(item: min(max(focus.item + step, 0), max(last, 0)));
  }

  /// OK, →: back to the genres; or opens the lists of the genre selected;
  /// or shows the list selected, on its channel [watching] if it has it.
  Future<void> itemPress(GuideShelf shelf, {required String watching}) async {
    final focus = state;
    if (focus == null) return;
    final items = focus.itemsOf(shelf);
    if (focus.item >= items.length) return;
    switch (items[focus.item]) {
      case BackPill():
        back(shelf);
      case final ListPill pill when pill.opens && focus.opened == null:
        final genre = pill.genre!.genre;
        final lists = pillsOf(shelf, opened: genre);
        final shown = lists.indexWhere(
          (item) => item is ListPill && item.list == focus.list,
        );
        state = focus._with(opened: genre, item: shown > 0 ? shown : 1);
      case ListPill(:final list):
        final channels = await ref.once(liveChannelsProvider(list).future);
        // The remote moved on meanwhile.
        if (!ref.mounted || state != focus) return;
        state = focus._with(
          list: list,
          row: _rowOf(channels, watching),
          onStar: false,
          listsOpen: false,
        );
    }
  }

  /// ←, Back: from the lists of a genre, back to the genres, on that
  /// genre; from the genres, back to the channels.
  void back(GuideShelf shelf) {
    final focus = state;
    if (focus == null) return;
    final opened = focus.opened;
    state = opened == null
        ? focus._with(listsOpen: false)
        : focus._with(
            opened: null,
            item: chosenPill(pillsOf(shelf), GenreList(opened)),
          );
  }

  static int _rowOf(List<LiveChannel> channels, String key) =>
      max(0, channels.indexWhere((live) => live.channel.key == key));
}
