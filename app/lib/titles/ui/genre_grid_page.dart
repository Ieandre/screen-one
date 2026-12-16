import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/titles/state/catalog_rows.dart';
import 'package:screen_one/titles/state/title_rows.dart';
import 'package:screen_one/titles/ui/title_grid.dart';
import 'package:screen_one/titles/ui/title_text.dart';
import 'package:screen_one_core/screen_one_core.dart';

/// Every title of [genre] of [kind], in a grid (`Catalogue.dc.html`),
/// opened from « Tout voir » at the end of its row on the page Films or
/// Séries. Back goes back to that page.
///
/// The grid is read a few lines ahead of the selection: a genre of
/// thousands of titles costs what a screen of them costs.
class GenreGridPage extends ConsumerStatefulWidget {
  /// The grid of [genre] of [kind].
  const new({required this.kind, required this.genre, super.key});

  /// Movies or series.
  final CatalogKind kind;

  /// The genre.
  final Genre genre;

  /// The orders of the tabs, from the left.
  static const List<WorkOrder> orders = [
    WorkOrder.popular,
    WorkOrder.released,
    WorkOrder.rating,
    WorkOrder.title,
  ];

  @override
  ConsumerState<GenreGridPage> createState() => _GenreGridPageState();
}

class _GenreGridPageState extends ConsumerState<GenreGridPage> {
  /// How many titles the grid wants read.
  int _reach = gridPageLength;

  /// The titles shown: while another order is read, the grid keeps the one
  /// it shows, and its posters then slide to their new places.
  List<RowTitle> _shown = const [];

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    final kind = widget.kind;
    final genre = widget.genre;
    final order = ref.watch(gridOrderProvider(kind, genre));
    final read = <RowTitle>[];
    var waiting = false;
    for (var page = 0; page * gridPageLength < _reach; page++) {
      final found = ref.watch(gridPageProvider(kind, genre, order, page)).value;
      if (found == null) {
        waiting = true;
        break;
      }
      read.addAll(found.map(RowTitle.new));
      if (found.length < gridPageLength) break;
    }
    if (!waiting || read.isNotEmpty) {
      _shown = withoutRepeats(read, (title) => title.title);
    }
    return TitleGrid(
      title: text.genreRowOf(kind, genre),
      tabs: [
        text.catalogSortPopular,
        text.catalogSortRecent,
        text.catalogSortRating,
        text.catalogSortTitle,
      ],
      currentTab: GenreGridPage.orders.indexOf(order),
      onTab: (tab) {
        setState(() => _reach = gridPageLength);
        ref
            .read(gridOrderProvider(kind, genre).notifier)
            .sortBy(GenreGridPage.orders[tab]);
      },
      titles: _shown,
      waiting: waiting,
      onReach: (reach) {
        if (reach > _reach) setState(() => _reach = reach);
      },
      onBack: () => context.pop(),
    );
  }
}
