import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:screen_one/account/ui/account_entry_page.dart';
import 'package:screen_one/account/ui/account_pairing_page.dart';
import 'package:screen_one/device/computer.dart';
import 'package:screen_one/first_launch/data/subscription_entry.dart';
import 'package:screen_one/first_launch/state/start_screen.dart';
import 'package:screen_one/first_launch/ui/add_subscription_page.dart';
import 'package:screen_one/first_launch/ui/check_page.dart';
import 'package:screen_one/first_launch/ui/import_page.dart';
import 'package:screen_one/first_launch/ui/remote_entry_page.dart';
import 'package:screen_one/first_launch/ui/welcome_page.dart';
import 'package:screen_one/first_sorting/ui/countries_page.dart';
import 'package:screen_one/first_sorting/ui/good_show_page.dart';
import 'package:screen_one/first_sorting/ui/last_step_page.dart';
import 'package:screen_one/first_sorting/ui/my_channels_page.dart';
import 'package:screen_one/first_sorting/ui/sorted_page.dart';
import 'package:screen_one/home/ui/home_page.dart';
import 'package:screen_one/live/state/live_list.dart';
import 'package:screen_one/live/ui/account_page.dart';
import 'package:screen_one/live/ui/guide_page.dart';
import 'package:screen_one/live/ui/live_page.dart';
import 'package:screen_one/navigation/go_back.dart';
import 'package:screen_one/navigation/menu_page.dart';
import 'package:screen_one/navigation/menu_shell.dart';
import 'package:screen_one/navigation/paths.dart';
import 'package:screen_one/player/ui/player_page.dart';
import 'package:screen_one/profiles/ui/profile_editor_page.dart';
import 'package:screen_one/profiles/ui/profiles_page.dart';
import 'package:screen_one/profiles/ui/who_is_watching_page.dart';
import 'package:screen_one/search/ui/search_page.dart';
import 'package:screen_one/settings/ui/licenses_page.dart';
import 'package:screen_one/settings/ui/settings_entry_page.dart';
import 'package:screen_one/settings/ui/settings_page.dart';
import 'package:screen_one/titles/ui/catalog_page.dart';
import 'package:screen_one/titles/ui/genre_grid_page.dart';
import 'package:screen_one/titles/ui/my_list_page.dart';
import 'package:screen_one/titles/ui/title_page.dart';
import 'package:screen_one_core/screen_one_core.dart';

export 'package:screen_one/navigation/paths.dart';

/// Where the app goes once it knows its [start] screen: « Bienvenue », the
/// [setup] left before its end, or the [opening] page of the menu.
String startPath(StartScreen start, MenuPage opening, {String? setup}) =>
    switch (start) {
      StartScreen.welcome => welcomePath,
      StartScreen.setup => setup ?? opening.path,
      StartScreen.home => opening.path,
      StartScreen.whoIsWatching => whoIsWatchingPath,
    };

/// The screens of the app, and the way between them.
///
/// The app opens on an empty screen, then goes to its first screen once it
/// has read what it keeps (see [startPath]). Each page of the menu has its
/// own history, kept while another is shown.
GoRouter createRouter() => GoRouter(
  initialLocation: openingPath,
  routes: [
    GoRoute(
      path: openingPath,
      builder: (context, state) => const SizedBox.expand(),
    ),
    GoRoute(
      path: welcomePath,
      builder: (context, state) => const GoesBack(child: WelcomePage()),
    ),
    GoRoute(
      path: addSubscriptionPath,
      builder: (context, state) => GoesBack(
        to: onComputer ? remoteEntryPath : null,
        child: const AddSubscriptionPage(),
      ),
    ),
    GoRoute(
      path: remoteEntryPath,
      builder: (context, state) => GoesBack(
        // A computer starts with it: back to what opened it.
        to: onComputer ? null : addSubscriptionPath,
        child: RemoteEntryPage(start: state.extra as SubscriptionEntry?),
      ),
    ),
    GoRoute(
      path: checkPath,
      // Nothing to check: back to the entry.
      redirect: (context, state) =>
          state.extra is SubscriptionEntry ? null : newSubscriptionPath,
      builder: (context, state) {
        final entry = state.extra! as SubscriptionEntry;
        final typed = state.uri.queryParameters[checkFrom] == checkFromRemote;
        // Back where the entry comes from: the QR code, or the keyboard
        // with what was typed.
        return GoesBack(
          to: typed ? remoteEntryPath : addSubscriptionPath,
          extra: typed ? entry : null,
          child: CheckPage(entry: entry),
        );
      },
    ),
    GoRoute(
      path: accountEntryPath,
      builder: (context, state) {
        final parameters = state.uri.queryParameters;
        final from =
            AccountFrom.values.asNameMap()[parameters[accountFrom]] ??
            AccountFrom.settings;
        final create = parameters.containsKey(accountNew);
        return GoesBack(
          to: from == AccountFrom.setup ? myChannelsPath : null,
          child: onComputer
              ? AccountEntryPage(
                  from: from,
                  task: create ? AccountTask.create : AccountTask.signIn,
                )
              : AccountPairingPage(from: from, create: create),
        );
      },
    ),
    for (final (path, task) in const [
      (accountPasswordPath, AccountTask.changePassword),
      (accountDeletePath, AccountTask.delete),
    ])
      GoRoute(
        path: path,
        builder: (context, state) => GoesBack(
          child: AccountEntryPage(from: AccountFrom.settings, task: task),
        ),
      ),
    GoRoute(path: importPath, builder: (context, state) => const ImportPage()),
    GoRoute(
      path: lastStepPath,
      builder: (context, state) => const LastStepPage(),
    ),
    GoRoute(path: sortedPath, builder: (context, state) => const SortedPage()),
    GoRoute(
      path: countriesPath,
      builder: (context, state) =>
          CountriesPage(fromSettings: _fromSettings(state)),
    ),
    GoRoute(
      path: myChannelsPath,
      builder: (context, state) =>
          MyChannelsPage(fromSettings: _fromSettings(state)),
    ),
    GoRoute(
      path: goodShowPath,
      builder: (context, state) => const GoodShowPage(),
    ),
    GoRoute(
      path: watchPath,
      builder: (context, state) {
        final parameters = state.uri.queryParameters;
        return LivePage(
          start: (
            list: LiveList.parse(parameters[watchList]),
            channel: parameters[watchChannel],
          ),
        );
      },
    ),
    GoRoute(
      path: accountPath,
      builder: (context, state) => const AccountPage(),
    ),
    // Above the menu, on the whole screen: Back goes back to the page that
    // opened it.
    GoRoute(path: playerPath, builder: (context, state) => const PlayerPage()),
    GoRoute(
      path: profilesPath,
      builder: (context, state) => const ProfilesPage(firstLaunch: true),
    ),
    GoRoute(
      path: manageProfilesPath,
      builder: (context, state) => const ProfilesPage(firstLaunch: false),
    ),
    GoRoute(
      path: profileEditorPath,
      builder: (context, state) => ProfileEditorPage(
        id: switch (state.uri.queryParameters[profileId]) {
          final id? => ProfileId(id),
          null => null,
        },
      ),
    ),
    GoRoute(
      path: whoIsWatchingPath,
      builder: (context, state) => const WhoIsWatchingPage(),
    ),
    GoRoute(
      path: titlePath,
      builder: (context, state) => titlePageOf(state.uri),
    ),
    GoRoute(
      path: settingsEntryPath,
      builder: (context, state) => switch (state.extra) {
        final SettingsEntry entry => GoesBack(
          child: SettingsEntryPage(entry: entry),
        ),
        _ => const GoesBack(child: SizedBox.expand()),
      },
    ),
    GoRoute(
      path: licensesPath,
      builder: (context, state) => const GoesBack(child: LicensesPage()),
    ),
    StatefulShellRoute(
      builder: (context, state, shell) => MenuShell(shell: shell),
      navigatorContainerBuilder: (context, shell, pages) =>
          MenuPages(current: shell.currentIndex, pages: pages),
      branches: [
        for (final page in MenuPage.values)
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: page.path,
                builder: (context, state) => switch (page) {
                  MenuPage.home => const HomePage(),
                  MenuPage.films => CatalogPage(
                    kind: CatalogKind.movie,
                    path: page.path,
                  ),
                  MenuPage.series => CatalogPage(
                    kind: CatalogKind.series,
                    path: page.path,
                  ),
                  MenuPage.live => const GuidePage(),
                  MenuPage.myList => const MyListPage(),
                  MenuPage.search => const SearchPage(),
                  MenuPage.settings => const SettingsPage(),
                },
                routes: [
                  if (_kindOf(page) case final kind?)
                    GoRoute(
                      path: '$genreSegment/:$genreName',
                      // An unknown genre: back to the page.
                      redirect: (context, state) =>
                          _genreOf(state) == null ? page.path : null,
                      builder: (context, state) =>
                          GenreGridPage(kind: kind, genre: _genreOf(state)!),
                    ),
                ],
              ),
            ],
          ),
      ],
    ),
  ],
);

/// Whether the screen at [state] was opened from the settings.
bool _fromSettings(GoRouterState state) =>
    state.uri.query == fromSettings.substring(1);

/// The kind of the titles of [page], for the pages Films and Séries.
CatalogKind? _kindOf(MenuPage page) => switch (page) {
  MenuPage.films => CatalogKind.movie,
  MenuPage.series => CatalogKind.series,
  _ => null,
};

/// The genre the grid at [state] shows.
Genre? _genreOf(GoRouterState state) =>
    Genre.values.asNameMap()[state.pathParameters[genreName]];
