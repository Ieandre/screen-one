import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:screen_one/subscriptions/data/guide_gaps.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_sorting/screen_one_sorting.dart';
import 'package:screen_one_sources/screen_one_sources.dart';

/// A TV guide of one country that anyone can read, for the days when the
/// guide of the provider has gaps (DECISIONS.md, point 3).
@immutable
final class OpenGuide {
  /// The guide of [country] at [link].
  const new({
    required this.country,
    required this.link,
    this.renamed = const {},
  });

  /// The country of its channels, as the sorting writes it.
  final String country;

  /// Its address, compressed: its bandwidth is paid by volunteers.
  final Uri link;

  /// The channels it still calls by an old identifier, in lower case, and
  /// the one the providers give.
  final Map<String, String> renamed;

  /// What the providers call its channel [channelId].
  String listed(String channelId) =>
      renamed[channelId.toLowerCase()] ?? channelId;
}

/// An open guide, and what reads it.
typedef OpenGuideReader = ({OpenGuide guide, XmltvClient client});

/// The guide of the French channels by XML TV Fr, made anew every night.
final frenchOpenGuide = OpenGuide(
  country: 'FR',
  link: Uri.https('xmltvfr.fr', '/xmltv/xmltv_fr.xml.gz'),
  renamed: const {'nt1.fr': 'tfx.fr'},
);

/// What an open guide would fill in, among the channels of its country.
///
/// It is asked only when the provider's guide fails on several of the main
/// channels, those the country numbers: one always lacks here and there,
/// and the open guide is not to be downloaded every day for it. Once it is
/// had, it fills the gaps of every channel of the country.
final class GuideFilling {
  /// What can be filled in for [channels], all of the country.
  new(List<SortedChannel> channels)
    : gaps = GuideGaps([for (final channel in channels) ...channel.guideIds]),
      _main = [
        for (final channel in channels)
          if (channel.countryNumber != null && channel.guideIds.isNotEmpty)
            channel.guideIds,
      ];

  /// How far ahead the guide is looked at: the next night updates it.
  static const _ahead = Duration(hours: 12);

  /// A main channel lacks its guide when more than this is missing.
  static const _tolerated = Duration(hours: 2);

  /// How many main channels must lack their guide, or all when there are
  /// fewer.
  static const _several = 3;

  /// Where the guide of the provider says nothing.
  final GuideGaps gaps;

  /// The guide identifiers of each main channel.
  final List<List<String>> _main;

  /// Whether the guide of the provider, once noted in [gaps], fails on the
  /// main channels from [now] on.
  bool isNeeded(DateTime now) {
    final until = now.add(_ahead);
    final lacking = _main.where(
      (ids) => ids.every(
        (id) => gaps.missing(id, from: now, until: until) > _tolerated,
      ),
    );
    return _main.isNotEmpty && lacking.length >= min(_several, _main.length);
  }
}

/// The identifier, in the guide kept, of a channel named [name] that its
/// provider gives none.
String guideIdOfName(String name) => 'name:${nameKey(name)}';

/// Which channels of an open guide are those of a playlist, told by their
/// names: a playlist seldom gives their identifiers in a guide.
///
/// A channel found by its identifier is not looked for by its name, and
/// each is given the programs of one channel of the guide at most.
final class GuideNames {
  /// Looks in [_guide] for those of [channels] that are of its country.
  new(this._guide, List<SortedChannel> channels) {
    for (final channel in channels) {
      if (channel.country != _guide.country || channel.guideIds.isEmpty) {
        continue;
      }
      _wanted.putIfAbsent(nameKey(channel.name), () => channel.guideIds);
      _ids.addAll(channel.guideIds.map((id) => id.toLowerCase()));
    }
  }

  final OpenGuide _guide;

  /// The identifiers of the channels wanted, by the key of their name.
  final _wanted = <String, List<String>>{};
  final _ids = <String>{};

  /// What the channels of the guide are called here, by their identifier
  /// there.
  final _found = <String, String>{};

  /// The identifiers already given programs.
  final _taken = <String>{};

  /// The channels found by name only, until all are noted.
  final _byName = <(String, List<String>)>[];

  /// Notes [channel], of the guide. They all come before the programs.
  void note(GuideChannel channel) {
    final listed = _guide.listed(channel.id).toLowerCase();
    if (_ids.contains(listed)) {
      _found[channel.id] = listed;
      _taken.add(listed);
      return;
    }
    for (final name in channel.names) {
      if (_wanted[nameKey(name)] case final ids?) {
        _byName.add((channel.id, ids));
        return;
      }
    }
  }

  /// What the channel [channelId] of the guide is called here; null when it
  /// is none of those wanted.
  String? listed(String channelId) {
    for (final (id, ids) in _byName) {
      final wanted = ids.map((id) => id.toLowerCase()).toList();
      if (wanted.any(_taken.contains)) continue;
      _found[id] = wanted.first;
      _taken.add(wanted.first);
    }
    _byName.clear();
    return _found[channelId];
  }
}
