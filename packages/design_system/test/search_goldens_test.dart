import 'dart:io';

import 'package:alchemist/alchemist.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

import 'helpers.dart';

/// Reference images of the search (`Recherche.dc.html`): made and compared
/// under Linux only, in the CI (`flutter_test_config.dart`).
Future<void> main() async {
  if (!Platform.isLinux) {
    test('reference images of the search', () {}, skip: 'Linux');
    return;
  }

  await goldenTest(
    'the search',
    fileName: 'search',
    builder: () => GoldenTestGroup(
      columns: 1,
      children: [
        GoldenTestScenario(
          name: 'before typing, a key selected',
          child: _Screen(
            field: '',
            selectedKey: 3,
            rows: [
              SearchRow(
                title: 'Recherches récentes',
                kind: SearchRowKind.text,
                count: 3,
                item: (context, index, selected) => SearchPill(
                  const ['dune', 'breaking bad', 'tf1'][index],
                  recent: true,
                  selected: selected,
                  onPressed: _none,
                ),
              ),
              _posters('Tendances'),
            ],
          ),
        ),
        GoldenTestScenario(
          name: 'the device listens',
          child: _Screen(
            field: 'Le port',
            voice: true,
            rows: [_posters('Tendances')],
          ),
        ),
        GoldenTestScenario(
          name: 'results, a channel selected',
          child: _Screen(
            field: 'canal',
            row: 1,
            rows: [
              _posters('Films'),
              SearchRow(
                title: 'Chaînes',
                kind: SearchRowKind.card,
                count: 3,
                item: (context, index, selected) => SearchChannelCard(
                  name: const ['Canal Mer', 'Canal Nord', 'Canal Sud'][index],
                  line: const ['Canal Mer', 'Canal Nord', 'Canal Sud'][index],
                  detail: const [
                    'Le journal',
                    'Brésil · Programme non communiqué',
                    'Le grand match',
                  ][index],
                  number: index == 0 ? 4 : null,
                  progress: index == 2 ? null : 0.4,
                  selected: selected,
                  onPressed: _none,
                ),
              ),
              SearchRow(
                title: 'Acteurs et réalisateurs',
                kind: SearchRowKind.person,
                count: 2,
                item: (context, index, selected) => SearchPersonCard(
                  name: const ['Maren Ostby', 'Tor Lund'][index],
                  role: const ['Actrice', 'Réalisateur et acteur'][index],
                  photo: index == 0 ? _photo : null,
                  selected: selected,
                  onPressed: _none,
                ),
              ),
              SearchRow(
                title: 'Pays et régions',
                kind: SearchRowKind.text,
                count: 1,
                item: (context, index, selected) =>
                    SearchPill('Canada', selected: selected, onPressed: _none),
              ),
            ],
          ),
        ),
        GoldenTestScenario(
          name: 'the page of a person',
          child: _Screen(
            field: 'ostby',
            row: 0,
            person: const SearchPersonHeader(
              name: 'Maren Ostby',
              role: 'Actrice',
              photo: _photo,
            ),
            rows: [_posters('Films')],
          ),
        ),
        GoldenTestScenario(
          name: 'no result',
          child: const _Screen(
            field: 'zzzz',
            selectedKey: SearchKeyboard.erase,
            rows: [],
            empty: 'Aucun résultat pour « zzzz ».',
          ),
        ),
      ],
    ),
  );
}

void _none() {}

/// The voice, while the device listens.
const _voice = AlwaysStoppedAnimation<double>(0.5);

const _poster = TestPicture();
const _photo = TestPicture(width: 240, height: 360);

SearchRow _posters(String title) => SearchRow(
  title: title,
  kind: SearchRowKind.poster,
  count: 6,
  item: (context, index, selected) => Poster(
    title: 'Le Port de verre $index',
    image: _poster,
    rating: '7,4',
    detail: '2026',
    selected: selected,
    onPressed: _none,
  ),
);

/// The search, on the screen of the TV: the keyboard and [rows], with [row]
/// selected when given, else the key [selectedKey]; with [voice], the
/// microphone, while the device listens.
class _Screen extends StatelessWidget {
  const new({
    required this.field,
    required this.rows,
    this.row,
    this.selectedKey,
    this.person,
    this.empty,
    this.voice = false,
  });

  final String field;
  final List<SearchRow> rows;
  final int? row;
  final int? selectedKey;
  final Widget? person;
  final String? empty;
  final bool voice;

  @override
  Widget build(BuildContext context) {
    final empty = this.empty;
    return Effects(
      // The caret does not blink: the image is the same each time.
      level: EffectsLevel.light,
      child: SizedBox(
        width: 1920,
        height: 1080,
        child: SearchLayout(
          background: const AmbientBackground(image: null, clearRight: true),
          logo: const ScreenOneLogo.small('Screen One'),
          field: SearchQueryBar(
            query: field,
            placeholder: 'Film, série, chaîne ou programme',
            voice: voice
                ? const SearchVoiceButton(
                    label: 'Rechercher par la voix',
                    level: _voice,
                    selected: true,
                    onPressed: _none,
                  )
                : null,
          ),
          keyboard: SearchKeyboard(
            selected: row == null ? selectedKey : null,
            onPressed: (_) {},
            spaceLabel: 'Espace',
            eraseLabel: 'Effacer',
          ),
          person: person,
          results: SearchRows(
            rows: rows,
            selected: row ?? 0,
            active: row != null,
          ),
          empty: empty == null
              ? null
              : Text(empty, style: ScreenOneSearchText.noResult),
        ),
      ),
    );
  }
}
