import 'dart:async';
import 'dart:io';

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one/pictures/data/network_picture.dart';
import 'package:screen_one/pictures/data/picture_cache.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_database/screen_one_database.dart';

import '../support/pictures.dart';

final Uri _logo = Uri.parse('http://logos.example.org/tf1.png');

void main() {
  late PictureCache cache;

  setUp(() async {
    final folder = await Directory.systemTemp.createTemp('pictures');
    addTearDown(() => folder.delete(recursive: true));
    final database = ScreenOneDatabase.inMemory();
    addTearDown(database.close);
    final now = DateTime.utc(2026, 12, 10);
    // The logo was kept before: no network in widget tests.
    final key = pictureKey(_logo);
    await File('${folder.path}/$key').writeAsBytes(onePixel);
    await PictureIndex(database).keep(key, _logo, onePixel.length, now);
    cache = PictureCache(
      folder: folder,
      index: PictureIndex(database),
      clock: ManualClock(now),
    );
    addTearDown(cache.close);
  });

  /// What [picture] gives once loaded: its width, or the error met.
  Future<Object?> load(WidgetTester tester, ImageProvider picture) =>
      tester.runAsync(() async {
        final loaded = Completer<Object>();
        final stream = picture.resolve(ImageConfiguration.empty);
        final listener = ImageStreamListener(
          (image, _) => loaded.complete(image.image.width),
          onError: (error, _) => loaded.complete(error),
        );
        stream.addListener(listener);
        final result = await loaded.future;
        stream.removeListener(listener);
        return result;
      });

  testWidgets('shows a picture through the cache', (tester) async {
    final picture = NetworkPicture(_logo, cache: Future.syncValue(cache));

    expect(await load(tester, picture), 1);
  });

  testWidgets('tells when the picture cannot be had', (tester) async {
    final picture = NetworkPicture(
      Uri.parse('file:///logo.png'),
      cache: Future.syncValue(cache),
    );

    expect(await load(tester, picture), isA<PictureUnavailable>());
  });

  test('is the same picture for the same address, and names none', () {
    final picture = NetworkPicture(_logo, cache: Future.syncValue(cache));

    expect(picture, NetworkPicture(_logo, cache: Future.syncValue(cache)));
    expect(picture.hashCode, _logo.hashCode);
    expect(
      picture,
      isNot(
        NetworkPicture(
          _logo.resolve('tf2.png'),
          cache: Future.syncValue(cache),
        ),
      ),
    );
    expect('$picture', isNot(contains('example')));
  });
}
