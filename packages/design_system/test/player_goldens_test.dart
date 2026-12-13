import 'dart:io';

import 'package:alchemist/alchemist.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

import 'helpers.dart';

/// Reference images of the player (`Lecteur.dc.html`, `LecteurFin.dc.html`):
/// made and compared under Linux only, in the CI (`flutter_test_config.dart`).
Future<void> main() async {
  if (!Platform.isLinux) {
    test(
      'reference images of the player',
      () {},
      skip: 'made under Linux only',
    );
    return;
  }
  await goldenTest(
    'the buttons of the player',
    fileName: 'player_buttons',
    builder: () => GoldenTestGroup(
      columns: 1,
      children: [
        GoldenTestScenario(
          name: 'under the bar, « Pause » selected',
          child: const _OverVideo(
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: PlayerLayout.buttonGap,
              children: [
                RoundButton(
                  icon: ScreenOneIcons.pause,
                  label: 'Pause',
                  size: RoundButtonSize.player,
                  overVideo: true,
                  selected: true,
                  onPressed: _none,
                ),
                RoundButton(
                  icon: ScreenOneIcons.back10,
                  label: 'Reculer',
                  size: RoundButtonSize.player,
                  overVideo: true,
                  onPressed: _none,
                ),
                RoundButton(
                  icon: ScreenOneIcons.forward10,
                  label: 'Avancer',
                  size: RoundButtonSize.player,
                  overVideo: true,
                  onPressed: _none,
                ),
                RoundButton(
                  icon: ScreenOneIcons.episodes,
                  label: 'Épisodes',
                  size: RoundButtonSize.player,
                  overVideo: true,
                  onPressed: _none,
                ),
                RoundButton(
                  icon: ScreenOneIcons.subtitles,
                  label: 'Audio et sous-titres',
                  size: RoundButtonSize.player,
                  overVideo: true,
                  onPressed: _none,
                ),
                RoundButton(
                  icon: ScreenOneIcons.next,
                  label: 'Épisode suivant',
                  size: RoundButtonSize.player,
                  overVideo: true,
                  onPressed: _none,
                ),
                RoundButton(
                  icon: ScreenOneIcons.more,
                  label: 'Options',
                  size: RoundButtonSize.player,
                  overVideo: true,
                  onPressed: _none,
                ),
              ],
            ),
          ),
        ),
        GoldenTestScenario(
          name: 'of the synchronisation, « Réécouter » selected',
          child: const _OverVideo(
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: PlayerLayout.buttonGap,
              children: [
                GlassButton(
                  icon: ScreenOneIcons.back5,
                  label: 'Réécouter',
                  selected: true,
                  overVideo: true,
                  onPressed: _none,
                ),
                GlassButton(
                  label: 'Remettre à zéro',
                  overVideo: true,
                  onPressed: _none,
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );

  await goldenTest(
    'the icons of the player',
    fileName: 'player_icons',
    builder: () => GoldenTestGroup(
      columns: 5,
      children: [
        for (final (name, icon) in [
          ('pause', ScreenOneIcons.pause),
          ('back 10', ScreenOneIcons.back10),
          ('forward 10', ScreenOneIcons.forward10),
          ('back 5', ScreenOneIcons.back5),
          ('episodes', ScreenOneIcons.episodes),
          ('next', ScreenOneIcons.next),
          ('more', ScreenOneIcons.more),
          ('arrow back', ScreenOneIcons.arrowBack),
          ('arrow forward', ScreenOneIcons.arrowForward),
        ])
          GoldenTestScenario(
            name: name,
            child: DefaultTextStyle(
              style: const TextStyle(color: ScreenOneColors.text),
              child: ScreenOneIcon(icon, size: 48),
            ),
          ),
      ],
    ),
  );

  await goldenTest(
    'the top of the player',
    fileName: 'player_top',
    builder: () => GoldenTestGroup(
      columns: 1,
      children: [
        GoldenTestScenario(
          name: 'a series without a logo, the controls shown',
          child: const SizedBox(
            width: 1920,
            height: 300,
            child: Stack(
              children: [
                PlayerShade(controls: true, paused: false),
                Positioned(
                  left: PlayerLayout.margin,
                  top: PlayerLayout.titleTop,
                  child: PlayerTitle(title: 'Dark', line: 'S3 · É2 · Le Pacte'),
                ),
                Positioned(
                  right: PlayerLayout.margin,
                  top: PlayerLayout.clockTop,
                  child: PlayerClock(time: '21:34', end: 'Fin à 22:27'),
                ),
              ],
            ),
          ),
        ),
        GoldenTestScenario(
          name: 'a movie with its logo',
          child: const SizedBox(
            width: 1920,
            height: 300,
            child: Stack(
              children: [
                Positioned(
                  left: PlayerLayout.margin,
                  top: PlayerLayout.titleTop,
                  child: PlayerTitle(title: 'Le Voyage', logo: _logo),
                ),
                Positioned(
                  right: PlayerLayout.margin,
                  top: PlayerLayout.clockTop,
                  child: PlayerClock(time: '21:34', end: 'Fin à 23:46'),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );

  await goldenTest(
    'the panel audio and subtitles',
    fileName: 'player_tracks',
    builder: () => GoldenTestGroup(
      columns: 1,
      children: [
        GoldenTestScenario(
          name: 'French subtitles shown, « Synchroniser » selected',
          child: const SizedBox(
            width: PlayerLayout.trackPanelWidth,
            height: 1080,
            child: TrackPanel(
              title: 'Audio et sous-titres',
              audioTitle: 'Audio',
              subtitlesTitle: 'Sous-titres',
              selectedSubtitles: 3,
              audio: [
                TrackRow(
                  label: 'Anglais',
                  sub: 'Dolby Digital 5.1',
                  chosen: true,
                ),
                TrackRow(label: 'Français', sub: 'Dolby Digital 5.1'),
                TrackRow(label: 'Français (audiodescription)', sub: 'Stéréo'),
              ],
              subtitles: [
                TrackRow(label: 'Désactivés'),
                TrackRow(label: 'Français', sub: 'Complets', chosen: true),
                TrackRow(label: 'Français', sub: 'Forcés'),
              ],
              sync: TrackRow(
                label: 'Synchroniser',
                sub: 'Affichés 0,4 s plus tard',
                subOn: true,
                opens: true,
                selected: true,
              ),
            ),
          ),
        ),
      ],
    ),
  );

  await goldenTest(
    'the synchronisation of the subtitles',
    fileName: 'player_sync',
    builder: () => GoldenTestGroup(
      columns: 1,
      children: [
        for (final (name, tenths, value, barSelected) in [
          ('in the middle, the bar selected', 0, 'Aucun décalage', true),
          (
            '0,4 s later, the bar selected',
            4,
            'Affichés 0,4 s plus tard',
            true,
          ),
          (
            '2,5 s earlier, the buttons selected',
            -25,
            'Affichés 2,5 s plus tôt',
            false,
          ),
        ])
          GoldenTestScenario(
            name: name,
            child: _OverVideo(
              SizedBox(
                width: 1920,
                child: SubtitleSync(
                  title: 'Synchroniser les sous-titres',
                  hint: 'Entrée pour valider · Retour pour annuler',
                  earlier: 'Le texte arrive après la voix',
                  later: 'Le texte arrive avant la voix',
                  position: SubtitleSync.positionOf(tenths, 300),
                  value: value,
                  barSelected: barSelected,
                  buttons: [
                    GlassButton(
                      icon: ScreenOneIcons.back5,
                      label: 'Réécouter',
                      selected: !barSelected,
                      overVideo: true,
                      onPressed: _none,
                    ),
                    Opacity(
                      opacity: tenths == 0 ? SubtitleSync.idleButtonOpacity : 1,
                      child: const GlassButton(
                        label: 'Remettre à zéro',
                        overVideo: true,
                        onPressed: _none,
                      ),
                    ),
                  ],
                ),
              ),
              padding: EdgeInsets.zero,
            ),
          ),
      ],
    ),
  );

  await goldenTest(
    'the drawer of the episodes',
    fileName: 'player_episodes',
    builder: () => GoldenTestGroup(
      columns: 1,
      children: [
        GoldenTestScenario(
          name: 'season 3, the episode played selected',
          child: _OverVideo(
            SizedBox(
              width: 1920,
              child: EpisodeDrawer(
                title: 'Saison 3',
                count: '8 épisodes',
                episodes: 8,
                selected: 1,
                episode: (context, index) => EpisodeThumbnail(
                  label: switch (index) {
                    0 => 'Épisode 1 · Vu',
                    1 => 'Épisode 2 · En cours',
                    _ => 'Épisode ${index + 1} · 59 min',
                  },
                  title: 'Titre de l’épisode ${index + 1}',
                  image: _still,
                  selected: index == 1,
                  progress: switch (index) {
                    0 => 1,
                    1 => 0.41,
                    _ => null,
                  },
                  onPressed: _none,
                ),
              ),
            ),
            padding: EdgeInsets.zero,
          ),
        ),
      ],
    ),
  );

  await goldenTest(
    'the end of an episode',
    fileName: 'player_ending',
    builder: () => GoldenTestGroup(
      columns: 1,
      children: [
        for (final (name, selected, countdown, count) in [
          ('« Lire maintenant » selected, 8 s left', 0, 0.2, '8 s'),
          ('« Regarder le générique » selected', 1, 0.6, '4 s'),
        ])
          GoldenTestScenario(
            name: name,
            child: SizedBox(
              width: 1920,
              height: 1080,
              child: Stack(
                children: [
                  const Positioned.fill(
                    child: DecoratedBox(decoration: _picture),
                  ),
                  const EndingShade(shown: true),
                  const Positioned(
                    left: PlayerLayout.margin,
                    top: EndCredits.top,
                    child: EndCredits(
                      label: 'Générique de fin',
                      line: 'S3 · É2 · Le Pacte',
                    ),
                  ),
                  Positioned(
                    left: NextEpisodeCard.left,
                    top: NextEpisodeCard.top,
                    child: NextEpisodeCard(
                      heading: 'Épisode suivant',
                      image: _still,
                      meta: 'S3 · É3 · 59 min',
                      title: 'Le Retour',
                      overview:
                          'Ce qui a commencé doit finir. Les familles se '
                          'retrouvent face à ce qu’elles ont caché.',
                      playLabel: 'Lire maintenant',
                      count: count,
                      countdown: countdown,
                      creditsLabel: 'Regarder le générique',
                      selected: selected,
                      onPlay: _none,
                      onCredits: _none,
                    ),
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

/// Pictures made on the spot (`helpers.dart`): an episode's still, a logo.
const _still = TestPicture(width: 768, height: 432);
const _logo = TestPicture(width: 314, height: 114);

/// Over the video: bands of color, which nothing blurs.
class _OverVideo extends StatelessWidget {
  const new(this.child, {this.padding = const EdgeInsets.all(40)});

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: _picture,
    child: Padding(padding: padding, child: child),
  );
}

/// What lies under the player: bands of color, as a video's.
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
