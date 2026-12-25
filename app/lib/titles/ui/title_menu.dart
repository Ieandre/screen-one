import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/titles/state/title_page_state.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

/// Shows what a right click on the title [work] offers, at the place [at] of
/// the screen; [open] opens its page. [onChanged] is called once « Ma liste »
/// or what was watched changed.
Future<void> showTitleMenu(
  BuildContext context,
  WidgetRef ref, {
  required Offset at,
  required CatalogKind kind,
  required WorkKey work,
  required VoidCallback open,
  VoidCallback? onChanged,
}) async {
  final text = AppLocalizations.of(context);
  final container = ProviderScope.containerOf(context, listen: false);
  final inList = titleInMyListProvider(kind, work);
  final progress = titleProgressProvider(kind, work);
  // Kept while a line of the menu works: nothing else on the screen does.
  Future<void> change(Future<void> Function() work) async {
    final kept = [
      container.listen(inList, (_, _) {}),
      container.listen(progress, (_, _) {}),
    ];
    try {
      await container.read(inList.future);
      await work();
      if (context.mounted) onChanged?.call();
    } finally {
      for (final subscription in kept) {
        subscription.close();
      }
    }
  }

  final reading = container.listen(inList, (_, _) {});
  final bool listed;
  try {
    listed = await container.read(inList.future);
  } finally {
    reading.close();
  }
  if (!context.mounted) return;
  showContextMenu(
    context,
    at: at,
    items: [
      (label: text.titleOpen, onPressed: open),
      (
        label: listed ? text.myListRemoveSpoken : text.titleAddToList,
        onPressed: () =>
            unawaited(change(() => container.read(inList.notifier).toggle())),
      ),
      // A series is marked season by season, on its page.
      if (kind == CatalogKind.movie)
        (
          label: text.titleMarkWatched,
          onPressed: () => unawaited(
            change(
              () => container.read(progress.notifier).markWatched({
                WatchKey(kind: kind, work: work): null,
              }),
            ),
          ),
        ),
    ],
  );
}
