import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/home/state/home_rows.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/navigation/paths.dart';
import 'package:screen_one/subscriptions/state/catalog_import.dart';
import 'package:screen_one/titles/state/catalog_rows.dart';
import 'package:screen_one/titles/ui/catalog_message.dart';
import 'package:screen_one/titles/ui/title_showcase.dart';
import 'package:screen_one/titles/ui/title_text.dart';
import 'package:screen_one_core/screen_one_core.dart';

/// The home (`DirectionB.dc.html`), where the app opens: to discover what
/// to watch, a title at a time, in rows.
///
/// A row shows once read, and only with something in it: before the
/// catalog is imported, the home says that it is on its way. Rows do not
/// come above the one selected: a row still being read holds those under it
/// a moment. A title of the catalog shows in one row only (see
/// [dealtRow]). OK on a channel of « En direct » watches it, zapping through
/// its list.
class HomePage extends ConsumerWidget {
  /// The home.
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = AppLocalizations.of(context);
    final dealer = RowDealer();
    final day = dayOf(ref.read(clockProvider).now());
    final because = ref.watch(homeBecauseProvider).value;
    final theme = ref.watch(homeThemeProvider).value;
    String titleOf(HomeRow row) => switch (row) {
      HomeRow.tonight => text.homeTonight,
      HomeRow.resume => text.homeResume,
      HomeRow.live => text.homeLive,
      HomeRow.because => text.homeBecause(because?.watched ?? ''),
      HomeRow.newMovies => text.homeNewMovies,
      HomeRow.newSeries => text.homeNewSeries,
      HomeRow.myList => text.homeMyList,
      HomeRow.binge => text.homeBinge,
      HomeRow.theme =>
        theme == null ? '' : text.themeRowOf(theme.kind, theme.theme, day),
    };
    return TitleShowcase(
      empty: catalogMessageOf(text, ref.watch(catalogImportProvider), const {
        ImportPart.channels,
        ImportPart.movies,
        ImportPart.series,
      }),
      shelves: [
        for (final row in HomeRow.values)
          ?switch (row) {
            HomeRow.live => shelfOf(
              row,
              ref.watch(homeChannelsProvider),
              (live) => TitleShelf.channels(
                id: row,
                title: titleOf(row),
                channels: live.channels,
                onWatch: (channel) => context.go(
                  watchLocation(
                    list: live.list.id,
                    channel: channel.channel.key,
                  ),
                ),
              ),
            ),
            _ => shelfOf(
              row,
              ref.watch(homeRowProvider(row)),
              (titles) => TitleShelf(
                id: row,
                title: titleOf(row),
                titles: dealtRow(row)
                    ? dealer.deal(titles, least: homeRowLeast(row))
                    : titles,
              ),
            ),
          },
      ],
      // Back from a page or from the player: what was watched, and My
      // list, may have changed. My list is read again at its source: the
      // page « Ma liste » may keep it too.
      onReturn: () => ref
        ..invalidate(homeRowProvider(HomeRow.resume))
        ..invalidate(homeBecauseProvider)
        ..invalidate(myListTitlesProvider),
    );
  }
}
