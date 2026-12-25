import 'dart:async';
import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/device/computer.dart';
import 'package:screen_one/first_sorting/ui/channel_text.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/live/state/guide_lists.dart';
import 'package:screen_one/live/state/live_channels.dart';
import 'package:screen_one/live/state/live_list.dart';
import 'package:screen_one/live/state/live_programs.dart';
import 'package:screen_one/live/state/mini_guide.dart';
import 'package:screen_one/live/ui/guide_text.dart';
import 'package:screen_one/live/ui/live_text.dart';
import 'package:screen_one/pictures/data/network_picture.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

/// The mini-guide over the live channel (`Direct.dc.html`): the channels
/// of a list and what they show, the detail of the one selected; on ←,
/// the genres and their lists.
class MiniGuideView extends ConsumerWidget {
  /// The mini-guide where the remote is at [focus], while the channel
  /// whose key is [watching] plays.
  const new({
    required this.focus,
    required this.watching,
    required this.onWatch,
    required this.onStar,
    super.key,
  });

  /// Where the remote is.
  final MiniGuideFocus focus;

  /// The key of the channel being watched.
  final String watching;

  /// A click on the channel at a row.
  final ValueChanged<int> onWatch;

  /// A click on the star of the channel at a row.
  final ValueChanged<int> onStar;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = AppLocalizations.of(context);
    final rows = ref.watch(liveChannelsProvider(focus.list)).value;
    final shelf = ref.watch(guideShelfProvider);
    final home = ref.watch(liveCountriesProvider).value?.firstOrNull;
    final count = rows?.length ?? 0;
    final row = count == 0 ? 0 : min(focus.row, count - 1);
    final lists = focus.listsOpen;
    final items = focus.itemsOf(shelf);
    final channels = text.guideChannels(count);
    final guide = ref.read(miniGuideProvider.notifier);
    Widget pointed(int index, Widget item) => Pointed(
      onPoint: () => guide.pointItem(index),
      onPressed: () {
        guide.pointItem(index);
        unawaited(guide.itemPress(shelf, watching: watching));
      },
      child: item,
    );
    return MiniGuideLayout(
      onHint: () => guide.left(shelf),
      title: text.listName(focus.list),
      count: switch (rows) {
        null => '',
        _ when count == 0 || lists => channels,
        _ => text.miniGuidePosition(channels, row + 1, count),
      },
      hint: genreOpenedFrom(focus.list, shelf) == null
          ? text.miniGuideGenres
          : text.miniGuideSubgroups,
      listsOpen: lists,
      items: [
        for (final (index, item) in items.indexed)
          pointed(index, switch (item) {
            BackPill(:final genre) => MiniGuideItem(
              text.genreName(genre),
              back: true,
              selected: lists && index == focus.item,
            ),
            ListPill(:final genre, :final count) => MiniGuideItem(
              genre == null
                  ? text.pillName(item, focus.list)
                  : text.genreName(genre.genre),
              count: '$count',
              current: item.holds(focus.list),
              selected: lists && index == focus.item,
              drill: item.opens && focus.opened == null,
            ),
          }),
      ],
      item: focus.item,
      rowCount: count,
      row: row,
      rowBuilder: (context, index) {
        final live = rows![index];
        return _MiniGuideLine(
          live: live,
          home: home,
          watching: live.channel.key == watching,
          selected: !lists && index == row,
          onStar: !lists && focus.onStar && index == row,
          onPoint: ({required star}) => guide.point(index, onStar: star),
          onPressed: () => onWatch(index),
          onPressStar: () => onStar(index),
        );
      },
      empty: switch (focus.list) {
        _ when rows == null => '',
        MineList() =>
          onComputer ? text.miniGuideEmptyMineMouse : text.miniGuideEmptyMine,
        final list => text.emptyOf(list),
      },
      detail: count == 0 ? null : _MiniGuideChannel(rows![row].channel),
    );
  }
}

/// A channel of the mini-guide, and the programme on air, read as it
/// comes into sight.
class _MiniGuideLine extends ConsumerWidget {
  const new({
    required this.live,
    required this.home,
    required this.watching,
    required this.selected,
    required this.onStar,
    required this.onPoint,
    required this.onPressed,
    required this.onPressStar,
  });

  final LiveChannel live;
  final String? home;
  final bool watching;
  final bool selected;
  final bool onStar;
  final void Function({required bool star}) onPoint;
  final VoidCallback onPressed;
  final VoidCallback onPressStar;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = AppLocalizations.of(context);
    final (:channel, :number) = live;
    final programs = ref.watch(liveProgramsProvider(channel)).value;
    final now =
        ref.watch(minuteProvider).value ?? ref.read(clockProvider).now();
    final program = programs?.now;
    final shown = text.programOf(channel, program);
    return MiniGuideRow(
      name: channel.name,
      logo: switch (channel.logo) {
        null => null,
        final logo => NetworkPicture(
          logo,
          cache: ref.watch(pictureCacheProvider.future),
        ),
      },
      country: home == null || channel.country == home ? null : channel.country,
      number: number == null ? '' : '$number',
      title: shown.title,
      titleMuted: shown.muted,
      time: shown.time,
      progress: text.progressOf(program, now),
      current: watching ? text.miniGuideWatching : '',
      mine: number != null,
      selected: selected,
      onStar: onStar,
      onPoint: () => onPoint(star: false),
      onPressed: onPressed,
      onPointStar: () => onPoint(star: true),
      onPressStar: onPressStar,
    );
  }
}

/// The detail of the channel selected in the mini-guide: what it shows,
/// and the programmes to come.
class _MiniGuideChannel extends ConsumerWidget {
  const new(this.channel);

  final SortedChannel channel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = AppLocalizations.of(context);
    final programs = ref.watch(liveProgramsProvider(channel)).value;
    final now =
        ref.watch(minuteProvider).value ?? ref.read(clockProvider).now();
    final cache = ref.watch(pictureCacheProvider.future);
    final program = programs?.now;
    final guide = program?.program;
    final shown = text.programOf(channel, program);
    final remaining = text.remainingOf(program, now);
    return MiniGuideDetail(
      name: channel.name,
      liveLabel: text.liveOnAir,
      picture: switch (guide?.image) {
        null => null,
        final image => NetworkPicture(image, cache: cache),
      },
      logo: switch (channel.logo) {
        null => null,
        final logo => NetworkPicture(logo, cache: cache),
      },
      time: [shown.time, if (remaining.isNotEmpty) remaining].join(' · '),
      title: shown.muted ? channel.name : shown.title,
      meta: guide == null
          ? text.channelPath(channel)
          : [
              shown.meta,
              ...shown.badges,
            ].where((s) => s.isNotEmpty).join(' · '),
      overview: guide?.description ?? '',
      nextLabel: text.liveNext,
      next: [
        for (final (:program, end: _)
            in programs?.next.take(nextShown) ?? const <TimedProgram>[])
          (
            time: text.clockOf(program.start),
            title: [program.title, ?program.subtitle].join(' · '),
          ),
      ],
    );
  }
}
