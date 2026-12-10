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
}
