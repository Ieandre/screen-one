import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/titles/state/catalog_rows.dart';
import 'package:screen_one/titles/ui/title_grid.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

/// « Ma liste » (`Catalogue.dc.html`): the movies and series added with +
/// on their page, the last added first, in a grid; its tabs show them all,
/// the movies only, or the series only.
///
/// Empty, it says how to fill it. It is read again each time it is
/// selected, as a title may have been added meanwhile.
class MyListPage extends ConsumerStatefulWidget {
  /// « Ma liste ».
  const new({super.key});

  /// The kinds of the tabs, from the left: all, the movies, the series.
  static const kinds = <CatalogKind?>[
    null,
    CatalogKind.movie,
    CatalogKind.series,
  ];

  @override
  ConsumerState<MyListPage> createState() => _MyListPageState();
}

class _MyListPageState extends ConsumerState<MyListPage> {
  var _tab = 0;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    final all = ref.watch(myListTitlesProvider(null));
    final everything = all.value ?? const [];
    final read = _tab == 0
        ? all
        : ref.watch(myListTitlesProvider(MyListPage.kinds[_tab]));
    final shown = read.value ?? const [];
    return TitleGrid(
      title: text.menuMyList,
      tabs: everything.isEmpty
          ? const []
          : [text.myListAll, text.myListMovies, text.myListSeries],
      currentTab: _tab,
      onTab: (tab) => setState(() => _tab = tab),
      titles: shown,
      waiting: !read.hasValue && !read.hasError,
      withKind: true,
      empty: all.hasValue && everything.isEmpty
          ? EmptyGrid(title: text.myListEmpty, text: text.myListEmptyHint)
          : null,
      onReturn: () => ref.invalidate(myListTitlesProvider),
    );
  }
}
