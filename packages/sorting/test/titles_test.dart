import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_sorting/src/titles.dart';
import 'package:test/test.dart';

void main() {
  group('cleanTitle', () {
    test('reads the title, the year and the tags of a name', () {
      final title = cleanTitle(
        'FR| Iron Man 3 - 2013 [VOSTFR]',
        categoryName: '[FR] FILMS',
      );
      expect(title.title, 'Iron Man 3');
      expect(title.key, 'iron man 3');
      expect(title.year, 2013);
      expect(
        title.tags,
        const VersionTags(
          language: 'fr',
          audio: AudioVersion.subtitled,
          subtitles: 'fr',
        ),
      );
    });

    test('gives a dubbed version without tags by default', () {
      final title = cleanTitle('Le Voyage');
      expect(title.title, 'Le Voyage');
      expect(title.year, isNull);
      expect(title.tags, const VersionTags());
    });

    test('keeps the capitals of the provider', () {
      expect(cleanTitle('FR| LE GRAND BLEU').title, 'LE GRAND BLEU');
      expect(cleanTitle('FR| LE GRAND BLEU').key, 'le grand bleu');
    });
  });

  group('cleanTitle prefixes', () {
    test('takes out the prefix of the name and reads its language', () {
      expect(_read('FR| Le Voyage'), ('Le Voyage', 'fr'));
      expect(_read('fr| Le Voyage'), ('Le Voyage', 'fr'));
      expect(_read('|FR| Le Voyage'), ('Le Voyage', 'fr'));
      expect(_read('¨PT| Le Voyage'), ('Le Voyage', 'pt'));
      expect(_read('EN || Le Voyage'), ('Le Voyage', 'en'));
      expect(_read('PT-BR| Le Voyage'), ('Le Voyage', 'pt'));
    });

    test('takes out a prefix in brackets of a known language', () {
      expect(_read('[KU] Le Voyage'), ('Le Voyage', 'ku'));
      expect(_read('[ZZ] Le Voyage'), ('[ZZ] Le Voyage', null));
    });

    test('takes out an unknown prefix in capitals, without a language', () {
      expect(_read('NF| Le Voyage'), ('Le Voyage', null));
      expect(_read('ZZ| Le Voyage'), ('Le Voyage', null));
    });

    test('keeps a word in lower case that is not a known prefix', () {
      expect(_read('Ab| Le Voyage'), ('Ab| Le Voyage', null));
    });

    test('takes out a prefix whose bar is a lone bracket', () {
      expect(_read('FR [ Le Voyage'), ('Le Voyage', 'fr'));
    });

    test('takes out second prefixes and reads their tags', () {
      final original = cleanTitle('FR| VO| Le Voyage');
      expect(original.title, 'Le Voyage');
      expect(original.tags.audio, AudioVersion.original);
      expect(_read('FR NETFLIX| Le Voyage'), ('Le Voyage', 'fr'));
      expect(_read('FR| 4K| Le Voyage'), ('Le Voyage', 'fr'));
      expect(cleanTitle('FR| 4K| Le Voyage').tags.uhd, isTrue);
    });

    test('reads the language of a region from its second prefix', () {
      expect(_read('IN| TELUGU| Kara'), ('Kara', 'te'));
      expect(_read('IN TELUGU| Kara'), ('Kara', 'te'));
      expect(_read('IN| PENJABI| Kara'), ('Kara', 'pa'));
      expect(_read('IN| Kara'), ('Kara', 'hi'));
      expect(_read('AF| Kara'), ('Kara', null));
      expect(_read('AF| SOMALI| Kara'), ('Kara', 'so'));
    });

    test('maps the prefixes of countries to their language', () {
      expect(_language('UK| A'), 'en');
      expect(_language('US| A'), 'en');
      expect(_language('GE| A'), 'de');
      expect(_language('LT| A'), 'es');
      expect(_language('BR| A'), 'pt');
      expect(_language('GR| A'), 'el');
      expect(_language('DK| A'), 'da');
      expect(_language('SW| A'), 'sv');
      expect(_language('KR| A'), 'ko');
      expect(_language('IR| A'), 'fa');
      expect(_language('ALB| A'), 'sq');
      expect(_language('IL| A'), 'he');
      expect(_language('CH| A'), 'zh');
      expect(_language('MA| A'), 'ar');
    });

    test('gives no language for lists of several languages', () {
      expect(_language('MULTI| A'), isNull);
      expect(_language('EXYU| A'), isNull);
      expect(_language('MY| A'), isNull);
      expect(_language('PH| A'), isNull);
      expect(_language('SC| A'), isNull);
      expect(_language('CA| A'), isNull);
    });
  });

  group('cleanTitle tags', () {
    test('reads the sound and the subtitles', () {
      expect(_sound('A [VOSTFR]'), (AudioVersion.subtitled, 'fr'));
      expect(_sound('A [VOSTENG]'), (AudioVersion.subtitled, 'en'));
      expect(_sound('A (VOSTA)'), (AudioVersion.subtitled, 'en'));
      expect(_sound('A (SUB)'), (AudioVersion.subtitled, null));
      expect(_sound('A (NL-SUB)'), (AudioVersion.subtitled, 'nl'));
      expect(_sound('A [EN-SUB]'), (AudioVersion.subtitled, 'en'));
      expect(_sound('A [ENGHARDSUB]'), (AudioVersion.subtitled, 'en'));
      expect(_sound('A (VO)'), (AudioVersion.original, null));
      expect(_sound('A [VF]'), (AudioVersion.dubbed, null));
      expect(_sound('A [TRUEFRENCH]'), (AudioVersion.dubbed, null));
      expect(_sound('A (مدبلج)'), (AudioVersion.dubbed, null));
    });

    test('reads several audio tracks, misspelled at times', () {
      expect(_sound('A [MULTI]'), (AudioVersion.multi, null));
      expect(_sound('A [MULTI-AUDIO]'), (AudioVersion.multi, null));
      expect(_sound('A (Dual Audio)'), (AudioVersion.multi, null));
      expect(_sound('A (MUTLI)'), (AudioVersion.multi, null));
      expect(_sound('A (MULIT)'), (AudioVersion.multi, null));
      expect(cleanTitle('A (MOVIE)').title, 'A (MOVIE)');
    });

    test('reads « MULTI-SUB » as subtitles, not several tracks', () {
      expect(_sound('A [MULTI-SUB]'), (AudioVersion.subtitled, null));
      expect(_sound('A (MULTI SUB)'), (AudioVersion.subtitled, null));
    });

    test('keeps the strongest sound among several tags', () {
      expect(_sound('A [VOSTFR] [MULTI]'), (AudioVersion.multi, null));
      expect(_sound('A [VF] [VOSTFR]'), (AudioVersion.subtitled, 'fr'));
      expect(_sound('A [VOSTFR] [VO]'), (AudioVersion.subtitled, 'fr'));
      expect(_sound('A [VF] [VO]'), (AudioVersion.original, null));
    });

    test('reads the picture', () {
      final uhd = cleanTitle('A [4K HDR]').tags;
      expect((uhd.uhd, uhd.hdr), (true, true));
      expect(cleanTitle('A [2160p]').tags.uhd, isTrue);
      expect(cleanTitle('A (UHD)').tags.uhd, isTrue);
      expect(cleanTitle('A (HDR10)').tags.hdr, isTrue);
      final hd = cleanTitle('A (1080P)');
      expect((hd.title, hd.tags.uhd), ('A', false));
    });

    test('reads the recordings in the cinema', () {
      expect(_recording('A [HDCAM]'), RecordingQuality.camera);
      expect(_recording('A (CAM)'), RecordingQuality.camera);
      expect(_recording('A [HDTS]'), RecordingQuality.telesync);
      expect(_recording('A (TS)'), RecordingQuality.telesync);
      expect(_recording('A TELESYNC'), RecordingQuality.telesync);
      expect(_recording('A (CAM) (TS)'), RecordingQuality.camera);
      expect(_recording('A (TS) (CAM)'), RecordingQuality.camera);
      expect(_recording('A'), RecordingQuality.normal);
    });

    test('takes out noise: quality words, codecs, checksums', () {
      expect(cleanTitle('A [1A2B3C4D]').title, 'A');
      expect(cleanTitle('A (10B)').title, 'A');
      expect(cleanTitle('A [x265 HEVC]').title, 'A');
      expect(cleanTitle('A [FHD]').title, 'A');
      expect(cleanTitle('A []').title, 'A');
    });

    test('keeps the groups it does not recognize', () {
      expect(cleanTitle('[REC]').title, '[REC]');
      expect(cleanTitle('[REC] 2').title, '[REC] 2');
      expect(cleanTitle('(500) Days of Summer').title, '(500) Days of Summer');
      expect(cleanTitle('A (Part 2)').title, 'A (Part 2)');
      expect(cleanTitle('A (Extended) [VF]').title, 'A (Extended)');
    });

    test('keeps a group of languages only: « (US) » tells a remake', () {
      expect(cleanTitle('The Office (US)').title, 'The Office (US)');
      expect(cleanTitle('A [FR EN]').title, 'A [FR EN]');
    });

    test('reads brackets the provider mismatched', () {
      expect(_sound('A [VOSTFR}'), (AudioVersion.subtitled, 'fr'));
      expect(_sound('A (VOSTFR]'), (AudioVersion.subtitled, 'fr'));
      expect(cleanTitle('A [VOSTFR}').title, 'A');
    });

    test('reads a tag opened by a bar', () {
      final title = cleanTitle('A |VOSTFR]');
      expect(title.title, 'A');
      expect(title.tags.audio, AudioVersion.subtitled);
    });

    test('takes out the quality words at the end of the title', () {
      expect(cleanTitle('A 4K').title, 'A');
      expect(cleanTitle('A 4K').tags.uhd, isTrue);
      expect(cleanTitle('A FHD').title, 'A');
      final both = cleanTitle('A HDR VOSTFR');
      expect(both.title, 'A');
      expect((both.tags.hdr, both.tags.audio), (true, AudioVersion.subtitled));
      expect(cleanTitle('A MULTI').tags.audio, AudioVersion.multi);
      expect(cleanTitle('A HDCAM').tags.recording, RecordingQuality.camera);
    });

    test('keeps a quality word that is the whole title', () {
      expect(cleanTitle('HD').title, 'HD');
      expect(cleanTitle('Super HD').title, 'Super');
    });
  });

  group('cleanTitle years', () {
    test('reads the year at the end, after a dash or a bar', () {
      expect(_year('A - 2013'), ('A', 2013));
      expect(_year('A -2013'), ('A', 2013));
      expect(_year('A- 2013'), ('A', 2013));
      expect(_year('A – 2013'), ('A', 2013));
      expect(_year('A | 2003'), ('A', 2003));
      expect(_year('A - 2013 4K'), ('A', 2013));
    });

    test('reads the year between brackets or parentheses', () {
      expect(_year('A (2013)'), ('A', 2013));
      expect(_year('A [2013]'), ('A', 2013));
      expect(_year('A (2013) (Extended)'), ('A (Extended)', 2013));
    });

    test('reads years between 1900 and 2100 only', () {
      expect(_year('A - 1850'), ('A - 1850', null));
      expect(_year('A (1850)'), ('A (1850)', null));
      expect(_year('A - 2101'), ('A - 2101', null));
      expect(_year('A - 1900'), ('A', 1900));
      expect(_year('A - 2100'), ('A', 2100));
    });

    test('reads no year inside the title', () {
      expect(_year('Blade Runner 2049'), ('Blade Runner 2049', null));
      expect(_year('A 2013'), ('A 2013', null));
      expect(_year('2001 : A Space Odyssey'), ('2001 : A Space Odyssey', null));
    });

    test('keeps a title that is a year', () {
      expect(_year('1917'), ('1917', null));
      expect(_year('1917 - 2019'), ('1917', 2019));
      expect(_year('FR| 1917 (2019)'), ('1917', 2019));
      expect(_year('- 2019'), ('2019', null));
    });

    test("keeps « '71 » and its apostrophe", () {
      final title = cleanTitle("'71 (2014)");
      expect((title.title, title.key, title.year), ("'71", '71', 2014));
      expect(cleanTitle("'71").title, "'71");
    });
  });

  group('cleanTitle edge cases', () {
    test('gives an empty title only for a blank name', () {
      expect(cleanTitle('').title, '');
      expect(cleanTitle('').key, '');
      expect(cleanTitle('   ').title, '');
    });

    test('falls back on the trimmed name when only tags are left', () {
      final tags = cleanTitle(' [4K] [VOSTFR] ');
      expect(tags.title, '[4K] [VOSTFR]');
      expect(tags.key, '4k vostfr');
      expect(tags.tags.uhd, isTrue);
      expect(cleanTitle('FR| [4K]').title, 'FR| [4K]');
      expect(_year('FR| - 2013'), ('2013', null));
    });

    test('keeps a bar inside the title', () {
      expect(_year('Face | Pile'), ('Face | Pile', null));
      expect(_year('Face | Pile - 2020'), ('Face | Pile', 2020));
      expect(_read('FR| Face | Pile'), ('Face | Pile', 'fr'));
      expect(cleanTitle('Face | Pile').key, 'face pile');
    });

    test('decodes HTML entities', () {
      expect(cleanTitle('Love &amp; Mercy').title, 'Love & Mercy');
      expect(
        cleanTitle('A &quot;B&quot; &lt;C&gt; &apos;D').title,
        'A "B" <C> \'D',
      );
      expect(cleanTitle('L&#39;Été').title, "L'Été");
      expect(cleanTitle('A &#0; B').title, 'A &#0; B');
      expect(cleanTitle('A & B').title, 'A & B');
    });

    test('takes out invisible characters and odd spaces', () {
      expect(cleanTitle('A\u200b B').title, 'A B');
      expect(cleanTitle('A\u00a0B').title, 'A B');
      expect(cleanTitle('\u202bFR| A\u202c').title, 'A');
      expect(cleanTitle('A  \t B').title, 'A B');
    });

    test('trims the separators around the title', () {
      expect(cleanTitle('FR| - A -').title, 'A');
      expect(cleanTitle('A : [VF]').title, 'A');
    });
  });

  group('cleanTitle categories', () {
    test('reads the language of the category first', () {
      expect(_language('A', category: '[FR] FILMS'), 'fr');
      expect(_language('EN| A', category: '[FR] FILMS'), 'fr');
      expect(_language('FR| A', category: 'MOVIES'), 'fr');
      expect(_language('A', category: 'FR | FILMS'), 'fr');
      expect(_language('A', category: 'FR - FILMS'), 'fr');
      expect(_language('A', category: 'ZZ - FILMS'), isNull);
      expect(_language('A', category: 'FILMS'), isNull);
    });

    test('gives no language for categories of several languages', () {
      expect(_language('A', category: '[MULTI-LANG] MOVIES'), isNull);
      expect(_language('A', category: '[EXYU] FILMOVI'), isNull);
      expect(_language('A', category: '[MY] MALAYSIA'), isNull);
      expect(_language('A', category: '[PH] FILIPINO'), isNull);
      expect(_language('A', category: '[SC] NORDIC'), isNull);
      expect(_language('A', category: '[AF] NOLLYWOOD'), isNull);
    });

    test('maps the prefixes the providers misuse', () {
      expect(_language('A', category: '[LT] LATINO'), 'es');
      expect(_language('A', category: '[GE] SERIES'), 'de');
      expect(_language('A', category: '[CH] CHINA'), 'zh');
    });

    test('reads the language a region names', () {
      expect(_language('A', category: '[IN] TAMIL MOVIES'), 'ta');
      expect(_language('A', category: '[IN] TAML'), 'ta');
      expect(_language('A', category: '[IN] MOVIES'), 'hi');
      expect(_language('IN| TELUGU| A', category: '[IN] MOVIES'), 'te');
      expect(_language('IN| A', category: 'TAMIL'), 'ta');
      expect(_language('A', category: '[AF] SOMALI MOVIES'), 'so');
    });

    test('gives its tags to the entries that have none', () {
      expect(_sound('A', category: '[FR] SERIES VOSTFR'), (
        AudioVersion.subtitled,
        'fr',
      ));
      expect(_sound('A', category: '[EN] SUB'), (AudioVersion.subtitled, 'en'));
      expect(_sound('A', category: '[FR] FILMS VF'), (
        AudioVersion.dubbed,
        null,
      ));
      expect(_sound('A [VF]', category: '[FR] SERIES VOSTFR'), (
        AudioVersion.dubbed,
        null,
      ));
      expect(cleanTitle('A', categoryName: '[FR] HDR').tags.hdr, isTrue);
    });

    test('reads « MULTI » in a category as several languages', () {
      final title = cleanTitle('A', categoryName: 'MULTI FILMS');
      expect(
        (title.tags.language, title.tags.audio),
        (null, AudioVersion.dubbed),
      );
    });

    test('gives 4K only to categories in 4K alone', () {
      expect(cleanTitle('A', categoryName: '[FR] FILMS 4K').tags.uhd, isTrue);
      expect(
        cleanTitle('A', categoryName: '[FR] FILMS (4K&1080P)').tags.uhd,
        isFalse,
      );
    });

    test('reads the same category the same way each time', () {
      final first = cleanTitle('A', categoryName: '[DE] FILME');
      final second = cleanTitle('B', categoryName: '[DE] FILME');
      expect((first.tags.language, second.tags.language), ('de', 'de'));
    });

    test('reads the categories of adults', () {
      expect(readTitleCategory('[FR] ADULTES').adult, isTrue);
      expect(readTitleCategory('XXX MOVIES').adult, isTrue);
      expect(readTitleCategory('FILMS +18').adult, isTrue);
      expect(readTitleCategory('18+ ONLY').adult, isTrue);
      expect(readTitleCategory('[EN] PORN').adult, isTrue);
      expect(readTitleCategory('[EN] Érotique').adult, isTrue);
      expect(readTitleCategory('[FR] FILMS 2018').adult, isFalse);
      expect(readTitleCategory('[FR] ENFANTS').adult, isFalse);
      expect(readTitleCategory(null).adult, isFalse);
    });

    test('reads the prefix and the words of a category', () {
      final category = readTitleCategory('[fr] Séries Récentes');
      expect(category.code, 'FR');
      expect(category.words, ['SERIES', 'RECENTES']);
    });
  });

  group('isAdultName', () {
    test('reads the « XXX| » prefix', () {
      expect(isAdultName('XXX| A'), isTrue);
      expect(isAdultName(' xxx | A'), isTrue);
      expect(isAdultName('XXX A'), isFalse);
      expect(isAdultName('A XXX| B'), isFalse);
    });
  });

  group('titleKeyOf', () {
    test('keeps letters and digits, in lower case, without accents', () {
      expect(titleKeyOf("L'Odyssée"), 'l odyssee');
      expect(titleKeyOf('Fast & Furious'), 'fast furious');
      expect(titleKeyOf('Mr. & Mrs. Smith'), 'mr mrs smith');
      expect(titleKeyOf('naïve café'), 'naive cafe');
      expect(titleKeyOf('Ğüçlü ÉTÉ'), 'guclu ete');
      expect(titleKeyOf('A_B-C'), 'a b c');
      expect(titleKeyOf('  '), '');
    });

    test('spells out ligatures', () {
      expect(titleKeyOf('Cœur Æther Straße'), 'coeur aether strasse');
    });

    test('splits what spelling out separates', () {
      expect(titleKeyOf('½ Moon'), '1 2 moon');
    });

    test('keeps other scripts', () {
      expect(titleKeyOf('Москва'), 'москва');
      expect(titleKeyOf('東京物語'), '東京物語');
    });

    test('drops symbols, emoji included', () {
      expect(titleKeyOf('A 🎬 B'), 'a b');
      expect(titleKeyOf('A🎬B'), 'a b');
    });

    test('keeps letters outside the basic plane', () {
      expect(titleKeyOf('𝐀 B'), 'a b');
    });

    test('decodes HTML entities', () {
      expect(titleKeyOf('Love &amp; Mercy'), 'love mercy');
    });

    test('gives the key of cleanTitle', () {
      const name = "FR| L'Été Où Tout Change - 2019";
      expect(titleKeyOf(cleanTitle(name).title), cleanTitle(name).key);
    });
  });
}

(String, String?) _read(String name) {
  final title = cleanTitle(name);
  return (title.title, title.tags.language);
}

String? _language(String name, {String? category}) =>
    cleanTitle(name, categoryName: category).tags.language;

(AudioVersion, String?) _sound(String name, {String? category}) {
  final tags = cleanTitle(name, categoryName: category).tags;
  return (tags.audio, tags.subtitles);
}

RecordingQuality _recording(String name) => cleanTitle(name).tags.recording;

(String, int?) _year(String name) {
  final title = cleanTitle(name);
  return (title.title, title.year);
}
