import 'dart:io';

import 'package:alchemist/alchemist.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

import 'helpers.dart';

/// Reference images of the grids of posters (`Catalogue.dc.html`): made and
/// compared under Linux only, in the CI (`flutter_test_config.dart`).
Future<void> main() async {
  if (!Platform.isLinux) {
    test('reference images of the grids of posters', () {}, skip: 'Linux');
    return;
  }

  await goldenTest(
    'a grid of posters',
    fileName: 'poster_grid',
    builder: () => GoldenTestGroup(
      columns: 1,
      children: [
        GoldenTestScenario(
          name: 'a genre sorted « Populaires », a poster selected',
          child: _Screen(
            PosterGrid(
              title: 'Action',
              tabs: [
                for (final (index, label) in [
                  'Populaires',
                  'Récents',
                  'Mieux notés',
                  'A à Z',
                ].indexed)
                  ChoiceTab(
                    label: label,
                    current: index == 0,
                    selected: false,
                    onPressed: _none,
                  ),
              ],
              count: _titles.length,
              selected: 1,
              keyOf: (index) => index,
              poster: (context, index, selected) => Poster(
                title: _titles[index],
                image: _poster,
                rating: '7,9',
                detail: '2026',
                selected: selected,
                inGrid: true,
                onPressed: _none,
              ),
            ),
          ),
        ),
        GoldenTestScenario(
          name: '« Ma liste », empty, a tab selected',
          child: const _Screen(
            PosterGrid(
              title: 'Ma liste',
              tabs: [
                ChoiceTab(
                  label: 'Tout',
                  current: true,
                  selected: true,
                  onPressed: _none,
                ),
              ],
              count: 0,
              selected: null,
              poster: _noPoster,
              keyOf: _noKey,
              empty: EmptyGrid(
                title: 'Ma liste est vide',
                text: 'Ajoutez un film ou une série avec + sur sa fiche.',
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

void _none() {}

Widget _noPoster(BuildContext context, int index, bool selected) =>
    const SizedBox.shrink();

Object _noKey(int index) => index;

const _poster = TestPicture();

const _titles = [
  'L’Odyssée',
  'Hunger Games : Lever de soleil sur la moisson',
  'Street Fighter',
  'Hope',
  'Inception',
  'Iron Man',
  'Heat',
  'Gladiator',
  'Dune',
  'Mad Max',
  'Top Gun',
];

/// The screen of the TV.
class _Screen extends StatelessWidget {
  const new(this.child);

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      SizedBox(width: 1920, height: 1080, child: child);
}
