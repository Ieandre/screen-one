import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one/subscriptions/data/guide_gaps.dart';
import 'package:screen_one/subscriptions/data/open_guide.dart';
import 'package:screen_one_core/screen_one_core.dart';

/// [hour] on Tuesday 22 December 2026, and [minute].
DateTime _at(int hour, [int minute = 0]) =>
    DateTime.utc(2026, 12, 22, hour, minute);

GuideProgram _program(
  DateTime start,
  DateTime? end, {
  String channel = 'tf1.fr',
}) => GuideProgram(channelId: channel, start: start, end: end, title: 'Film');

SortedChannel _channel(String name, List<String> guideIds, {int? number}) =>
    SortedChannel(
      name: name,
      country: 'FR',
      countryNumber: number,
      genre: ChannelGenre.general,
      guideIds: guideIds,
      versions: const [],
    );

void main() {
  group('GuideGaps', () {
    late GuideGaps gaps;

    setUp(() => gaps = GuideGaps(['tf1.fr', 'M6.fr']));

    (DateTime, DateTime?)? filled(DateTime start, DateTime? end) =>
        switch (gaps.fill(_program(start, end))) {
          final it? => (it.start, it.end),
          null => null,
        };

    test('fills everything in for a channel without a guide', () {
      expect(filled(_at(8), _at(9)), (_at(8), _at(9)));
      expect(filled(_at(9), null), (_at(9), null));
      expect(filled(_at(9), _at(9, 2)), (_at(9), _at(9, 2)));
    });

    test('leaves the other channels alone', () {
      expect(gaps.concerns('m6.FR'), isTrue);
      expect(gaps.concerns('bbc1.uk'), isFalse);
      expect(gaps.fill(_program(_at(8), _at(9), channel: 'bbc1.uk')), isNull);
    });

    test('never touches what the first guide gives', () {
      gaps
        ..note(_program(_at(8), _at(9)))
        ..note(_program(_at(9), _at(10)));

      expect(filled(_at(8), _at(9)), isNull);
      expect(filled(_at(8, 30), _at(9, 30)), isNull);
      expect(filled(_at(9, 30), null), isNull);
    });

    test('cuts a program where it meets the first guide', () {
      gaps
        ..note(_program(_at(12), _at(13)))
        ..note(_program(_at(8), _at(9)));

      expect(filled(_at(8, 30), _at(10)), (_at(9), _at(10)));
      expect(filled(_at(11), _at(12, 30)), (_at(11), _at(12)));
      expect(filled(_at(11), null), (_at(11), _at(12)));
      expect(filled(_at(8, 30), _at(14)), (_at(9), _at(12)));
    });

    test('drops the few minutes on which the guides do not agree', () {
      gaps.note(_program(_at(8), _at(9)));

      expect(filled(_at(8, 5), _at(9, 4)), isNull);
      expect(filled(_at(8, 5), _at(9, 5)), (_at(9), _at(9, 5)));
    });

    test('ends a program without an end at the next one', () {
      gaps
        ..note(_program(_at(8), null))
        ..note(_program(_at(10), null));

      expect(filled(_at(9), _at(10)), isNull);
      // The last one is taken to last an hour.
      expect(filled(_at(10, 30), _at(12)), (_at(11), _at(12)));
    });

    test('tells how much is missing', () {
      gaps
        ..note(_program(_at(6), _at(9)))
        ..note(_program(_at(8), _at(10)))
        ..note(_program(_at(12), _at(20)));

      Duration missing(String id) =>
          gaps.missing(id, from: _at(8), until: _at(14));
      expect(missing('TF1.fr'), const Duration(hours: 2));
      expect(missing('m6.fr'), const Duration(hours: 6));
    });

    test('takes in what is noted after a question', () {
      expect(filled(_at(8), _at(9)), isNotNull);
      gaps.note(_program(_at(8), _at(9)));
      expect(filled(_at(8), _at(9)), isNull);
    });
  });

  group('GuideFilling', () {
    /// Whether it is needed at 8, when only [guided] have a guide.
    bool needed(List<SortedChannel> channels, {Set<String> guided = const {}}) {
      final filling = GuideFilling(channels);
      for (final id in guided) {
        filling.gaps.note(_program(_at(0), _at(23), channel: id));
      }
      return filling.isNeeded(_at(8));
    }

    final main = [
      for (var number = 1; number <= 5; number++)
        _channel('Channel $number', ['c$number.fr'], number: number),
    ];

    test('is needed when several main channels lack their guide', () {
      expect(needed(main), isTrue);
      expect(needed(main, guided: {'c1.fr', 'c2.fr'}), isTrue);
    });

    test('is not needed for a main channel or two', () {
      expect(needed(main, guided: {'c1.fr', 'c2.fr', 'c3.fr'}), isFalse);
    });

    test('is needed when all of the few main channels lack theirs', () {
      expect(needed(main.sublist(0, 1)), isTrue);
      expect(needed(main.sublist(0, 2), guided: {'c1.fr'}), isFalse);
    });

    test('does not look at the other channels', () {
      expect(needed(const []), isFalse);
      expect(
        needed([
          for (final name in ['a', 'b', 'c', 'd']) _channel(name, ['$name.fr']),
          _channel('Without a guide', const [], number: 1),
        ]),
        isFalse,
      );
    });

    test('takes the guide of any version of a channel', () {
      final channel = _channel('TF1', ['tf1.fr', 'tf1hd.fr'], number: 1);
      expect(needed([channel]), isTrue);
      expect(needed([channel], guided: {'tf1hd.fr'}), isFalse);
    });
  });

  test('the French guide calls TFX by its old name', () {
    expect(frenchOpenGuide.listed('NT1.fr'), 'tfx.fr');
    expect(frenchOpenGuide.listed('TF1.fr'), 'TF1.fr');
    expect(frenchOpenGuide.link.scheme, 'https');
  });
}
