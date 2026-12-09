import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_sources/src/http/link_secrets.dart';
import 'package:test/test.dart';

void main() {
  test('registers server, user info, query values and folders', () {
    final redactor = Redactor();

    addLinkSecrets(
      redactor,
      Uri.parse(
        'https://bob:pa55@lists.example.org/bob/9f8e7d6c5b/fr.m3u?k=k3y',
      ),
    );

    expect(
      redactor.redact('lists.example.org bob pa55 9f8e7d6c5b k3y fr.m3u'),
      '*** *** *** *** *** fr.m3u',
    );
  });

  test('leaves out values that are never credentials, and short ones', () {
    final redactor = Redactor();

    addLinkSecrets(
      redactor,
      Uri.parse(
        'http://tv.example.net/live/playlist/get.php'
        '?username=alice&password=s3cret&type=m3u_plus&output=ts&n=1',
      ),
    );

    expect(
      redactor.redact('alice s3cret live playlist m3u_plus ts 1'),
      '*** *** live playlist m3u_plus ts 1',
    );
  });
}
