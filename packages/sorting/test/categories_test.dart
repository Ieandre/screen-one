import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_sorting/src/categories.dart';
import 'package:test/test.dart';

void main() {
  group('readCategory', () {
    test('reads the country and the genre', () {
      final sports = readCategory('EU | FRANCE SPORTS ');
      expect((sports.country, sports.genre), ('FR', ChannelGenre.sports));
      final greek = readCategory('EU | GREECE ΓΕΝΙΚΑ');
      expect((greek.country, greek.genre), ('GR', ChannelGenre.general));
      final quebec = readCategory('AM | CANADA FRANÇAIS');
      expect((quebec.country, quebec.genre), ('QC', ChannelGenre.general));
      final tamil = readCategory('AS | INDIA TAMIL');
      expect((tamil.country, tamil.genre), ('IN', null));
    });

    test('reads Ukraine, not the United Kingdom', () {
      expect(readCategory('EU | UKRAINE ').country, 'UA');
      expect(readCategory('EU | UK GENERAL ').country, 'GB');
    });

    test('falls back on the region of the prefix', () {
      final arab = readCategory('AR | KIDS');
      expect(
        (arab.country, arab.genre),
        (Regions.arabWorld, ChannelGenre.kids),
      );
      expect(readCategory('AF | NOLLYWOOD').country, Regions.africa);
      expect(readCategory('ZZ | NOWHERE').country, Regions.international);
    });

    test('reads the VIP categories', () {
      final uefa = readCategory('VIP | UEFA PPV');
      expect(uefa.country, Regions.international);
      expect(uefa.genre, ChannelGenre.events);
      expect(uefa.subgroup, const ChannelSubgroup.brand('UEFA'));
      expect(uefa.eventLike, isTrue);
      expect(readCategory('VIP | SHAHID').country, Regions.arabWorld);
      final christmas = readCategory('VIP | CHRISTMAS');
      expect(christmas.genre, ChannelGenre.other);
      expect(
        christmas.subgroup,
        const ChannelSubgroup.named(SubgroupName.christmas),
      );
    });

    test('puts channels of no country and no genre in sports', () {
      expect(readCategory('VIP | FIFA PLUS').genre, ChannelGenre.sports);
      expect(readCategory('NOTHING').genre, ChannelGenre.sports);
    });

    test('reads the channels that loop, by language', () {
      final french = readCategory('24/7 | FRENCH');
      expect((french.country, french.genre), ('FR', ChannelGenre.nonStop));
      expect(readCategory('24/7 | KLINGON').country, Regions.international);
    });

    test('reads the adult and junk categories', () {
      expect(readCategory('XX | ADULTS').genre, ChannelGenre.adult);
      expect(readCategory('Account Information').junk, isTrue);
      expect(readCategory('EU | FRANCE SPORTS').junk, isFalse);
    });
  });

  test('continents gives the continent of every country and region', () {
    expect(continents['FR'], Continent.europe);
    expect(continents['QC'], Continent.americas);
    expect(continents[Regions.arabWorld], Continent.arabWorld);
    expect(continents[Regions.africa], Continent.africa);
    expect(continents[Regions.international], Continent.international);
  });
}
