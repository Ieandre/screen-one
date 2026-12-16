import 'dart:io';

import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_sorting/src/data/house_channels.dart';
import 'package:test/test.dart';

/// The dictionary and the sorting of the prototype, from the package.
const _prototype = '../../outils/rangement';

/// The genres of the prototype's dictionary, by their name there.
const _genres = <String, ChannelGenre>{
  'gen': ChannelGenre.general,
  'info': ChannelGenre.news,
  'sport': ChannelGenre.sports,
  'cine': ChannelGenre.movies,
  'series': ChannelGenre.series,
  'kids': ChannelGenre.kids,
  'docs': ChannelGenre.documentaries,
  'music': ChannelGenre.music,
  'ent': ChannelGenre.entertainment,
  'reg': ChannelGenre.regional,
  'h24': ChannelGenre.nonStop,
  'other': ChannelGenre.other,
};

/// An entry of the dictionary, as one line to compare.
String _line(String country, ChannelGenre genre, String name, Object? number) =>
    '$country ${genre.name} $name #${number ?? ''}';

void main() {
  test('the TNT numbers its 25 channels, once each', () {
    final tnt = countryNumbering('FR');

    expect(
      [for (final channel in tnt) channel.number],
      [for (var number = 1; number <= 25; number++) number],
    );
    expect(tnt.first.name, 'TF1');
    expect(tnt.last.name, 'RMC Life');
  });

  test('numbers the main channels of other countries', () {
    expect(
      [for (final channel in countryNumbering('GB').take(6)) channel.name],
      ['BBC One', 'BBC Two', 'ITV1', 'Channel 4', 'Channel 5', 'ITV2'],
    );
    expect(countryNumbering('IT'), hasLength(9));
    expect(countryNumbering('QC').first.name, 'ICI Radio-Canada Télé');
  });

  test('numbers nothing in a country without a numbering', () {
    expect(countryNumbering('BE'), isEmpty);
    expect(countryNumbering('XX'), isEmpty);
  });

  test('gives each number of a country to one channel', () {
    for (final country in {for (final c in houseChannels) c.country}) {
      final numbers = [
        for (final channel in countryNumbering(country)) channel.number,
      ];

      expect(numbers.toSet(), hasLength(numbers.length), reason: country);
    }
  });

  test('suggests channels that the dictionary knows, and does not number', () {
    for (final MapEntry(key: country, value: names)
        in myChannelsSuggestions.entries) {
      final known = {
        for (final channel in houseChannels)
          if (channel.country == country && channel.number == null)
            channel.name,
      };

      expect(known.containsAll(names), isTrue, reason: country);
      expect(names.toSet(), hasLength(names.length), reason: country);
      expect(names.length, lessThanOrEqualTo(12), reason: country);
    }
  });

  test('is the dictionary of the prototype, entry for entry', () {
    final expected = <String>[];
    (String, String)? section;
    for (final raw in File('$_prototype/dictionnaire.txt').readAsLinesSync()) {
      final line = raw.trim();
      if (line.isEmpty || line.startsWith('#')) continue;
      if (line.startsWith('[')) {
        final [country, genre] = line.substring(1, line.length - 1).split(' ');
        section = (country, genre);
        continue;
      }
      final bar = line.indexOf('|');
      final name = (bar < 0 ? line : line.substring(0, bar)).trim();
      final tokens = bar < 0
          ? const <String>[]
          : line.substring(bar + 1).trim().split(RegExp(r'\s+'));
      if (tokens.contains('-dict')) continue;
      final number = tokens
          .where((token) => token.startsWith('#'))
          .map((token) => token.substring(1))
          .firstOrNull;
      final (country, genre) = section!;
      expect(_genres, contains(genre), reason: line);
      expect(number == null || int.tryParse(number) != null, isTrue);
      expect(name, isNotEmpty, reason: line);
      expected.add(_line(country, _genres[genre]!, name, number));
    }

    expect([
      for (final channel in houseChannels)
        _line(channel.country, channel.genre, channel.name, channel.number),
    ], expected);
  });

  test('knows the spellings of the prototype, country by country', () {
    final source = File('$_prototype/rangement.py').readAsStringSync();
    final start = source.indexOf('ALIASES = {');
    final end = source.indexOf('\n}\n', start);
    final countryPattern = RegExp(r'"([A-Z]{2,3})": \{([^}]*)\}');
    final pairPattern = RegExp('"([^"]+)": "([^"]*)"');
    final expected = {
      for (final country in countryPattern.allMatches(
        source.substring(start, end),
      ))
        country[1]!: {
          for (final pair in pairPattern.allMatches(country[2]!))
            pair[1]!: pair[2]!,
        },
    };

    expect(expected, isNotEmpty);
    expect(houseAliases, expected);
  });
}
