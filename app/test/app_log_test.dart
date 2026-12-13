import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logging/logging.dart';
import 'package:screen_one/app_log.dart';
import 'package:screen_one_core/screen_one_core.dart';

void main() {
  late List<String> printed;
  late DebugPrintCallback print;
  late FlutterExceptionHandler? onError;

  setUp(() {
    printed = [];
    print = debugPrint;
    onError = FlutterError.onError;
    debugPrint = (message, {wrapWidth}) => printed.add(message ?? '');
  });

  tearDown(() {
    debugPrint = print;
    FlutterError.onError = onError;
  });

  test('writes each message of the journal with its servers hidden', () async {
    final subscription = writeLog(Redactor());
    addTearDown(subscription.cancel);

    Logger('Pictures').warning(
      'No answer from https://cdn.example.org/one.png',
      StateError('at http://other.example.org/'),
    );
    await Future<void>.delayed(Duration.zero);

    expect(printed, hasLength(1));
    expect(printed.single, startsWith('WARNING Pictures: No answer from'));
    expect(printed.single, isNot(contains('example.org')));
    expect(printed.single, contains(Redactor.hiddenServer));
  });

  test('writes the errors Flutter reports, hidden the same way', () async {
    final subscription = writeLog(Redactor());
    addTearDown(subscription.cancel);

    FlutterError.onError!(
      FlutterErrorDetails(
        exception: StateError('no picture at https://cdn.example.org/a.png'),
      ),
    );
    await Future<void>.delayed(Duration.zero);

    expect(printed, hasLength(1));
    expect(printed.single, startsWith('SEVERE App:'));
    expect(printed.single, isNot(contains('example.org')));
  });

  test('writes the providers that fail, and not those that only read '
      'them', () async {
    final subscription = writeLog(Redactor());
    addTearDown(subscription.cancel);
    final failing = FutureProvider<int>(
      (ref) => Future.error(StateError('no page at https://cdn.example.org/')),
      name: 'failing',
      retry: (count, error) => null,
    );
    final reading = FutureProvider<int>(
      (ref) => ref.watch(failing.future),
      name: 'reading',
      retry: (count, error) => null,
    );
    final container = ProviderContainer(observers: const [FailureLog()]);
    addTearDown(container.dispose);

    await expectLater(container.read(reading.future), throwsA(anything));
    await Future<void>.delayed(Duration.zero);

    expect(printed, hasLength(1));
    expect(printed.single, startsWith('WARNING App: failing'));
    expect(printed.single, isNot(contains('example.org')));
  });
}
