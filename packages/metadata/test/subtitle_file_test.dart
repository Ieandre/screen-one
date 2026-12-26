import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_metadata/src/subtitle_file.dart';
import 'package:screen_one_metadata/src/subtitle_language.dart';
import 'package:test/test.dart';

SubtitleCue _cue(int start, int end, String text) => SubtitleCue(
  Duration(milliseconds: start),
  Duration(milliseconds: end),
  text,
);

void main() {
  group('SubRip', () {
    test('gives the lines, without their styles', () {
      expect(
        readSubtitleFile(
          '\uFEFF1\r\n00:00:01,000 --> 00:00:02,500\r\n'
          '<i>Bonjour</i>\r\n{\\an8}à <3 tous &amp; toutes\r\n\r\n'
          '2\r\n01:00:03,5 --> 01:00:04,000 X1:10\r\nFin\r\n',
        ),
        [
          _cue(1000, 2500, 'Bonjour\nà <3 tous & toutes'),
          _cue(3603500, 3604000, 'Fin'),
        ],
      );
    });

    test('keeps what is well made of a file that is not', () {
      expect(
        readSubtitleFile(
          // An empty line within, none between, a number said, times the
          // wrong way round, nothing said, and out of order.
          '1\n00:00:05.000 --> 00:00:06.000\nUn\n\nDeux\n'
          '2\n00:00:07,000 --> 00:00:08,000\n1984\n\n'
          '3\n00:00:09,000 --> 00:00:08,000\nAvant\n\n'
          '4\n00:00:10,000 --> 00:00:11,000\n<b> </b>\n\n'
          '5\n00:00:01,000 --> 00:00:02,000\nPremier\n',
        ),
        [
          _cue(1000, 2000, 'Premier'),
          _cue(5000, 6000, 'Un\nDeux'),
          _cue(7000, 8000, '1984'),
        ],
      );
    });

    test('is nothing without a time', () {
      expect(readSubtitleFile(''), isEmpty);
      expect(readSubtitleFile('Hello\n\nWorld'), isEmpty);
    });
  });

  test('WebVTT leaves out its notes and its names', () {
    expect(
      readSubtitleFile(
        'WEBVTT\n\nNOTE made by hand\n\nintro\n'
        '00:01.000 --> 00:02.000 align:start\n<v Ann>Hi\n\n'
        'NOTE another\n\nlast\n00:03.000 --> 00:04.000\nBye\n',
      ),
      [_cue(1000, 2000, 'Hi'), _cue(3000, 4000, 'Bye')],
    );
  });

  group('SubStation Alpha', () {
    test('gives the lines, without drawings nor styles', () {
      expect(
        readSubtitleFile(
          '[Script Info]\nTitle: Test\n\n[V4+ Styles]\n'
          'Format: Name, Fontname\nStyle: Default,Arial\n\n[Events]\n'
          'Format: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, '
          'Effect, Text\n'
          r'Dialogue: 0,0:00:03.50,0:00:04.00,Default,,0,0,0,,{\i1}Oui{\i0}, '
          r'non\Nsi\hbien'
          '\n'
          'Comment: 0,0:00:01.00,0:00:02.00,Default,,0,0,0,,Note\n'
          'Dialogue: 0,0:00:01.00,0:00:02.00,Default,,0,0,0,,{\\p1}m 0 0 l 1 1\n'
          'Dialogue: 0,0:00:01.00,0:00:02.00,Default,,0,0,0,,Début\n'
          'Dialogue: 0,wrong\n'
          'Dialogue: 0,a,b,Default,,0,0,0,,Sans heure\n',
        ),
        [_cue(1000, 2000, 'Début'), _cue(3500, 4000, 'Oui, non\nsi bien')],
      );
    });

    test('follows the order of its fields', () {
      expect(
        readSubtitleFile(
          '[Events]\nFormat: Start, End, Text\n'
          'Dialogue: 0:00:01.00,0:00:02.00,Un, deux\n',
        ),
        [_cue(1000, 2000, 'Un, deux')],
      );
    });
  });

  group('the language', () {
    List<SubtitleCue> said(String line) => [
      for (var i = 0; i < 12; i++) _cue(i * 1000, i * 1000 + 900, line),
    ];
    const french = 'Je ne sais pas, mais nous avons une idée pour vous.';
    const english = 'What is this? You are with the others, and I know.';
    const spanish = 'No sé por qué está aquí, pero yo voy con los otros.';

    test('is told by the most common words', () {
      expect(isOtherLanguage(said(french), 'fr'), isFalse);
      expect(isOtherLanguage(said(english), 'fr'), isTrue);
      expect(isOtherLanguage(said(french), 'en'), isTrue);
      expect(isOtherLanguage(said(spanish), 'es'), isFalse);
      expect(
        isOtherLanguage(said('Nem tudom, hogy hol van a kulcs.'), 'fr'),
        isTrue,
      );
    });

    test('is told by the letters for Arabic and Greek', () {
      expect(isOtherLanguage(said('أريد أن أعرف اسمك'), 'ar'), isFalse);
      expect(isOtherLanguage(said(english), 'ar'), isTrue);
      expect(isOtherLanguage(said('Δεν ξέρω τι λες'), 'el'), isFalse);
      expect(isOtherLanguage(said(english), 'el'), isTrue);
    });

    test('is trusted when nothing tells', () {
      expect(isOtherLanguage([_cue(0, 900, english)], 'fr'), isFalse);
      expect(isOtherLanguage(said(english), 'xx'), isFalse);
    });
  });
}
