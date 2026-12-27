import 'package:screen_one_core/src/profiles/profile.dart';
import 'package:screen_one_core/src/sources/xtream_source.dart';

/// What the devices of an account share, kind by kind (DECISIONS.md,
/// point 7).
///
/// Stored by its name: never rename a value.
enum PersonalPart {
  /// The profiles, those deleted too.
  profiles,

  /// How far each movie and episode was watched.
  progress,

  /// « Ma liste », the works removed too.
  myList,

  /// The version and the subtitles chosen for each work.
  choices,

  /// The countries shown.
  countries,

  /// « Mes chaînes ».
  myChannels,
}

/// One personal thing kept by a device, in a form every device reads.
///
/// None of them holds an address or a credential: a source is only named by
/// its identifier.
final class PersonalRow {
  /// The row [key] of [part].
  const new({
    required this.part,
    required this.key,
    required this.values,
    required this.modifiedAt,
  });

  /// The kind of thing it is.
  final PersonalPart part;

  /// What names it among its [part]: texts and whole numbers.
  final List<Object> key;

  /// What is kept of it: texts, whole numbers and nulls, by name.
  final Map<String, Object?> values;

  /// When it was last changed, in seconds since 1970, UTC.
  final int modifiedAt;
}

/// The personal data of the device, read and merged as a whole for the
/// account. The screens use the other repositories.
abstract interface class PersonalRowRepository {
  /// Tells that something of it may have changed.
  Stream<void> get changes;

  /// Everything the device keeps of [part].
  Future<List<PersonalRow>> rows(PersonalPart part);

  /// Keeps each of [rows] that is as recent as what the device has, or
  /// more; returns whether any was. What cannot be read is left out: it may
  /// come from a later version of the app.
  Future<bool> merge(Iterable<PersonalRow> rows);

  /// Gives to the source [to] what is kept under [from], the most recent
  /// winning: the same subscription, added on two devices.
  Future<void> joinSources(SourceId from, SourceId to);

  /// Gives to the profile [to] what is kept by [from], the most recent
  /// winning, then deletes [from] as of [at].
  Future<void> joinProfiles(
    ProfileId from,
    ProfileId to, {
    required DateTime at,
  });

  /// Erases everything, for the device to be as new: what it kept stays in
  /// the account it leaves.
  Future<void> erase();
}
