import 'package:screen_one_sorting/src/similarity.dart';
import 'package:screen_one_sorting/src/text.dart';
import 'package:test/test.dart';

void main() {
  group('stripAccents', () {
    test('removes accents and decomposes compatibility characters', () {
      expect(stripAccents('Télé Ushuaïa Ça'), 'Tele Ushuaia Ca');
      expect(stripAccents('ﬁlm²'), 'film2');
      expect(stripAccents('a\u{a0}b'), 'a b');
    });

    test('keeps characters that hold no plain ASCII letter', () {
      expect(stripAccents('ΣΚΑΪ'), 'ΣΚΑΪ');
      expect(stripAccents('Fußball'), 'Fußball');
    });

    test('drops combining marks', () {
      expect(stripAccents('e\u{301}te\u{301}'), 'ete');
    });
  });

  group('upper and lower', () {
    test('write capitals as Python does', () {
      expect(upper('straße ﬁx'), 'STRASSE FIX');
      expect(upper('tf1'), 'TF1');
    });

    test('end Greek words with the final sigma', () {
      expect(lower('ΣΑΣ ΣΑΣ.'), 'σας σας.');
      expect(lower('Α.Σ'), 'α.ς');
      expect(lower("ΑΣ'Α"), "ασ'α");
      expect(lower('Σ'), 'σ');
      expect(lower('ΑΣ1'), 'ας1');
      expect(lower('TF1'), 'tf1');
    });
  });

  test('simplify lower-cases, strips accents and straightens apostrophes', () {
    expect(simplify('  L’Équipe '), "l'equipe");
  });

  test('nameKey reads « + » and « & » as words', () {
    expect(nameKey('Canal+ Sport'), nameKey('CANAL PLUS SPORT'));
    expect(nameKey('Science & Vie'), 'scienceetvie');
    expect(nameKey('TF1 +1'), 'tf1plus1');
  });

  test('stripChars trims the given characters only', () {
    expect(stripChars(' -|TF1|- ', ' -|'), 'TF1');
    expect(stripChars('---', '-'), '');
  });

  test('words splits on any space', () {
    expect(words('  TF1\tSéries  Films '), ['TF1', 'Séries', 'Films']);
    expect(words('   '), isEmpty);
  });

  group('pattern', () {
    test(r'reads \w and \b in every script', () {
      expect(pattern(r'\bΣΚΑΪ\b').hasMatch('ΣΚΑΪ HD'), isTrue);
      expect(pattern(r'\bTV\b').hasMatch('ÉTV'), isFalse);
      expect(pattern(r'^\w+$').hasMatch('Ушуая'), isTrue);
      expect(pattern(r'\W').hasMatch('été'), isFalse);
    });

    test('reads classes, escapes and case as Python does', () {
      expect(pattern(r'[\w-]+').stringMatch('à-b c'), 'à-b');
      expect(pattern(r'\d\.\d').hasMatch('2.5'), isTrue);
      expect(pattern('tf1', ignoreCase: true).hasMatch('TF1'), isTrue);
      expect(pattern('tf1').hasMatch('TF1'), isFalse);
    });
  });

  group('similarity', () {
    // Values of Python's difflib.SequenceMatcher(None, a, b).ratio().
    test('measures as difflib does', () {
      expect(similarity('cherie25', 'cherrie25'), closeTo(0.941176, 1e-6));
      expect(similarity('tvbreizh', 'tvbriezh'), 0.875);
      expect(similarity('abcd', 'dcba'), 0.25);
      expect(similarity('skysport1', 'skysport2'), closeTo(0.888889, 1e-6));
      expect(similarity('qabxcd', 'abycdf'), closeTo(0.666667, 1e-6));
      expect(similarity('aaaa', 'aa'), closeTo(0.666667, 1e-6));
    });

    test('of empty texts', () {
      expect(similarity('', ''), 1);
      expect(similarity('abc', ''), 0);
    });
  });
}
