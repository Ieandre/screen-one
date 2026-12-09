import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_sources/screen_one_sources.dart';
import 'package:test/test.dart';
import 'package:xml/xml_events.dart';

// The window kept in these tests: 8 to 12 December 2026, in UTC.
final _from = DateTime.utc(2026, 12, 8);
final _until = DateTime.utc(2026, 12, 12);

/// Reads [guide] whole, and returns what it gives.
(List<GuideItem>, XmltvReader) read(
  String guide, {
  bool Function(String channelId)? keepChannel,
}) {
  final reader = XmltvReader(
    from: _from,
    until: _until,
    keepChannel: keepChannel,
  );
  final items = reader.add(parseEvents(guide).toList());
  reader.close();
  return (items, reader);
}

/// A guide made of [body].
String tv(String body) =>
    '''
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE tv SYSTEM "xmltv.dtd">
<tv generator-info-name="test">
$body
</tv>
''';

/// A program of channel `c1` from [start] to [stop], titled [title].
String programme(String start, String stop, [String title = 'News']) =>
    '<programme channel="c1" start="$start +0000" stop="$stop +0000">'
    ' <title>$title</title> </programme>';

List<String> titles(List<GuideItem> items) => [
  for (final item in items)
    if (item is GuideProgram) item.title,
];

void main() {
  test('reads a channel', () {
    final (items, _) = read(
      tv('''
<channel id="France2.fr">
  <display-name lang="fr">France 2</display-name>
  <display-name>France 2 HD</display-name>
  <display-name>France 2</display-name>
  <icon src="https://img.example.net/france2.png"/>
  <icon src="https://img.example.net/other.png"/>
  <url>https://www.example.net</url>
</channel>
<channel id="Bare.fr"/>
'''),
    );

    expect(items, [
      GuideChannel(
        id: 'France2.fr',
        names: ['France 2', 'France 2 HD'],
        logo: Uri.parse('https://img.example.net/france2.png'),
      ),
      const GuideChannel(id: 'Bare.fr'),
    ]);
  });

  test('reads a full program', () {
    final (items, _) = read(
      tv('''
<programme start="20261209200000 +0100" stop="20261209213000 +0100" channel="France2.fr">
  <title lang="fr">Envoyé spécial</title>
  <title lang="en">Special Envoy</title>
  <sub-title>Les ports de l'Europe</sub-title>
  <desc lang="fr"><![CDATA[Un reportage <inédit> sur les ports.]]></desc>
  <credits><director>Jane Doe</director><actor role="Host">John Doe</actor></credits>
  <date>2026</date>
  <category lang="fr">Magazine</category>
  <category lang="fr">Reportage</category>
  <category lang="en">Magazine</category>
  <icon src="https://img.example.net/es.jpg"/>
  <episode-num system="xmltv_ns">11.4.</episode-num>
  <episode-num system="onscreen">S99E99</episode-num>
  <rating system="CSA"><value>-10</value><icon src="https://img.example.net/csa10.png"/></rating>
  <new/>
</programme>
'''),
    );

    expect(items, [
      GuideProgram(
        channelId: 'France2.fr',
        start: DateTime.utc(2026, 12, 9, 19),
        end: DateTime.utc(2026, 12, 9, 20, 30),
        title: 'Envoyé spécial',
        subtitle: "Les ports de l'Europe",
        description: 'Un reportage <inédit> sur les ports.',
        categories: ['Magazine', 'Reportage'],
        season: 12,
        episode: 5,
        year: 2026,
        rating: '-10',
        isNew: true,
        image: Uri.parse('https://img.example.net/es.jpg'),
      ),
    ]);
  });

  test('decodes entities, and reads images and first broadcasts', () {
    final (items, _) = read(
      tv('''
<programme channel="c1" start="20261209200000" stop="20261209210000">
  <title>Tom &amp; Jerry</title>
  <image type="poster">https://img.example.net/tj.jpg</image>
  <premiere>First time on TV</premiere>
</programme>
'''),
    );

    final program = items.single as GuideProgram;
    expect(program.title, 'Tom & Jerry');
    expect(program.image, Uri.parse('https://img.example.net/tj.jpg'));
    expect(program.isNew, isTrue);
  });

  test('keeps only the programs that overlap the window', () {
    final (items, _) = read(
      tv(
        [
          programme('20261207220000', '20261207230000', 'Before'),
          programme('20261207233000', '20261208003000', 'Overlaps the start'),
          programme('20261211233000', '20261212003000', 'Overlaps the end'),
          programme('20261212000000', '20261212010000', 'After'),
          programme('20261207230000', '20261208000000', 'Ends at the start'),
        ].join('\n'),
      ),
    );

    expect(titles(items), ['Overlaps the start', 'Overlaps the end']);
  });

  test('reads a program without a valid end as one without an end', () {
    final (items, _) = read(
      tv('''
<programme channel="c1" start="20261209200000 +0000"><title>A</title></programme>
<programme channel="c1" start="20261209200000 +0000" stop="20261209190000 +0000"><title>B</title></programme>
<programme channel="c1" start="20261207200000 +0000"><title>Too old</title></programme>
'''),
    );

    expect(items.map((item) => (item as GuideProgram).end), [null, null]);
  });

  test('keeps only the channels asked for, and their programs', () {
    final (items, _) = read(
      tv('''
<channel id="c1"><display-name>One</display-name></channel>
<channel id="c2"><display-name>Two</display-name></channel>
<channel id="c3"/>
${programme('20261209200000', '20261209210000', 'Kept')}
<programme channel="c2" start="20261209200000 +0000"><title>Left out</title></programme>
'''),
      keepChannel: (id) => id == 'c1',
    );

    expect(items, [
      const GuideChannel(id: 'c1', names: ['One']),
      GuideProgram(
        channelId: 'c1',
        start: DateTime.utc(2026, 12, 9, 20),
        end: DateTime.utc(2026, 12, 9, 21),
        title: 'Kept',
      ),
    ]);
  });

  test('skips and counts programs that cannot be read', () {
    final (items, reader) = read(
      tv('''
<programme start="20261209200000 +0000"><title>No channel</title></programme>
<programme channel="c1" start="tonight"><title>No start</title></programme>
<programme channel="c1" start="20261209200000 +0000"><title> </title></programme>
<programme channel="c1" start="20261209200000 +0000"/>
<channel><display-name>No id</display-name></channel>
<unknown><title>Not a program</title></unknown>
${programme('20261209200000', '20261209210000', 'Fine')}
'''),
    );

    expect(titles(items), ['Fine']);
    expect(items, hasLength(1));
    expect(reader.skipped, 4);
  });

  test('can be given the guide in several parts', () {
    final reader = XmltvReader(from: _from, until: _until);
    final events = parseEvents(
      tv(programme('20261209200000', '20261209210000')),
    ).toList();

    final items = [
      for (final event in events) ...reader.add([event]),
    ];
    reader.close();

    expect(titles(items), ['News']);
  });

  test('leaves out anything after the guide, and stray end tags', () {
    final (items, _) = read(
      '${tv(programme('20261209200000', '20261209210000'))}'
      '</extra><tv>${programme('20261209200000', '20261209210000', 'X')}</tv>',
    );

    expect(titles(items), ['News']);
  });

  test('refuses what is not an XMLTV guide', () {
    for (final text in [
      '',
      '{"error": "Expired"}',
      '<html><body>Forbidden</body></html>',
    ]) {
      expect(() => read(text), throwsA(isA<FormatException>()), reason: text);
    }
  });

  test('refuses a guide that is cut short', () {
    expect(
      () => read('<tv>${programme('20261209200000', '20261209210000')}'),
      throwsA(
        isA<FormatException>().having(
          (e) => e.message,
          'message',
          'Truncated XMLTV guide.',
        ),
      ),
    );
  });
}
