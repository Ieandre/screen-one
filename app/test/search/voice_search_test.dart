import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one/search/data/voice_input.dart';
import 'package:screen_one/search/state/search_session.dart';
import 'package:screen_one/search/state/voice_search.dart';
import 'package:screen_one_core/screen_one_core.dart';

const _channel = MethodChannel('org.screenone.app/voice');
const _events = EventChannel('org.screenone.app/voice/events');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final calls = <MethodCall>[];

  /// The system, that answers as [answer].
  void system(Object? Function(MethodCall call) answer) {
    calls.clear();
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          ..setMockMethodCallHandler(_channel, (call) async {
            calls.add(call);
            return answer(call);
          });
    addTearDown(() => messenger.setMockMethodCallHandler(_channel, null));
  }

  /// The speech service, that tells what [events] says.
  void speech(void Function(MockStreamHandlerEventSink events) told) {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          ..setMockStreamHandler(
            _events,
            MockStreamHandler.inline(
              onListen: (language, events) {
                calls.add(MethodCall('listen', language));
                told(events);
              },
            ),
          );
    addTearDown(() => messenger.setMockStreamHandler(_events, null));
  }

  Stream<VoiceEvent> listen() =>
      const AndroidVoiceInput().listen(language: 'fr');

  group('the speech service of Android', () {
    test('is offered when the system has one', () async {
      system((call) => true);
      expect(await const AndroidVoiceInput().isAvailable(), isTrue);
      system((call) => false);
      expect(await const AndroidVoiceInput().isAvailable(), isFalse);
      expect(calls.single.method, 'available');
    });

    test('tells the voice, and the words as they come', () async {
      calls.clear();
      speech(
        (events) => events
          ..success(0.25)
          ..success('Le Grand')
          ..success(' Le Grand Voyage ')
          ..endOfStream(),
      );

      expect(
        [
          await for (final event in listen())
            switch (event) {
              VoiceLevel(:final level) => level,
              VoiceWords(:final words) => words,
            },
        ],
        [0.25, 'Le Grand', 'Le Grand Voyage'],
      );
      expect(calls.single.arguments, 'fr');
    });

    test('fails in plain words', () async {
      for (final (code, failure) in const [
        ('offline', VoiceFailure.offline()),
        ('refused', VoiceFailure.refused()),
        ('unavailable', VoiceFailure.unavailable()),
      ]) {
        speech(
          (events) => events
            ..error(code: code)
            ..endOfStream(),
        );
        await expectLater(
          listen(),
          emitsInOrder([emitsError(failure), emitsDone]),
        );
      }
    });
  });

  group('the voice is offered', () {
    Future<bool> offered(TargetPlatform platform) async {
      debugDefaultTargetPlatformOverride = platform;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      final container = ProviderContainer();
      addTearDown(container.dispose);
      return await container.read(voiceSearchOfferedProvider.future);
    }

    test('on Android, when the system listens', () async {
      system((call) => true);
      expect(await offered(TargetPlatform.android), isTrue);
      system((call) => false);
      expect(await offered(TargetPlatform.android), isFalse);
    });

    test('not on a computer', () async {
      system((call) => true);
      expect(await offered(TargetPlatform.windows), isFalse);
      expect(await offered(TargetPlatform.macOS), isFalse);
      expect(calls, isEmpty);
    });
  });

  group('what was heard is searched as if typed', () {
    test('in lower case', () {
      expect(typedFrom(' Spider-Man '), 'spider-man');
    });

    test('cut between two words when it is long', () {
      expect(
        typedFrom("Le Seigneur des anneaux la communauté de l'anneau"),
        'le seigneur des anneaux la',
      );
      // A word that ends at the limit is kept whole.
      final whole = '${'a' * (searchQueryLength - 2)} b';
      expect(typedFrom('$whole c'), whole);
      expect(typedFrom('a' * 50), 'a' * searchQueryLength);
    });
  });
}
