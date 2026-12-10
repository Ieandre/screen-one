import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:screen_one_core/src/channels/sorted_channel.dart';

part 'sorting_example.freezed.dart';

/// What an example of the sorting shows (`Organisation.dc.html`, « Avant,
/// après »).
enum SortingExampleKind {
  /// One channel for its many entries, one per quality: « Versions ».
  versions,

  /// The backups, recognized among the versions: « Secours ».
  backups,

  /// The match read in the name of an event channel: « Matchs ».
  matches,

  /// The decorations listed as channels, left out: « Décorations ».
  decorations,
}

/// An entry of the provider's list, as an example shows it: its category,
/// its name, and whether the sorting dropped it.
typedef ExampleEntry = ({String category, String name, bool dropped});

/// What the sorting did, on entries of the provider's own list: the
/// [entries] before, the [channels] after.
@freezed
abstract class SortingExample with _$SortingExample {
  /// An example of the [kind] of work the sorting did.
  const factory({
    required SortingExampleKind kind,
    required List<ExampleEntry> entries,
    required List<SortedChannel> channels,
  }) = _SortingExample;
}
