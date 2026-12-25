import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/live/state/live_session.dart';
import 'package:screen_one/live/state/live_trouble.dart';
import 'package:screen_one/live/ui/trouble_text.dart';
import 'package:screen_one/player/state/playback_plan.dart';
import 'package:screen_one/player/state/player_session.dart';
import 'package:screen_one/player/ui/player_text.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_player/screen_one_player.dart';

import '../support/titles.dart';

void main() {
  final en = lookupAppLocalizations(const Locale('en'));
  final fr = lookupAppLocalizations(const Locale('fr'));
  final at = DateTime(2026, 12, 11, 21, 30);
  setUpAll(initializeDateFormatting);

  PlayItem item({int? season, int? episode, String? title}) => PlayItem(
    key: const WatchKey(kind: CatalogKind.series, work: WorkKey('dark')),
    request: MediaRequest(
      Uri.parse('http://tv.example.net:8080/series/alice/s3cret/1.mkv'),
    ),
    title: 'Dark',
    season: season,
    episode: episode,
    episodeTitle: title,
  );

  test('a time in the video, in minutes or hours', () {
    expect(en.timeOf(Duration.zero), '0:00');
    expect(en.timeOf(const Duration(minutes: 28, seconds: 12)), '28:12');
    expect(
      en.timeOf(const Duration(hours: 1, minutes: 2, seconds: 3)),
      '1:02:03',
    );
  });

  test('the line of an episode; none for a movie', () {
    expect(
      fr.episodeLineOf(item(season: 3, episode: 2, title: 'Le Pacte')),
      'S3 · É2 · Le Pacte',
    );
    expect(fr.episodeLineOf(item(season: 3, episode: 2)), 'S3 · É2');
    expect(fr.episodeLineOf(item()), isNull);
  });

  test('a jump on the bar, in seconds or minutes, both ways', () {
    expect(en.jumpOf(const Duration(seconds: 30), 1), '+30 s');
    expect(en.jumpOf(const Duration(seconds: 10), -1), '−10 s');
    expect(en.jumpOf(const Duration(minutes: 2), 1), '+2 min');
  });

  test('the delay of the subtitles, both ways', () {
    expect(fr.syncOf(Duration.zero), fr.playerSyncNone);
    expect(
      fr.syncOf(const Duration(milliseconds: 400)),
      fr.playerSyncLater(0.4),
    );
    expect(
      fr.syncOf(const Duration(milliseconds: -2500)),
      fr.playerSyncEarlier(2.5),
    );
    expect(
      en.syncKeptOf(const Duration(milliseconds: 400), CatalogKind.series),
      contains('series'),
    );
    expect(
      en.syncKeptOf(const Duration(milliseconds: -400), CatalogKind.movie),
      contains('movie'),
    );
    expect(
      en.syncKeptOf(Duration.zero, CatalogKind.movie),
      en.playerSyncKeptNone,
    );
  });

  test('the notices of the player', () {
    expect(
      en.playerNoticeOf(const Resumed(Duration(minutes: 3))),
      en.playerResumed('3:00'),
    );
    expect(
      en.playerNoticeOf(
        EpisodeStarted(item(season: 1, episode: 2), automatic: true),
      ),
      en.playerNextAutomatic('S1 · E2'),
    );
    expect(en.playerNoticeOf(EpisodeStarted(item(), automatic: false)), isNull);
    expect(en.playerNoticeOf(const LastEpisode()), en.playerLastEpisode);
    expect(
      en.playerNoticeOf(SourceNotice(TroubleEnded(ConnectionTrouble(at: at)))),
      isNotNull,
    );
  });

  test('the technical information never tells the address', () {
    final lines = en.playerTechOf(
      const PlaybackState(
        buffered: Duration(seconds: 12),
        audioTracks: [
          MediaTrack(id: 'a', language: 'fr', codec: 'ac3', isSelected: true),
        ],
      ),
      titleSubscription,
    );
    expect(lines.last, (label: en.liveTechSource, value: en.liveTechXtream));
    expect(lines.map((line) => line.label), contains(en.liveTechAudio));
    for (final line in lines) {
      expect(line.value, isNot(contains('example')));
    }
  });

  test('a video that does not play: the title, never a code', () {
    final says = en.playerTroubleOf(
      PlayerTrouble(
        failure: const PlaybackFailure.unplayable(detail: 'codec 0x1234'),
        at: at,
        position: const Duration(minutes: 12),
      ),
      item(season: 3, episode: 2, title: 'Chapter 2'),
      CatalogKind.series,
    );
    expect(says.title, en.playerTroubleEpisode);
    expect(says.details.first.value, 'Dark · S3 · E2 · Chapter 2');
    for (final line in says.details) {
      expect(line.value, isNot(contains('0x1234')));
    }

    final source = en.playerTroubleOf(
      PlayerTrouble(
        failure: const PlaybackFailure.unreachable(),
        at: at,
        position: Duration.zero,
        cause: ServerTrouble(at: at),
      ),
      item(),
      CatalogKind.movie,
    );
    expect(source.title, en.sourceTroubleOf(ServerTrouble(at: at)).title);
  });
}
