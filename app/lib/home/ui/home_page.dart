import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:screen_one/home/state/home_rows.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/titles/state/catalog_rows.dart';
import 'package:screen_one/titles/ui/title_showcase.dart';

/// The home (`DirectionB.dc.html`), where the app opens: to discover what
/// to watch, a title at a time, in rows.
///
/// A row shows once read, and only with something in it: before the
/// catalog is imported, the home is empty.
class HomePage extends ConsumerWidget {
  /// The home.
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = AppLocalizations.of(context);
    return TitleShowcase(
      shelves: [
        for (final row in HomeRow.values)
          if (ref.watch(homeRowProvider(row)).value case final titles?)
            TitleShelf(id: row, title: _titleOf(text, row), titles: titles),
      ],
      // Back from a page or from the player: what was watched, and My
      // list, may have changed. My list is read again at its source: the
      // page « Ma liste » may keep it too.
      onReturn: () => ref
        ..invalidate(homeRowProvider(HomeRow.resume))
        ..invalidate(myListTitlesProvider),
    );
  }

  static String _titleOf(AppLocalizations text, HomeRow row) => switch (row) {
    HomeRow.tonight => text.homeTonight,
    HomeRow.resume => text.homeResume,
    HomeRow.newMovies => text.homeNewMovies,
    HomeRow.newSeries => text.homeNewSeries,
    HomeRow.myList => text.homeMyList,
    HomeRow.binge => text.homeBinge,
  };
}
