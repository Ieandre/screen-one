import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one/first_launch/data/entry_reading.dart';
import 'package:screen_one/first_launch/data/subscription_entry.dart';

void main() {
  EntryReading credentials(String server, [String user = 'alice']) => readEntry(
    EnteredCredentials(server: server, username: user, password: 's3cret'),
  );

  group('credentials', () {
    test('are read, spaces ignored', () {
      expect(
        readEntry(
          const EnteredCredentials(
            server: ' http://tv.example.net:8080/ ',
            username: ' alice ',
            password: ' s3cret ',
          ),
        ),
        XtreamPlan(
          server: Uri.parse('http://tv.example.net:8080'),
          username: 'alice',
          password: 's3cret',
          addedScheme: false,
        ),
      );
    });

    test('get « http:// » when the address has none, and say it', () {
      final plan = credentials('tv.example.net:8080') as XtreamPlan;

      expect(plan.server, Uri.parse('http://tv.example.net:8080'));
      expect(plan.addedScheme, isTrue);
      expect(plan.host, 'tv.example.net:8080');
    });

    test('keep « https:// »', () {
      final plan = credentials('https://tv.example.net') as XtreamPlan;

      expect(plan.server, Uri.parse('https://tv.example.net'));
      expect(plan.addedScheme, isFalse);
    });

    test('lose the file pasted with the address', () {
      final plan = credentials(
        'http://tv.example.net:8080/player_api.php',
      ) as XtreamPlan;

      expect(plan.server, Uri.parse('http://tv.example.net:8080'));
    });

    test('accept an IP address, or localhost', () {
      for (final server in ['192.168.1.20:8000', 'localhost:8080', '[::1]']) {
        expect(credentials(server), isA<XtreamPlan>(), reason: server);
      }
    });

    test('say the first field missing', () {
      expect(
        readEntry(
          const EnteredCredentials(server: ' ', username: '', password: ''),
        ),
        const EntryProblem(EntryField.server, missing: true),
      );
      expect(
        credentials('tv.example.net', ' '),
        const EntryProblem(EntryField.username, missing: true),
      );
      expect(
        readEntry(
          const EnteredCredentials(
            server: 'tv.example.net',
            username: 'alice',
            password: '',
          ),
        ),
        const EntryProblem(EntryField.password, missing: true),
      );
    });

    test('refuse what does not look like a server', () {
      for (final server in [
        'monserveur',
        'ftp://tv.example.net',
        'tv.example.',
        'http://',
      ]) {
        expect(
          credentials(server),
          const EntryProblem(EntryField.server, missing: false),
          reason: server,
        );
      }
    });
  });

  group('a link', () {
    test('of a playlist is read with its guide', () {
      expect(
        readEntry(
          const EnteredLink(
            playlist: ' https://lists.example.org/fr.m3u ',
            guide: 'guide.example.org/fr.xml',
          ),
        ),
        PlaylistPlan(
          playlist: Uri.parse('https://lists.example.org/fr.m3u'),
          guide: Uri.parse('http://guide.example.org/fr.xml'),
          addedScheme: false,
        ),
      );
    });

    test('gets « http:// » when it has none', () {
      final plan = readEntry(
        const EnteredLink(playlist: 'lists.example.org/fr.m3u'),
      ) as PlaylistPlan;

      expect(plan.playlist, Uri.parse('http://lists.example.org/fr.m3u'));
      expect(plan.guide, isNull);
      expect(plan.addedScheme, isTrue);
      expect(plan.host, 'lists.example.org');
    });

    test('that holds credentials is read as credentials', () {
      expect(
        readEntry(
          const EnteredLink(
            playlist:
                'tv.example.net:8080/get.php?username=alice&password=s3cret'
                '&type=m3u_plus',
          ),
        ),
        XtreamPlan(
          server: Uri.parse('http://tv.example.net:8080'),
          username: 'alice',
          password: 's3cret',
          addedScheme: true,
          fromLink: true,
        ),
      );
    });

    test('is missing, or not an address', () {
      expect(
        readEntry(const EnteredLink(playlist: '  ')),
        const EntryProblem(EntryField.playlist, missing: true),
      );
      expect(
        readEntry(const EnteredLink(playlist: 'ma liste')),
        const EntryProblem(EntryField.playlist, missing: false),
      );
      expect(
        readEntry(
          const EnteredLink(
            playlist: 'http://lists.example.org/fr.m3u',
            guide: 'mon guide',
          ),
        ),
        const EntryProblem(EntryField.guide, missing: false),
      );
    });
  });

  test('two readings of the same entry are equal', () {
    expect(
      readEntry(const EnteredLink(playlist: 'lists.example.org/fr.m3u')),
      readEntry(const EnteredLink(playlist: 'lists.example.org/fr.m3u')),
    );
    expect(
      const EnteredLink(playlist: 'a.example', guide: 'b.example').hashCode,
      const EnteredLink(playlist: 'a.example', guide: 'b.example').hashCode,
    );
    expect(
      const EnteredCredentials(server: 'a', username: 'b', password: 'c'),
      const EnteredCredentials(server: 'a', username: 'b', password: 'c'),
    );
  });
}
