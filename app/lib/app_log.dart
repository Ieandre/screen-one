import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderException;
import 'package:logging/logging.dart';
import 'package:screen_one_core/screen_one_core.dart';

final _log = Logger('App');

/// Sends the journal of the app to the log of the system, each message
/// through [redactor] (DECISIONS.md, point 9): warnings and errors in the
/// builds given to users, everything else too in the others.
///
/// The errors nothing caught go there as well, hidden the same way: their
/// message may name a server.
StreamSubscription<LogRecord> writeLog(Redactor redactor) {
  Logger.root.level = kReleaseMode ? Level.WARNING : Level.FINE;
  final subscription = Logger.root.onRecord.listen((record) {
    final error = record.error;
    final line = redactor.redact(
      '${record.level.name} ${record.loggerName}: ${record.message}'
      '${error == null ? '' : ' ($error)'}',
    );
    debugPrint(line);
  });
  FlutterError.onError = (details) =>
      _log.severe(details.exceptionAsString(), null, details.stack);
  PlatformDispatcher.instance.onError = (error, stack) {
    _log.severe('Uncaught: $error', null, stack);
    return true;
  };
  return subscription;
}

/// Writes in the journal each provider that fails: a screen that reads
/// only the value of a provider would otherwise drop its error unseen.
///
/// A provider failing because one it reads failed is not written again.
final class FailureLog extends ProviderObserver {
  /// Writes the failures of the providers in the journal.
  const new();

  @override
  void providerDidFail(
    ProviderObserverContext context,
    Object error,
    StackTrace stackTrace,
  ) {
    if (error is ProviderException || !_firstTime(error)) return;
    _log.warning('${context.provider} failed', error, stackTrace);
  }
}

/// The errors already written: a failure that several providers read
/// reaches each of them as the same error.
final Expando<bool> _written = Expando('written');

/// Whether [error] is written for the first time; the values that cannot
/// be told apart from their equals always are.
bool _firstTime(Object error) {
  if (error is num || error is String || error is bool || error is Record) {
    return true;
  }
  if (_written[error] ?? false) return false;
  _written[error] = true;
  return true;
}
