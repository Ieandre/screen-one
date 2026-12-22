import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:screen_one/subscriptions/data/guide_gaps.dart';
import 'package:screen_one_core/screen_one_core.dart';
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
