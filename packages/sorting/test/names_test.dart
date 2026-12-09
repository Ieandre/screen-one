import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_sorting/src/genres.dart';
import 'package:screen_one_sorting/src/names.dart';
import 'package:test/test.dart';

void main() {
  group('readEntryName', () {
    test('reads the prefix, the quality and the backup tag', () {
      final name = readEntryName('FR| TF1 FHD [BK]');
      expect(name.base, 'TF1');
      expect(name.prefix, 'FR');
      expect(name.quality, ChannelQuality.fullHd);
      expect(name.backup, isTrue);
      expect(readEntryName('CA| TSN 2 HD [BACK-UP]').backup, isTrue);
      expect(readEntryName('FR| TF1 4K').quality, ChannelQuality.uhd);
      expect(readEntryName('FR| TF1 H265').quality, ChannelQuality.hevc);
      expect(readEntryName('FR| TF1').quality, ChannelQuality.unknown);
    });

    test('reads the other ways of writing a prefix', () {
      expect(readEntryName('(FR) TV5 MONDE').prefix, 'FR');
      expect(readEntryName('FR-CAR| TF1 HD').prefix, 'FR-CAR');
      final twice = readEntryName('FR| FR: TF1');
      expect((twice.prefix, twice.base), ('FR', 'TF1'));
      expect(readEntryName('TF1').prefix, '');
    });

    test('takes the match out of the name', () {
      final name = readEntryName('PPV| UEFA 19 [Kairat vs Mjallby 15:30pm]');
      expect(name.base, 'UEFA 19');
      expect(name.info, 'Kairat vs Mjallby 15:30pm');
      expect(
        readEntryName('US| NBA LIVE [KM] 01 [Pacers vs Heat = @ Dec 7 7:00 PM]')
            .base,
        'NBA LIVE 01',
      );
    });

    test('reads the event and loop tags', () {
      expect(readEntryName('FR| PRIME 13 [EVENT ONLY]').eventOnly, isTrue);
      expect(readEntryName('FR| PRIME 13 - LIVE ONLY').eventOnly, isTrue);
      final loop = readEntryName('BE| OD NETFLIX | STRANGER THINGS');
      expect((loop.loop, loop.base), (true, 'STRANGER THINGS'));
    });

    test('cleans what is left', () {
      expect(readEntryName('UK| SKY SPORTS F1 50FPS HD').base, 'SKY SPORTS F1');
      expect(readEntryName('FR| (SKWEEK) - EVENT 1').base, 'SKWEEK EVENT 1');
      expect(readEntryName('FR| ‎TF1 ()').base, 'TF1');
      expect(readEntryName('FR| HD').base, '');
    });
  });

  test('separator and accountInformation recognize what is no channel', () {
    expect(separator.hasMatch('✦●✦ FRANCE ✦●✦'), isTrue);
    expect(separator.hasMatch('##### SPORTS #####'), isTrue);
    expect(separator.hasMatch('FR| TF1'), isFalse);
    expect(accountInformation.hasMatch('Account Information - Expiry'), isTrue);
    expect(accountInformation.hasMatch('Acont Information'), isTrue);
  });

  group('smartCase', () {
    test('writes names in capitals in mixed case', () {
      expect(smartCase('CANAL+ SPORT', french: true), 'Canal+ Sport');
      expect(smartCase('RMC SPORT 1', french: true), 'RMC Sport 1');
      expect(
        smartCase('HISTOIRE ET CIVILISATIONS', french: true),
        'Histoire et Civilisations',
      );
      expect(smartCase('CANAL-PLUS FAMILY', french: true), 'Canal-Plus Family');
    });

    test('gives French words their accents in French only', () {
      expect(smartCase("L'EQUIPE LIVE 1", french: true), "L'Équipe Live 1");
      expect(smartCase('TELE LOISIRS', french: true), 'Télé Loisirs');
      expect(smartCase('TELE LOISIRS', french: false), 'Tele Loisirs');
    });

    test('keeps names that are not all in capitals', () {
      expect(smartCase('Already Mixed', french: true), 'Already Mixed');
      expect(smartCase('TF1', french: true), 'TF1');
      expect(smartCase('ΣΚΑΪ ΣΕΙΡΕΣ', french: false), 'ΣΚΑΪ ΣΕΙΡΕΣ');
      expect(
        smartCase('TELEKOM FUßBALL 1', french: false),
        'TELEKOM FUßBALL 1',
      );
    });

    test('writes a few brands their own way', () {
      expect(smartCase('BEIN SPORTS MAX4', french: true), 'beIN SPORTS MAX 4');
      expect(brandCase('Bein-Sport Extra2'), 'beIN SPORTS EXTRA 2');
    });
  });

  group('genres', () {
    test('genreOfName reads the words of a name', () {
      expect(genreOfName('Discovery Science'), ChannelGenre.documentaries);
      expect(genreOfName('Sky Sports News'), ChannelGenre.sports);
      expect(genreOfName('Zouk'), null);
    });

    test('eventBrand names the brand of an event channel', () {
      expect(eventBrand('Ligue 1+ 03', french: true), 'Ligue 1+');
      expect(eventBrand('SETANTA EVENT 03', french: false), 'Setanta Event');
      expect(eventBrand('12', french: false), '');
    });

    test('the brands of other genres', () {
      expect(
        sportsBrand('bein sports 1'),
        const ChannelSubgroup.brand('beIN SPORTS'),
      );
      expect(sportsBrand('sky sport 1'), null);
      expect(
        otherBrand(ChannelGenre.other, 'rede vida'),
        const ChannelSubgroup.named(SubgroupName.religious),
      );
      expect(otherBrand(ChannelGenre.movies, 'rede vida'), null);
      expect(
        nonStopBrand('box office 1'),
        const ChannelSubgroup.brand('Canal+ Box Office'),
      );
      expect(nonStopBrand('friends'), null);
    });
  });
}
