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

  group('SourceFailure', () {
    test('expected failures are exceptions that can be told apart', () {
      const failure = SourceFailure.subscriptionExpired();

      expect(failure, isA<Exception>());
      expect(failure, isA<SubscriptionExpired>());
      expect(failure, isNot(const SourceFailure.serverUnreachable()));
    });
  });
}
