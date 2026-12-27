import 'dart:convert';

import 'package:screen_one_core/screen_one_core.dart';

/// The subscriptions of the device, for the account.
abstract interface class DeviceSubscriptions {
  /// Those the device keeps.
  Future<List<Subscription>> read();

  /// Does on the device what [changes] say.
  Future<void> apply(SubscriptionChanges changes);
}

/// What the account changes in the subscriptions of a device.
final class SubscriptionChanges {
  /// Keeps [kept], gives to others what [joined] had, forgets [forgotten].
  const new({
    this.kept = const [],
    this.joined = const {},
    this.forgotten = const {},
  });

  /// Those to keep, in place of the ones with the same id.
  final List<Subscription> kept;

  /// The same subscriptions as others of the account, with the id they have
  /// there: each device had given its own.
  final Map<SourceId, SourceId> joined;

  /// Those deleted on another device.
  final Set<SourceId> forgotten;

  /// Whether there is nothing to change.
  bool get isEmpty => kept.isEmpty && joined.isEmpty && forgotten.isEmpty;
}

/// The subscriptions of a device and those of its account, brought together.
final class MergedSubscriptions {
  const new _({
    required this.all,
    required this.lost,
    required this.changes,
    required this.toSend,
  });

  /// Brings together those of the device, [here], and those of the account,
  /// [there]: null when a forgotten password lost them. The most recent
  /// wins.
  ///
  /// [known] tells when each was last changed as of the last exchange: one
  /// that is known and no longer there was deleted, not one that the other
  /// side has yet to receive. [sources] are the ids the account has had.
  factory of({
    required List<Subscription> here,
    required List<Subscription>? there,
    Map<SourceId, int> known = const {},
    List<String> sources = const [],
  }) {
    final ofDevice = {for (final it in here) it.id: it};
    final ofAccount = {
      for (final it in there ?? const <Subscription>[]) it.id: it,
    };
    bool deleted(Subscription left) =>
        there != null &&
        known.containsKey(left.id) &&
        left.changed <= known[left.id]!;

    final all = <SourceId, Subscription>{
      for (final MapEntry(key: id, value: it) in ofAccount.entries)
        if (ofDevice.containsKey(id) || !deleted(it)) id: it,
    };
    final forgotten = <SourceId>{};
    final joined = <SourceId, SourceId>{};
    for (final it in here) {
      final same = all[it.id];
      if (same != null) {
        if (it.changed > same.changed) all[it.id] = it;
      } else if (deleted(it)) {
        forgotten.add(it.id);
      } else if (ofAccount.values
              .where((other) => all.containsKey(other.id) && _same(it, other))
              .firstOrNull
          case final twin?) {
        joined[it.id] = twin.id;
        if (it.changed > all[twin.id]!.changed) {
          all[twin.id] = _withId(it, twin.id);
        }
      } else {
        all[it.id] = it;
      }
    }
    return MergedSubscriptions._(
      all: [...all.values],
      lost: [
        for (final id in sources)
          if (!ofAccount.containsKey(SourceId(id)) &&
              !all.containsKey(SourceId(id)) &&
              !known.containsKey(SourceId(id)))
            id,
      ],
      changes: SubscriptionChanges(
        kept: [
          for (final it in all.values)
            if (ofDevice[it.id]?.changed != it.changed) it,
        ],
        joined: joined,
        forgotten: forgotten,
      ),
      toSend: there == null
          ? all.isNotEmpty
          : all.length != ofAccount.length ||
                all.values.any((it) => ofAccount[it.id]?.changed != it.changed),
    );
  }

  /// Every subscription of the account.
  final List<Subscription> all;

  /// The ids of those a forgotten password lost, still to be typed again.
  final List<String> lost;

  /// What it changes on the device.
  final SubscriptionChanges changes;

  /// Whether the account has something to receive.
  final bool toSend;

  /// When each was last changed: what the next exchange knows of them.
  Map<SourceId, int> get known => {for (final it in all) it.id: it.changed};

  /// The ids the account keeps in the clear.
  List<String> get sources => [for (final it in all) it.id.value, ...lost];

  /// What the account keeps of them, encrypted.
  String get secrets => jsonEncode({
    'format': 1,
    'subscriptions': [for (final it in all) SubscriptionJson.encode(it)],
  });

  /// The subscriptions of [secrets].
  ///
  /// Throws an [AccountFailure.unreadable] when a later version of the app
  /// wrote them: nothing must then be written over them.
  static List<Subscription> readSecrets(String secrets) {
    try {
      if (jsonDecode(secrets) case {
        'format': 1,
        'subscriptions': final List<Object?> kept,
      }) {
        return [for (final it in kept) SubscriptionJson.decode(it)];
      }
    } on FormatException {
      // Told below, without what it holds.
    }
    throw const AccountFailure.unreadable('Not subscriptions');
  }

  /// Whether both give the same provider the same credentials.
  static bool _same(Subscription one, Subscription other) =>
      switch ((one, other)) {
        (
          XtreamSubscription(source: final a),
          XtreamSubscription(source: final b),
        ) =>
          a.username == b.username &&
              a.servers.any(
                (server) => b.servers.any(
                  (it) => it.host == server.host && it.port == server.port,
                ),
              ),
        (
          PlaylistSubscription(source: final a),
          PlaylistSubscription(source: final b),
        ) =>
          a.playlists.any(b.playlists.contains),
        _ => false,
      };

  static Subscription _withId(Subscription it, SourceId id) => switch (it) {
    XtreamSubscription(:final source, :final modifiedAt) => Subscription.xtream(
      source.copyWith(id: id),
      modifiedAt: modifiedAt,
    ),
    PlaylistSubscription(:final source, :final modifiedAt) =>
      Subscription.playlist(source.copyWith(id: id), modifiedAt: modifiedAt),
  };
}

extension on Subscription {
  int get changed => modifiedAt.millisecondsSinceEpoch;
}
