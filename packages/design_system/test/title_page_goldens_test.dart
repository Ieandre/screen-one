import 'dart:io';

import 'package:alchemist/alchemist.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

import 'helpers.dart';

/// Reference images of the page of a title (`FicheFilm.dc.html`,
/// `FicheSerie.dc.html`), part by part: made and compared under Linux only,
/// in the CI (`flutter_test_config.dart`).
Future<void> main() async {
  if (!Platform.isLinux) {
    test('reference images of the page of a title', () {}, skip: 'Linux');
    return;
  }

  await goldenTest(
    'the header of a title',
    fileName: 'title_header',
    builder: () => GoldenTestGroup(
      columns: 1,
      children: [
        GoldenTestScenario(
          name: 'movie, without a logo, resumed, Version selected',
          child: TitleHeader(
            title: 'L’Odyssée',
            tagline: 'Défiez les dieux.',
            info: const TitleInfoLine(
              info: '2026 · Aventure, Action · 2 h 52',
              certification: '12+',
              badges: ['4K', 'HDR', 'VF'],
            ),
            ratings: const [
              (brand: RatingBrand.imdb, name: 'IMDb', score: '8,3'),
              (
                brand: RatingBrand.freshTomato,
                name: 'Rotten Tomatoes',
                score: '94 %',
              ),
              (brand: RatingBrand.metacritic, name: 'Metacritic', score: '88'),
              (brand: RatingBrand.tmdb, name: 'TMDB', score: '8,0'),
            ],
            overview:
                'Après la guerre de Troie, Ulysse entreprend un long et '
                'périlleux voyage pour regagner Ithaque, où l’attendent sa '
                'femme Pénélope et son fils Télémaque.',
            buttons: _buttons(resume: true, selected: 1),
          ),
        ),
        GoldenTestScenario(
          name: 'series, with a logo, Lecture selected',
          child: TitleHeader(
            title: 'Les Anneaux de pouvoir',
            logo: _logo,
            info: const TitleInfoLine(
              info: '2022 · Fantastique · 2 saisons',
              certification: 'Tous publics',
            ),
            overview: 'Des milliers d’années avant Le Hobbit.',
            buttons: _buttons(resume: false, selected: 0),
          ),
        ),
      ],
    ),
  );

  await goldenTest(
    'the rows of the page of a title',
    fileName: 'title_rows',
    builder: () => GoldenTestGroup(
      columns: 2,
      children: [
        GoldenTestScenario(
          name: 'seasons, the second shown and selected',
          child: const SeasonTabs(
            labels: ['Saison 1', 'Saison 2', 'Épisodes spéciaux'],
            current: 1,
            selected: true,
            info: '8 épisodes · 1 vu, 1 en cours',
          ),
        ),
        GoldenTestScenario(
          name: 'seasons, the first shown',
          child: const SeasonTabs(
            labels: ['Saison 1', 'Saison 2'],
            current: 0,
            info: '8 épisodes · saison terminée',
          ),
        ),
        for (final (name, selected, watched, progress) in [
          ('episode, selected, in progress', true, null, 0.4),
          ('episode, watched', false, 'Vu', 1.0),
          ('episode, not started', false, null, null),
        ])
          GoldenTestScenario(
            name: name,
            child: _Room(
              EpisodeCard(
                label: 'Épisode 2 · 59 min',
                title: 'Les Ombres d’Ostirith',
                image: _still,
                overview:
                    'Galadriel et Halbrand découvrent les secrets de '
                    'Númenor, tandis qu’Arondir est fait prisonnier.',
                progress: progress,
                watched: watched,
                selected: selected,
              ),
            ),
          ),
        for (final (name, selected, photo) in [
          ('actor, selected', true, _photo),
          ('actor, at rest', false, _photo),
          ('actor, without a photo', false, null),
        ])
          GoldenTestScenario(
            name: name,
            child: _Room(
              CastCard(
                name: 'Morfydd Clark',
                role: 'Galadriel',
                photo: photo,
                selected: selected,
              ),
            ),
          ),
        GoldenTestScenario(
          name: 'information',
          child: const TitleSection(
            title: 'Informations',
            child: TitleInfoGrid([
              (label: 'Genres', value: 'Aventure, Action'),
              (label: 'Réalisation', value: 'Christopher Nolan'),
              (
                label: 'Classification',
                value: 'Déconseillé aux moins de 12 ans',
              ),
              (label: 'Source', value: 'Xtream Codes'),
              (label: 'Audio', value: 'Français 5.1'),
              (label: 'Note TMDB', value: '8,0 sur 10 · 5 903 votes'),
            ]),
          ),
        ),
      ],
    ),
  );

  await goldenTest(
    'the panels of the page of a title',
    fileName: 'title_panels',
    builder: () => GoldenTestGroup(
      columns: 2,
      children: [
        GoldenTestScenario(
          name: 'versions, the second selected',
          child: const _Panel(
            TitlePanel(
              title: 'Versions',
              selected: 1,
              rows: [
                TitlePanelRow(
                  label: '4K HDR · VF',
                  sub: 'Audio : Français 5.1',
                  chip: 'Recommandée',
                  checked: true,
                ),
                TitlePanelRow(
                  label: 'VOSTFR',
                  sub:
                      'Audio : Version originale · '
                      'Sous-titres : Français (incrustés)',
                  selected: true,
                ),
                TitlePanelRow(
                  label: 'VF · CAM',
                  sub: 'Audio : Français · Enregistrement en salle',
                ),
              ],
            ),
          ),
        ),
        GoldenTestScenario(
          name: 'correction, and technical details',
          child: const _Panel(
            TitlePanel(
              title: 'Corriger la fiche',
              selected: 0,
              rows: [
                TitlePanelRow(
                  label: 'L’Odyssée',
                  sub: '2026 · The Odyssey',
                  leading: PanelPoster(_poster),
                  checked: true,
                  selected: true,
                ),
                TitlePanelRow(label: 'Garder les informations du fournisseur'),
                TitlePanelLine(label: 'Vidéo', value: 'HEVC · 3840×2160'),
                TitlePanelLine(
                  value:
                      'Le fournisseur ne donne aucune information '
                      'technique sur cette version.',
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

void _none() {}

/// « Lecture » or « Reprendre », then the round buttons, the one at
/// [selected] selected.
List<Widget> _buttons({required bool resume, required int selected}) => [
  if (resume)
    PrimaryButton.resume(
      label: 'Reprendre',
      progress: 0.41,
      detail: 'Il reste 41 min',
      selected: selected == 0,
      onPressed: _none,
    )
  else
    PrimaryButton(label: 'Lecture', selected: selected == 0, onPressed: _none),
  RoundButton(
    icon: ScreenOneIcons.layers,
    label: 'Version · 4K HDR · VF',
    selected: selected == 1,
    onPressed: _none,
  ),
  RoundButton(
    icon: ScreenOneIcons.add,
    label: 'Ajouter à Ma liste',
    selected: selected == 2,
    onPressed: _none,
  ),
  RoundButton(
    icon: ScreenOneIcons.more,
    label: 'Plus d’options',
    selected: selected == 3,
    onPressed: _none,
  ),
];

/// Pictures made on the spot (`helpers.dart`): a poster, an episode's still,
/// a logo, a photo.
const _poster = TestPicture();
const _still = TestPicture(width: 768, height: 432);
const _logo = TestPicture(width: 314, height: 114);
const _photo = TestPicture(width: 300, height: 300);

/// Room around a card for what shows when it is selected: it grows.
class _Room extends StatelessWidget {
  const new(this.child);

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      Padding(padding: const EdgeInsets.all(30), child: child);
}

/// A panel as it shows on the right of the screen, over a picture for its
/// glass to show.
class _Panel extends StatelessWidget {
  const new(this.child);

  final Widget child;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: TitlePanel.width,
    height: 820,
    child: GlassBackdrop(
      background: const DecoratedBox(decoration: _picture),
      child: child,
    ),
  );
}

/// What lies behind the glass: bands of color, as a picture's.
const _picture = BoxDecoration(
  gradient: LinearGradient(
    colors: [
      Color(0xFF1F3B5C),
      Color(0xFFD9822B),
      Color(0xFFF2E1C2),
      Color(0xFF2E1A12),
    ],
    stops: [0, 0.35, 0.55, 1],
  ),
);
