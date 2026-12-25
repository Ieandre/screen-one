import 'dart:async';
import 'dart:math';

import 'package:screen_one/first_launch/data/entry_reading.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_sources/screen_one_sources.dart';

/// Asks the provider about a subscription, to check it before it is kept.
///
/// Every failure is a [SourceFailure]. Only information is read: no video
/// is ever opened.
abstract interface class SubscriptionChecker {
  /// What the provider says about the account of [plan].
  ///
  /// Throws [InvalidCredentials], [SubscriptionExpired] or
  /// [SubscriptionSuspended] when the account cannot be used, on top of
  /// [ServerUnreachable] and [UnexpectedResponse].
  Future<AccountInfo> account(XtreamPlan plan);

  /// What the account of [plan] holds: channels, movies, series.
  Future<Set<CatalogKind>> content(XtreamPlan plan);

  /// Reads the start of the playlist of [plan], to know it is one.
  Future<void> readPlaylist(PlaylistPlan plan);

  /// Stops: what is under way fails, and the connections close.
  void close();
}

/// The [SubscriptionChecker] of the app, with the clients of the sources.
final class SourcesChecker implements SubscriptionChecker {
  /// A checker that hides what it handles with `redactor`, and dates with
  /// `clock`.
  new({required this._redactor, required this._clock});

  final Redactor _redactor;
  final Clock _clock;
  final _closers = <void Function()>[];

  /// The source of a subscription while it is checked: it gets its own
  /// identifier when it is kept.
  static const _checking = SourceId('checking');

  XtreamClient _xtream(XtreamPlan plan) {
    final client = XtreamClient(
      source: XtreamSource(
        id: _checking,
        servers: [plan.server],
        username: plan.username,
        password: plan.password,
      ),
      redactor: _redactor,
      clock: _clock,
    );
    _closers.add(client.close);
    return client;
  }

  @override
  Future<AccountInfo> account(XtreamPlan plan) => _xtream(plan).ensureAccess();

  @override
  Future<Set<CatalogKind>> content(XtreamPlan plan) async {
    final client = _xtream(plan);
    final found = await Future.wait([
      for (final kind in CatalogKind.values)
        client.categories(kind).isEmpty.then((empty) => empty ? null : kind),
    ]);
    return found.nonNulls.toSet();
  }

  @override
  Future<void> readPlaylist(PlaylistPlan plan) async {
    final client = PlaylistClient(
      source: PlaylistSource(
        id: _checking,
        playlists: [plan.playlist],
        guides: [?plan.guide],
      ),
      redactor: _redactor,
    );
    _closers.add(client.close);
    // The first entry is enough: the rest is read by the import.
    await for (final _ in client.entries()) {
      return;
    }
    throw const SourceFailure.unexpectedResponse('The playlist is empty.');
  }

  @override
  void close() {
    for (final close in _closers) {
      close();
    }
    _closers.clear();
  }
}

/// A new identifier for a source, that does not depend on its address
/// (DECISIONS.md, point 7).
SourceId newSourceId([Random? random]) {
  final dice = random ?? Random.secure();
  return SourceId(
    List.generate(
      16,
      (_) => dice.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join(),
  );
}

/// [before], edited as [plan] checked it, modified [at]: same id, so that
/// what was kept under it stays. An Xtream subscription keeps its backup
/// servers, its User-Agent and its TV guide links; a playlist, its backup
/// links and its User-Agent.
Subscription editedSubscription(
  Subscription before,
  CheckPlan plan,
  DateTime at,
) => switch ((before, plan)) {
  (
    XtreamSubscription(:final source),
    XtreamPlan(:final server, :final username, :final password),
  ) =>
    Subscription.xtream(
      source.copyWith(
        servers: [
          server,
          ...source.servers.skip(1).where((it) => it != server),
        ],
        username: username,
        password: password,
      ),
      modifiedAt: at,
    ),
  (
    PlaylistSubscription(:final source),
    PlaylistPlan(:final playlist, :final guide),
  ) =>
    Subscription.playlist(
      source.copyWith(
        playlists: [
          playlist,
          ...source.playlists.skip(1).where((it) => it != playlist),
        ],
        guides: [?guide],
      ),
      modifiedAt: at,
    ),
  _ => subscriptionOf(plan, before.id, at),
};

/// The subscription that [plan] checked, to keep, with its new [id],
/// modified [at].
Subscription subscriptionOf(CheckPlan plan, SourceId id, DateTime at) =>
    switch (plan) {
      XtreamPlan() => Subscription.xtream(
        XtreamSource(
          id: id,
          servers: [plan.server],
          username: plan.username,
          password: plan.password,
        ),
        modifiedAt: at,
      ),
      PlaylistPlan() => Subscription.playlist(
        PlaylistSource(
          id: id,
          playlists: [plan.playlist],
          guides: [?plan.guide],
        ),
        modifiedAt: at,
      ),
    };
