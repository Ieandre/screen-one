import 'package:screen_one_account/src/personal_row_file.dart';
import 'package:screen_one_account/src/shared_subscriptions.dart';
import 'package:screen_one_core/screen_one_core.dart';

/// What the account held of a part at the last exchange: its revision, and
/// what tells its rows from others. The free service counts each reading and
/// each writing: only what changed is asked and sent (DECISIONS.md, point 7).
typedef SyncMark = ({int revision, String digest});

/// What a device remembers of its last exchange with the account.
final class SyncMemory {
  /// What is remembered; nothing before the first exchange.
  const new({
    this.marks = const {},
    this.subscriptions = const {},
    this.lost = const [],
  });

  /// Reads what [toJson] gave; nothing remembered when it is something else:
  /// the next exchange reads everything again.
  factory fromJson(Object? json) {
    if (json case {
      'marks': final Map<String, Object?> marks,
      'subscriptions': final Map<String, Object?> subscriptions,
      'lost': final List<Object?> lost,
    }) {
      return SyncMemory(
        marks: {
          for (final part in PersonalPart.values)
            if (marks[part.name] case [final int revision, final String digest])
              part: (revision: revision, digest: digest),
        },
        subscriptions: {
          for (final MapEntry(:key, :value) in subscriptions.entries)
            if (value is int) SourceId(key): value,
        },
        lost: [...lost.whereType<String>()],
      );
    }
    return const SyncMemory();
  }

  /// What the account held of each part.
  final Map<PersonalPart, SyncMark> marks;

  /// When each subscription of the account was last changed.
  final Map<SourceId, int> subscriptions;

  /// The ids of the subscriptions a forgotten password lost: the next one
  /// typed on the device takes the first.
  final List<String> lost;

  /// Whether no exchange was made yet.
  bool get isEmpty => marks.isEmpty;

  /// What to keep of it: no address, no credential.
  Map<String, Object?> toJson() => {
    'marks': {
      for (final MapEntry(key: part, value: mark) in marks.entries)
        part.name: [mark.revision, mark.digest],
    },
    'subscriptions': {
      for (final MapEntry(key: id, value: at) in subscriptions.entries)
        id.value: at,
    },
    'lost': lost,
  };
}

/// What an exchange with the account did: what to remember of it, and
/// whether the screens have something new to show.
typedef SyncResult = ({SyncMemory memory, bool deviceChanged});

/// Exchanges what the device keeps with the account.
final class AccountSync {
  /// Exchanges what [_rows] and [_subscriptions] keep through [_service].
  const new(this._service, this._rows, this._subscriptions, this._clock);

  final AccountService _service;
  final PersonalRowRepository _rows;
  final DeviceSubscriptions _subscriptions;
  final Clock _clock;

  static const _tries = 4;

  /// Brings to the device what the account has, then sends what the device
  /// changed since [memory].
  ///
  /// Without [withSubscriptions], the subscriptions wait for the next one.
  ///
  /// Throws an [AccountFailure]; what was already brought stays, and the
  /// next exchange takes it up again.
  Future<SyncResult> run(
    AccountSession session, {
    SyncMemory memory = const SyncMemory(),
    bool withSubscriptions = true,
  }) async {
    final held = {...memory.marks};
    var deviceChanged = false;
    for (var tried = 1; ; tried++) {
      final state = await _service.read(session);
      int revisionOf(PersonalPart part) => state.revisions[part.name] ?? 0;

      // First: what the rows belong to.
      final merged = !withSubscriptions
          ? null
          : MergedSubscriptions.of(
              here: await _subscriptions.read(),
              there: switch (state.secrets) {
                final secrets? => MergedSubscriptions.readSecrets(secrets),
                null => null,
              },
              known: memory.subscriptions,
              sources: state.sources,
            );
      if (merged != null && !merged.changes.isEmpty) {
        for (final MapEntry(key: from, value: to)
            in merged.changes.joined.entries) {
          await _rows.joinSources(from, to);
        }
        await _subscriptions.apply(merged.changes);
        deviceChanged = true;
      }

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
      if (memory.isEmpty) {
        final joined = await _joinProfiles(arrived[PersonalPart.profiles]);
        deviceChanged = joined || deviceChanged;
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
      SyncResult done() => (
        memory: SyncMemory(
          marks: held,
          subscriptions: merged?.known ?? memory.subscriptions,
          lost: merged?.lost ?? memory.lost,
        ),
        deviceChanged: deviceChanged,
      );
      final subscriptions = merged != null && merged.toSend ? merged : null;
      if (toSend.isEmpty && subscriptions == null) return done();
      try {
        final written = await _service.write(
          session,
          state,
          parts: {for (final part in toSend) part: here[part]!},
          secrets: subscriptions?.secrets,
          sources: subscriptions?.sources,
        );
        for (final part in toSend) {
          held[part] = (
            revision: written.revisions[part.name]!,
            digest: digests[part]!,
          );
        }
        return done();
      } on AccountChangedMeanwhile {
        if (tried == _tries) rethrow;
      }
    }
  }

  /// The first time, the profiles of the device named as one of the account
  /// become that one.
  Future<bool> _joinProfiles(List<PersonalRow>? arrived) async {
    if (arrived == null || arrived.isEmpty) return false;
    final ids = {for (final row in arrived) row.key.first};
    final byName = {
      for (final row in arrived.reversed) ?_nameOf(row): row.key.first,
    };
    var joined = false;
    for (final row in await _rows.rows(PersonalPart.profiles)) {
      final id = row.key.first;
      final same = byName[_nameOf(row)];
      if (ids.contains(id) || same is! String || id is! String) continue;
      await _rows.joinProfiles(
        ProfileId(id),
        ProfileId(same),
        at: _clock.now(),
      );
      joined = true;
    }
    return joined;
  }

  /// The name of a profile, however it is typed; null for one deleted.
  static String? _nameOf(PersonalRow profile) =>
      switch (profile.values['name']) {
        final String name => name.trim().toLowerCase(),
        _ => null,
      };
}
