import 'package:screen_one_core/screen_one_core.dart';

// Every value below is invented for the tests.

/// Monday 7 December 2026 at [hour]:[minute], UTC.
DateTime monday(int hour, [int minute = 0]) =>
    DateTime.utc(2026, 12, 7, hour, minute);

/// A program of [channelId] from [start], until [end] when given.
GuideProgram program(
  String channelId,
  DateTime start,
  String title, {
  DateTime? end,
}) => GuideProgram(channelId: channelId, start: start, end: end, title: title);

/// The guide of most tests: two channels, then their evening.
final guide = <GuideItem>[
  GuideChannel(
    id: 'TF1.fr',
    names: const ['TF1', 'TF1 HD'],
    logo: Uri.parse('http://img.example.net/tf1.png'),
  ),
  const GuideChannel(id: 'France2.fr', names: ['France 2']),
  GuideProgram(
    channelId: 'TF1.fr',
    start: monday(19),
    end: monday(20),
    title: 'Le journal',
    subtitle: 'Édition du soir',
    description: "L'actualité du jour.",
    categories: const ['Information', 'Journal'],
    rating: '-10',
    isNew: true,
    image: Uri.parse('http://img.example.net/journal.jpg'),
  ),
  program('TF1.fr', monday(20), 'Météo', end: monday(20, 10)),
  // No end: it ends when the next one starts.
  GuideProgram(
    channelId: 'TF1.fr',
    start: monday(20, 10),
    title: 'Les Revenants',
    season: 2,
    episode: 4,
    year: 2015,
  ),
  program('TF1.fr', monday(22), 'Grand reportage', end: monday(23)),
  program('TF1.fr', monday(23), 'Dernière minute'),
  program('France2.fr', monday(20), 'Le 20 heures', end: monday(20, 45)),
  program('France2.fr', monday(21), 'Envoyé spécial', end: monday(23)),
];

/// [items] as a stream, as a guide client gives them.
Stream<GuideItem> streamOf(Iterable<GuideItem> items) =>
    Stream.fromIterable(items);
