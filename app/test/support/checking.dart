import 'dart:async';

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:screen_one/app_services.dart';
import 'package:screen_one/first_launch/data/subscription_checker.dart';
import 'package:screen_one/first_launch/state/subscription_check.dart';
import 'package:screen_one_core/screen_one_core.dart';

/// The day of the tests.
final DateTime today = DateTime(2026, 12, 7, 20);

/// An account, invented for the tests: one screen, until 14 March 2027.
final AccountInfo anAccount = AccountInfo(
  status: AccountStatus.active,
  expiresAt: DateTime(2027, 3, 14),
  maxConnections: 1,
);

/// A provider that answers as told, when told.
final class FakeChecker implements SubscriptionChecker {
  /// What [account] answers, or throws.
  FutureOr<AccountInfo> Function() answerAccount = () => anAccount;

  /// What [content] answers, or throws.
  FutureOr<Set<CatalogKind>> Function() answerContent = () =>
      CatalogKind.values.toSet();

  /// What [readPlaylist] throws, if anything.
  FutureOr<void> Function() answerPlaylist = () {};

  /// The plans it was asked about, in order.
  final asked = <CheckPlan>[];

  /// Whether [close] was called.
  bool closed = false;

  @override
  Future<AccountInfo> account(XtreamPlan plan) {
    asked.add(plan);
    return Future.sync(answerAccount);
  }

  @override
  Future<Set<CatalogKind>> content(XtreamPlan plan) =>
      Future.sync(answerContent);

  @override
  Future<void> readPlaylist(PlaylistPlan plan) async {
    asked.add(plan);
    await answerPlaylist();
  }

  @override
  void close() => closed = true;
}

/// The overrides of a check with [checker], on [today], at [pace].
List<Override> checking(FakeChecker checker, {Duration pace = Duration.zero}) =>
    [
      subscriptionCheckerProvider.overrideWithValue(checker),
      checkPaceProvider.overrideWithValue(pace),
      clockProvider.overrideWithValue(ManualClock(today)),
    ];
