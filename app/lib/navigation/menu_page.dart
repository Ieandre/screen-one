import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

/// The pages of the menu at the top, from the left.
///
/// Each keeps its place while another is shown: coming back to a page finds
/// it as it was left.
enum MenuPage {
  /// Search, shown as a magnifier.
  search('/search'),

  /// Home, where the app opens.
  home('/home'),

  /// The films.
  films('/films'),

  /// The series.
  series('/series'),

  /// Live TV: the channels and the TV guide.
  live('/live'),

  /// The films and series added to « Ma liste ».
  myList('/my-list'),

  /// The settings, shown as a gear.
  settings('/settings');

  new(this.path);

  /// Where the page lies, for the router.
  final String path;

  /// The page's item in the menu, in the user's language.
  TopMenuItem item(AppLocalizations text) => switch (this) {
    search => TopMenuItem.icon(ScreenOneIcons.search, label: text.menuSearch),
    home => TopMenuItem.text(text.menuHome),
    films => TopMenuItem.text(text.menuFilms),
    series => TopMenuItem.text(text.menuSeries),
    live => TopMenuItem.text(text.menuLive),
    myList => TopMenuItem.text(text.menuMyList),
    settings => TopMenuItem.icon(
      ScreenOneIcons.settings,
      label: text.menuSettings,
    ),
  };
}
