import 'package:screen_one_sources/screen_one_sources.dart';
import 'package:test/test.dart';

void main() {
  group('parseServerAddress', () {
    test('adds http:// when it is missing', () {
      expect(
        parseServerAddress('tv.example.net'),
        Uri.parse('http://tv.example.net'),
      );
    });

    test('keeps the scheme, the port and a path prefix', () {
      expect(
        parseServerAddress('https://tv.example.net:8443/iptv'),
        Uri.parse('https://tv.example.net:8443/iptv'),
      );
    });

    test('removes spaces, a final slash and an empty path', () {
      expect(
        parseServerAddress('  http://tv.example.net:8080/  '),
        Uri.parse('http://tv.example.net:8080'),
      );
    });

    test('ignores the case of the scheme and of the host', () {
      expect(
        parseServerAddress('HTTP://TV.Example.NET'),
        Uri.parse('http://tv.example.net'),
      );
    });

    test('removes an API file pasted with the address, and its query', () {
      expect(
        parseServerAddress(
          'tv.example.net:8080/player_api.php?username=a&password=b',
        ),
        Uri.parse('http://tv.example.net:8080'),
      );
      expect(
        parseServerAddress('http://tv.example.net/get.php?type=m3u'),
        Uri.parse('http://tv.example.net'),
      );
    });

    test('refuses an empty text, another scheme or a missing host', () {
      expect(parseServerAddress('   '), isNull);
      expect(parseServerAddress('ftp://tv.example.net'), isNull);
      expect(parseServerAddress('http://'), isNull);
      expect(parseServerAddress('http://[broken'), isNull);
    });
  });

  group('parseXtreamLink', () {
    test('reads the server and the credentials of a playlist link', () {
      final login = parseXtreamLink(
        'http://tv.example.net:8080/get.php?username=alice&password=s3cret'
        '&type=m3u_plus&output=ts',
      );

      expect(login?.server, Uri.parse('http://tv.example.net:8080'));
      expect(login?.username, 'alice');
      expect(login?.password, 's3cret');
    });

    test('reads an API link too', () {
      expect(
        parseXtreamLink(
          'https://tv.example.net/player_api.php?username=a&password=b',
        )?.server,
        Uri.parse('https://tv.example.net'),
      );
    });

    test('ignores a link without credentials or to another file', () {
      expect(parseXtreamLink('http://tv.example.net/get.php'), isNull);
      expect(
        parseXtreamLink('http://tv.example.net/get.php?username=a&password='),
        isNull,
      );
      expect(parseXtreamLink('http://lists.example.org/fr.m3u'), isNull);
      expect(parseXtreamLink(''), isNull);
    });

    test('ignores a link that is not an http address', () {
      expect(
        parseXtreamLink('ftp://tv.example.net/get.php?username=a&password=b'),
        isNull,
      );
    });
  });
}
