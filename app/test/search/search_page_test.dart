import 'dart:async';

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/live/state/guide_focus.dart';
import 'package:screen_one/live/state/live_channels.dart';
import 'package:screen_one/live/state/live_list.dart';
import 'package:screen_one/live/state/live_programs.dart';
import 'package:screen_one/navigation/go_back.dart';
import 'package:screen_one/navigation/menu_page.dart';
import 'package:screen_one/navigation/paths.dart';
import 'package:screen_one/pictures/data/picture_cache.dart';
import 'package:screen_one/search/data/people_search.dart';
import 'package:screen_one/search/data/voice_input.dart';
import 'package:screen_one/search/state/search_session.dart';
import 'package:screen_one/search/state/voice_search.dart';
import 'package:screen_one/search/ui/search_page.dart';
import 'package:screen_one/titles/state/title_rows.dart';
import 'package:screen_one/titles/state/title_source.dart' hide titleSource;
import 'package:screen_one/titles/state/title_upkeep.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

import '../support/live.dart';
import '../support/profiles.dart';
import '../support/search.dart';
import '../support/sorting.dart';
import '../support/titles.dart';

/// 20:40 on the device.
final DateTime _now = DateTime(2026, 12, 11, 20, 40);

CatalogTitle _matched(Work work, int id, {double vote = 7.5}) => CatalogTitle(
  work: work,
  metadata: TitleSummary(
    id: id,
    kind: work.kind,
    title: work.title,
    voteAverage: vote,
    voteCount: 500,
  ),
);

final SortedChannel _france2 = frenchChannel('France 2');

/// A programme of tonight, to come at 22:10.
final TonightProgram _late = TonightProgram(
  channel: _france2,
  title: 'Le Grand Débat',
  start: DateTime(2026, 12, 11, 22, 10),
  end: DateTime(2026, 12, 11, 23, 30),
);

/// A programme on air.
final TonightProgram _onAir = TonightProgram(
  channel: tf1,
  title: 'Le Grand Journal',
  start: DateTime(2026, 12, 11, 20, 30),
  end: DateTime(2026, 12, 11, 21),
);

const PersonSummary _director = (
  id: 7,
  name: 'Maren Grand',
  photo: null,
  gender: PersonGender.female,
  popularity: 9,
);

/// The guide, as the search sets it.
final class _Navigator extends GuideNavigator {
  final List<Object> calls = [];

  @override
  void showAt(
    LiveList list,
    int row, {
    required int rows,
    required DateTime at,
  }) => calls.add(('showAt', list, row, rows, at));

  @override
  Future<void> visit(String country) async => calls.add(('visit', country));
}

void main() {
  late ScriptedSearch search;
  late MemoryRecentSearches recent;
  late FakeMetadata metadata;
  late MatchedTitles matched;
  late _Navigator navigator;
  FakeVoice? voice;
  late GoRouter router;
  late int backs;
  Uri? opened;

  setUp(() {
    backs = 0;
    opened = null;
    search = ScriptedSearch();
    recent = MemoryRecentSearches();
    metadata = FakeMetadata();
    matched = MatchedTitles();
    navigator = _Navigator();
    voice = null;
    search.answers['grand'] = (query) => LocalFindings(
      query: query,
      films: [(title: _matched(voyage, 1001), score: 92)],
      channels: const [(channel: tf1, score: 50)],
      programs: [(program: _onAir, score: 85), (program: _late, score: 85)],
      countries: const [(country: 'BR', score: 70)],
    );
  });

  String location() =>
      router.routerDelegate.currentConfiguration.uri.toString();

  Future<void> show(
    WidgetTester tester, {
    List<RowTitle> trends = const [],
  }) async {
    tester.view
      ..physicalSize = const Size(1920, 1080)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    router = GoRouter(
      initialLocation: MenuPage.search.path,
      routes: [
        GoRoute(
          path: MenuPage.search.path,
          builder: (context, state) => Shortcuts(
            shortcuts: goBackKeys,
            child: Actions(
              actions: {
                GoBackIntent: CallbackAction<GoBackIntent>(
                  onInvoke: (_) => backs++,
                ),
              },
              child: const SearchPage(),
            ),
          ),
        ),
        GoRoute(
          path: titlePath,
          builder: (context, state) {
            opened = state.uri;
            return const GoesBack(
              child: Focus(autofocus: true, child: SizedBox.expand()),
            );
          },
        ),
        GoRoute(path: watchPath, builder: (context, state) => const SizedBox()),
        GoRoute(
          path: MenuPage.live.path,
          builder: (context, state) => const SizedBox(),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          clockProvider.overrideWithValue(ManualClock(_now)),
          minuteProvider.overrideWith((ref) => Stream.value(_now)),
          searchBackendProvider.overrideWith((ref) async => search),
          peopleSearchProvider.overrideWith(
            (ref) async => PeopleSearch(metadata, matched),
          ),
          recentSearchesRepositoryProvider.overrideWith((ref) async => recent),
          searchTrendsProvider.overrideWith((ref) async => trends),
          voiceInputProvider.overrideWithValue(voice),
          titleSourceProvider.overrideWith((ref) async => titleSubscription),
          liveSourceProvider.overrideWith((ref) async => titleSubscription),
          liveCountriesProvider.overrideWith((ref) async => {'FR'}),
          liveCountryCountsProvider.overrideWith(
            (ref) async => {'FR': 3, 'BR': 1},
          ),
          myNumbersProvider.overrideWith((ref) async => {tf1.key: 1}),
          shownLanguagesProvider.overrideWith((ref, kind) async => {'fr'}),
          metadataLanguageProvider.overrideWithValue(french),
          guideRepositoryProvider.overrideWith((ref) async => MemoryGuide()),
          liveChannelsProvider.overrideWith(
            (ref, list) async => [(channel: _france2, number: null)],
          ),
          guideNavigatorProvider.overrideWith(() => navigator),
          pictureCacheProvider.overrideWith(
            (ref) => Completer<PictureCache>().future,
          ),
          ...profiled(),
        ],
        child: WidgetsApp.router(
          routerConfig: router,
          locale: const Locale('fr'),
          color: ScreenOneColors.background,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          textStyle: ScreenOneText.body,
          builder: (context, screens) => Effects(
            level: EffectsLevel.light,
            child: DesignCanvas(
              child: PointerWatch(child: screens ?? const SizedBox.shrink()),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> press(
    WidgetTester tester,
    LogicalKeyboardKey key, {
    int times = 1,
  }) async {
    for (var i = 0; i < times; i++) {
      await tester.sendKeyEvent(key);
      await tester.pumpAndSettle();
    }
  }

  /// Types [text] on the keyboard of a computer, then waits for the
  /// people.
  Future<void> type(WidgetTester tester, String text) async {
    for (final character in text.split('')) {
      final key = LogicalKeyboardKey(character.toLowerCase().codeUnitAt(0));
      await tester.sendKeyDownEvent(key, character: character);
      await tester.sendKeyUpEvent(key);
      await tester.pump();
    }
    await tester.pumpAndSettle();
    await tester.pump(SearchSession.peoplePause);
    await tester.pumpAndSettle();
  }

  String query(WidgetTester tester) =>
      tester.widget<SearchQueryBar>(find.byType(SearchQueryBar)).query;

  int? keySelected(WidgetTester tester) =>
      tester.widget<SearchKeyboard>(find.byType(SearchKeyboard)).selected;

  SearchRows rows(WidgetTester tester) =>
      tester.widget<SearchRows>(find.byType(SearchRows));

  List<String> rowTitles(WidgetTester tester) => [
    for (final row in rows(tester).rows) row.title,
  ];

  testWidgets('shows the recent searches and the trends before anything is '
      'typed; OK on a recent search searches it again', (tester) async {
    recent.kept.add((query: 'grand', searchedAt: titleNow));
    await show(tester, trends: [RowTitle(_matched(neighbours, 3003))]);

    expect(find.text('Film, série, chaîne ou programme'), findsOneWidget);
    expect(rowTitles(tester), ['Recherches récentes', 'Tendances']);
    expect(find.text('· 2025 · Série'), findsOneWidget);
    expect(search.prepared, 1);

    // From the last column of the keyboard to the recent searches.
    await press(tester, LogicalKeyboardKey.arrowRight, times: 6);
    expect(rows(tester).active, isTrue);
    expect(keySelected(tester), isNull);
    await press(tester, LogicalKeyboardKey.select);

    expect(query(tester), 'grand');
    expect(rowTitles(tester).first, 'Films');
    expect(rows(tester).active, isTrue);
  });

  testWidgets('types with the keys of the screen, and erases', (tester) async {
    await show(tester);

    // « b », then « a » back on the left.
    await press(tester, LogicalKeyboardKey.arrowRight);
    await press(tester, LogicalKeyboardKey.enter);
    await press(tester, LogicalKeyboardKey.arrowLeft);
    await press(tester, LogicalKeyboardKey.select);
    expect(query(tester), 'ba');
    expect(search.asked, ['b', 'ba']);

    // Down to the space, then the erase key.
    await press(tester, LogicalKeyboardKey.arrowDown, times: 6);
    expect(keySelected(tester), SearchKeyboard.space);
    await press(tester, LogicalKeyboardKey.select);
    await press(tester, LogicalKeyboardKey.select);
    expect(query(tester), 'ba ', reason: 'one space at a time');
    await press(tester, LogicalKeyboardKey.arrowRight);
    expect(keySelected(tester), SearchKeyboard.erase);
    await press(tester, LogicalKeyboardKey.select, times: 2);
    expect(query(tester), 'b');

    // Up from the first row: the menu answers.
    await press(tester, LogicalKeyboardKey.arrowUp, times: 7);
    expect(keySelected(tester), 3);
  });

  testWidgets('types on the keyboard of a computer; Backspace erases, then '
      'goes back', (tester) async {
    await show(tester);

    await type(tester, 'Grand');
    expect(query(tester), 'grand');
    expect(rowTitles(tester), [
      'Films',
      'Ce soir à la TV',
      'Pays et régions',
      'Chaînes',
    ]);
    // Under its poster, and in place of its picture, which it has not.
    expect(find.text('Le Grand Voyage'), findsNWidgets(2));
    expect(find.text('7,5'), findsOneWidget);
    expect(find.text('Brésil'), findsOneWidget);
    expect(find.text('TF1 · En direct'), findsOneWidget);
    expect(find.text('France 2 · 22:10'), findsOneWidget);

    await press(tester, LogicalKeyboardKey.backspace);
    expect(query(tester), 'gran');
    for (final _ in 'gran'.split('')) {
      await press(tester, LogicalKeyboardKey.backspace);
    }
    expect(query(tester), isEmpty);
    expect(backs, 0);
    await press(tester, LogicalKeyboardKey.backspace);
    expect(backs, 1);
  });

  testWidgets('says when nothing answers', (tester) async {
    await show(tester);

    await type(tester, 'zzz');

    expect(find.text('Aucun résultat pour « zzz ».'), findsOneWidget);
    expect(rows(tester).rows, isEmpty);
    // Nothing to go to on the right.
    await press(tester, LogicalKeyboardKey.arrowRight, times: 6);
    expect(keySelected(tester), 5);
  });

  group('the voice', () {
    bool? microphone(WidgetTester tester) => tester
        .widgetList<SearchVoiceButton>(find.byType(SearchVoiceButton))
        .singleOrNull
        ?.selected;

    testWidgets('is not offered where the device cannot listen', (
      tester,
    ) async {
      voice = FakeVoice(available: false);
      await show(tester);

      expect(microphone(tester), isNull);
      // Up from the first row: the menu answers.
      await press(tester, LogicalKeyboardKey.arrowUp);
      expect(keySelected(tester), 0);
    });

    ValueListenable<double>? level(WidgetTester tester) =>
        tester.widget<SearchVoiceButton>(find.byType(SearchVoiceButton)).level;

    /// Shows the search, and has the device listen.
    Future<FakeVoice> listen(WidgetTester tester) async {
      final device = voice = FakeVoice();
      await show(tester);
      await press(tester, LogicalKeyboardKey.arrowUp);
      await press(tester, LogicalKeyboardKey.select);
      expect(device.listening, isTrue);
      return device;
    }

    testWidgets('writes what is said as it comes, then searches it', (
      tester,
    ) async {
      final device = voice = FakeVoice();
      await show(tester);
      expect(microphone(tester), isFalse);
      expect(keySelected(tester), 0);

      await press(tester, LogicalKeyboardKey.arrowUp);
      expect(microphone(tester), isTrue);
      expect(keySelected(tester), isNull);
      expect(level(tester), isNull);
      await press(tester, LogicalKeyboardKey.select);

      expect(device.asked, ['fr']);
      expect(
        find.text('Dites un titre, un acteur ou une chaîne'),
        findsOneWidget,
      );
      device.voice.add(const VoiceLevel(0.5));
      await tester.pumpAndSettle();
      expect(level(tester)?.value, 0.5);
      device.voice.add(const VoiceWords('Le'));
      await tester.pumpAndSettle();
      expect(query(tester), 'Le');
      expect(search.asked, isEmpty);

      device.say('Grand');
      await tester.pumpAndSettle();
      expect(query(tester), 'grand');
      expect(search.asked, ['grand']);
      expect(rows(tester).active, isTrue);
      expect(microphone(tester), isFalse);
      expect(level(tester), isNull);

      // Back on the keyboard, then to the menu.
      await press(tester, LogicalKeyboardKey.escape);
      expect(keySelected(tester), 0);
      await press(tester, LogicalKeyboardKey.arrowUp);
      await press(tester, LogicalKeyboardKey.arrowRight);
      expect(rows(tester).active, isTrue);
      await press(tester, LogicalKeyboardKey.escape);
      await press(tester, LogicalKeyboardKey.arrowUp);
      await press(tester, LogicalKeyboardKey.escape);
      expect(backs, 1);
    });

    testWidgets('OK again searches what was heard so far', (tester) async {
      final device = await listen(tester);
      device.voice.add(const VoiceWords('grand'));
      await tester.pumpAndSettle();

      await press(tester, LogicalKeyboardKey.select);

      expect(device.listening, isFalse);
      expect(search.asked, ['grand']);
      expect(rows(tester).active, isTrue);
    });

    testWidgets('Back stops it, and stays on the microphone', (tester) async {
      final device = await listen(tester);
      device.voice.add(const VoiceWords('grand'));
      await tester.pumpAndSettle();

      await press(tester, LogicalKeyboardKey.escape);

      expect(device.listening, isFalse);
      expect(backs, 0);
      expect(query(tester), isEmpty);
      expect(search.asked, isEmpty);
      expect(microphone(tester), isTrue);
    });

    testWidgets('an arrow, a letter or Backspace stops it', (tester) async {
      final device = await listen(tester);
      await press(tester, LogicalKeyboardKey.arrowDown);
      expect(device.listening, isFalse);
      expect(keySelected(tester), 0);

      await press(tester, LogicalKeyboardKey.arrowUp);
      await press(tester, LogicalKeyboardKey.select);
      expect(device.listening, isTrue);
      await press(tester, LogicalKeyboardKey.backspace);
      expect(device.listening, isFalse);
      expect(backs, 0);

      await press(tester, LogicalKeyboardKey.select);
      expect(device.listening, isTrue);
      await type(tester, 'g');
      expect(device.listening, isFalse);
      expect(query(tester), 'g');
    });

    testWidgets('stays on the microphone when nothing answers, to say it '
        'again', (tester) async {
      final device = await listen(tester);
      device.say('zzz');
      await tester.pumpAndSettle();

      expect(find.text('Aucun résultat pour « zzz ».'), findsOneWidget);
      expect(microphone(tester), isTrue);
      await press(tester, LogicalKeyboardKey.select);
      expect(device.asked, hasLength(2));

      await press(tester, LogicalKeyboardKey.arrowDown);
      expect(microphone(tester), isFalse);
      expect(keySelected(tester), 0);
    });

    testWidgets('changes nothing when nothing was heard', (tester) async {
      final device = voice = FakeVoice();
      await show(tester);
      await type(tester, 'grand');
      await press(tester, LogicalKeyboardKey.arrowUp);
      await press(tester, LogicalKeyboardKey.select);
      expect(query(tester), isEmpty);

      await device.voice.close();
      await tester.pumpAndSettle();
      expect(query(tester), 'grand');
      expect(microphone(tester), isTrue);
    });

    testWidgets('says when the device could not listen', (tester) async {
      final device = voice = FakeVoice();
      await show(tester);
      NotificationToast toast() =>
          tester.widget<NotificationToast>(find.byType(NotificationToast));
      expect(toast().visible, isFalse);

      for (final (failure, said) in const [
        (VoiceFailure.unavailable(), 'La recherche vocale ne répond pas.'),
        (VoiceFailure.offline(), 'La recherche vocale a besoin d’Internet.'),
        (
          VoiceFailure.refused(),
          'Le micro n’est pas autorisé pour Screen One.',
        ),
      ]) {
        await tester.tap(find.byType(SearchVoiceButton));
        await tester.pump();
        device.voice.addError(failure);
        await tester.pump();
        await tester.pump();
        expect(toast().message, said);
        expect(toast().visible, isTrue);
        expect(device.listening, isFalse);
        expect(microphone(tester), isTrue);
        await tester.pump(ScreenOneMotion.notification);
        expect(toast().visible, isFalse);
        await tester.pumpAndSettle();
      }
    });

    testWidgets('stops when the search goes away', (tester) async {
      final device = await listen(tester);
      await tester.pumpWidget(const SizedBox());
      expect(device.listening, isFalse);
    });
  });

  testWidgets('opens the page of a title, and keeps the search', (
    tester,
  ) async {
    await show(tester);
    await type(tester, 'grand');

    await press(tester, LogicalKeyboardKey.arrowRight, times: 6);
    await press(tester, LogicalKeyboardKey.select);

    expect('$opened', titleLocation(voyage.kind, voyage.key));
    expect([for (final search in recent.kept) search.query], ['grand']);

    // Back on the search, as it was left.
    await press(tester, LogicalKeyboardKey.escape);
    expect(find.byType(SearchPage), findsOneWidget);
    expect(rows(tester).active, isTrue);
    await press(tester, LogicalKeyboardKey.escape);
    expect(rows(tester).active, isFalse);
    expect(keySelected(tester), 5);
    await press(tester, LogicalKeyboardKey.escape);
    expect(backs, 1);
  });

  testWidgets('plays a channel in « Mes chaînes »', (tester) async {
    await show(tester);
    await type(tester, 'grand');
    await press(tester, LogicalKeyboardKey.arrowRight, times: 6);

    await press(tester, LogicalKeyboardKey.arrowDown, times: 3);
    expect(rows(tester).selected, 3);
    // A channel of the countries shown: what it shows, without a country.
    expect(find.text('Programme non communiqué'), findsOneWidget);
    await press(tester, LogicalKeyboardKey.select);

    expect(
      location(),
      watchLocation(list: const MineList().id, channel: tf1.key),
    );
  });

  testWidgets('plays the programme on air; sets the guide on the one to '
      'come', (tester) async {
    await show(tester);
    await type(tester, 'grand');
    await press(tester, LogicalKeyboardKey.arrowRight, times: 6);
    await press(tester, LogicalKeyboardKey.arrowDown);

    await press(tester, LogicalKeyboardKey.arrowRight);
    await press(tester, LogicalKeyboardKey.enter);

    expect(location(), MenuPage.live.path);
    expect(navigator.calls, [
      ('showAt', const GenreList(ChannelGenre.general), 0, 1, _late.start),
    ]);

    router.go(MenuPage.search.path);
    await tester.pumpAndSettle();
    await press(tester, LogicalKeyboardKey.arrowRight, times: 6);
    await press(tester, LogicalKeyboardKey.arrowDown);
    await press(tester, LogicalKeyboardKey.enter);
    expect(
      location(),
      watchLocation(list: const MineList().id, channel: tf1.key),
    );
  });

  testWidgets('visits a country in the guide', (tester) async {
    await show(tester);
    await type(tester, 'grand');
    await press(tester, LogicalKeyboardKey.arrowRight, times: 6);
    await press(tester, LogicalKeyboardKey.arrowDown, times: 2);

    await press(tester, LogicalKeyboardKey.enter);

    expect(location(), MenuPage.live.path);
    expect(navigator.calls, [('visit', 'BR')]);
  });

  testWidgets('shows the titles of a person; Back goes back to the results', (
    tester,
  ) async {
    metadata
      ..people = [_director]
      ..credited[7] = [
        (kind: CatalogKind.movie, id: 1001, role: PersonRole.directing),
        (kind: CatalogKind.series, id: 3003, role: PersonRole.acting),
      ];
    matched.kept.addAll([_matched(voyage, 1001), _matched(neighbours, 3003)]);
    await show(tester);

    await type(tester, 'grand');
    expect(rowTitles(tester), contains('Acteurs et réalisateurs'));
    expect(find.text('Réalisatrice et actrice'), findsOneWidget);
    expect(find.text('MG'), findsOneWidget);

    final row = rowTitles(tester).indexOf('Acteurs et réalisateurs');
    await press(tester, LogicalKeyboardKey.arrowRight, times: 6);
    await press(tester, LogicalKeyboardKey.arrowDown, times: row);
    await press(tester, LogicalKeyboardKey.select);

    expect(find.byType(SearchPersonHeader), findsOneWidget);
    expect(rowTitles(tester), ['Films', 'Séries']);
    expect([for (final search in recent.kept) search.query], ['grand']);
    // Left from the first title: the keyboard is not there.
    await press(tester, LogicalKeyboardKey.arrowLeft);
    expect(rows(tester).active, isTrue);

    await press(tester, LogicalKeyboardKey.escape);
    expect(find.byType(SearchPersonHeader), findsNothing);
    expect(rows(tester).selected, row);
    expect(rows(tester).active, isTrue);
  });

  testWidgets('a tap selects a card, a second one opens it; a tap on a '
      'key types it', (tester) async {
    await show(tester);
    await tester.tap(find.text('G'));
    await tester.pumpAndSettle();
    await type(tester, 'rand');
    expect(query(tester), 'grand');

    await tester.tap(find.byType(Poster));
    await tester.pumpAndSettle();
    expect(opened, isNull);
    expect(rows(tester).active, isTrue);
    await tester.tap(find.byType(Poster));
    await tester.pumpAndSettle();

    expect('$opened', titleLocation(voyage.kind, voyage.key));
  });
}
