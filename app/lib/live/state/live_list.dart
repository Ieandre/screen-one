import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:screen_one_core/screen_one_core.dart';

/// A list of channels to zap through (DECISIONS.md, point 6): « Mes
/// chaînes », « Récentes », a genre, a list of the provider.
@immutable
sealed class LiveList {
  const new();

  /// The list an [id] names; « Mes chaînes » for an id it does not know.
  factory parse(String? id) => switch (id) {
    RecentList.key => const RecentList(),
    final id? when id.startsWith('${GenreList.key}:') =>
      GenreList._parse(id) ?? const MineList(),
    final id? when id.startsWith('${ProviderList.key}:') =>
      ProviderList._parse(id) ?? const MineList(),
    _ => const MineList(),
  };

  /// What names the list, kept with the recent channels: `mine`.
  String get id;

  @override
  bool operator ==(Object other) => other is LiveList && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

/// « Mes chaînes », by number.
final class MineList extends LiveList {
  /// « Mes chaînes ».
  const new();

  /// Its [id].
  static const key = 'mine';

  @override
  String get id => key;
}

/// « Récentes », the last watched first.
final class RecentList extends LiveList {
  /// « Récentes ».
  const new();

  /// Its [id].
  static const key = 'recent';

  @override
  String get id => key;
}

/// The channels of a genre in the countries shown, or of a part of it: a
/// subgroup, or the channels of none (`GuideTV.dc.html`).
final class GenreList extends LiveList {
  /// All the channels of [genre]; for events, those of the matches still to
  /// come or on, soonest first.
  const new(this.genre) : subgroup = null, others = false;

  /// The channels of [genre] in [subgroup].
  const new subgroup(this.genre, ChannelSubgroup this.subgroup)
    : others = false;

  /// The channels of [genre] in no subgroup: « Autres ».
  const new others(this.genre) : subgroup = null, others = true;

  /// The genre.
  final ChannelGenre genre;

  /// The subgroup, for a list of one.
  final ChannelSubgroup? subgroup;

  /// Whether the list holds the channels of [genre] in no subgroup.
  final bool others;

  /// Whether the list holds all the channels of [genre].
  bool get whole => subgroup == null && !others;

  /// What starts its [id].
  static const key = 'genre';

  static const _brand = 'brand';
  static const _named = 'named';
  static const _others = 'others';

  @override
  String get id => [
    key,
    genre.name,
    ...switch (subgroup) {
      BrandSubgroup(:final name) => [_brand, name],
      NamedSubgroup(:final name) => [_named, name.name],
      null => [if (others) _others],
    },
  ].join(':');

  static GenreList? _parse(String id) {
    final parts = id.split(':');
    final genre = ChannelGenre.values.asNameMap()[parts[1]];
    if (genre == null) return null;
    final rest = parts.length > 3 ? parts.sublist(3).join(':') : null;
    return switch ((parts.length > 2 ? parts[2] : null, rest)) {
      (null, null) => GenreList(genre),
      (_others, null) => GenreList.others(genre),
      (_brand, final name?) => GenreList.subgroup(
        genre,
        ChannelSubgroup.brand(name),
      ),
      (_named, final name?) => switch (SubgroupName.values.asNameMap()[name]) {
        final subgroup? => GenreList.subgroup(
          genre,
          ChannelSubgroup.named(subgroup),
        ),
        null => null,
      },
      _ => null,
    };
  }

  /// The channels of the list among [channels], all of [genre], at [now].
  List<SortedChannel> pick(List<SortedChannel> channels, DateTime now) {
    if (others) {
      return [
        for (final c in channels)
          if (c.subgroup == null) c,
      ];
    }
    if (subgroup case final subgroup?) {
      return [
        for (final c in channels)
          if (c.subgroup == subgroup) c,
      ];
    }
    if (genre != ChannelGenre.events) return channels;
    // Tonight: the matches that are not over, soonest first, then those
    // without a time, in the provider's order.
    final coming = [
      for (final (index, channel) in channels.indexed)
        if (channel.event case final event? when _notOver(event, now))
          (index: index, channel: channel, start: event.start),
    ];
    final ordered = coming
      ..sort(
        (a, b) => switch ((a.start, b.start)) {
          (final first?, final second?) when first != second => first.compareTo(
            second,
          ),
          (null, _?) => 1,
          (_?, null) => -1,
          _ => a.index.compareTo(b.index),
        },
      );
    return [for (final (:channel, index: _, start: _) in ordered) channel];
  }

  static bool _notOver(ChannelEvent event, DateTime now) =>
      event.end?.isAfter(now) ?? true;
}

/// A category of the provider (« Listes du fournisseur »), as the provider
/// names it: its channels in the countries shown, in the provider's order.
final class ProviderList extends LiveList {
  /// The category [categoryId] of the provider, named [name].
  const new(this.categoryId, this.name);

  /// The provider's identifier of the category.
  final String categoryId;

  /// The provider's name of the category: « EU | FRANCE GENERALE ».
  final String name;

  /// What starts its [id].
  static const key = 'provider';

  @override
  String get id => '$key:${jsonEncode([categoryId, name])}';

  static ProviderList? _parse(String id) {
    try {
      return switch (jsonDecode(id.substring(key.length + 1))) {
        [final String categoryId, final String name] => ProviderList(
          categoryId,
          name,
        ),
        _ => null,
      };
    } on FormatException {
      // Not written by [id]: not a list of the provider.
      return null;
    }
  }
}

/// A channel of a list, with its number in « Mes chaînes », if any.
typedef LiveChannel = ({SortedChannel channel, int? number});
