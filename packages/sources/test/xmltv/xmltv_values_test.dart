import 'package:screen_one_sources/src/xmltv/xmltv_values.dart';
import 'package:test/test.dart';

void main() {
  group('readXmltvTime', () {
    test('reads a time with its time zone, as UTC', () {
      expect(
        readXmltvTime('20261209214700 +0100'),
        DateTime.utc(2026, 12, 9, 20, 47),
      );
      expect(
        readXmltvTime('20261209214730 -0500'),
        DateTime.utc(2026, 12, 10, 2, 47, 30),
      );
      expect(
        readXmltvTime('20261209214700+01:00'),
        DateTime.utc(2026, 12, 9, 20, 47),
      );
    });

    test('reads a time without seconds or time zone as UTC', () {
      expect(readXmltvTime('202612092147'), DateTime.utc(2026, 12, 9, 21, 47));
      expect(
        readXmltvTime(' 20261209214700 Z '),
        DateTime.utc(2026, 12, 9, 21, 47),
      );
      expect(
        readXmltvTime('20261209214700 utc'),
        DateTime.utc(2026, 12, 9, 21, 47),
      );
    });

    test('refuses what is not a valid time', () {
      for (final text in [
        '',
        'tonight',
        '20261209',
        '20260230120000 +0000',
        '20261209246000 +0000',
        '20261209214700 +1500',
        '20261209214700 +0160',
        '20261209214700 CET',
      ]) {
        expect(readXmltvTime(text), isNull, reason: text);
      }
    });
  });

  group('readEpisode', () {
    test('counts xmltv_ns values from 0', () {
      expect(readEpisode('0.4.0/1', 'xmltv_ns'), (1, 5));
      expect(readEpisode('2/3 . 9/10 . ', 'xmltv_ns'), (3, 10));
      expect(readEpisode(' . 4 . ', 'xmltv_ns'), (null, 5));
      expect(readEpisode('-1.x', 'xmltv_ns'), (null, null));
      expect(readEpisode('3', 'xmltv_ns'), (4, null));
    });

    test('reads the ways an episode is shown', () {
      expect(readEpisode('S01E05', 'onscreen'), (1, 5));
      expect(readEpisode('S1 E5', null), (1, 5));
      expect(readEpisode('s02 ep. 7', null), (2, 7));
      expect(readEpisode('S3 Episode 12', null), (3, 12));
      expect(readEpisode('1x05', null), (1, 5));
      expect(readEpisode('E12', null), (null, 12));
      expect(readEpisode('Episode 3', null), (null, 3));
      expect(readEpisode('Pilot', null), (null, null));
    });
  });

  test('readYear reads the year of a date', () {
    expect(readYear('2021'), 2021);
    expect(readYear('20210512'), 2021);
    expect(readYear('0099'), isNull);
    expect(readYear('soon'), isNull);
  });

  test('readWebAddress accepts only web addresses', () {
    expect(
      readWebAddress(' https://img.example.net/a.jpg '),
      Uri.parse('https://img.example.net/a.jpg'),
    );
    expect(readWebAddress('ftp://img.example.net/a.jpg'), isNull);
    expect(readWebAddress('/a.jpg'), isNull);
    expect(readWebAddress(null), isNull);
  });
}
