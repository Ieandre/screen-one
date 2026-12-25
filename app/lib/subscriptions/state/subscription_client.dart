import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/subscriptions/data/subscription_client.dart';
import 'package:screen_one/subscriptions/state/subscription_vault.dart';
import 'package:screen_one_core/screen_one_core.dart';

export 'package:screen_one/subscriptions/data/subscription_client.dart'
    show SubscriptionClient;

/// A client of [subscription]: to close once it is no longer used.
Future<SubscriptionClient> openClient(
  Ref ref,
  Subscription subscription,
) async {
  final redactor = ref.read(redactorProvider);
  switch (subscription) {
    case XtreamSubscription(:final source):
      return XtreamSubscriptionClient(
        source,
        redactor: redactor,
        clock: ref.read(clockProvider),
      );
    case PlaylistSubscription(:final source):
      final vault = ref.read(videoPlaceVaultProvider);
      return PlaylistSubscriptionClient(
        source,
        videos: await ref.read(playlistVideoRepositoryProvider.future),
        vault: vault,
        redactor: redactor,
      );
  }
}
