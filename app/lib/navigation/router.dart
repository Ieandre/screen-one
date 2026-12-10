import 'package:go_router/go_router.dart';
import 'package:screen_one/first_launch/ui/add_subscription_page.dart';
import 'package:screen_one/navigation/empty_page.dart';
import 'package:screen_one/navigation/menu_page.dart';
import 'package:screen_one/navigation/menu_shell.dart';

/// « Ajoutez votre abonnement », where the phone sends a subscription.
const addSubscriptionPath = '/add-subscription';

/// The screens of the app, and the way between them.
///
/// The app opens on Home. Each page of the menu has its own history, kept
/// while another is shown.
GoRouter createRouter() => GoRouter(
  initialLocation: MenuPage.home.path,
  routes: [
    GoRoute(path: '/', redirect: (context, state) => MenuPage.home.path),
    GoRoute(
      path: addSubscriptionPath,
      builder: (context, state) => const AddSubscriptionPage(),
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
                builder: (context, state) => const EmptyPage(),
              ),
            ],
          ),
      ],
    ),
  ],
);
