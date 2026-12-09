import 'dart:io';

import 'package:alchemist/alchemist.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

import 'helpers.dart';

/// Reference images of the component board, state by state: made and
/// compared under Linux only, in the CI (`flutter_test_config.dart`).
Future<void> main() async {
  if (!Platform.isLinux) {
    test('reference images', () {}, skip: 'made under Linux only');
    return;
  }
  await goldenTest(
    'the type scale',
    fileName: 'type_scale',
    builder: () => GoldenTestGroup(
      columns: 1,
      children: [
        for (final (name, text, style) in [
          ('screen title', 'Films', ScreenOneText.screenTitle),
          ('panel title', 'Audio et sous-titres', ScreenOneText.panelTitle),
          ('row title', 'À la une ce soir', ScreenOneText.rowTitle),
          ('body', 'Un périple pour regagner Ithaque.', ScreenOneText.body),
          (
            'secondary',
            '2026 · Aventure, Action · 2 h 52',
            ScreenOneText.secondary,
          ),
          ('label', 'audio', ScreenOneText.label),
          ('address', 'fournisseur.example', ScreenOneText.address),
        ])
          GoldenTestScenario(
            name: name,
            child: Text(text, style: style),
          ),
      ],
    ),
  );

  await goldenTest(
    'the buttons',
    fileName: 'buttons',
    builder: () => GoldenTestGroup(
      columns: 2,
      children: [
        GoldenTestScenario(
          name: 'main, at rest',
          child: const PrimaryButton(label: 'Lecture', onPressed: _none),
        ),
        GoldenTestScenario(
          name: 'main, selected',
          child: const _Selected(
            PrimaryButton(label: 'Lecture', onPressed: _none),
          ),
        ),
        GoldenTestScenario(
          name: 'main, to resume',
          child: const PrimaryButton.resume(
            label: 'Reprendre',
            progress: 0.4,
            detail: 'S3 · É2',
            onPressed: _none,
          ),
        ),
        GoldenTestScenario(
          name: 'main, light effects',
          child: const Effects(
            level: EffectsLevel.light,
            child: _Selected(PrimaryButton(label: 'Lecture', onPressed: _none)),
          ),
        ),
        GoldenTestScenario(
          name: 'glass, at rest',
          child: const _OnPicture(
            GlassButton(label: 'Réessayer', onPressed: _none),
          ),
        ),
        GoldenTestScenario(
          name: 'glass, selected',
          child: const _OnPicture(
            _Selected(GlassButton(label: 'Réessayer', onPressed: _none)),
          ),
        ),
        GoldenTestScenario(
          name: 'glass, light effects',
          child: const Effects(
            level: EffectsLevel.light,
            child: _OnPicture(
              GlassButton(label: 'Réessayer', onPressed: _none),
            ),
          ),
        ),
        GoldenTestScenario(
          name: 'glass, with an icon',
          child: const _OnPicture(
            GlassButton(
              label: 'Rechercher',
              icon: ScreenOneIcons.search,
              onPressed: _none,
            ),
          ),
        ),
        GoldenTestScenario(
          name: 'discreet, at rest',
          child: const GlassButton.discreet(label: 'Détails', onPressed: _none),
        ),
        GoldenTestScenario(
          name: 'discreet, selected',
          child: const _Selected(
            GlassButton.discreet(label: 'Détails', onPressed: _none),
          ),
        ),
      ],
    ),
  );

  await goldenTest(
    'the round buttons',
    fileName: 'round_buttons',
    builder: () => GoldenTestGroup(
      columns: 2,
      children: [
        GoldenTestScenario(
          name: 'page, at rest',
          child: const _OnPicture(
            RoundButton(
              icon: ScreenOneIcons.add,
              label: 'Ajouter à Ma liste',
              onPressed: _none,
            ),
          ),
        ),
        GoldenTestScenario(
          name: 'page, selected',
          child: const _OnPicture(
            _Selected(
              RoundButton(
                icon: ScreenOneIcons.add,
                label: 'Ajouter à Ma liste',
                onPressed: _none,
              ),
            ),
          ),
        ),
        GoldenTestScenario(
          name: 'player, at rest',
          child: const _OnPicture(
            RoundButton(
              icon: ScreenOneIcons.subtitles,
              label: 'Audio et sous-titres',
              size: RoundButtonSize.player,
              onPressed: _none,
            ),
          ),
        ),
        GoldenTestScenario(
          name: 'player, selected',
          child: const _OnPicture(
            _Selected(
              RoundButton(
                icon: ScreenOneIcons.subtitles,
                label: 'Audio et sous-titres',
                size: RoundButtonSize.player,
                onPressed: _none,
              ),
            ),
          ),
        ),
      ],
    ),
  );

  await goldenTest(
    'the switches and the tabs',
    fileName: 'switches_tabs',
    builder: () => GoldenTestGroup(
      columns: 1,
      children: [
        GoldenTestScenario(
          name: 'switches, off and on',
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ToggleSwitch(on: false),
              SizedBox(width: 40),
              ToggleSwitch(on: true),
            ],
          ),
        ),
        GoldenTestScenario(
          name: 'tabs: in use, selected, other',
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ChoiceTab(label: 'Populaires', current: true, onPressed: _none),
              SizedBox(width: 6),
              _Selected(
                ChoiceTab(
                  label: 'Mieux notés',
                  current: false,
                  onPressed: _none,
                ),
              ),
              SizedBox(width: 6),
              ChoiceTab(label: 'A à Z', current: false, onPressed: _none),
            ],
          ),
        ),
      ],
    ),
  );

  await goldenTest(
    'the top menu',
    fileName: 'top_menu',
    pumpBeforeTest: (tester) async {
      Focus.of(tester.element(find.text('Séries'))).requestFocus();
      await tester.pumpAndSettle();
    },
    builder: () => GoldenTestGroup(
      columns: 1,
      children: [
        GoldenTestScenario(
          name: 'current page Films, Séries selected',
          child: _OnPicture(
            TopMenu(
              items: const [
                TopMenuItem.icon(ScreenOneIcons.search, label: 'Recherche'),
                TopMenuItem.text('Accueil'),
                TopMenuItem.text('Films'),
                TopMenuItem.text('Séries'),
                TopMenuItem.text('Direct'),
                TopMenuItem.text('Ma liste'),
                TopMenuItem.icon(ScreenOneIcons.settings, label: 'Paramètres'),
              ],
              current: 2,
              onPressed: (_) {},
            ),
          ),
        ),
      ],
    ),
  );

  await goldenTest(
    'the keys',
    fileName: 'keys',
    builder: () => GoldenTestGroup(
      columns: 1,
      children: [
        GoldenTestScenario(
          name: 'keyboard, b selected',
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              OnScreenKey.character('a', onPressed: _none),
              SizedBox(width: 9),
              _Selected(OnScreenKey.character('b', onPressed: _none)),
              SizedBox(width: 9),
              OnScreenKey.character('c', onPressed: _none),
              SizedBox(width: 9),
              OnScreenKey.wide('Espace', width: 285, onPressed: _none),
              SizedBox(width: 9),
              OnScreenKey.wide('Effacer', width: 200, onPressed: _none),
            ],
          ),
        ),
        GoldenTestScenario(
          name: 'parental code, two digits typed, 5 selected',
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              PinDots(filled: 2),
              SizedBox(width: 60),
              PinKey(4, onPressed: _none),
              SizedBox(width: 14),
              _Selected(PinKey(5, onPressed: _none)),
              SizedBox(width: 14),
              PinKey(6, onPressed: _none),
            ],
          ),
        ),
      ],
    ),
  );

  await goldenTest(
    'the icons',
    fileName: 'icons',
    builder: () => GoldenTestGroup(
      columns: 5,
      children: [
        for (final (name, icon) in [
          ('play', ScreenOneIcons.play),
          ('add', ScreenOneIcons.add),
          ('subtitles', ScreenOneIcons.subtitles),
          ('search', ScreenOneIcons.search),
          ('settings', ScreenOneIcons.settings),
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
    'the posters',
    fileName: 'posters',
    builder: () => GoldenTestGroup(
      columns: 4,
      children: [
        GoldenTestScenario(
          name: 'at rest',
          child: const _Room(
            Poster(title: 'Heat', image: _poster, onPressed: _none),
          ),
        ),
        GoldenTestScenario(
          name: 'selected',
          child: const _Room(
            _Selected(
              Poster(
                title: 'The Dark Knight : Le Chevalier noir',
                image: _poster,
                rating: '8,5',
                detail: '2008',
                onPressed: _none,
              ),
            ),
          ),
        ),
        GoldenTestScenario(
          name: 'in another row',
          child: const _Room(
            Poster(
              title: 'Heat',
              image: _poster,
              dimmed: true,
              onPressed: _none,
            ),
          ),
        ),
        GoldenTestScenario(
          name: 'selected, light effects',
          child: const Effects(
            level: EffectsLevel.light,
            child: _Room(
              _Selected(
                Poster(
                  title: 'Heat',
                  image: _poster,
                  detail: '1995',
                  onPressed: _none,
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );

  await goldenTest(
    'the episode thumbnails',
    fileName: 'thumbnails',
    builder: () => GoldenTestGroup(
      columns: 2,
      children: [
        GoldenTestScenario(
          name: 'watched, at rest',
          child: const _Room(
            EpisodeThumbnail(
              label: 'Épisode 1 · Vu',
              title: 'Marnûkh',
              image: _still,
              progress: 1,
              onPressed: _none,
            ),
          ),
        ),
        GoldenTestScenario(
          name: 'started, selected',
          child: const _Room(
            _Selected(
              EpisodeThumbnail(
                label: 'Épisode 2 · En cours',
                title: 'Le Cadeau des Hommes',
                image: _still,
                progress: 0.41,
                onPressed: _none,
              ),
            ),
          ),
        ),
      ],
    ),
  );

  await goldenTest(
    'the channels, the badges and the rating',
    fileName: 'channels_badges',
    builder: () => GoldenTestGroup(
      columns: 2,
      children: [
        GoldenTestScenario(
          name: 'a logo',
          child: const ChannelLogo(name: 'TF1', logo: _logo),
        ),
        GoldenTestScenario(
          name: 'no logo: the name',
          child: const ChannelLogo(name: 'Paris Première'),
        ),
        GoldenTestScenario(
          name: 'version badges',
          child: const VersionBadges([
            '4K',
            'HDR',
            'VF',
            'MULTI',
            'VOSTFR',
            '720p',
          ]),
        ),
        GoldenTestScenario(
          name: 'a rating',
          child: const RatingLine(score: '8,0', detail: 'sur 10 · 5 903 votes'),
        ),
      ],
    ),
  );

  await goldenTest(
    'the avatars',
    fileName: 'avatars',
    builder: () => GoldenTestGroup(
      columns: 5,
      children: [
        GoldenTestScenario(
          name: 'at rest',
          child: const Avatar(
            name: 'Camille',
            color: AvatarColor.gold,
            onPressed: _none,
          ),
        ),
        GoldenTestScenario(
          name: 'selected',
          child: const _Selected(
            Avatar(name: 'Sam', color: AvatarColor.blue, onPressed: _none),
          ),
        ),
        GoldenTestScenario(
          name: 'a child',
          child: const Avatar(
            name: 'Léo',
            color: AvatarColor.teal,
            detail: 'Enfant, jusqu’à 10 ans',
            onPressed: _none,
          ),
        ),
        GoldenTestScenario(
          name: 'add',
          child: const Avatar.add(label: 'Ajouter', onPressed: _none),
        ),
        GoldenTestScenario(
          name: 'add, selected',
          child: const _Selected(
            Avatar.add(label: 'Ajouter', onPressed: _none),
          ),
        ),
        for (final color in AvatarColor.values)
          GoldenTestScenario(
            name: color.name,
            child: Avatar(
              name: color.name,
              color: color,
              diameter: 80,
              onPressed: _none,
            ),
          ),
      ],
    ),
  );
}

void _none() {}

/// Pictures made on the spot (`helpers.dart`): a poster, an episode's still,
/// a logo.
const _poster = TestPicture();
const _still = TestPicture(width: 768, height: 432);
const _logo = TestPicture(width: 314, height: 114);

/// Room around a picture for what shows when it is selected: it grows, and
/// a poster shows its title under it.
class _Room extends StatelessWidget {
  const new(this.child);

  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 30, 70, 110),
    child: child,
  );
}

/// Shown selected, whatever the focus.
class _Selected extends StatelessWidget {
  const new(this.child);

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      SelectedPreview(selected: true, child: child);
}

/// Over a picture, for the glass to show: bands of color, as a poster.
class _OnPicture extends StatelessWidget {
  const new(this.child);

  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(40, 30, 40, 70),
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        colors: [
          Color(0xFF1F3B5C),
          Color(0xFFD9822B),
          Color(0xFFF2E1C2),
          Color(0xFF2E1A12),
        ],
        stops: [0, 0.35, 0.55, 1],
      ),
    ),
    child: child,
  );
}
