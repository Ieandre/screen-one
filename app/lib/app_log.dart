import 'dart:async';

import 'package:flutter/foundation.dart';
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
