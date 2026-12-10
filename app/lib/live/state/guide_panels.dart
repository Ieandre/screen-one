import 'package:screen_one_sorting/screen_one_sorting.dart';

/// The panels of the TV guide (`GuideTV.dc.html`).
enum GuidePanel {
  /// « Pays et régions »: the countries to show, or to visit.
  countries,

  /// « Listes du fournisseur »: the provider's own lists.
  categories,
}

/// A country or region of « Pays et régions »: its `code` in the sorting,
/// its part of the world, its `channels`, and whether the guide shows it
/// or visits it.
typedef CountryRow = ({
  String code,
  Continent? continent,
  int channels,
  bool shown,
  bool visited,
});

/// What OK does on a country of « Pays et régions ».
enum CountryAction {
  /// « Parcourir »: visits the country.
  browse,

  /// « Terminer la visite »: back to the countries shown.
  endVisit,

  /// « Toujours afficher »: shows the country along with the others.
  show,

  /// « Ne plus afficher »: stops showing the country.
  hide,
}

/// The countries of [counts], their channels by code, for « Pays et
/// régions »: those [shown] first, in their order, then the others by
/// their name in [nameOf], accents and case ignored. [visit] is the
/// country visited, if any: it keeps its place.
List<CountryRow> countryRowsOf(
  Map<String, int> counts, {
  required List<String> shown,
  required String Function(String code) nameOf,
  String? visit,
}) {
  final yours = shown.toSet();
  final names = {for (final code in counts.keys) code: simplify(nameOf(code))};
  final others =
      [
        for (final code in counts.keys)
          if (!yours.contains(code)) code,
      ]..sort(
        (a, b) => switch (names[a]!.compareTo(names[b]!)) {
          0 => a.compareTo(b),
          final order => order,
        },
      );
  CountryRow row(String code) => (
    code: code,
    continent: continents[code],
    channels: counts[code] ?? 0,
    shown: yours.contains(code),
    visited: code == visit,
  );
  return [
    for (final code in shown) row(code),
    for (final code in others) row(code),
  ];
}

/// What can be done with [row]: stop showing it; else visit it, or end
/// its visit, and show it.
List<CountryAction> actionsOf(CountryRow row) => row.shown
    ? const [CountryAction.hide]
    : [
        if (row.visited) CountryAction.endVisit else CountryAction.browse,
        CountryAction.show,
      ];

/// The row of [rows] that [letter] leads to, from the row [from]: the next
/// country not shown whose name in [nameOf] starts with it, going round,
/// accents and case ignored; null if none does.
int? countryStartingWith(
  List<CountryRow> rows,
  String letter, {
  required int from,
  required String Function(String code) nameOf,
}) {
  final wanted = simplify(letter);
  if (wanted.isEmpty) return null;
  for (var step = 1; step <= rows.length; step++) {
    final index = (from + step) % rows.length;
    final row = rows[index];
    if (!row.shown && simplify(nameOf(row.code)).startsWith(wanted)) {
      return index;
    }
  }
  return null;
}
