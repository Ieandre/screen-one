import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_sources/screen_one_sources.dart';
import 'package:test/test.dart';

/// Reads every line of [playlist].
(List<PlaylistEntry>, M3uReader) read(String playlist) {
  final reader = M3uReader();
  final entries = [
    for (final line in playlist.split('\n')) ?reader.addLine(line),
  ];
  reader.close();
  return (entries, reader);
}

void main() {
  test('tells a movie by its file, even before a slash', () {
    final reader = M3uReader()..addLine('#EXTINF:-1,Dune');
    expect(
      reader.addLine('http://tv.example.net/a/5.MKV/')!.kind,
      CatalogKind.movie,
    );
  });

  test('reads attributes without quotes, and leaves out broken ones', () {
    final reader = M3uReader()
      ..addLine('#EXTINF:-1 =x tvg-id = c1 tvg-chno=7 group-title="TNT,TF1');
    final entry = reader.addLine('http://tv.example.net/1.ts')!;
    expect((entry.guideId, entry.number, entry.group), ('c1', 7, null));
  });

  test('reads a full entry', () {
    final (entries, _) = read('''
#EXTM3U
#EXTINF:-1 tvg-id="TF1.fr" tvg-name="TF1" tvg-logo="https://img.example.net/tf1.png" tvg-chno="1" group-title="FR| GENERAL" catchup="xc" catchup-days="7",FR| TF1 FHD
http://tv.example.net:8080/live/alice/s3cret/101.ts
''');

    expect(entries, [
      PlaylistEntry(
        name: 'FR| TF1 FHD',
        url: Uri.parse('http://tv.example.net:8080/live/alice/s3cret/101.ts'),
        kind: CatalogKind.live,
        group: 'FR| GENERAL',
        logo: Uri.parse('https://img.example.net/tf1.png'),
        guideId: 'TF1.fr',
        guideName: 'TF1',
        number: 1,
        archiveDays: 7,
      ),
    ]);
  });

  test('keeps commas inside quotes and in the title', () {
    final (entries, _) = read('''
#EXTINF:0 group-title="Movies, 2024",Mission: Impossible, Dead Reckoning
http://tv.example.net/movie/a/b/5.mkv
''');

    expect(entries.single.group, 'Movies, 2024');
    expect(entries.single.name, 'Mission: Impossible, Dead Reckoning');
  });

  test('reads attributes in single quotes, without quotes, in any case', () {
    final (entries, _) = read('''
#EXTINF:-1 TVG-ID='arte.fr' tvg-chno=7 Group-Title="Docs",Arte
http://tv.example.net/arte.m3u8
''');

    expect(entries.single.guideId, 'arte.fr');
    expect(entries.single.number, 7);
    expect(entries.single.group, 'Docs');
  });

  test('names an entry without a title after tvg-name, then its address', () {
    final (entries, _) = read('''
#EXTINF:-1 tvg-name="France 2",
http://tv.example.net/fr2.m3u8
#EXTINF:-1 tvg-name="France 3"
http://tv.example.net/fr3.m3u8
http://tv.example.net/chaines/La%20Une.ts
''');

    expect(entries.map((e) => e.name), ['France 2', 'France 3', 'La Une.ts']);
  });

  test('takes the category of #EXTGRP when there is no group-title', () {
    final (entries, _) = read('''
#EXTINF:-1,Euronews
#EXTGRP:News
http://tv.example.net/euronews.m3u8
#EXTINF:-1 group-title="Info",BFM
#EXTGRP:News
http://tv.example.net/bfm.m3u8
''');

    expect(entries.map((e) => e.group), ['News', 'Info']);
  });

  test('reads the headers of #EXTVLCOPT, #EXTHTTP and after a |', () {
    final (entries, _) = read(r'''
#EXTINF:-1,A
#EXTVLCOPT:http-user-agent=VLC/3.0.21
#EXTVLCOPT:http-referrer=https://site.example.net/
#EXTVLCOPT:network-caching=1000
http://tv.example.net/a.m3u8
#EXTINF:-1,B
#EXTHTTP:{"User-Agent":"Kodi/21","cookie":"session=\"abc\""}
http://tv.example.net/b.m3u8
#EXTINF:-1,C
http://tv.example.net/c.m3u8|User-Agent=Mozilla%2F5.0&Referer=https://site.example.net/&X-Other=1
''');

    expect(entries.map((e) => e.headers), [
      {'User-Agent': 'VLC/3.0.21', 'Referer': 'https://site.example.net/'},
      {'User-Agent': 'Kodi/21', 'Cookie': 'session="abc"'},
      {'User-Agent': 'Mozilla/5.0', 'Referer': 'https://site.example.net/'},
    ]);
    expect(entries.last.url, Uri.parse('http://tv.example.net/c.m3u8'));
  });

  test('forgets the attributes of an entry once it is read', () {
    final (entries, _) = read('''
#EXTINF:-1 tvg-id="a" group-title="G",A
#EXTVLCOPT:http-user-agent=VLC
http://tv.example.net/a.ts
http://tv.example.net/b.ts
''');

    expect(entries.last.name, 'b.ts');
    expect(entries.last.guideId, isNull);
    expect(entries.last.group, isNull);
    expect(entries.last.headers, isEmpty);
  });

  test('guesses channels, movies and series from the address', () {
    final (entries, _) = read('''
http://tv.example.net/live/a/b/1.ts
http://tv.example.net/movie/a/b/2.mkv
http://tv.example.net/series/a/b/3.mp4
http://tv.example.net/vod/film.MP4
http://tv.example.net/movies/4
http://tv.example.net/hls/channel.m3u8
''');

    expect(entries.map((e) => e.kind), [
      CatalogKind.live,
      CatalogKind.movie,
      CatalogKind.series,
      CatalogKind.movie,
      CatalogKind.movie,
      CatalogKind.live,
    ]);
  });

  test('reads the archive from timeshift, and ignores odd values', () {
    final (entries, _) = read('''
#EXTINF:-1 timeshift="3",A
http://tv.example.net/a.ts
#EXTINF:-1 catchup-days="-2",B
http://tv.example.net/b.ts
#EXTINF:-1 catchup-days="many",C
http://tv.example.net/c.ts
''');

    expect(entries.map((e) => e.archiveDays), [3, 0, 0]);
  });

  test('accepts other streaming protocols', () {
    final (entries, _) = read('''
rtmp://live.example.net/app/stream
udp://@239.0.0.1:1234
''');

    expect(entries.map((e) => e.url.scheme), ['rtmp', 'udp']);
  });

  test('skips and counts lines that are not addresses', () {
    final (entries, reader) = read('''
#EXTM3U
#EXTINF:-1,Broken
not an address
#EXTINF:-1,Fine
http://tv.example.net/ok.ts
''');

    expect(entries.map((e) => e.name), ['Fine']);
    expect(reader.skipped, 1);
  });

  test('keeps broken escapes in a name as they are', () {
    final (entries, _) = read('''
http://tv.example.net/100%25%20sport.ts
http://tv.example.net/50%-off.ts
http://tv.example.net/bad%C3%28.ts
''');

    expect(entries.map((e) => e.name), [
      '100% sport.ts',
      '50%-off.ts',
      'bad%C3%28.ts',
    ]);
  });

  test('reads the TV guide links of the header', () {
    final (_, reader) = read('''
#EXTM3U url-tvg="http://epg.example.net/a.xml,http://epg.example.net/b.xml.gz" x-tvg-url="http://epg.example.net/a.xml"
''');

    expect(reader.guideUrls, [
      Uri.parse('http://epg.example.net/a.xml'),
      Uri.parse('http://epg.example.net/b.xml.gz'),
    ]);
  });

  test('accepts a byte order mark, Windows line ends and lower case', () {
    final (entries, _) = read(
      '﻿#EXTM3U\r\n#extinf:-1,Arte\r\nhttp://tv.example.net/arte.ts\r\n',
    );

    expect(entries.single.name, 'Arte');
  });

  test('reads empty data and a header alone as an empty playlist', () {
    expect(read('').$1, isEmpty);
    expect(read('#EXTM3U\n').$1, isEmpty);
  });

  test('refuses an HTML page or JSON', () {
    expect(
      () => read('<html><body>Forbidden</body></html>'),
      throwsA(isA<FormatException>()),
    );
    expect(() => read('{"error":"expired"}'), throwsA(isA<FormatException>()));
  });

  test('refuses a text that has neither header nor entries', () {
    expect(
      () => read('Your subscription has expired.'),
      throwsA(isA<FormatException>()),
    );
  });
}
