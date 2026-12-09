import 'package:screen_one_core/screen_one_core.dart';
import 'package:test/test.dart';

// Every value below is invented for the tests.
const _user = 'alice42';
const _password = 's3cret-pw';
const _host = 'tv.example.net';

void main() {
  late Redactor redactor;

  setUp(() => redactor = Redactor());

  group('server names', () {
    test('hides the server of any URL, with its port', () {
      expect(
        redactor.redact('GET http://$_host:8080/player_api.php failed'),
        'GET http://<server>/player_api.php failed',
      );
    });

    test('hides credentials written before the server', () {
      expect(
        redactor.redact('https://$_user:$_password@$_host/list.m3u'),
        'https://<server>/list.m3u',
      );
    });

    test('keeps the scheme, for diagnosis', () {
      expect(redactor.redact('rtmp://$_host/live'), 'rtmp://<server>/live');
    });
  });

  group('Xtream Codes paths', () {
    test('hides the credentials of live, movie, series and timeshift', () {
      for (final kind in ['live', 'movie', 'series', 'timeshift']) {
        expect(
          redactor.redact('http://$_host/$kind/$_user/$_password/123.ts'),
          'http://<server>/$kind/***/***/123.ts',
          reason: kind,
        );
      }
    });

    test('hides the credentials of the short form', () {
      expect(
        redactor.redact('http://$_host:80/$_user/$_password/98765'),
        'http://<server>/***/***/98765',
      );
    });
  });

  group('query parameters', () {
    test('hides the values that carry credentials', () {
      expect(
        redactor.redact(
          'http://$_host/get.php?username=$_user&password=$_password&type=m3u',
        ),
        'http://<server>/get.php?username=***&password=***&type=m3u',
      );
    });

    test('ignores the case of the parameter name', () {
      expect(
        redactor.redact('/player_api.php?USERNAME=$_user&Pass=$_password'),
        '/player_api.php?USERNAME=***&Pass=***',
      );
    });

    test('hides API keys and tokens', () {
      expect(
        redactor.redact('/3/movie/603?api_key=abc123&language=fr-FR'),
        '/3/movie/603?api_key=***&language=fr-FR',
      );
      expect(redactor.redact('/epg?token=xyz'), '/epg?token=***');
    });
  });

  group('registered secrets', () {
    test('are hidden anywhere, even outside a URL', () {
      redactor
        ..addSecret(_user)
        ..addSecret(_password);

      expect(
        redactor.redact('{"user":"$_user","pass":"$_password"}'),
        '{"user":"***","pass":"***"}',
      );
    });

    test('are hidden longest first', () {
      redactor
        ..addSecret('abc')
        ..addSecret('abcdef');

      expect(redactor.redact('x abcdef y'), 'x *** y');
    });

    test('ignore empty values', () {
      redactor.addSecret('');

      expect(redactor.redact('nothing to hide'), 'nothing to hide');
    });

    test('are no longer hidden once removed', () {
      redactor
        ..addSecret(_user)
        ..removeSecret(_user);

      expect(redactor.redact('user $_user'), 'user $_user');
    });
  });

  test('leaves a text without secrets unchanged', () {
    const text = 'Import finished: 12 340 channels in 4.2 s';

    expect(redactor.redact(text), text);
  });
}
