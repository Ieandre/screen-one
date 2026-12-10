import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/live/state/live_list.dart';
import 'package:screen_one/live/state/live_programs.dart';
import 'package:screen_one/live/state/live_session.dart';
import 'package:screen_one/live/ui/live_text.dart';
import 'package:screen_one_core/screen_one_core.dart';

import '../support/sorting.dart';

void main() {
  final en = lookupAppLocalizations(const Locale('en'));
  final fr = lookupAppLocalizations(const Locale('fr'));
  final start = DateTime(2026, 12, 10, 21, 10);

  // As the app does, with its localizations.
  setUpAll(initializeDateFormatting);

  TimedProgram timed(GuideProgram program, {Duration? length}) => (
    program: program,
    end: length == null ? null : program.start.add(length),
  );

  GuideProgram rugby({
    String? subtitle,
    List<String> categories = const [],
    int? year,
    String? rating,
    bool isNew = false,
  }) => GuideProgram(
    channelId: 'France2.fr',
    start: start,
    title: 'Rugby',
    subtitle: subtitle,
    categories: categories,
    year: year,
    rating: rating,
    isNew: isNew,
  );

  test('says durations to the minute', () {
    expect(fr.durationOf(const Duration(minutes: 42)), '42 min');
    expect(fr.durationOf(const Duration(hours: 1, minutes: 5)), '1 h 05');
    expect(en.durationOf(const Duration(hours: 2)), '2 h 00');
  });

  test('says when a programme runs', () {
    expect(
      fr.timesOf(timed(rugby(), length: const Duration(minutes: 95))),
      '21:10 – 22:45',
    );
    expect(fr.timesOf(timed(rugby())), '21:10');
    expect(
      fr.timesOf(timed(rugby(), length: const Duration(hours: 24))),
      fr.liveAllDay,
    );
  });

  test('names the lists', () {
    expect(fr.listName(const MineList()), 'Mes chaînes');
    expect(fr.listName(const RecentList()), 'Récentes');
  });

  group('the programme on air', () {
    test('gives its episode, or its genre and year, and its badges', () {
      final episode = fr.programOf(
        tf1,
        timed(
          rugby(subtitle: 'Toulouse – La Rochelle', rating: '-10', isNew: true),
          length: const Duration(minutes: 95),
        ),
      );
      expect(episode.title, 'Rugby');
      expect(episode.muted, isFalse);
      expect(episode.meta, 'Toulouse – La Rochelle');
      expect(episode.badges, ['-10', 'Inédit']);

      final film = fr.programOf(
        tf1,
        timed(rugby(categories: ['Sport', 'Rugby'], year: 2025)),
      );
      expect(film.meta, 'Sport · 2025');
      expect(film.badges, isEmpty);
    });

    test('is not listed without a guide', () {
      final none = fr.programOf(tf1, null);

      expect(none.title, fr.liveNoGuide);
      expect(none.time, fr.liveNoGuideLine);
      expect(none.muted, isTrue);
    });

    test('is the match an event channel announces', () {
      final soon = fr.programOf(uefa, null);
      expect(soon.title, 'À 21:00 · Lens – Lille');
      expect(soon.time, 'Ligue 1 · pas encore commencé');

      final unnamed = fr.programOf(
        uefa.copyWith(event: const ChannelEvent(title: 'Lens – Lille')),
        null,
      );
      expect(unnamed.title, 'Lens – Lille');
      expect(unnamed.time, fr.liveNotStarted);

      final none = fr.programOf(uefa.copyWith(event: null), null);
      expect(none.title, fr.liveNoEvent);
      expect(none.time, fr.liveEventChannel);
      expect(none.muted, isTrue);
    });
  });

  test('says where a channel is, and its country when foreign', () {
    expect(fr.placeOf((channel: tf1, number: 1), {'FR'}), 'n° 1');
    expect(fr.placeOf((channel: tf1, number: null), {'FR'}), 'Généralistes');
    expect(
      fr.placeOf((channel: uefa, number: null), {'FR'}),
      'Événements › Football · INT',
    );
  });

  test('tells what happened', () {
    const fullHd = ChannelVersion(streamId: 1, quality: ChannelQuality.fullHd);
    const backup = ChannelVersion(
      streamId: 2,
      quality: ChannelQuality.hd,
      backup: true,
    );
    expect(
      fr.noticeOf(const VersionSwitched(from: fullHd, to: backup)),
      'Version FHD indisponible · passage automatique en Secours',
    );
    expect(
      fr.noticeOf(const NumberMissing(42)),
      'Aucune chaîne n° 42 dans Mes chaînes',
    );
    expect(
      fr.noticeOf(const ChannelDown('TF1')),
      'TF1 ne répond pas pour le moment',
    );
  });
}
