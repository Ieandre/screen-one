import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one/titles/state/logo_queue.dart';
import 'package:screen_one_core/screen_one_core.dart';

void main() {
  const one = (CatalogKind.movie, 1);
  const two = (CatalogKind.movie, 2);
  const three = (CatalogKind.series, 3);

  late List<TitleId> asked;
  late List<Completer<void>> answers;
  late LogoQueue queue;

  setUp(() {
    asked = [];
    answers = [];
    queue = LogoQueue((title) {
      asked.add(title);
      answers.add(Completer());
      return answers.last.future;
    });
  });

  /// The title being asked is answered.
  Future<void> answer() async {
    answers.last.complete();
    await pumpEventQueue();
  }

  test('asks nothing before the remote rests', () async {
    queue.want('a', one, first: true);
    await pumpEventQueue();
    expect(asked, isEmpty);
  });

  test('asks one title at a time, those of the row selected first', () async {
    queue
      ..want('a', one, first: false)
      ..want('b', two, first: true)
      ..want('c', three, first: true)
      ..resume();
    await pumpEventQueue();
    expect(asked, [two]);
    await answer();
    expect(asked, [two, three]);
    await answer();
    expect(asked, [two, three, one]);
    await answer();
    expect(asked, hasLength(3));
  });

  test('stops when the remote moves, and goes on once it rests', () async {
    queue
      ..want('a', one, first: true)
      ..want('b', two, first: true)
      ..resume();
    await pumpEventQueue();
    queue.pause();
    await answer();
    expect(asked, [one]);

    queue
      ..drop('a')
      ..resume();
    await pumpEventQueue();
    expect(asked, [one, two]);
  });

  test('leaves out the cards gone, and the titles on their way', () async {
    queue
      ..want('a', one, first: true)
      ..want('b', two, first: true)
      ..want('c', three, first: true)
      ..drop('a')
      ..resume(asked: {two});
    await pumpEventQueue();
    expect(asked, [three]);
  });

  test('asks a title that two cards show once, and one that could not be '
      'had the next time only', () async {
    queue
      ..want('a', one, first: true)
      ..want('b', one, first: false)
      ..resume();
    await pumpEventQueue();
    await answer();
    expect(asked, [one]);

    queue
      ..pause()
      ..resume();
    await pumpEventQueue();
    expect(asked, [one, one]);
  });

  test('asks the title of a card that comes while the remote rests', () async {
    queue.resume();
    await pumpEventQueue();
    queue.want('a', one, first: true);
    await pumpEventQueue();
    expect(asked, [one]);
  });
}
