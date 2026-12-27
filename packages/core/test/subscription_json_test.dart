import 'dart:convert';

import 'package:screen_one_core/screen_one_core.dart';
import 'package:test/test.dart';

void main() {
  final at = DateTime.utc(2026, 12, 9, 21);
  final xtream = Subscription.xtream(
    XtreamSource(
      id: const SourceId('one'),
      servers: [
        Uri.parse('http://tv.example.net:8080'),
        Uri.parse('https://backup.example.net'),
      ],
      username: 'alice',
      password: 's3cret',
      userAgent: 'Box/1.0',
      guides: [Uri.parse('http://guide.example.net/epg.xml')],
    ),
    modifiedAt: at,
  );
  final playlist = Subscription.playlist(
    PlaylistSource(
      id: const SourceId('two'),
      playlists: [Uri.parse('https://lists.example.org/fr.m3u')],
    ),
    modifiedAt: at,
  );

  test('a subscription is read back as it was', () {
    for (final subscription in [xtream, playlist]) {
      final json = jsonEncode(SubscriptionJson.encode(subscription));
      expect(SubscriptionJson.decode(jsonDecode(json)), subscription);
    }
  });

  test('one kept before the guides were is read too', () {
    final before = SubscriptionJson.encode(xtream)..remove('guides');

    final read = SubscriptionJson.decode(before) as XtreamSubscription;

    expect(read.source.guides, isEmpty);
    expect(read.source.username, 'alice');
  });

  test('anything else is refused', () {
    for (final json in <Object?>[
      null,
      {...SubscriptionJson.encode(xtream), 'format': 2},
      {...SubscriptionJson.encode(xtream), 'guides': 'x'},
      {
        ...SubscriptionJson.encode(playlist),
        'playlists': [1],
      },
    ]) {
      expect(() => SubscriptionJson.decode(json), throwsFormatException);
    }
  });
}
