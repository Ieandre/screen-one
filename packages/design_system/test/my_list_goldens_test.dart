import 'dart:io';

import 'package:alchemist/alchemist.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

import 'helpers.dart';

/// Reference images of « Ma liste » (`MaListe.dc.html` and its variants):
/// made and compared under Linux only, in the CI
/// (`flutter_test_config.dart`).
Future<void> main() async {
  if (!Platform.isLinux) {
    test('reference images of « Ma liste »', () {}, skip: 'Linux');
    return;
  }

  await goldenTest(
    '« Ma liste »',
    fileName: 'my_list',
    builder: () => GoldenTestGroup(
      columns: 1,
      children: [
        GoldenTestScenario(
          name: 'a few titles, the first one open',
          child: _Screen(
            title: 'Ma liste',
            body: MyListFile(
              posters: [
                _poster(0, progress: 0.4),
                _poster(1, part: 1),
                _poster(2, part: 1, image: null),
                _poster(3, part: 2, watched: true),
              ],
              partNames: const {0: 'À continuer', 1: 'À voir', 2: 'Déjà vus'},
              selected: 0,
              ringed: true,
              sheet: const MyListSheet.file(
                title: 'Dune : Troisième partie',
                rating: '8,5',
                info: '2026 · 2 h 52',
                genres: 'Science-fiction, Aventure',
                overview: _overview,
                progress: 0.4,
                progressLabel: 'Il reste 1 h 12',
              ),
              buttons: _buttons(label: 'Reprendre'),
            ),
          ),
        ),
        GoldenTestScenario(
          name: 'many titles, one of the second line selected',
          child: _Screen(
            title: 'Ma liste',
            body: MyListWall(
              posters: [
                for (var number = 0; number < 24; number++)
                  _poster(
                    number,
                    progress: number < 3 ? 0.5 : null,
                    image: number == 5 ? null : const TestPicture(),
                    watched: number > 14,
                  ),
              ],
              columns: 6,
              selected: 8,
              ringed: true,
              sheetId: 8,
              sheet: const MyListSheet.wall(
                title: 'Les Voisins',
                rating: '7,2',
                info: '2025 · 3 saisons',
                genres: 'Comédie, Drame',
                overview: _overview,
                progress: 0.7,
                progressLabel: 'S3 · É2 · Il reste 41 min',
              ),
              buttons: _buttons(label: 'Reprendre', detail: 'S3 · É2'),
            ),
          ),
        ),
        GoldenTestScenario(
          name: 'empty',
          child: const _Screen(
            body: MyListEmpty(
              title: 'Ma liste est vide',
              text: 'Ajoutez un film ou une série avec + sur sa fiche.',
              posters: [TestPicture(), TestPicture(), TestPicture()],
              button: PrimaryButton(
                label: 'Voir les films',
                icon: null,
                selected: true,
                onPressed: _none,
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

void _none() {}

const _overview =
    'Une rue, des voisins, et un secret que tout le monde garde. Quand une '
    'famille emménage au numéro sept, chacun se demande ce qu’elle sait, et '
    'les portes se ferment une à une. Il faudra tout un hiver pour les '
    'rouvrir, et quelques vérités que personne ne voulait entendre.';

MyListPoster _poster(
  int number, {
  int part = 0,
  double? progress,
  bool watched = false,
  ImageProvider? image = const TestPicture(),
}) => MyListPoster(
  id: number,
  title: 'Le film numéro $number',
  image: image,
  detail: '2026 · Film',
  progress: progress,
  part: part,
  watched: watched,
  onPressed: _none,
);

Widget _buttons({required String label, String? detail}) => Row(
  spacing: MyListMetrics.buttonGap,
  children: [
    if (detail == null)
      PrimaryButton(label: label, selected: false, onPressed: _none)
    else
      PrimaryButton.detailed(
        label: label,
        detail: detail,
        selected: false,
        onPressed: _none,
      ),
    const RoundButton(
      icon: ScreenOneIcons.check,
      label: 'Retirer',
      selected: false,
      onPressed: _none,
    ),
  ],
);

/// The screen of the TV, with the tabs of « Ma liste » when it has a
/// [title].
class _Screen extends StatelessWidget {
  const new({required this.body, this.title});

  final String? title;
  final Widget body;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 1920,
    height: 1080,
    child: MyListLayout(
      title: title,
      tabs: [
        if (title != null)
          for (final (index, label) in ['Tout', 'Films', 'Séries'].indexed)
            ChoiceTab(
              label: label,
              current: index == 0,
              selected: false,
              onPressed: _none,
            ),
      ],
      body: body,
    ),
  );
}
