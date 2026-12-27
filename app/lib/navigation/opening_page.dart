import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:screen_one/navigation/menu_page.dart';
import 'package:screen_one/navigation/paths.dart';
import 'package:screen_one/profiles/state/profile_list.dart';

part 'opening_page.g.dart';

/// The page of the menu the app opens on once a subscription is kept, and
/// where Back ends before leaving the app: Home.
@Riverpod(keepAlive: true)
MenuPage openingPage(Ref ref) => MenuPage.home;

/// Where the app goes once it opens, with a subscription set up: « Qui
/// regarde ? » from two profiles, else the page of the menu it opens on.
@riverpod
Future<String> openedPath(Ref ref) async {
  final opening = ref.watch(openingPageProvider);
  final profiles = await ref.watch(profileListProvider.future);
  return profiles.length >= 2 ? whoIsWatchingPath : opening.path;
}
