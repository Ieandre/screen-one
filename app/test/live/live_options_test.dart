import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/live/state/live_options.dart';
import 'package:screen_one_player/screen_one_player.dart';

import '../support/live.dart';

void main() {
  const french = MediaTrack(id: 'a1', language: 'fr');
  const english = MediaTrack(id: 'a2', language: 'en');
  const unplayable = MediaTrack(id: 'a3', language: 'de', isSupported: false);

  group('the next audio track', () {
    test('follows the one played, round the list', () {
      expect(
        nextAudioOf([french.copyWith(isSelected: true), english]),
        english,
      );
      expect(nextAudioOf([french, english.copyWith(isSelected: true)]), french);
      expect(nextAudioOf([french, english]), french);
    });

    test('is one the device plays, and another one', () {
      expect(
        nextAudioOf([french.copyWith(isSelected: true), unplayable]),
        isNull,
      );
      expect(nextAudioOf(const []), isNull);
    });
  });

  group('the next subtitles', () {
    const text = MediaTrack(id: 's1', language: 'fr');
    const other = MediaTrack(id: 's2', language: 'en');
    const picture = MediaTrack(id: 's3', language: 'fr', isImage: true);

    test('are in text, which the app draws', () {
      expect(subtitlesOf(const [text, picture, other]), [text, other]);
    });

    test('go from none to the first, then to none after the last', () {
      expect(nextSubtitlesOf(const [text, other]), text);
      expect(nextSubtitlesOf([text.copyWith(isSelected: true), other]), other);
      expect(nextSubtitlesOf([text, other.copyWith(isSelected: true)]), isNull);
    });
  });

  group('the options', () {
    late FakePlayer player;
    late ProviderContainer container;

    setUp(() {
      player = FakePlayer();
      container = ProviderContainer(
        overrides: [mediaPlayerProvider.overrideWithValue(player)],
      );
      addTearDown(container.dispose);
    });

    LiveOptionsFocus options() {
      container.listen(liveOptionsFocusProvider, (_, _) {});
      return container.read(liveOptionsFocusProvider.notifier);
    }

    LiveOption? selected() => container.read(liveOptionsFocusProvider);

    test('open on the first, and the selection stops at the ends', () {
      final focus = options();
      expect(selected(), isNull);

      focus
        ..open()
        ..step(-1);
      expect(selected(), LiveOption.mine);

      focus.step(9);
      expect(selected(), LiveOption.technical);

      focus
        ..close()
        ..step(1);
      expect(selected(), isNull);
    });

    test('a tap selects an option, and presses it when it was', () {
      final focus = options()..open();

      expect(focus.tap(LiveOption.picture), isFalse);
      expect(selected(), LiveOption.picture);
      expect(focus.tap(LiveOption.picture), isTrue);
    });

    test('play the next audio track, if there is one', () async {
      final focus = options();
      player.emit(
        PlaybackState(
          audioTracks: [french.copyWith(isSelected: true), english],
        ),
      );

      expect(await focus.nextAudio(), english);
      expect(player.audioChosen, ['a2']);

      player.emit(
        PlaybackState(audioTracks: [french.copyWith(isSelected: true)]),
      );
      expect(await focus.nextAudio(), isNull);
      expect(player.audioChosen, ['a2']);
    });

    test('show the next subtitles, if there are some', () async {
      final focus = options();
      const subtitles = MediaTrack(id: 's1', language: 'fr');
      player.emit(const PlaybackState(subtitleTracks: [subtitles]));

      expect(await focus.nextSubtitles(), (shown: subtitles));

      player.emit(
        PlaybackState(subtitleTracks: [subtitles.copyWith(isSelected: true)]),
      );
      expect(await focus.nextSubtitles(), (shown: null));
      expect(player.subtitlesChosen, ['s1', null]);

      player.emit(const PlaybackState());
      expect(await focus.nextSubtitles(), isNull);
      expect(player.subtitlesChosen, hasLength(2));
    });

    test('show the whole picture first, then fill and stretch it', () {
      player.fit = PictureFit.stretch;
      container.listen(livePictureProvider, (_, _) {});
      final picture = container.read(livePictureProvider.notifier);
      expect(player.fit, PictureFit.original);

      picture.next();
      expect(container.read(livePictureProvider), PictureFit.fill);
      expect(player.fit, PictureFit.fill);

      picture
        ..next()
        ..next();
      expect(player.fit, PictureFit.original);
    });

    test('pass the subtitles of the player on', () async {
      final lines = container.listen(liveSubtitlesProvider, (_, _) {});
      await Future<void>.delayed(Duration.zero);

      player.says(['Bonsoir.']);
      await Future<void>.delayed(Duration.zero);

      expect(lines.read().value, ['Bonsoir.']);
    });
  });
}
