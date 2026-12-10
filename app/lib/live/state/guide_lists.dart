import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/live/state/live_channels.dart';
import 'package:screen_one/live/state/live_list.dart';
import 'package:screen_one_core/screen_one_core.dart';

part 'guide_lists.g.dart';

/// A list of a genre, with the channels it holds.
typedef GenreListCount = ({GenreList list, int count});

/// A genre of the guide, and its lists: the whole genre first, then its
/// subgroups, then « Autres » for its channels in none.
typedef GuideGenre = ({ChannelGenre genre, List<GenreListCount> lists});

/// What the row of pills is made of: the channels of « Mes chaînes » and of
/// « Récentes », and the genres.
typedef GuideShelf = ({int mine, int recent, List<GuideGenre> genres});

/// The lists of [genre], whose [channels] are those given, at [now]: the
/// whole genre, then its subgroups in the provider's order, then
/// « Autres » when some channels are in none.
List<GenreListCount> listsOf(
  ChannelGenre genre,
  List<SortedChannel> channels,
  DateTime now,
) {
  final whole = GenreList(genre);
  final subgroups = <ChannelSubgroup, int>{};
  var others = 0;
  for (final channel in channels) {
    if (channel.subgroup case final subgroup?) {
      subgroups.update(subgroup, (count) => count + 1, ifAbsent: () => 1);
    } else {
      others++;
    }
  }
  return [
    (list: whole, count: whole.pick(channels, now).length),
    for (final MapEntry(key: subgroup, value: count) in subgroups.entries)
      (list: GenreList.subgroup(genre, subgroup), count: count),
    if (subgroups.isNotEmpty && others > 0)
      (list: GenreList.others(genre), count: others),
  ];
}

/// The genres that have channels in the countries shown, in the order of
/// the screens; adult channels stay hidden.
@riverpod
Future<List<GuideGenre>> guideGenres(Ref ref) async {
  final source = await ref.watch(liveSourceProvider.future);
  if (source == null) return const [];
  final countries = await ref.watch(liveCountriesProvider.future);
  final repository = await ref.watch(channelRepositoryProvider.future);
  final counts = await repository.genres(source.id, countries: countries);
  final genres = [
    for (final genre in ChannelGenre.values)
      if (genre != ChannelGenre.adult && (counts[genre] ?? 0) > 0) genre,
  ];
  final channels = await Future.wait([
    for (final genre in genres) ref.watch(genreChannelsProvider(genre).future),
  ]);
  final now = ref.read(clockProvider).now();
  return [
    for (final (index, genre) in genres.indexed)
      (genre: genre, lists: listsOf(genre, channels[index], now)),
  ];
}

/// What the lists of the guide and of the mini-guide are made of, as far
/// as it is read.
@riverpod
GuideShelf guideShelf(Ref ref) => (
  mine: ref.watch(liveChannelsProvider(const MineList())).value?.length ?? 0,
  recent:
      ref.watch(liveChannelsProvider(const RecentList())).value?.length ?? 0,
  genres: ref.watch(guideGenresProvider).value ?? const <GuideGenre>[],
);

/// A pill of the row above the guide (`GuideTV.dc.html`).
@immutable
sealed class PillTarget {
  const new();
}

/// A list of channels: OK shows it, or opens its subgroups.
final class ListPill extends PillTarget {
  /// The pill of [list], holding [count] channels.
  const new(this.list, this.count, {this.genre});

  /// The list it shows.
  final LiveList list;

  /// The channels of [list].
  final int count;

  /// Among the genres: the genre it stands for, with all its lists.
  final GuideGenre? genre;

  /// Whether OK opens the subgroups of its genre.
  bool get opens => (genre?.lists.length ?? 0) > 1;

  /// Whether [shown] is its list, or one of its genre.
  bool holds(LiveList shown) => switch (genre) {
    final genre? => shown is GenreList && shown.genre == genre.genre,
    null => shown == list,
  };

  @override
  bool operator ==(Object other) =>
      other is ListPill &&
      other.list == list &&
      other.count == count &&
      other.genre?.genre == genre?.genre;

  @override
  int get hashCode => Object.hash(list, count, genre?.genre);
}

/// Back from the subgroups of [genre] to the genres.
final class BackPill extends PillTarget {
  /// Back from [genre].
  const new(this.genre);

  /// The genre whose subgroups are shown.
  final ChannelGenre genre;

  @override
  bool operator ==(Object other) => other is BackPill && other.genre == genre;

  @override
  int get hashCode => genre.hashCode;
}

/// The pills of [shelf]: « Mes chaînes », « Récentes », then the genres;
/// within the genre [opened], back, then its lists.
List<PillTarget> pillsOf(GuideShelf shelf, {ChannelGenre? opened}) {
  if (opened != null) {
    final genre = shelf.genres.where((g) => g.genre == opened).firstOrNull;
    if (genre != null) {
      return [
        BackPill(opened),
        for (final (:list, :count) in genre.lists) ListPill(list, count),
      ];
    }
  }
  return [
    ListPill(const MineList(), shelf.mine),
    ListPill(const RecentList(), shelf.recent),
    for (final genre in shelf.genres)
      ListPill(genre.lists.first.list, genre.lists.first.count, genre: genre),
  ];
}

/// The pill of [pills] that holds [shown]; the first one if none does.
int chosenPill(List<PillTarget> pills, LiveList shown) {
  final index = pills.indexWhere(
    (pill) => pill is ListPill && pill.holds(shown),
  );
  return index < 0 ? 0 : index;
}
