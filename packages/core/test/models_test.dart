import 'dart:convert';

import 'package:screen_one_core/screen_one_core.dart';
import 'package:test/test.dart';

void main() {
  group('SourceId', () {
    test('wraps any text, such as a generated identifier', () {
      final generated = List.generate(3, (i) => '$i').join();

      expect(SourceId(generated).value, '012');
    });

    test('is equal to another id with the same value', () {
      expect(const SourceId('a'), const SourceId('a'));
      expect(const SourceId('a').value, 'a');
    });
  });

  group('XtreamSource', () {
    final source = XtreamSource(
      id: const SourceId('source-1'),
      servers: [Uri.parse('http://tv.example.net')],
      username: 'alice',
      password: 's3cret',
    );

    test('never shows its credentials or its servers as text', () {
      final text = source.toString();

      expect(text, isNot(contains('alice')));
      expect(text, isNot(contains('s3cret')));
      expect(text, isNot(contains('tv.example.net')));
    });

    test('is equal to a source with the same values', () {
      expect(
        source,
        XtreamSource(
          id: const SourceId('source-1'),
          servers: [Uri.parse('http://tv.example.net')],
          username: 'alice',
          password: 's3cret',
        ),
      );
    });
  });

  group('PlaylistSource and PlaylistEntry', () {
    test('never show their links as text', () {
      final link = Uri.parse('http://tv.example.net/get.php?password=s3cret');
      final texts = [
        PlaylistSource(id: const SourceId('s'), playlists: [link]).toString(),
        PlaylistEntry(
          name: 'TF1',
          url: link,
          kind: CatalogKind.live,
        ).toString(),
      ];

      for (final text in texts) {
        expect(text, isNot(contains('s3cret')));
        expect(text, isNot(contains('tv.example.net')));
      }
    });
  });

  group('GuideChannel and GuideProgram', () {
    test('have sensible defaults', () {
      final program = GuideProgram(
        channelId: 'TF1.fr',
        start: DateTime.utc(2026, 12, 9, 20),
        title: 'News',
      );

      expect(const GuideChannel(id: 'TF1.fr').names, isEmpty);
      expect(program.end, isNull);
      expect(program.categories, isEmpty);
      expect(program.isNew, isFalse);
      expect(<GuideItem>[program], isNotEmpty);
    });
  });

  group('Subscription', () {
    final changed = DateTime.utc(2026, 12, 9, 21);
    final xtream = Subscription.xtream(
      XtreamSource(
        id: const SourceId('source-1'),
        servers: [Uri.parse('http://tv.example.net')],
        username: 'alice',
        password: 's3cret',
      ),
      modifiedAt: changed,
    );
    final playlist = Subscription.playlist(
      PlaylistSource(
        id: const SourceId('source-2'),
        playlists: [Uri.parse('http://tv.example.net/get.php?password=s3cret')],
      ),
      modifiedAt: changed,
    );

    test('has the id of its source, whatever its kind', () {
      expect(xtream.id, const SourceId('source-1'));
      expect(playlist.id, const SourceId('source-2'));
      expect(xtream.modifiedAt, changed);
    });

    test('never shows its credentials or its links as text', () {
      for (final text in [xtream.toString(), playlist.toString()]) {
        expect(text, isNot(contains('alice')));
        expect(text, isNot(contains('s3cret')));
        expect(text, isNot(contains('tv.example.net')));
      }
    });
  });

  group('VaultFailure', () {
    test('expected failures are exceptions that can be told apart', () {
      const failure = VaultFailure.unreadable();

      expect(failure, isA<Exception>());
      expect(failure, isA<VaultUnreadable>());
      expect(failure, isNot(const VaultFailure.unwritable()));
    });
  });

  group('SourceFailure', () {
    test('expected failures are exceptions that can be told apart', () {
      const failure = SourceFailure.subscriptionExpired();

      expect(failure, isA<Exception>());
      expect(failure, isA<SubscriptionExpired>());
      expect(failure, isNot(const SourceFailure.serverUnreachable()));
    });
  });

  group('PlaybackFailure', () {
    test('expected failures are exceptions that can be told apart', () {
      const failure = PlaybackFailure.refused(status: 403);

      expect(failure, isA<Exception>());
      expect(failure, isA<StreamRefused>());
      expect(failure, const PlaybackFailure.refused(status: 403));
      expect(failure, isNot(const PlaybackFailure.refused(status: 401)));
      expect(
        const PlaybackFailure.unreachable(),
        isNot(const PlaybackFailure.interrupted()),
      );
    });
  });

  group('SortedChannel', () {
    SortedChannel channel(List<ChannelVersion> versions) => SortedChannel(
      name: 'TF1',
      country: 'FR',
      genre: ChannelGenre.general,
      versions: versions,
    );

    test('lists the qualities of its versions, best first, once each', () {
      final tf1 = channel(const [
        ChannelVersion(streamId: 1, quality: ChannelQuality.sd),
        ChannelVersion(streamId: 2, quality: ChannelQuality.uhd),
        ChannelVersion(streamId: 3, quality: ChannelQuality.unknown),
        ChannelVersion(streamId: 4, quality: ChannelQuality.sd, backup: true),
      ]);

      expect(tf1.qualities, [ChannelQuality.uhd, ChannelQuality.sd]);
      expect(tf1.hasBackup, isTrue);
    });

    test('keeps an unknown quality when it is the only one', () {
      final tf1 = channel(const [
        ChannelVersion(streamId: 1, quality: ChannelQuality.unknown),
      ]);

      expect(tf1.qualities, [ChannelQuality.unknown]);
      expect(tf1.hasBackup, isFalse);
      expect(tf1.subgroup, null);
      expect(tf1.caribbeanFeed, isFalse);
    });

    test('is named by its country and clean name, from one import to the '
        'next', () {
      final tf1 = channel(const [
        ChannelVersion(streamId: 1, quality: ChannelQuality.hd),
      ]);

      expect(tf1.key, 'FR/TF1');
      // Other streams: the same channel.
      expect(
        channel(const [ChannelVersion(streamId: 9, quality: ChannelQuality.sd)])
            .key,
        tf1.key,
      );
      expect(tf1.copyWith(caribbeanFeed: true).key, 'FR/TF1/caribbean');
    });

    test('a subgroup is a brand or a named group', () {
      expect(
        const ChannelSubgroup.brand('Ciné+'),
        isA<BrandSubgroup>().having((s) => s.name, 'name', 'Ciné+'),
      );
      expect(
        const ChannelSubgroup.named(SubgroupName.overseas),
        isNot(const ChannelSubgroup.named(SubgroupName.local)),
      );
    });

    test('an event has a title, and may have a competition and times', () {
      const event = ChannelEvent(title: 'Lens – Lille');

      expect(event.competition, null);
      expect(event.start, null);
      expect(event, const ChannelEvent(title: 'Lens – Lille'));
    });
  });

  group('CleanTitle and Work', () {
    test('keep what the provider says of a version', () {
      const title = CleanTitle(
        title: 'Iron Man 3',
        key: 'iron man 3',
        year: 2013,
        tags: VersionTags(
          language: 'fr',
          audio: AudioVersion.subtitled,
          subtitles: 'fr',
          uhd: true,
          recording: RecordingQuality.camera,
        ),
      );
      final work = Work(
        key: const WorkKey('iron man 3|2013'),
        kind: CatalogKind.movie,
        title: title.title,
        titleKey: title.key,
        year: title.year,
        versions: [WorkVersion(id: 7, tags: title.tags, extension: 'mkv')],
        languages: const {'fr'},
        genres: const {Genre.action},
      );

      expect(work.key.value, 'iron man 3|2013');
      expect(work.versions.single.tags.audio, AudioVersion.subtitled);
      expect(work.versions.single.tags.hdr, false);
      expect(const VersionTags().audio, AudioVersion.dubbed);
    });
  });

  group('Metadata', () {
    test('describe a title, its details and its seasons', () {
      const summary = TitleSummary(
        id: 1,
        kind: CatalogKind.series,
        title: 'Les Anneaux de pouvoir',
        voteAverage: 7.4,
        voteCount: 3000,
        genres: {Genre.fantasy, Genre.adventure},
      );
      const details = TitleDetails(
        summary: summary,
        tagline: 'Défiez les dieux.',
        runtime: Duration(minutes: 69),
        cast: [CastMember(name: 'Morfydd Clark', character: 'Galadriel')],
        seasons: [SeasonSummary(number: 1, episodeCount: 8)],
      );
      const season = SeasonDetails(
        number: 1,
        episodes: [EpisodeDetails(season: 1, number: 1, title: 'Un')],
      );
      const language = MetadataLanguage(language: 'fr', country: 'FR');

      expect(details.summary.voteCount, 3000);
      expect(details.cast.single.character, 'Galadriel');
      expect(season.episodes.single.number, 1);
      expect(language.country, 'FR');
      expect(summary.popularity, 0);
    });

    test('fail in expected ways', () {
      expect(
        const MetadataFailure.tooManyRequests(retryAfter: Duration(seconds: 2)),
        isA<MetadataTooManyRequests>(),
      );
      expect(const MetadataFailure.unavailable(), isA<MetadataUnavailable>());
      expect(const MetadataFailure.unreachable(), isA<MetadataUnreachable>());
      expect(const MetadataFailure.notFound(), isA<MetadataNotFound>());
      expect(
        const MetadataFailure.unreadable('no results'),
        isA<MetadataUnreadable>(),
      );
    });
  });

  group('Provider details', () {
    test('describe a movie and a series with their episodes', () {
      const movie = MovieInfo(
        streamId: 5,
        tmdbId: 603,
        duration: Duration(minutes: 136),
        media: MediaDetails(width: 1280, height: 532, videoCodec: 'h264'),
      );
      const series = SeriesInfo(
        seriesId: 9,
        seasons: [ProviderSeason(number: 1, name: 'Saison 1')],
        episodes: [ProviderEpisode(id: 90, season: 1, number: 1)],
      );

      expect(movie.media.height, 532);
      expect(series.episodes.single.media, const MediaDetails());
      expect(series.seasons.single.name, 'Saison 1');
    });
  });

  group('JSON', () {
    test('keeps every cached model as it was', () {
      final details = TitleDetails(
        summary: TitleSummary(
          id: 1,
          kind: CatalogKind.movie,
          title: "L'Odyssée",
          releaseDate: DateTime.utc(2026, 7, 17),
          genres: const {Genre.adventure, Genre.fantasy},
          poster: Uri.parse('https://example.org/poster.jpg'),
        ),
        runtime: const Duration(minutes: 150),
        cast: const [CastMember(name: 'Matt Damon', character: 'Odysseus')],
        seasons: const [SeasonSummary(number: 1, episodeCount: 8)],
        recommendations: const [
          TitleSummary(id: 2, kind: CatalogKind.movie, title: 'Troie'),
        ],
      );
      final series = SeriesInfo(
        seriesId: 9,
        genres: const ['Drame'],
        seasons: const [ProviderSeason(number: 1)],
        episodes: [
          ProviderEpisode(
            id: 90,
            season: 1,
            number: 1,
            duration: const Duration(minutes: 52),
            addedAt: DateTime.utc(2026, 1, 2),
            media: const MediaDetails(width: 1920, height: 1080),
          ),
        ],
      );
      const movie = MovieInfo(streamId: 5, tmdbId: 603);
      const season = SeasonDetails(
        number: 1,
        episodes: [EpisodeDetails(season: 1, number: 1)],
      );
      const version = WorkVersion(
        id: 7,
        tags: VersionTags(audio: AudioVersion.multi, uhd: true),
      );
      const language = MetadataLanguage(language: 'fr', country: 'FR');

      Map<String, Object?> through(Map<String, Object?> json) =>
          jsonDecode(jsonEncode(json)) as Map<String, Object?>;

      expect(TitleDetails.fromJson(through(details.toJson())), details);
      expect(SeriesInfo.fromJson(through(series.toJson())), series);
      expect(MovieInfo.fromJson(through(movie.toJson())), movie);
      expect(SeasonDetails.fromJson(through(season.toJson())), season);
      expect(WorkVersion.fromJson(through(version.toJson())), version);
      expect(MetadataLanguage.fromJson(through(language.toJson())), language);
      expect(movie.toJson().containsKey('plot'), false);
    });
  });
}
