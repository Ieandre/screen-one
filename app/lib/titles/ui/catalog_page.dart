import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/navigation/paths.dart';
import 'package:screen_one/subscriptions/state/catalog_import.dart';
import 'package:screen_one/titles/state/catalog_rows.dart';
import 'package:screen_one/titles/state/title_rows.dart';
import 'package:screen_one/titles/ui/catalog_message.dart';
import 'package:screen_one/titles/ui/title_showcase.dart';
import 'package:screen_one/titles/ui/title_text.dart';
import 'package:screen_one_core/screen_one_core.dart';

/// The page Films or Séries of the menu (`Catalogue.dc.html`): the titles
/// of [kind] in rows, a title at a time, as the home shows them.
///
/// The rows of [catalogRows]: the trends of the week, the newest, then the
/// genres, the most popular first, ending with « Tout voir », which opens
/// every title of the genre in a grid, and the themes in turn. A title
/// shows in one row only ([RowDealer]).
class CatalogPage extends ConsumerWidget {
  /// The page of [kind], at [path] in the menu.
  const new({required this.kind, required this.path, super.key});

  /// Movies or series.
  final CatalogKind kind;

  /// Where the page lies, for the router: the grids of its genres lie
  /// under it.
  final String path;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = AppLocalizations.of(context);
    final day = dayOf(ref.watch(clockProvider).now());
    final dealer = RowDealer();
    TitleShelf shelf(Object id, String title, List<RowTitle> candidates) =>
        TitleShelf(id: id, title: title, titles: dealer.deal(candidates));
    return TitleShowcase(
      empty: catalogMessageOf(text, ref.watch(catalogImportProvider), {
        if (kind == CatalogKind.movie) ImportPart.movies else ImportPart.series,
      }),
      shelves: [
        for (final row in catalogRows(kind))
          switch (row) {
            TrendsRow() => shelfOf(
              #trends,
              ref.watch(trendingTitlesProvider(kind)),
              (titles) => shelf(#trends, text.catalogTrends, titles),
            ),
            NewestRow() => shelfOf(
              #newest,
              ref.watch(newestTitlesProvider(kind)),
              (titles) => shelf(#newest, text.catalogNew, titles),
            ),
            GenreRow(:final genre) => shelfOf(
              genre,
              ref.watch(gridPageProvider(kind, genre, WorkOrder.popular, 0)),
              (found) {
                final titles = dealer.deal([
                  for (final title in found) RowTitle(title),
                ]);
                return TitleShelf(
                  id: genre,
                  title: text.genreRowOf(kind, genre),
                  titles: titles,
                  onSeeAll: titles.isEmpty
                      ? null
                      : () => context.go(genreLocation(path, genre)),
                );
              },
            ),
            ThemeRow(:final theme) => shelfOf(
              theme,
              ref.watch(themeTitlesProvider(kind, theme)),
              (titles) => TitleShelf(
                id: theme,
                title: text.themeRowOf(kind, theme, day),
                titles: dealer.deal(titles, least: themeLeast),
              ),
            ),
          },
      ].nonNulls.toList(),
    );
  }
}
