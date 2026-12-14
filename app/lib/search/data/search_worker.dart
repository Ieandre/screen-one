import 'dart:async';
import 'dart:collection';
import 'dart:io';
import 'dart:isolate';

import 'package:logging/logging.dart';
import 'package:screen_one/search/data/search_engine.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_database/screen_one_database.dart';

final _log = Logger('SearchWorker');

/// The search, on an isolate of its own, with its own connection to the
/// database stored in a file: the interface never waits for it, and what
/// it keeps in memory (the words of the titles, the channels, the
/// programmes of tonight) stays there.
///
/// Requests are answered in order; one that a later one overtakes before
/// it is run is answered with null: typing fast runs only the last word.
final class SearchWorker implements SearchBackend {
  new _(this._port, this._answers, this._requests) {
    _answers.listen(_answer);
  }

  /// Starts the search of the database stored in [file].
  static Future<SearchWorker> start(File file) async {
    final port = ReceivePort();
    await Isolate.spawn(
      _serve,
      (port.sendPort, file.path),
      debugName: 'search',
      errorsAreFatal: false,
      onError: port.sendPort,
      onExit: port.sendPort,
    );
    // The isolate first sends the port of its requests.
    final answers = port.asBroadcastStream();
    final requests = await answers.firstWhere((message) => message is SendPort);
    return SearchWorker._(port, answers, requests! as SendPort);
  }

  final ReceivePort _port;
  final Stream<Object?> _answers;
  final SendPort _requests;
  final _waiting = <int, Completer<LocalFindings?>>{};
  final _exited = Completer<void>();
  var _next = 0;

  void _answer(Object? message) {
    switch (message) {
      case null:
        _port.close();
        _exited.complete();
      case (final int id, final LocalFindings? findings):
        _waiting.remove(id)?.complete(findings);
      case (final int id, final String error):
        _waiting.remove(id)?.completeError(SearchStopped(error));
      case [final Object? error, final Object? stack]:
        // An error of the isolate outside a request: logged, the search
        // goes on.
        _log.warning('The search failed: $error\n$stack');
    }
  }

  Future<LocalFindings?> _ask(SearchRequest request, {required bool find}) {
    final id = _next++;
    final answer = Completer<LocalFindings?>();
    _waiting[id] = answer;
    _requests.send((id, request, find));
    return answer.future;
  }

  @override
  Future<LocalFindings?> find(SearchRequest request) =>
      _ask(request, find: true);

  @override
  Future<void> prepare(SearchRequest request) => _ask(request, find: false);

  /// Stops the search once the database is closed.
  @override
  Future<void> close() async {
    if (_exited.isCompleted) return;
    for (final answer in _waiting.values) {
      answer.complete(null);
    }
    _waiting.clear();
    _requests.send(null);
    await _exited.future;
  }
}

/// The search, in its own isolate: requests come through the port it
/// sends first, answers go through [job]'s.
Future<void> _serve((SendPort, String) job) async {
  final (answers, path) = job;
  final requests = ReceivePort();
  final database = ScreenOneDatabase.openHere(File(path));
  final engine = SearchEngine(
    titles: TitleSearchStore(database),
    channels: ChannelStore(database),
    guide: GuideStore(database),
  );
  final queue = Queue<(int, SearchRequest, bool)>();
  var running = false;
  var closing = false;

  Future<void> close() async {
    requests.close();
    await database.close();
    Isolate.exit();
  }

  Future<void> pump() async {
    if (running) return;
    running = true;
    while (queue.isNotEmpty && !closing) {
      // The requests sent meanwhile come first: typing fast, the letters
      // typed after this one.
      await Future<void>.delayed(Duration.zero);
      final (id, request, find) = queue.removeFirst();
      // A search overtaken by a later one is not run.
      if (find && queue.any((waiting) => waiting.$3)) {
        answers.send((id, null));
        continue;
      }
      try {
        if (find) {
          answers.send((id, await engine.find(request)));
        } else {
          await engine.prepare(request);
          answers.send((id, null));
        }
      } on Object catch (error, stack) {
        answers.send((id, '$error\n$stack'));
      }
    }
    running = false;
    if (closing) await close();
  }

  requests.listen((message) {
    if (message case (
      final int id,
      final SearchRequest request,
      final bool find,
    )) {
      queue.add((id, request, find));
      unawaited(pump());
    } else {
      // Stopped: the requests left are dropped, the one running ends.
      closing = true;
      queue.clear();
      if (!running) unawaited(close());
    }
  });
  answers.send(requests.sendPort);
}
