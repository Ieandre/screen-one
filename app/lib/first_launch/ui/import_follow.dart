import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/subscriptions/state/catalog_import.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

/// The import that goes on while the user makes the profiles, at the top
/// right of the screens (`PremierLancement.dc.html`); nothing without one.
class ImportFollow extends ConsumerWidget {
  /// The import in the background.
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(catalogImportProvider);
    if (progress == null) return const SizedBox.shrink();
    final text = AppLocalizations.of(context);
    final ready = progress.parts.values
        .where((state) => state == PartState.ready)
        .length;
    // The part being imported, else the next one.
    final part = [PartState.running, PartState.next]
        .expand(
          (state) =>
              ImportPart.values.where((part) => progress.parts[part] == state),
        )
        .firstOrNull;
    return ImportFollower(
      switch (part) {
        ImportPart.channels => text.importFollowList,
        ImportPart.movies => text.importFollowMovies,
        ImportPart.series => text.importFollowSeries,
        ImportPart.guide => text.importFollowGuide,
        null when progress.failed.isEmpty => text.importFollowDone,
        null => text.importFollowPartial,
      },
      progress: ready / ImportPart.values.length,
      done: part == null && progress.failed.isEmpty,
    );
  }
}
