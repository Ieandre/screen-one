import 'package:screen_one_account/src/personal_row_file.dart';
import 'package:screen_one_core/screen_one_core.dart';

/// What the account held of a part at the last exchange: its revision, and
/// what tells its rows from others. The free service counts each reading and
/// each writing: only what changed is asked and sent (DECISIONS.md, point 7).
typedef SyncMark = ({int revision, String digest});

/// What an exchange with the account did.
typedef SyncResult = ({
  AccountState state,
  Map<PersonalPart, SyncMark> marks,
  bool deviceChanged,
});

/// Exchanges the personal data of the device with the account.
final class AccountSync {
  /// Exchanges what [_rows] keeps through [_service].
  const new(this._service, this._rows);

  final AccountService _service;
  final PersonalRowRepository _rows;

  static const _tries = 4;

  /// Brings to the device what the account has, then sends what the device
  /// changed since [marks].
  ///
  /// Throws an [AccountFailure]; what was already brought stays, and the
  /// next exchange takes it up again.
  Future<SyncResult> run(
    AccountSession session, {
    Map<PersonalPart, SyncMark> marks = const {},
  }) async {
    final held = {...marks};
    var deviceChanged = false;
    for (var tried = 1; ; tried++) {
      final state = await _service.read(session);
      int revisionOf(PersonalPart part) => state.revisions[part.name] ?? 0;

      final arrived = <PersonalPart, List<PersonalRow>>{};
      // In their order: a deleted profile takes with it what it kept.
      for (final part in PersonalPart.values) {
        if (held[part]?.revision == revisionOf(part)) continue;
        final rows = revisionOf(part) == 0
            ? const <PersonalRow>[]
            : await _service.readPart(session, part);
        deviceChanged = await _rows.merge(rows) || deviceChanged;
        arrived[part] = rows;
      }
      for (final MapEntry(key: part, value: digest) in (await digestsOf(
        arrived,
      )).entries) {
        held[part] = (revision: revisionOf(part), digest: digest);
      }

      final here = {
        for (final part in PersonalPart.values) part: await _rows.rows(part),
      };
      final digests = await digestsOf(here);
      final toSend = [
        for (final part in PersonalPart.values)
          if (digests[part] != held[part]!.digest) part,
      ];
      if (toSend.isEmpty) {
        return (state: state, marks: held, deviceChanged: deviceChanged);
      }
      try {
        final written = await _service.write(
          session,
          state,
          parts: {for (final part in toSend) part: here[part]!},
        );
        for (final part in toSend) {
          held[part] = (
            revision: written.revisions[part.name]!,
            digest: digests[part]!,
          );
        }
        return (state: written, marks: held, deviceChanged: deviceChanged);
      } on AccountChangedMeanwhile {
        if (tried == _tries) rethrow;
      }
    }
  }
}
