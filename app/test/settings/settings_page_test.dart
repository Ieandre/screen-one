import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/first_launch/ui/welcome_page.dart';
import 'package:screen_one/first_sorting/ui/countries_page.dart';
import 'package:screen_one/first_sorting/ui/my_channels_page.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/live/state/live_channels.dart';
import 'package:screen_one/navigation/menu_page.dart';
import 'package:screen_one/pictures/data/picture_cache.dart';
import 'package:screen_one/settings/data/app_version.dart';
import 'package:screen_one/settings/data/privacy_policy.dart';
import 'package:screen_one/settings/ui/licenses_page.dart';
import 'package:screen_one/settings/ui/settings_entry_page.dart';
import 'package:screen_one/settings/ui/settings_page.dart';
import 'package:screen_one/subscriptions/data/catalog_download.dart';
import 'package:screen_one/update/data/app_release.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_database/screen_one_database.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

import '../support/importing.dart';
import '../support/kept.dart';
import '../support/settings.dart';
import '../support/sorting.dart';
import '../support/update.dart';

/// A second subscription, invented for the tests.
final Subscription _other = Subscription.xtream(
  XtreamSource(
    id: const SourceId('other'),
    servers: [Uri.parse('http://other.example.net')],
    username: 'bob',
    password: 'pa55',
  ),
  modifiedAt: DateTime.utc(2026, 12, 9),
);

void main() {
  // The language of the tests: English.
  final text = lookupAppLocalizations(const Locale('en'));
  late MemoryVault vault;
  late MemorySettings settings;
  late MemoryKeyVault keys;
  late RecordingEraser eraser;

  setUp(() {
    settings = MemorySettings();
    keys = MemoryKeyVault();
    eraser = RecordingEraser();
  });

  Future<void> showSettings(
    WidgetTester tester, {
    List<Subscription>? kept,
    List<Override> overrides = const [],
    PictureCache? pictures,
    FakeImporter? importer,
    List<Override>? update,
  }) async {
    tester.view
      ..physicalSize = const Size(1920, 1080)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    vault = MemoryVault(kept ?? [aSubscription]);
    await openApp(
      tester,
      vault,
      opening: MenuPage.settings,
      importer: importer,
      settings: settings,
      keys: keys,
      eraser: eraser,
      update: update,
      overrides: [
        channelRepositoryProvider.overrideWith((ref) => aSorting()),
        countryChoiceRepositoryProvider.overrideWith(
          (ref) => MemoryCountryChoices(),
        ),
        pictureCacheProvider.overrideWith(
          (ref) => pictures == null
              ? Completer<PictureCache>().future
              : Future.syncValue(pictures),
        ),
        myChannelsRepositoryProvider.overrideWith((ref) => MemoryMyChannels()),
        ...overrides,
      ],
    );
    await tester.pumpAndSettle();
  }

  Future<void> press(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await tester.pumpAndSettle();
  }

  /// Opens a screen that types: its caret blinks, so nothing settles.
  Future<void> openEntry(WidgetTester tester) async {
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    await tester.pump(ScreenOneMotion.menuSlide);
    await tester.pump(ScreenOneMotion.menuSlide);
  }

  Future<void> pressTimes(
    WidgetTester tester,
    LogicalKeyboardKey key,
    int times,
  ) async {
    for (var i = 0; i < times; i++) {
      await press(tester, key);
    }
  }

  SettingsSectionTab tab(WidgetTester tester, String label) =>
      tester.widget<SettingsSectionTab>(
        find.byWidgetPredicate(
          (w) => w is SettingsSectionTab && w.label == label,
        ),
      );

  List<SettingRow> rows(WidgetTester tester) =>
      tester.widgetList<SettingRow>(find.byType(SettingRow)).toList();

  SettingRow row(WidgetTester tester, String label) =>
      rows(tester).firstWhere((it) => it.label == label);

  String? selectedRow(WidgetTester tester) =>
      rows(tester).where((it) => it.selected ?? false).firstOrNull?.label;

  SidePanel panel(WidgetTester tester) =>
      tester.widget<SidePanel>(find.byType(SidePanel));

  bool panelOpen(WidgetTester tester) =>
      find.byType(SidePanel).evaluate().isNotEmpty && panel(tester).open;

  List<PanelChoice> choices(WidgetTester tester) =>
      tester.widgetList<PanelChoice>(find.byType(PanelChoice)).toList();

  String? selectedChoice(WidgetTester tester) =>
      choices(tester).where((it) => it.selected ?? false).firstOrNull?.label;

  String? currentChoice(WidgetTester tester) =>
      choices(tester).where((it) => it.current).firstOrNull?.label;

  String toast(WidgetTester tester) => tester
      .widget<NotificationToast>(
        find.descendant(
          of: find.byType(SettingsLayout),
          matching: find.byType(NotificationToast),
        ),
      )
      .message;

  /// The page of the menu selected, if the selection is in the menu.
  MenuPage? selectedItem() =>
      MenuPage.values.asNameMap()[primaryFocus?.debugLabel];

  /// Goes to the section [index], then to its first setting.
  Future<void> openSection(WidgetTester tester, int index) async {
    await pressTimes(tester, LogicalKeyboardKey.arrowDown, index);
    await press(tester, LogicalKeyboardKey.arrowRight);
  }

  testWidgets('the gear opens the settings, on the subscription', (
    tester,
  ) async {
    await showSettings(tester);

    expect(find.byType(SettingsPage), findsOneWidget);
    expect(find.text(text.menuSettings), findsWidgets);
    expect(tab(tester, text.settingsSectionSubscriptions).current, isTrue);
    expect(tab(tester, text.settingsSectionSubscriptions).selected, isTrue);
    final header = tester.widget<SubscriptionHeader>(
      find.byType(SubscriptionHeader),
    );
    expect(header.title, text.settingsSubscriptionYours);
    expect(header.address, 'tv.example.net:8080');
    expect(header.facts, contains(text.settingsUpdatedNow));
    // The password and the user never show.
    expect(find.textContaining('s3cret'), findsNothing);
    expect(find.textContaining('alice'), findsNothing);
    expect(
      [for (final it in rows(tester)) it.label],
      [
        text.settingsUpdateNow,
        text.settingsAutoUpdate,
        text.settingsGuide,
        text.settingsBackups,
        text.settingsEdit,
        text.settingsDelete,
        text.settingsAdd,
      ],
    );
    expect(row(tester, text.settingsDelete).danger, isTrue);
    expect(
      row(tester, text.settingsBackups).value,
      text.settingsBackupsCount(0),
    );
    expect(
      row(tester, text.settingsAutoUpdate).value,
      text.settingsUpdateNightly,
    );
  });

  testWidgets('↑ and ↓ go through the sections, → and ← through their '
      'settings; ↑ from the top goes to the menu', (tester) async {
    await showSettings(tester);

    await press(tester, LogicalKeyboardKey.arrowDown);
    expect(tab(tester, text.settingsSectionAccount).selected, isTrue);
    await press(tester, LogicalKeyboardKey.arrowDown);
    expect(tab(tester, text.settingsSectionProfiles).selected, isTrue);
    await press(tester, LogicalKeyboardKey.arrowDown);
    expect(tab(tester, text.settingsSectionPlayback).selected, isTrue);
    expect(row(tester, text.settingsAudio), isNotNull);
    expect(selectedRow(tester), isNull);

    await press(tester, LogicalKeyboardKey.arrowRight);
    expect(selectedRow(tester), text.settingsAudio);
    expect(tab(tester, text.settingsSectionPlayback).selected, isFalse);
    expect(tab(tester, text.settingsSectionPlayback).current, isTrue);
    await press(tester, LogicalKeyboardKey.arrowDown);
    expect(selectedRow(tester), text.settingsSubtitles);
    // The last one stays.
    await pressTimes(tester, LogicalKeyboardKey.arrowDown, 10);
    expect(selectedRow(tester), text.settingsFrameRate);

    await press(tester, LogicalKeyboardKey.arrowLeft);
    expect(selectedRow(tester), isNull);
    expect(tab(tester, text.settingsSectionPlayback).selected, isTrue);
    await pressTimes(tester, LogicalKeyboardKey.arrowDown, 10);
    expect(tab(tester, text.settingsSectionAbout).selected, isTrue);

    await pressTimes(tester, LogicalKeyboardKey.arrowUp, 7);
    expect(tab(tester, text.settingsSectionSubscriptions).selected, isTrue);
    await press(tester, LogicalKeyboardKey.arrowUp);
    expect(selectedItem(), MenuPage.settings);
  });

  testWidgets('a choice opens its panel on the one in use, and is kept', (
    tester,
  ) async {
    await showSettings(tester);
    await openSection(tester, 3);
    await pressTimes(tester, LogicalKeyboardKey.arrowDown, 3);
    expect(selectedRow(tester), text.settingsSubtitlesSize);
    expect(
      row(tester, text.settingsSubtitlesSize).value,
      text.settingsSizeMedium,
    );

    await press(tester, LogicalKeyboardKey.enter);
    expect(panelOpen(tester), isTrue);
    expect(panel(tester).title, text.settingsSubtitlesSize);
    expect(
      [for (final it in choices(tester)) it.label],
      [text.settingsSizeSmall, text.settingsSizeMedium, text.settingsSizeLarge],
    );
    expect(currentChoice(tester), text.settingsSizeMedium);
    expect(selectedChoice(tester), text.settingsSizeMedium);

    await press(tester, LogicalKeyboardKey.arrowDown);
    expect(selectedChoice(tester), text.settingsSizeLarge);
    await press(tester, LogicalKeyboardKey.enter);
    expect(panelOpen(tester), isFalse);
    expect(settings.values[SettingKeys.subtitlesSize], 'large');
    expect(
      row(tester, text.settingsSubtitlesSize).value,
      text.settingsSizeLarge,
    );
    expect(selectedRow(tester), text.settingsSubtitlesSize);
  });

  testWidgets('a switch turns at once', (tester) async {
    await showSettings(tester);
    await openSection(tester, 3);
    await pressTimes(tester, LogicalKeyboardKey.arrowDown, 5);
    expect(selectedRow(tester), text.settingsAutoNext);
    expect(row(tester, text.settingsAutoNext).end, SettingEnd.switchOn);

    await press(tester, LogicalKeyboardKey.enter);
    expect(panelOpen(tester), isFalse);
    expect(row(tester, text.settingsAutoNext).end, SettingEnd.switchOff);
    expect(settings.values[SettingKeys.autoNextEpisode], 'false');

    await press(tester, LogicalKeyboardKey.enter);
    expect(settings.values[SettingKeys.autoNextEpisode], 'true');
  });

  testWidgets('the intro can be left alone, and who is asked is said', (
    tester,
  ) async {
    await showSettings(tester);
    await openSection(tester, 3);
    await pressTimes(tester, LogicalKeyboardKey.arrowDown, 7);
    expect(selectedRow(tester), text.settingsSkip);
    expect(row(tester, text.settingsSkip).value, text.settingsSkipButton);

    await press(tester, LogicalKeyboardKey.enter);
    expect(find.text(text.settingsSkipText), findsOneWidget);
    await pressTimes(tester, LogicalKeyboardKey.arrowDown, 2);
    await press(tester, LogicalKeyboardKey.enter);
    expect(settings.values[SettingKeys.skipping], 'off');
    expect(row(tester, text.settingsSkip).value, text.settingsSkipOff);
  });

  testWidgets('Back closes the panel, leaves the settings of the section, '
      'then goes to the menu', (tester) async {
    await showSettings(tester);
    await openSection(tester, 3);
    await press(tester, LogicalKeyboardKey.enter);
    expect(panelOpen(tester), isTrue);

    await press(tester, LogicalKeyboardKey.escape);
    expect(panelOpen(tester), isFalse);
    expect(selectedRow(tester), text.settingsAudio);

    await press(tester, LogicalKeyboardKey.escape);
    expect(selectedRow(tester), isNull);
    expect(tab(tester, text.settingsSectionPlayback).selected, isTrue);

    await press(tester, LogicalKeyboardKey.escape);
    expect(selectedItem(), MenuPage.settings);
  });

  testWidgets('← closes a panel too, without changing anything', (
    tester,
  ) async {
    await showSettings(tester);
    await openSection(tester, 3);
    await press(tester, LogicalKeyboardKey.enter);
    await press(tester, LogicalKeyboardKey.arrowDown);
    await press(tester, LogicalKeyboardKey.arrowLeft);
    expect(panelOpen(tester), isFalse);
    expect(settings.values, isEmpty);
  });

  testWidgets('deleting the subscription asks first, on « Cancel »', (
    tester,
  ) async {
    await showSettings(tester);
    await openSection(tester, 0);
    await pressTimes(tester, LogicalKeyboardKey.arrowDown, 5);
    expect(selectedRow(tester), text.settingsDelete);

    await press(tester, LogicalKeyboardKey.enter);
    expect(panel(tester).title, text.settingsDeleteTitle);
    expect(panel(tester).text, text.settingsDeleteText);
    expect(selectedChoice(tester), text.settingsCancel);
    expect(
      choices(tester).firstWhere((it) => it.danger).label,
      text.settingsDeleteConfirm,
    );

    await press(tester, LogicalKeyboardKey.enter);
    expect(panelOpen(tester), isFalse);
    expect(vault.kept, hasLength(1));

    await press(tester, LogicalKeyboardKey.enter);
    await press(tester, LogicalKeyboardKey.arrowUp);
    await press(tester, LogicalKeyboardKey.enter);
    expect(vault.kept, isEmpty);
    expect(eraser.erased, [aSubscription.id]);
    // None left: the app starts again.
    expect(find.byType(WelcomePage), findsOneWidget);
  });

  testWidgets('with two subscriptions, one is used, and the other at once', (
    tester,
  ) async {
    await showSettings(tester, kept: [aSubscription, _other]);
    final header = tester.widget<SubscriptionHeader>(
      find.byType(SubscriptionHeader),
    );
    expect(header.title, text.settingsSubscriptionInUse);
    await openSection(tester, 0);
    await pressTimes(tester, LogicalKeyboardKey.arrowDown, 6);
    expect(selectedRow(tester), text.settingsSwitch);

    await press(tester, LogicalKeyboardKey.enter);
    expect(
      [for (final it in choices(tester)) it.label],
      ['tv.example.net:8080', 'other.example.net'],
    );
    expect(currentChoice(tester), 'tv.example.net:8080');
    await press(tester, LogicalKeyboardKey.arrowDown);
    await press(tester, LogicalKeyboardKey.enter);
    expect(settings.values[SettingKeys.activeSource], 'other');
    expect(
      tester
          .widget<SubscriptionHeader>(find.byType(SubscriptionHeader))
          .address,
      'other.example.net',
    );
  });

  testWidgets('the automatic update is chosen for the subscription', (
    tester,
  ) async {
    await showSettings(tester);
    await openSection(tester, 0);
    await press(tester, LogicalKeyboardKey.arrowDown);
    await press(tester, LogicalKeyboardKey.enter);
    expect(panel(tester).title, text.settingsAutoUpdateTitle);
    await pressTimes(tester, LogicalKeyboardKey.arrowDown, 2);
    await press(tester, LogicalKeyboardKey.enter);
    expect(settings.values[SettingKeys.update(aSubscription.id)], 'onDemand');
    expect(
      row(tester, text.settingsAutoUpdate).value,
      text.settingsUpdateOnDemand,
    );
  });

  testWidgets('a backup server is typed, added, and taken out', (tester) async {
    await showSettings(tester);
    await openSection(tester, 0);
    await pressTimes(tester, LogicalKeyboardKey.arrowDown, 3);
    await press(tester, LogicalKeyboardKey.enter);
    expect(panel(tester).title, text.settingsBackups);
    expect(
      [for (final it in choices(tester)) it.label],
      [text.settingsBackupAdd],
    );

    await openEntry(tester);
    expect(find.byType(SettingsEntryPage), findsOneWidget);
    for (final key in [
      LogicalKeyboardKey.keyB,
      LogicalKeyboardKey.keyA,
      LogicalKeyboardKey.keyC,
      LogicalKeyboardKey.keyK,
      LogicalKeyboardKey.period,
      LogicalKeyboardKey.keyN,
      LogicalKeyboardKey.keyE,
      LogicalKeyboardKey.keyT,
    ]) {
      await tester.sendKeyEvent(key);
    }
    await tester.pump();
    await tester.tap(find.text(text.settingsSave));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsEntryPage), findsNothing);
    final servers = (vault.kept.single as XtreamSubscription).source.servers;
    expect(servers.last, Uri.parse('http://back.net'));
    expect(
      row(tester, text.settingsBackups).value,
      text.settingsBackupsCount(1),
    );

    await press(tester, LogicalKeyboardKey.enter);
    expect(choices(tester).first.label, 'back.net');
    await press(tester, LogicalKeyboardKey.enter);
    expect(panel(tester).title, text.settingsBackupRemoveTitle('back.net'));
    expect(selectedChoice(tester), text.settingsCancel);
    await press(tester, LogicalKeyboardKey.arrowUp);
    await press(tester, LogicalKeyboardKey.enter);
    expect(
      (vault.kept.single as XtreamSubscription).source.servers,
      hasLength(1),
    );
  });

  testWidgets('« Update now » imports the list again, and says when it is '
      'done', (tester) async {
    final importer = FakeImporter();
    await showSettings(tester, importer: importer);
    await openSection(tester, 0);
    expect(selectedRow(tester), text.settingsUpdateNow);

    await press(tester, LogicalKeyboardKey.enter);
    expect(toast(tester), text.settingsUpdateStarted);
    expect(importer.runs.single.$2, ImportPart.values.toSet());
    expect(
      tester.widget<SubscriptionHeader>(find.byType(SubscriptionHeader)).facts,
      contains(text.settingsUpdating),
    );
    await press(tester, LogicalKeyboardKey.enter);
    expect(toast(tester), text.settingsUpdateBusy);
    expect(importer.runs, hasLength(1));

    for (final part in ImportPart.values) {
      importer.tell(PartReady(part, 1));
    }
    await importer.end();
    await tester.pumpAndSettle();
    expect(toast(tester), text.settingsUpdateDone);
  });

  testWidgets("the TV guide is read at a link typed, or the provider's "
      'again', (tester) async {
    final importer = FakeImporter();
    await showSettings(tester, importer: importer);
    await openSection(tester, 0);
    await pressTimes(tester, LogicalKeyboardKey.arrowDown, 2);
    expect(row(tester, text.settingsGuide).value, text.settingsGuideProvided);
    await press(tester, LogicalKeyboardKey.enter);
    expect(panel(tester).text, text.settingsGuideText);
    expect(currentChoice(tester), text.settingsGuideProvided);
    await press(tester, LogicalKeyboardKey.arrowDown);
    await openEntry(tester);
    for (final key in [
      LogicalKeyboardKey.keyE,
      LogicalKeyboardKey.keyP,
      LogicalKeyboardKey.keyG,
      LogicalKeyboardKey.period,
      LogicalKeyboardKey.keyN,
      LogicalKeyboardKey.keyE,
      LogicalKeyboardKey.keyT,
    ]) {
      await tester.sendKeyEvent(key);
    }
    await tester.pump();
    await tester.tap(find.text(text.settingsSave));
    await tester.pumpAndSettle();

    XtreamSource source() => (vault.kept.single as XtreamSubscription).source;
    expect(source().guides, [Uri.parse('http://epg.net')]);
    expect(row(tester, text.settingsGuide).value, 'epg.net');
    // The guide comes with the next update: now.
    expect(importer.runs, hasLength(1));
    await importer.end();
    await tester.pumpAndSettle();

    await press(tester, LogicalKeyboardKey.enter);
    await press(tester, LogicalKeyboardKey.arrowUp);
    await press(tester, LogicalKeyboardKey.enter);
    expect(source().guides, isEmpty);
    await importer.end();
    await tester.pumpAndSettle();
  });

  testWidgets('the language of the interface changes at once', (tester) async {
    await showSettings(tester);
    expect(
      tab(tester, text.settingsSectionLanguage).label,
      'Langue · Language',
    );
    await openSection(tester, 5);
    expect(row(tester, text.settingsInterfaceLanguage).value, 'English');
    await press(tester, LogicalKeyboardKey.enter);
    expect(currentChoice(tester), 'English');
    final languages = [for (final it in choices(tester)) it.label];
    expect(languages, unorderedEquals(['English', 'Français']));
    final step = languages.indexOf('Français') - languages.indexOf('English');
    await pressTimes(
      tester,
      step > 0 ? LogicalKeyboardKey.arrowDown : LogicalKeyboardKey.arrowUp,
      step.abs(),
    );
    await press(tester, LogicalKeyboardKey.enter);

    final french = lookupAppLocalizations(const Locale('fr'));
    expect(find.text(french.settingsInterfaceLanguage), findsOneWidget);
    expect(row(tester, french.settingsInterfaceLanguage).value, 'Français');
  });

  testWidgets('the own key of TMDB is typed, kept, and never shown', (
    tester,
  ) async {
    await showSettings(tester);
    await openSection(tester, 6);
    await pressTimes(tester, LogicalKeyboardKey.arrowDown, 3);
    expect(selectedRow(tester), text.settingsTmdbKey);
    expect(row(tester, text.settingsTmdbKey).value, text.settingsTmdbKeyUnused);
    await press(tester, LogicalKeyboardKey.enter);
    await press(tester, LogicalKeyboardKey.arrowDown);
    await openEntry(tester);
    expect(find.byType(SettingsEntryPage), findsOneWidget);

    // Not a key.
    await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
    await tester.tap(find.text(text.settingsSave));
    await tester.pump();
    expect(find.text(text.settingsTmdbKeyInvalid), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.backspace);

    const typed = '0123456789abcdef0123456789abcdef';
    for (final character in typed.split('')) {
      await tester.sendKeyEvent(
        LogicalKeyboardKey.findKeyByKeyId(character.codeUnitAt(0))!,
      );
    }
    await tester.pump();
    await tester.tap(find.text(text.settingsSave));
    await tester.pumpAndSettle();
    expect(keys.key, typed);
    expect(row(tester, text.settingsTmdbKey).value, text.settingsTmdbKeyUsed);
    expect(find.textContaining(typed), findsNothing);

    // Back to the app's key.
    await press(tester, LogicalKeyboardKey.enter);
    expect(currentChoice(tester), text.settingsTmdbKeyMine);
    await press(tester, LogicalKeyboardKey.arrowUp);
    await press(tester, LogicalKeyboardKey.enter);
    expect(keys.key, isNull);
  });

  testWidgets('the advanced settings: decoding, reserve, User-Agent, cache '
      'and what the device is', (tester) async {
    final database = ScreenOneDatabase.inMemory();
    addTearDown(database.close);
    final pictures = PictureCache(
      folder: Directory('pictures'),
      index: PictureIndex(database),
      clock: const SystemClock(),
    );
    addTearDown(pictures.close);
    await showSettings(tester, pictures: pictures);
    await openSection(tester, 6);
    await press(tester, LogicalKeyboardKey.enter);
    expect(settings.values[SettingKeys.hardwareDecoding], 'false');

    await press(tester, LogicalKeyboardKey.arrowDown);
    await press(tester, LogicalKeyboardKey.enter);
    expect(selectedChoice(tester), text.settingsReserveNormal);
    await press(tester, LogicalKeyboardKey.arrowDown);
    await press(tester, LogicalKeyboardKey.enter);
    expect(settings.values[SettingKeys.reserve], 'long');

    await press(tester, LogicalKeyboardKey.arrowDown);
    expect(
      row(tester, text.settingsUserAgent).value,
      text.settingsUserAgentDefault,
    );
    await press(tester, LogicalKeyboardKey.enter);
    await press(tester, LogicalKeyboardKey.arrowDown);
    await openEntry(tester);
    for (final key in [
      LogicalKeyboardKey.keyV,
      LogicalKeyboardKey.keyL,
      LogicalKeyboardKey.keyC,
      LogicalKeyboardKey.space,
      LogicalKeyboardKey.digit3,
    ]) {
      await tester.sendKeyEvent(key);
    }
    await tester.pump();
    await tester.tap(find.text(text.settingsSave));
    await tester.pumpAndSettle();
    expect((vault.kept.single as XtreamSubscription).source.userAgent, 'vlc 3');
    expect(row(tester, text.settingsUserAgent).value, 'vlc 3');

    await pressTimes(tester, LogicalKeyboardKey.arrowDown, 2);
    expect(selectedRow(tester), text.settingsClearCache);
    await press(tester, LogicalKeyboardKey.enter);
    expect(toast(tester), text.settingsCacheCleared);

    await press(tester, LogicalKeyboardKey.arrowDown);
    await press(tester, LogicalKeyboardKey.enter);
    expect(panel(tester).title, text.settingsTechnical);
    final lines = tester.widget<InfoLines>(find.byType(InfoLines)).lines;
    expect(lines.first, (label: text.settingsTechVersion, value: appVersion));
    expect(
      lines.map((it) => it.label),
      containsAll([text.settingsTechSystem, text.settingsTechPlayer]),
    );
  });

  testWidgets('« About » tells the licence and the software used', (
    tester,
  ) async {
    await showSettings(tester);
    await openSection(tester, 7);
    expect(find.byType(AboutHeader), findsOneWidget);
    expect(find.text(text.settingsTmdbNotice), findsOneWidget);
    expect(find.text(text.settingsRatingsNotice), findsOneWidget);
    expect(find.text(text.settingsSegmentsNotice), findsOneWidget);
    expect(find.text(text.settingsLegal), findsOneWidget);

    // The update first: this version is the latest.
    expect(selectedRow(tester), text.updateCheck);
    await press(tester, LogicalKeyboardKey.enter);
    expect(toast(tester), text.updateUpToDate);
    expect(panelOpen(tester), isFalse);

    await press(tester, LogicalKeyboardKey.arrowDown);
    await press(tester, LogicalKeyboardKey.enter);
    expect(panel(tester).text, text.settingsLicenseText);
    // Nothing to choose: the arrows stay, OK closes.
    await press(tester, LogicalKeyboardKey.arrowDown);
    await press(tester, LogicalKeyboardKey.arrowUp);
    expect(panelOpen(tester), isTrue);
    await press(tester, LogicalKeyboardKey.enter);
    expect(panelOpen(tester), isFalse);
    expect(selectedRow(tester), text.settingsLicense);

    await press(tester, LogicalKeyboardKey.arrowDown);
    await press(tester, LogicalKeyboardKey.enter);
    expect(find.byType(LicensesPage), findsOneWidget);
    await press(tester, LogicalKeyboardKey.escape);
    expect(find.byType(LicensesPage), findsNothing);
    expect(selectedRow(tester), text.settingsSoftware);

    await press(tester, LogicalKeyboardKey.arrowDown);
    await press(tester, LogicalKeyboardKey.enter);
    expect(panel(tester).text, text.settingsPrivacyText);
    // The full policy, on the website, in the language of the app.
    final link = tester.widget<PanelQrLink>(find.byType(PanelQrLink));
    expect(link.address, privacyPolicyAddress);
    expect(
      Uri.parse(link.link),
      Uri.parse('https://ieandre.github.io/screen-one/privacy/?lang=en'),
    );
  });

  testWidgets('before the channels are there, says so instead of opening an '
      'empty screen', (tester) async {
    await showSettings(
      tester,
      overrides: [
        liveCountryCountsProvider.overrideWith((ref) async => const {}),
      ],
    );
    await openSection(tester, 4);
    await press(tester, LogicalKeyboardKey.enter);

    expect(find.byType(MyChannelsPage), findsNothing);
    expect(find.text(text.settingsChannelsComing), findsOneWidget);
    expect(selectedRow(tester), text.settingsMyChannels);
    await tester.pump(ScreenOneMotion.notification);
  });

  testWidgets('« Live and TV guide » leads to « My channels » and the '
      'countries, then back', (tester) async {
    await showSettings(tester);
    await openSection(tester, 4);
    expect(
      [for (final it in rows(tester)) it.label],
      [
        text.settingsMyChannels,
        text.settingsCountries,
        text.settingsZapping,
        text.settingsOpenOn,
        text.settingsOpeningSound,
        text.settingsRedoSorting,
      ],
    );

    await press(tester, LogicalKeyboardKey.enter);
    expect(find.byType(MyChannelsPage), findsOneWidget);
    expect(find.text(text.settingsDone), findsOneWidget);
    await press(tester, LogicalKeyboardKey.escape);
    expect(find.byType(MyChannelsPage), findsNothing);
    expect(selectedRow(tester), text.settingsMyChannels);

    await press(tester, LogicalKeyboardKey.arrowDown);
    await press(tester, LogicalKeyboardKey.enter);
    expect(find.byType(CountriesPage), findsOneWidget);
    await press(tester, LogicalKeyboardKey.escape);
    expect(find.byType(CountriesPage), findsNothing);

    await press(tester, LogicalKeyboardKey.arrowDown);
    await press(tester, LogicalKeyboardKey.enter);
    await press(tester, LogicalKeyboardKey.arrowDown);
    await press(tester, LogicalKeyboardKey.enter);
    expect(settings.values[SettingKeys.zapping], 'upIsLower');

    await press(tester, LogicalKeyboardKey.arrowDown);
    await press(tester, LogicalKeyboardKey.enter);
    await press(tester, LogicalKeyboardKey.arrowDown);
    await press(tester, LogicalKeyboardKey.enter);
    expect(settings.values[SettingKeys.openOn], 'lastChannel');

    await press(tester, LogicalKeyboardKey.arrowDown);
    await press(tester, LogicalKeyboardKey.enter);
    expect(settings.values[SettingKeys.openingSound], 'false');
    await press(tester, LogicalKeyboardKey.enter);
    expect(settings.values[SettingKeys.openingSound], 'true');
  });

  group('« About » updates the app', () {
    testWidgets('it finds a newer version, then installs it', (tester) async {
      final downloads = FakeUpdateDownloads()..hold = Completer();
      final installer = FakeUpdateInstaller();
      await showSettings(
        tester,
        update: updateOverrides(
          feed: FakeReleaseFeed(release: newerRelease),
          downloads: downloads,
          installer: installer,
        ),
      );
      await openSection(tester, 7);
      expect(selectedRow(tester), text.updateCheck);

      await press(tester, LogicalKeyboardKey.enter);
      expect(toast(tester), text.updateFound('99.0.0'));
      expect(selectedRow(tester), text.updateInstall);
      expect(
        row(tester, text.updateInstall).value,
        text.settingsVersion('99.0.0'),
      );

      await press(tester, LogicalKeyboardKey.enter);
      expect(panel(tester).title, text.updateTitle('99.0.0'));
      expect(panel(tester).text, text.updateText(text.settingsMegabytes(44)));
      expect(choices(tester).map((it) => it.label), [
        text.updateDownloadAndInstall,
      ]);
      expect(find.byType(PanelQrLink), findsNothing);

      // It downloads: how far it went, on the row.
      await press(tester, LogicalKeyboardKey.enter);
      expect(panelOpen(tester), isFalse);
      expect(
        row(tester, text.updateInstall).value,
        text.updateDownloading(100),
      );
      await press(tester, LogicalKeyboardKey.enter);
      expect(toast(tester), text.updateBusy);

      // The system asks the viewer, who cancels: it stays ready.
      downloads.hold!.complete();
      await tester.pumpAndSettle();
      expect(installer.installed.single.$2, newerRelease.sha256);
      expect(toast(tester), text.updateCancelled);
      expect(
        row(tester, text.updateInstall).value,
        text.settingsVersion('99.0.0'),
      );
    });

    testWidgets('a failure is said, then explained, with a new try', (
      tester,
    ) async {
      final downloads = FakeUpdateDownloads(
        failure: const UpdateFailure.noRoom(),
      );
      await showSettings(
        tester,
        update: updateOverrides(
          feed: FakeReleaseFeed(release: newerRelease),
          downloads: downloads,
        ),
      );
      await openSection(tester, 7);
      await press(tester, LogicalKeyboardKey.enter);
      await press(tester, LogicalKeyboardKey.enter);
      await press(tester, LogicalKeyboardKey.enter);
      expect(toast(tester), text.updateNoRoom);

      await press(tester, LogicalKeyboardKey.enter);
      expect(panel(tester).text, text.updateNoRoomText);
      expect(choices(tester).map((it) => it.label), [text.updateTryAgain]);

      downloads.failure = null;
      await press(tester, LogicalKeyboardKey.enter);
      expect(downloads.downloaded, hasLength(2));
      expect(toast(tester), text.updateCancelled);
    });

    testWidgets('a copy that cannot update itself is shown the website', (
      tester,
    ) async {
      final downloads = FakeUpdateDownloads();
      await showSettings(
        tester,
        update: updateOverrides(
          feed: FakeReleaseFeed(release: newerRelease),
          downloads: downloads,
          installer: FakeUpdateInstaller(signedWith: 'debug'),
        ),
      );
      await openSection(tester, 7);
      await press(tester, LogicalKeyboardKey.enter);
      await press(tester, LogicalKeyboardKey.enter);
      await press(tester, LogicalKeyboardKey.enter);
      expect(toast(tester), text.updateUnofficial);
      expect(downloads.downloaded, isEmpty);

      await press(tester, LogicalKeyboardKey.enter);
      expect(panel(tester).text, text.updateUnofficialText);
      expect(choices(tester), isEmpty);
      final link = tester.widget<PanelQrLink>(find.byType(PanelQrLink));
      expect(link.address, websiteAddress);
      expect(Uri.parse(link.link), websiteLink('en'));
    });

    testWidgets('it says when the latest version cannot be asked', (
      tester,
    ) async {
      await showSettings(
        tester,
        update: updateOverrides(
          feed: FakeReleaseFeed(failure: const UpdateFailure.unreachable()),
        ),
      );
      await openSection(tester, 7);

      await press(tester, LogicalKeyboardKey.enter);

      expect(toast(tester), text.updateUnreachable);
      expect(selectedRow(tester), text.updateCheck);
    });

    testWidgets('not on Windows, whose version is not published', (
      tester,
    ) async {
      await showSettings(tester);
      await openSection(tester, 7);

      expect(selectedRow(tester), text.settingsLicense);
      expect(find.text(text.updateCheck), findsNothing);
    }, variant: TargetPlatformVariant.only(TargetPlatform.windows));
  });
}
