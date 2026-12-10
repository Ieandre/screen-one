import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_player/screen_one_player.dart';
import 'package:screen_one_sources/screen_one_sources.dart';

/// Where the streams of the live channels of a subscription are.
///
/// The addresses hold the credentials of the source: they go to the player
/// only, never to a log or an error. The [Redactor] given learns them.
final class LiveStreams {
  /// The streams of the source given.
  new(this._source, {required Redactor redactor, required Clock clock})
    : _client = XtreamClient(source: _source, redactor: redactor, clock: clock);

  final XtreamSource _source;
  final XtreamClient _client;

  /// What to ask the player for, to play [version] of a channel.
  MediaRequest request(ChannelVersion version) => MediaRequest(
    _client.liveUrl(version.streamId),
    live: true,
    userAgent: _source.userAgent ?? XtreamClient.defaultUserAgent,
  );

  /// What the provider says about the subscription: see
  /// [XtreamClient.account].
  Future<AccountInfo> account() => _client.account();

  /// Closes the connections of the source.
  void close() => _client.close();
}
