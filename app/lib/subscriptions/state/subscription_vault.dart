import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:screen_one/subscriptions/data/secure_subscription_vault.dart';
import 'package:screen_one_core/screen_one_core.dart';

part 'subscription_vault.g.dart';

/// Where the subscriptions are kept, encrypted. Tests keep them in memory.
@Riverpod(keepAlive: true)
SubscriptionVault subscriptionVault(Ref ref) => const SecureSubscriptionVault();

/// Where the places of the videos of the playlists are kept, encrypted.
/// Tests keep them in memory.
@Riverpod(keepAlive: true)
VideoPlaceVault videoPlaceVault(Ref ref) => const SecureSubscriptionVault();
