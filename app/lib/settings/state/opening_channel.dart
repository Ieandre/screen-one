import 'package:logging/logging.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/navigation/paths.dart';
import 'package:screen_one/settings/state/app_settings.dart';
import 'package:screen_one/subscriptions/state/active_subscription.dart';
import 'package:screen_one_core/screen_one_core.dart';

part 'opening_channel.g.dart';

final _log = Logger('OpeningChannel');

/// Where the last channel watched is, when the app opens on it (« Ouvrir
/// Screen One sur »); null to open on the page of the menu, as when no
/// channel was watched yet.
@riverpod
Future<String?> openingChannel(Ref ref) async {
  final settings = await ref.watch(appSettingsProvider.future);
  if (settings.openOn != OpeningScreen.lastChannel) return null;
  try {
    final source = await ref.watch(activeSubscriptionProvider.future);
    if (source == null) return null;
    final recent = await ref.watch(recentChannelsRepositoryProvider.future);
    final last = (await recent.recent(source.id)).firstOrNull;
    if (last == null) return null;
    return watchLocation(list: last.list, channel: last.channel);
  } on VaultFailure catch (failure) {
    _log.warning('The subscriptions could not be read: $failure');
  } on Exception catch (error, stack) {
    // The database could not be read: the app opens on its page.
    _log.severe(
      ref
          .read(redactorProvider)
          .redact('The last channel could not be read: $error'),
      null,
      stack,
    );
  }
  return null;
}
