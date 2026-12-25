import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;

/// Noon on Wednesday 9 December 2026, local time: the guide keeps from
/// Tuesday 8 December at midnight to Sunday 13 December at midnight.
final DateTime providerNow = DateTime(2026, 12, 9, 12);

/// An invented provider, on this machine, with two channels (three
/// entries), a movie, a series, and a guide of three channels.
///
/// [failing] lists the actions it answers with a server error, such as
/// `get_vod_streams`, and `xmltv.php` for the guide. It also gives the
/// guide at [ownGuidePath], as a guide of the user's own would be, and
/// another one at [openGuidePath].
final class FakeProvider {
  new _(this._server);

  /// Starts the provider; it stops at the end of the test.
  static Future<FakeProvider> start() async {
    late final FakeProvider provider;
    final server = await shelf_io.serve(
      (request) => provider._answer(request),
      InternetAddress.loopbackIPv4,
      0,
    );
    addTearDown(() => server.close(force: true));
    return provider = FakeProvider._(server);
  }

  final HttpServer _server;

  /// Where it gives the guide, as another address would.
  static const ownGuidePath = 'my-guide.xml';

  /// Where it gives a guide that anyone can read: both channels, now.
  static const openGuidePath = 'open-guide.xml';

  /// Where it gives a playlist, [playlist].
  static const playlistPath = 'lists/s3cret/all.m3u';

  /// The playlist it gives, its `SERVER` replaced by its address.
  String playlist = '';

  /// The subscription to that playlist.
  PlaylistSubscription get playlistSubscription => Subscription.playlist(
    PlaylistSource(
      id: const SourceId('list'),
      playlists: [Uri.parse('http://localhost:${_server.port}/$playlistPath')],
    ),
    modifiedAt: DateTime.utc(2026, 12, 9),
  ) as PlaylistSubscription;

  /// The actions answered with a server error.
  final Set<String> failing = {};

  /// The actions asked, in order.
  final List<String> asked = [];

  /// The source of this provider.
  XtreamSource get source => XtreamSource(
    id: const SourceId('provider'),
    servers: [Uri.parse('http://localhost:${_server.port}')],
    username: 'alice',
    password: 's3cret',
  );

  /// The subscription to this provider.
  XtreamSubscription get subscription =>
      Subscription.xtream(source, modifiedAt: DateTime.utc(2026, 12, 9))
          as XtreamSubscription;

  Response _answer(Request request) {
    final action = switch (request.url.path) {
      final path &&
          ('xmltv.php' || ownGuidePath || openGuidePath || playlistPath) =>
        path,
      _ => request.url.queryParameters['action'] ?? 'account',
    };
    asked.add(action);
    if (failing.contains(action)) return Response.internalServerError();
    if (action case 'xmltv.php' || ownGuidePath) {
      return Response.ok(_guide, headers: {'content-type': 'text/xml'});
    }
    if (action == playlistPath) {
      return Response.ok(
        playlist.replaceAll('SERVER', 'http://localhost:${_server.port}'),
      );
    }
    if (action == openGuidePath) {
      return Response.ok(_openGuide, headers: {'content-type': 'text/xml'});
    }
    return Response.ok(
      jsonEncode(switch (action) {
        'get_live_categories' => [
          {'category_id': '1', 'category_name': 'EU | FRANCE GENERALE'},
        ],
        'get_live_streams' => [
          {
            'stream_id': 1,
            'name': 'FR| TF1',
            'category_id': '1',
            'epg_channel_id': 'c1',
          },
          {
            'stream_id': 2,
            'name': 'FR| France 2',
            'category_id': '1',
            'epg_channel_id': 'c2',
          },
          // A second version of TF1.
          {
            'stream_id': 3,
            'name': 'FR| TF1 HD',
            'category_id': '1',
            'epg_channel_id': 'c1',
          },
        ],
        'get_vod_categories' => [
          {'category_id': '5', 'category_name': 'FR| FILMS'},
        ],
        'get_vod_streams' => [
          {
            'stream_id': 10,
            'name': 'Dune',
            'category_id': '5',
            'container_extension': 'mkv',
          },
        ],
        'get_series_categories' => [
          {'category_id': '7', 'category_name': 'FR| SÉRIES'},
        ],
        'get_series' => [
          {'series_id': 20, 'name': 'Dark', 'category_id': '7'},
        ],
        _ => <Object>[],
      }),
      headers: {'content-type': 'application/json'},
    );
  }
}

/// A program of [channel] starting [start] hours after Tuesday midnight,
/// local time.
String _programme(String channel, String title, int start) {
  String time(int hours) {
    final utc = DateTime(2026, 12, 8, hours).toUtc();
    String two(int value) => value.toString().padLeft(2, '0');
    return '${utc.year}${two(utc.month)}${two(utc.day)}'
        '${two(utc.hour)}${two(utc.minute)}00 +0000';
  }

  return '<programme channel="$channel" start="${time(start)}" '
      'stop="${time(start + 1)}"><title>$title</title></programme>';
}

/// Programs of the open guide: on TF1, one that the provider gives too, and
/// one on Wednesday at noon; on France 2, under an old identifier, one at
/// the same time; and one for a channel the provider does not list.
final _openGuide =
    '''
<?xml version="1.0" encoding="UTF-8"?>
<tv>
<channel id="C1"><display-name>TF1 (open)</display-name></channel>
<channel id="old2"><display-name>France 2</display-name></channel>
${_programme('C1', 'Journal (open)', 20)}
${_programme('C1', 'Midday news', 36)}
${_programme('old2', 'Midday show', 36)}
${_programme('c3', 'Not listed', 36)}
</tv>
''';

/// Programs for TF1 and for a channel the provider does not list.
final _guide =
    '''
<?xml version="1.0" encoding="UTF-8"?>
<tv>
<channel id="c1"><display-name>TF1</display-name></channel>
<channel id="c2"><display-name>France 2</display-name></channel>
<channel id="c3"><display-name>Elsewhere</display-name></channel>
${_programme('c1', 'Journal', 20)}
${_programme('c1', 'Film', 21)}
${_programme('c3', 'Not listed', 20)}
</tv>
''';
