import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:screen_one/navigation/menu_page.dart';

part 'opening_page.g.dart';

/// The page of the menu the app opens on once a subscription is kept, and
/// where Back ends before leaving the app: Live TV, while Home has nothing
/// to show.
@Riverpod(keepAlive: true)
MenuPage openingPage(Ref ref) => MenuPage.live;
