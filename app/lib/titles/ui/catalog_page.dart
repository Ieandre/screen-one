import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/navigation/paths.dart';
import 'package:screen_one/titles/state/catalog_rows.dart';
import 'package:screen_one/titles/state/title_rows.dart';
import 'package:screen_one/titles/ui/title_showcase.dart';
import 'package:screen_one/titles/ui/title_text.dart';
import 'package:screen_one_core/screen_one_core.dart';

/// The page Films or Séries of the menu (`Catalogue.dc.html`): the titles
/// of [kind] in rows, a title at a time, as the home shows them.
///
/// The rows: the trends of the week, the newest, then a row for each genre
/// of [catalogGenres], the most popular first, ending with « Tout voir »,
/// which opens every title of the genre in a grid.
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
    return TitleShowcase(
      shelves: [
        ?shelfOf(
          #trends,
          ref.watch(trendingTitlesProvider(kind)),
          (titles) => TitleShelf(
            id: #trends,
            title: text.catalogTrends,
            titles: titles,
          ),
        ),
        ?shelfOf(
          #newest,
          ref.watch(newestTitlesProvider(kind)),
          (titles) =>
              TitleShelf(id: #newest, title: text.catalogNew, titles: titles),
        ),
        for (final genre in catalogGenres(kind))
          ?shelfOf(
            genre,
            ref.watch(gridPageProvider(kind, genre, WorkOrder.popular, 0)),
            (found) => TitleShelf(
              id: genre,
              title: text.genreRowOf(kind, genre),
              titles: [
                for (final title in withoutRepeats(
                  found,
                  (title) => title,
                ).take(catalogRowLength))
                  RowTitle(title),
              ],
              onSeeAll: found.isEmpty
                  ? null
                  : () => context.go(genreLocation(path, genre)),
            ),
          ),
      ],
    );
  }
}
