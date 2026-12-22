import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/live/state/live_channels.dart';
import 'package:screen_one/live/state/live_list.dart';
import 'package:screen_one/live/state/read_once.dart';
import 'package:screen_one/profiles/state/profile_list.dart';
import 'package:screen_one_core/screen_one_core.dart';

part 'guide_lists.g.dart';

/// A list of a genre, with the channels it holds.
typedef GenreListCount = ({GenreList list, int count});

/// A genre of the guide, and its lists: the whole genre first, then its
/// subgroups, then « Autres » for its channels in none.
typedef GuideGenre = ({ChannelGenre genre, List<GenreListCount> lists});

/// What the row of pills is made of: the channels of « Mes chaînes » and of
/// « Récentes », the genres; the country visited, the countries shown, and
/// the provider's lists.
typedef GuideShelf = ({
  int mine,
  int recent,
  List<GuideGenre> genres,
  String? visit,
  List<String> countries,
  int categories,
});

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

/// The genres that have channels in the countries browsed, in the order of
/// the screens, among those the profile watching sees: adult channels stay
/// hidden until the parental code shows them.
@riverpod
Future<List<GuideGenre>> guideGenres(Ref ref) async {
  final source = await ref.watch(liveSourceProvider.future);
  if (source == null) return const [];
  final access = await ref.watch(channelAccessProvider.future);
  final countries = await ref.watch(browsedCountriesProvider.future);
  final repository = await ref.watch(channelRepositoryProvider.future);
  final counts = await repository.genres(source.id, countries: countries);
  final genres = [
    for (final genre in ChannelGenre.values)
      if (access.shows(genre) && (counts[genre] ?? 0) > 0) genre,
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
  visit: ref.watch(countryVisitProvider),
  countries: ref.watch(shownCountriesProvider).value ?? const <String>[],
  categories: ref.watch(providerCategoriesProvider).value?.length ?? 0,
);

/// What the row of pills is made of, once read: to place the remote on it
/// at once after a change.
Future<GuideShelf> readShelf(Ref ref) async => (
  mine: (await ref.once(liveChannelsProvider(const MineList()).future)).length,
  recent: (await ref.once(liveChannelsProvider(const RecentList()).future))
      .length,
  genres: await ref.once(guideGenresProvider.future),
  visit: ref.read(countryVisitProvider),
  countries: await ref.once(shownCountriesProvider.future),
  categories: (await ref.once(providerCategoriesProvider.future)).length,
);

/// A pill of the row above the guide (`GuideTV.dc.html`).
@immutable
sealed class PillTarget {
  const new();
}

/// The search: OK opens it, on the live channels first.
final class OpenSearchPill extends PillTarget {
  /// The search.
  const new();
}

/// A pill of a list, or back to the genres: the pills that the guide and
/// the mini-guide share.
sealed class ShelfPill extends PillTarget {
  const new();
}

/// A list of channels: OK shows it, or opens its subgroups.
final class ListPill extends ShelfPill {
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
final class BackPill extends ShelfPill {
  /// Back from [genre].
  const new(this.genre);

  /// The genre whose subgroups are shown.
  final ChannelGenre genre;

  @override
  bool operator ==(Object other) => other is BackPill && other.genre == genre;

  @override
  int get hashCode => genre.hashCode;
}

/// The visit of [country]: OK ends it.
final class VisitPill extends PillTarget {
  /// The visit of [country].
  const new(this.country);

  /// The country visited.
  final String country;

  @override
  bool operator ==(Object other) =>
      other is VisitPill && other.country == country;

  @override
  int get hashCode => country.hashCode;
}

/// « Pays et régions », showing the [countries] shown: OK opens its panel.
final class CountriesPill extends PillTarget {
  /// The pill, showing [countries].
  const new(this.countries);

  /// The countries shown, in their order.
  final List<String> countries;

  @override
  bool operator ==(Object other) =>
      other is CountriesPill && listEquals(other.countries, countries);

  @override
  int get hashCode => Object.hashAll(countries);
}

/// « Listes du fournisseur », holding [count] lists: OK opens its panel.
final class CategoriesPill extends PillTarget {
  /// The pill of [count] lists.
  const new(this.count);

  /// The provider's lists with channels in the countries browsed.
  final int count;

  /// Whether [shown] is one of its lists.
  bool holds(LiveList shown) => shown is ProviderList;

  @override
  bool operator ==(Object other) =>
      other is CategoriesPill && other.count == count;

  @override
  int get hashCode => count.hashCode;
}

/// The pills of [shelf] that the guide and the mini-guide share: « Mes
/// chaînes », « Récentes », then the genres; within the genre [opened],
/// back, then its lists.
List<ShelfPill> pillsOf(GuideShelf shelf, {ChannelGenre? opened}) {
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

/// The pills of the guide (`GuideTV.dc.html`): the search, the visit, if
/// any, the pills of [pillsOf], then « Pays et régions » and « Listes du
/// fournisseur »; within the genre [opened], back, then its lists.
List<PillTarget> guidePillsOf(GuideShelf shelf, {ChannelGenre? opened}) {
  final shared = pillsOf(shelf, opened: opened);
  if (shared.firstOrNull is BackPill) return shared;
  return [
    const OpenSearchPill(),
    if (shelf.visit case final visit?) VisitPill(visit),
    ...shared,
    CountriesPill(shelf.countries),
    CategoriesPill(shelf.categories),
  ];
}

/// The pill of [pills] that holds [shown]; the first list if none does.
int chosenPill(List<PillTarget> pills, LiveList shown) {
  final index = pills.indexWhere(
    (pill) => switch (pill) {
      ListPill() => pill.holds(shown),
      CategoriesPill() => pill.holds(shown),
      _ => false,
    },
  );
  if (index >= 0) return index;
  final first = pills.indexWhere((pill) => pill is ListPill);
  return first < 0 ? 0 : first;
}
