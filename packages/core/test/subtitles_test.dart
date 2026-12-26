import 'package:screen_one_core/screen_one_core.dart';
import 'package:test/test.dart';

Duration _s(num seconds) => Duration(milliseconds: (seconds * 1000).round());

SubtitleCue _cue(num start, num end, String text) =>
    SubtitleCue(_s(start), _s(end), text);

OnlineSubtitle _file(
  int id, {
  int? minutes,
  int lines = 1000,
  double? frameRate,
  bool hearing = false,
  bool machine = false,
}) => OnlineSubtitle(
  id: id,
  language: 'fr',
  length: minutes == null ? null : Duration(minutes: minutes),
  lines: lines,
  frameRate: frameRate,
  isHearingImpaired: hearing,
  isMachineMade: machine,
);

List<List<int>> _ids(List<List<OnlineSubtitle>> groups) => [
  for (final group in groups) [for (final file in group) file.id],
];

void main() {
  group('the timeline', () {
    test('shows each line from its start to its end', () {
      final timeline = SubtitleTimeline.of([
        _cue(4, 5, 'Second'),
        _cue(1, 2, 'First\nline'),
      ]);

      expect(timeline.linesAt(Duration.zero), isEmpty);
      expect(timeline.linesAt(_s(1)), ['First', 'line']);
      expect(timeline.linesAt(_s(1.999)), ['First', 'line']);
      expect(timeline.linesAt(_s(2)), isEmpty);
      expect(timeline.linesAt(_s(4.5)), ['Second']);
      expect(timeline.linesAt(_s(60)), isEmpty);
    });

    test('tells when what is shown changes next', () {
      final timeline = SubtitleTimeline.of([_cue(1, 2, 'A'), _cue(2, 3, 'B')]);

      expect(timeline.nextChange(_s(-5)), _s(1));
      expect(timeline.nextChange(_s(1)), _s(2));
      expect(timeline.nextChange(_s(2.5)), _s(3));
      expect(timeline.nextChange(_s(3)), isNull);
    });

    test('shows together the lines that overlap, a same text once', () {
      final timeline = SubtitleTimeline.of([
        _cue(1, 5, 'Long'),
        _cue(2, 3, 'Short'),
        _cue(2, 3, 'Short'),
      ]);

      expect(timeline.linesAt(_s(2)), ['Long', 'Short']);
      expect(timeline.linesAt(_s(3)), ['Long']);
    });

    test('is empty without a line', () {
      final timeline = SubtitleTimeline.of(const []);

      expect(timeline.linesAt(_s(1)), isEmpty);
      expect(timeline.nextChange(Duration.zero), isNull);
    });
  });

  group('the ranking', () {
    test('puts first the timings most files agree on', () {
      expect(
        _ids(
          rankSubtitles([
            _file(1, minutes: 90),
            _file(2, minutes: 95),
            _file(3, minutes: 95),
            _file(4),
          ]),
        ),
        [
          [2, 3],
          [1],
          [4],
        ],
      );
    });

    test('puts last those longer than the video, or with few lines', () {
      expect(
        _ids(
          rankSubtitles([
            _file(1, minutes: 120),
            _file(2, minutes: 120),
            _file(3, minutes: 80, lines: 60),
            _file(4, minutes: 99),
          ], duration: const Duration(minutes: 100)),
        ),
        [
          [4],
          [1, 2],
          [3],
        ],
      );
    });

    test('puts last those made for a video at another speed', () {
      final files = [
        _file(1, minutes: 96, frameRate: 25),
        _file(2, minutes: 96),
        _file(3, minutes: 99, frameRate: 23.976),
      ];

      expect(_ids(rankSubtitles(files, frameRate: 24)).first, [3]);
      expect(_ids(rankSubtitles(files, frameRate: 25)).first, [1, 2]);
      expect(_ids(rankSubtitles(files)).first, [1, 2]);
    });

    test('tries last those of a machine, then for the hard of hearing', () {
      expect(
        _ids(
          rankSubtitles([
            _file(1, minutes: 90, machine: true),
            _file(2, minutes: 90, hearing: true),
            _file(3, minutes: 90),
            _file(4, minutes: 95, machine: true),
          ]),
        ),
        [
          [3, 2, 1],
          [4],
        ],
      );
    });

    test('has nothing to sort without a file', () {
      expect(rankSubtitles(const []), isEmpty);
    });
  });

  test('subtitles are the same by their identifier, lines by all', () {
    expect(_file(1, minutes: 4), _file(1));
    expect({_file(1), _file(1), _file(2)}, hasLength(2));
    expect('${_file(1)}', 'OnlineSubtitle(1, fr)');
    expect({_cue(1, 2, 'A'), _cue(1, 2, 'A')}, hasLength(1));
    expect(_cue(1, 2, 'A'), isNot(_cue(1, 2, 'B')));
    expect('${_cue(1, 2, 'A')}', contains('A'));
  });
}
