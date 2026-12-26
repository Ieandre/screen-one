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
          name: 'without a picture',
          child: const _Room(
            Poster(
              title: 'Berserk - La Bataille de Doldrey',
              image: null,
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
        GoldenTestScenario(
          name: 'the ratings',
          child: const RatingsLine(_ratings),
        ),
        GoldenTestScenario(
          name: 'the ratings, without the logos',
          child: const RatingsLine(_ratings, logos: false),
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
  await goldenTest(
    'the setting rows',
    fileName: 'setting_rows',
    builder: () => GoldenTestGroup(
      columns: 1,
      children: [
        GoldenTestScenario(
          name: 'at rest, selected, switch, padlock, deletion',
          child: const SizedBox(
            width: 820,
            child: Column(
              spacing: 8,
              children: [
                SettingRow(
                  label: 'Qualité',
                  value: 'La meilleure possible',
                  onPressed: _none,
                ),
                _Selected(
                  SettingRow(
                    label: 'Sous-titres',
                    value: 'Si l’audio n’est pas en français',
                    onPressed: _none,
                  ),
                ),
                SettingRow(
                  label: 'Épisode suivant automatique',
                  end: SettingEnd.switchOn,
                  onPressed: _none,
                ),
                SettingRow(
                  label: 'Contenus pour adultes',
                  value: 'Masqués',
                  end: SettingEnd.lock,
                  onPressed: _none,
                ),
                SettingRow(
                  label: 'Supprimer l’abonnement',
                  end: SettingEnd.none,
                  danger: true,
                  onPressed: _none,
                ),
                _Selected(
                  SettingRow(
                    label: 'Fréquence de l’écran',
                    end: SettingEnd.switchOff,
                    onPressed: _none,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );

  await goldenTest(
    'the side panel',
    fileName: 'side_panel',
    builder: () => GoldenTestGroup(
      columns: 1,
      children: [
        GoldenTestScenario(
          name: 'open, « Chaque nuit » in use, « À chaque démarrage » selected',
          child: const SizedBox(
            width: 900,
            height: 560,
            child: GlassBackdrop(
              background: DecoratedBox(decoration: _picture),
              child: SidePanel(
                open: true,
                title: 'Mise à jour de la liste',
                choices: [
                  PanelChoice(
                    label: 'Chaque nuit',
                    current: true,
                    onPressed: _none,
                  ),
                  _Selected(
                    PanelChoice(label: 'À chaque démarrage', onPressed: _none),
                  ),
                  PanelChoice(
                    label: 'Seulement à la demande',
                    onPressed: _none,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    ),
  );

  await goldenTest(
    'the playback bar and the progress lines',
    fileName: 'playback',
    builder: () => GoldenTestGroup(
      columns: 1,
      children: [
        GoldenTestScenario(
          name: 'at rest',
          child: const _OnPicture(
            SizedBox(
              width: 824,
              child: PlaybackBar(
                played: 0.4,
                buffered: 0.52,
                elapsed: '28:12',
                remaining: '−40:48',
              ),
            ),
          ),
        ),
        GoldenTestScenario(
          name: 'selected, moving one minute ahead',
          child: const _OnPicture(
            SizedBox(
              width: 824,
              child: PlaybackBar(
                played: 0.4,
                buffered: 0.52,
                elapsed: '28:12',
                remaining: '−40:48',
                selected: true,
                aim: '29:12',
                jump: '+1 min',
              ),
            ),
          ),
        ),
        GoldenTestScenario(
          name: 'progress lines: to resume, to a new attempt',
          child: const SizedBox(
            width: 260,
            child: Column(
              spacing: 30,
              children: [ProgressLine(0.41), ProgressLine.thin(0.63)],
            ),
          ),
        ),
      ],
    ),
  );

  await goldenTest(
    'the messages',
    fileName: 'messages',
    builder: () => GoldenTestGroup(
      columns: 2,
      children: [
        GoldenTestScenario(
          name: 'notification',
          child: const _OnPicture(
            NotificationToast('Liste mise à jour', visible: true),
          ),
        ),
        GoldenTestScenario(name: 'menu above', child: const UpHint('Menu')),
        GoldenTestScenario(
          name: 'loading',
          // Still, for the picture: it turns in the app.
          child: const TickerMode(
            enabled: false,
            child: LoadingRing(label: 'Connexion'),
          ),
        ),
        GoldenTestScenario(
          name: 'search field',
          child: const SearchField('dune'),
        ),
      ],
    ),
  );

  await goldenTest(
    'the phone pairing',
    fileName: 'pairing',
    builder: () => GoldenTestGroup(
      columns: 2,
      children: [
        GoldenTestScenario(
          name: 'QR code',
          child: const QrPlate(
            'http://192.168.1.23:8642/?code=4821',
            semanticLabel: 'QR code du formulaire',
          ),
        ),
        GoldenTestScenario(
          name: 'where the phone is',
          // Still, for the picture: the dot breathes in the app.
          child: const TickerMode(
            enabled: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 24,
              children: [
                PhoneStatus(
                  'En attente du téléphone',
                  connected: false,
                  done: false,
                ),
                PhoneStatus('Téléphone connecté', connected: true, done: false),
                PhoneStatus('Reçu', connected: true, done: true),
              ],
            ),
          ),
        ),
        GoldenTestScenario(
          name: 'received by the TV',
          child: const SizedBox(
            width: 680,
            child: ReceivedColumn(
              title: 'Reçu par la TV',
              lines: [
                ReceivedLine(
                  'Adresse du serveur',
                  value: 'http://tv.example.net:8080',
                ),
                ReceivedLine('Nom d’utilisateur', value: 'salon'),
                ReceivedLine('Mot de passe', value: 's3cret', secret: true),
              ],
              note:
                  'Vos identifiants passent par votre Wi-Fi, '
                  'jamais par un serveur.',
            ),
          ),
        ),
        GoldenTestScenario(
          name: 'phone without a camera',
          child: const TickerMode(
            enabled: false,
            child: SizedBox(
              width: 480,
              child: PhoneDetails(
                status: PhoneStatus(
                  'En attente du téléphone',
                  connected: false,
                  done: false,
                ),
                openHint: 'Ou ouvrez',
                address: '192.168.1.23:8642',
                codeHint: 'puis tapez le code',
                code: '4821',
              ),
            ),
          ),
        ),
      ],
    ),
  );

  await goldenTest(
    'the first launch',
    fileName: 'first_launch',
    builder: () => GoldenTestGroup(
      columns: 1,
      children: [
        GoldenTestScenario(
          name: 'large mark',
          child: const ScreenOneLogo.large('Screen One'),
        ),
        GoldenTestScenario(
          name: 'small mark',
          child: const ScreenOneLogo.small('Screen One'),
        ),
        GoldenTestScenario(
          name: 'buttons of « Bienvenue »',
          child: const ButtonRow(
            children: [
              PrimaryButton(
                label: 'Commencer',
                icon: null,
                autofocus: true,
                onPressed: _none,
              ),
              GlassButton(
                label: 'Français',
                icon: ScreenOneIcons.globe,
                onPressed: _none,
              ),
            ],
          ),
        ),
      ],
    ),
  );

  await goldenTest(
    'the check',
    fileName: 'check',
    builder: () => GoldenTestGroup(
      columns: 1,
      children: [
        GoldenTestScenario(
          name: 'lines',
          // Still, for the picture: the dot breathes in the app.
          child: const TickerMode(
            enabled: false,
            child: SizedBox(
              width: 1100,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CheckLine(
                    'Le serveur répond',
                    state: CheckLineState.done,
                    detail: 'tv.example.net:8080',
                  ),
                  CheckLine(
                    'Identifiants refusés',
                    state: CheckLineState.failed,
                    detail: 'vérifiez le nom d’utilisateur et le mot de passe',
                  ),
                  CheckLine('Date d’expiration', state: CheckLineState.running),
                  CheckLine('Écrans simultanés', state: CheckLineState.waiting),
                ],
              ),
            ),
          ),
        ),
        GoldenTestScenario(
          name: 'a button not ready yet',
          child: const ButtonRow(
            children: [
              NotReady(
                ready: false,
                child: PrimaryButton(
                  label: 'Importer le catalogue',
                  icon: null,
                  onPressed: _none,
                ),
              ),
              GlassButton(label: 'Modifier', onPressed: _none),
            ],
          ),
        ),
      ],
    ),
  );

  await goldenTest(
    'the entry with the remote',
    fileName: 'entry',
    builder: () => GoldenTestGroup(
      columns: 1,
      children: [
        GoldenTestScenario(
          name: 'fields',
          // Still, for the picture: the caret blinks in the app.
          child: const TickerMode(
            enabled: false,
            child: SizedBox(
              width: 816,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: [
                  TypedField(
                    label: 'Adresse du serveur',
                    value: 'http://tv.example.net:8080',
                    active: true,
                    onPressed: _none,
                  ),
                  SelectedPreview(
                    selected: true,
                    child: TypedField(
                      label: 'Nom d’utilisateur',
                      value: 'alice',
                      onPressed: _none,
                    ),
                  ),
                  TypedField(
                    label: 'Lien du guide TV',
                    value: '',
                    placeholder: 'Facultatif',
                    onPressed: _none,
                  ),
                ],
              ),
            ),
          ),
        ),
        GoldenTestScenario(
          name: 'keys',
          child: TypingKeyboard(
            rows: [
              [
                for (final key in 'uvwxyz.-_@'.split(''))
                  TypingKey(key, onPressed: _none),
                const TypingKey.icon(
                  ScreenOneIcons.shift,
                  label: 'Majuscules',
                  on: true,
                  onPressed: _none,
                ),
              ],
              [
                for (final key in ['http://', '.com', '.net'])
                  TypingKey(
                    key,
                    width: TypingKeyboard.keyWidth(4),
                    onPressed: _none,
                  ),
                const SelectedPreview(
                  selected: true,
                  child: TypingKey.icon(
                    ScreenOneIcons.backspace,
                    label: 'Effacer',
                    onPressed: _none,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    ),
  );

  await goldenTest(
    'the import',
    fileName: 'import',
    builder: () => GoldenTestGroup(
      columns: 1,
      children: [
        GoldenTestScenario(
          name: 'lines',
          // Still, for the picture: the light sweeps in the app.
          child: const TickerMode(
            enabled: false,
            child: SizedBox(
              width: 600,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ImportLine(
                    'Chaînes',
                    state: ImportLineState.ready,
                    status: '23 823',
                  ),
                  ImportLine(
                    'Films',
                    state: ImportLineState.running,
                    status: 'En cours',
                  ),
                  ImportLine(
                    'Séries',
                    state: ImportLineState.next,
                    status: 'Ensuite',
                  ),
                  ImportLine(
                    'Guide TV',
                    state: ImportLineState.failed,
                    status: 'Non reçu',
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    ),
  );

  await goldenTest(
    'the first sorting',
    fileName: 'sorting',
    builder: () => GoldenTestGroup(
      columns: 1,
      children: [
        GoldenTestScenario(
          name: 'figures and ledger',
          child: const SizedBox(
            width: 800,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 60,
              children: [
                FigureRow([
                  (
                    value: '23 823',
                    label: 'chaînes, au lieu de 28 942 entrées',
                  ),
                  (value: '13', label: 'genres, au lieu de 449 catégories'),
                  (
                    value: '113',
                    label: 'pays et régions, les vôtres en premier',
                  ),
                ]),
                Ledger([
                  LedgerLine('808', 'séparateurs et titres décoratifs retirés'),
                  LedgerLine(
                    '4 138',
                    'doublons regroupés en versions : 4K, FHD, HD, SD, HEVC, '
                        'secours',
                  ),
                  LedgerLine('89 %', 'des chaînes classées par genre'),
                  // Not shown yet: it fades in.
                  LedgerLine('173', 'chaînes pour adultes', shown: false),
                ]),
              ],
            ),
          ),
        ),
        GoldenTestScenario(
          name: 'before, after',
          child: const BeforeAfter(
            heading: 'Avant, après',
            tabs: [
              ExampleTab('Versions', shown: true, onPressed: _none),
              SelectedPreview(
                selected: true,
                child: ExampleTab('Secours', shown: false, onPressed: _none),
              ),
              ExampleTab('Matchs', shown: false, onPressed: _none),
              ExampleTab('Décorations', shown: false, onPressed: _none),
            ],
            title: 'Une chaîne, six entrées',
            beforeLabel: 'Dans la liste du fournisseur',
            before: [
              RawEntryLine('EU | FRANCE GENERALE', 'FR| TF1 UHD'),
              RawEntryLine('EU | FRANCE GENERALE', 'FR| TF1 FHD'),
              RawEntryLine(
                'EU | FRANCE GENERALE',
                '✦●✦| GENERAL FHD |✦●✦',
                dropped: true,
                droppedLabel: 'retiré',
              ),
            ],
            afterLabel: 'Dans Screen One',
            after: [
              CleanChannelLine(
                'TF1',
                path: 'Généralistes',
                logo: _logo,
                number: 'n° 1',
                versions: '4K  ·  FHD  ·  HD  ·  HEVC  ·  SD',
              ),
              CleanChannelLine(
                'UEFA 01',
                path: 'Événements › UEFA',
                event: 'UEFA · Lens – Lille · 21:00',
              ),
            ],
          ),
        ),
      ],
    ),
  );

  await goldenTest(
    'the countries',
    fileName: 'countries',
    builder: () => GoldenTestGroup(
      columns: 1,
      children: [
        GoldenTestScenario(
          name: 'suggested',
          child: const Row(
            spacing: 25,
            children: [
              CountryCard(
                'France',
                code: 'FR',
                channels: '919 chaînes',
                checked: true,
                onPressed: _none,
              ),
              SelectedPreview(
                selected: true,
                child: CountryCard(
                  'International',
                  code: 'INT',
                  channels: '845 chaînes',
                  checked: true,
                  onPressed: _none,
                ),
              ),
              CountryCard(
                'Belgique',
                code: 'BE',
                channels: '244 chaînes',
                checked: false,
                onPressed: _none,
              ),
            ],
          ),
        ),
        GoldenTestScenario(
          name: 'others',
          child: const Row(
            spacing: 21,
            children: [
              CountryChip(
                'États-Unis',
                channels: '6 110',
                checked: true,
                onPressed: _none,
              ),
              SelectedPreview(
                selected: true,
                child: CountryChip(
                  'Suède',
                  channels: '1 177',
                  checked: false,
                  onPressed: _none,
                ),
              ),
              CountryChip(
                'Monde arabe',
                channels: '1 052',
                checked: false,
                onPressed: _none,
              ),
              CountryChip.more('90 autres pays et régions', onPressed: _none),
            ],
          ),
        ),
      ],
    ),
  );

  await goldenTest(
    'my channels',
    fileName: 'my_channels',
    builder: () => GoldenTestGroup(
      columns: 1,
      children: [
        GoldenTestScenario(
          name: 'places',
          child: const Row(
            spacing: 19,
            children: [
              ChannelTile(
                'TF1',
                number: '1',
                state: ChannelTileState.numbered,
                logo: _logo,
                onPressed: _none,
              ),
              SelectedPreview(
                selected: true,
                child: ChannelTile(
                  'LCI',
                  number: '15',
                  state: ChannelTileState.numbered,
                  onPressed: _none,
                ),
              ),
              ChannelTile(
                'TF1 Séries Films',
                number: '20',
                state: ChannelTileState.removed,
                onPressed: _none,
              ),
              ChannelTile(
                'Novo19',
                number: '19',
                state: ChannelTileState.missing,
                missingLabel: 'absente',
                onPressed: _none,
              ),
              ChannelTile(
                'Série Club',
                number: '+',
                state: ChannelTileState.suggested,
                onPressed: _none,
              ),
              ChannelTile(
                'Canal+',
                number: '26',
                state: ChannelTileState.numbered,
                onPressed: _none,
              ),
            ],
          ),
        ),
      ],
    ),
  );

  await goldenTest(
    'good show',
    fileName: 'good_show',
    builder: () => GoldenTestGroup(
      columns: 1,
      children: [
        GoldenTestScenario(
          name: 'tips',
          child: const IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                GoodShowTip(
                  '↑ ↓',
                  title: 'Zapper',
                  text: '← pour la chaîne précédente.',
                  first: true,
                ),
                GoodShowTip(
                  '1 2 3',
                  title: 'Aller à un numéro',
                  text: '13 pour BFMTV, 21 pour L’Équipe.',
                ),
                GoodShowTip(
                  'Recherche',
                  title: 'Tout le reste',
                  text: 'Quelques lettres suffisent.',
                ),
              ],
            ),
          ),
        ),
        GoldenTestScenario(
          name: 'title',
          child: const Text('Bonne séance', style: ScreenOneGoodShowText.title),
        ),
      ],
    ),
  );

  await goldenTest(
    'live',
    fileName: 'live',
    builder: () => GoldenTestGroup(
      columns: 1,
      children: [
        GoldenTestScenario(
          name: 'banner',
          // Still, for the picture: the dot breathes in the app.
          child: const TickerMode(
            enabled: false,
            child: LiveBanner(
              logo: ChannelLogo(name: 'France 2', logo: _logo),
              numberLabel: 'n° 2',
              liveLabel: 'En direct',
              time: '21:10 – 22:45',
              title: 'Rugby : Toulouse – La Rochelle',
              meta: 'Top 14 · 12e journée',
              badges: ['Inédit'],
              progress: 0.4,
              remaining: 'Il reste 58 min',
              nextLabel: 'À suivre',
              next: [
                (time: '22:45', title: 'Le journal de la nuit'),
                (time: '23:10', title: 'Grand format'),
              ],
            ),
          ),
        ),
        GoldenTestScenario(
          name: 'banner without a guide',
          child: const TickerMode(
            enabled: false,
            child: LiveBanner(
              logo: ChannelLogo(name: 'Novo19'),
              numberLabel: 'Généralistes · BE',
              liveLabel: 'En direct',
              time: 'Guide des programmes absent',
              title: 'Programme non communiqué',
              titleMuted: true,
            ),
          ),
        ),
        GoldenTestScenario(
          name: 'number',
          child: const Row(
            spacing: 40,
            children: [
              LiveNumberCard(
                label: 'Mes chaînes · n°',
                number: '1 3 _',
                name: 'BFMTV',
                found: true,
              ),
              LiveNumberCard(
                label: 'Mes chaînes · n°',
                number: '9 9 _',
                name: 'Aucune chaîne à ce numéro',
                found: false,
              ),
            ],
          ),
        ),
      ],
    ),
  );

  GuideSlot slot(
    double start,
    double end,
    String title, {
    String time = '',
    bool live = false,
    bool past = false,
    bool missing = false,
    double progress = 0,
  }) => (
    start: start,
    end: end,
    title: title,
    time: time,
    missing: missing,
    live: live,
    past: past,
    progress: progress,
  );

  await goldenTest(
    'the TV guide',
    fileName: 'guide',
    builder: () => MediaQuery(
      // The screen of a TV: on a wider one, the guide widens.
      data: const MediaQueryData(size: Size(1920, 1080)),
      child: GoldenTestGroup(
        columns: 1,
        children: [
          GoldenTestScenario(
            name: 'hero',
            // Still, for the picture: the dot breathes in the app.
            child: const TickerMode(
              enabled: false,
              child: GuideHero(
                state: 'En direct',
                live: true,
                time: '21:10 – 22:45 · 1 h 35',
                channel: 'France 2',
                channelInfo: 'n° 2',
                title: 'Rugby : Toulouse – La Rochelle',
                meta: 'Top 14 · 12e journée',
                badges: ['-10', 'Inédit'],
                overview:
                    'Choc au sommet entre le champion en titre et son dauphin, '
                    'pour la 12e journée du championnat.',
                progress: 0.39,
                remaining: 'Il reste 58 min',
              ),
            ),
          ),
          GoldenTestScenario(
            name: 'hero without a guide',
            child: const GuideHero(
              state: 'Pas de guide',
              stateMuted: true,
              channel: 'Novo19',
              channelInfo: 'Belgique',
              title: 'Novo19',
              titleMuted: true,
              meta: 'Généralistes · Belgique',
            ),
          ),
          GoldenTestScenario(
            name: 'pills',
            child: const GuidePillRow(
              selected: 0,
              pills: [
                GuidePill.icon(ScreenOneIcons.search, label: 'Recherche'),
                GuidePill('Mes chaînes', count: '12', selected: true),
                GuidePill('Récentes', count: '4'),
                GuidePill(
                  'Sport · beIN SPORTS',
                  count: '6',
                  look: GuidePillLook.chosen,
                  drill: true,
                ),
                GuidePill('Info', count: '31'),
                GuidePill('Sport', look: GuidePillLook.back),
              ],
            ),
          ),
          GoldenTestScenario(
            name: 'ruler and grid',
            child: SizedBox(
              width: 1920,
              height: GuideRuler.height + 6 + 3 * GuideMetrics.rowExtent,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(left: GuideMetrics.programsLeft),
                    child: GuideRuler(
                      ticks: ['20:00', '20:30', '21:00', '21:30', '22:00'],
                      now: 107,
                      clock: '21:47',
                      window: 60,
                    ),
                  ),
                  const SizedBox(height: 6),
                  // Three rows of the grid, without the rest of its height.
                  Expanded(
                    child: ClipRect(
                      child: OverflowBox(
                        alignment: Alignment.topLeft,
                        maxHeight: GuideGrid.size.height,
                        child: GuideGrid(
                          rowCount: 3,
                          topRow: 0,
                          now: 107,
                          window: 60,
                          row: (context, index) => [
                            GuideRow(
                              number: '2',
                              card: const GuideChannelCard(
                                name: 'France 2',
                                logo: _logo,
                                rowSelected: true,
                              ),
                              window: 60,
                              rowSelected: true,
                              selected: 1,
                              slots: [
                                slot(
                                  20,
                                  70,
                                  'Le journal',
                                  time: '20:20 – 21:10',
                                  past: true,
                                ),
                                slot(
                                  70,
                                  165,
                                  'Rugby',
                                  time: '21:10 – 22:45',
                                  live: true,
                                  progress: 0.39,
                                ),
                                slot(
                                  165,
                                  190,
                                  'Le journal de la nuit',
                                  time: '22:45 – 23:10',
                                ),
                              ],
                            ),
                            GuideRow(
                              number: '13',
                              card: const GuideChannelCard(name: 'BFMTV'),
                              window: 60,
                              slots: [
                                slot(
                                  0,
                                  120,
                                  'Le fil de l’info',
                                  time: '20:00 – 22:00',
                                  live: true,
                                  progress: 0.9,
                                ),
                                slot(
                                  120,
                                  240,
                                  'Le grand débat',
                                  time: '22:00 – 24:00',
                                ),
                              ],
                            ),
                            GuideRow(
                              number: '',
                              card: const GuideChannelCard(
                                name: 'Novo19',
                                country: 'BE',
                                selected: true,
                              ),
                              window: 60,
                              slots: [
                                slot(
                                  0,
                                  300,
                                  'Programme non communiqué',
                                  missing: true,
                                ),
                              ],
                            ),
                          ][index],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          GoldenTestScenario(
            name: 'behind the guide',
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 40,
              children: [
                GuideBackdrop(name: 'France 2', logo: _logo),
                GuideBackdrop(name: 'Novo19'),
              ],
            ),
          ),
          GoldenTestScenario(
            name: 'behind the guide, the picture of the programme',
            child: const GuidePicture(
              image: TestPicture(width: 1280, height: 720),
            ),
          ),
        ],
      ),
    ),
  );

  await goldenTest(
    'the mini-guide',
    fileName: 'mini_guide',
    builder: () => GoldenTestGroup(
      columns: 1,
      children: [
        GoldenTestScenario(
          name: 'channels',
          child: const Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              MiniGuideRow(
                name: 'France 2',
                logo: _logo,
                number: '2',
                title: 'Rugby : Toulouse – La Rochelle',
                time: '21:10 – 22:45',
                progress: 0.39,
                current: 'En cours',
                mine: true,
                selected: true,
              ),
              MiniGuideRow(
                name: 'BFMTV',
                number: '13',
                title: 'Le fil de l’info',
                time: '20:00 – 22:00',
                progress: 0.9,
                mine: true,
              ),
              MiniGuideRow(
                name: 'Arte',
                title: 'Le dessous des cartes',
                time: '21:40 – 21:55',
                progress: 0.5,
                selected: true,
                onStar: true,
              ),
              MiniGuideRow(
                name: 'Novo19 Télévision régionale',
                country: 'BE',
                title: 'Programme non communiqué',
                titleMuted: true,
                time: 'Guide des programmes absent',
              ),
            ],
          ),
        ),
        GoldenTestScenario(
          name: 'lists',
          child: const Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 6,
            children: [
              MiniGuideItem('Sport', back: true),
              MiniGuideItem('Tout', count: '40', current: true),
              MiniGuideItem('beIN SPORTS', count: '6', selected: true),
              MiniGuideItem('Cinéma', count: '18', drill: true),
            ],
          ),
        ),
        GoldenTestScenario(
          name: 'detail',
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 40,
            children: [
              MiniGuideDetail(
                name: 'France 2',
                logo: _logo,
                liveLabel: 'En direct',
                time: '21:10 – 22:45 · Il reste 58 min',
                title: 'Rugby : Toulouse – La Rochelle',
                meta: 'Top 14 · -10',
                overview:
                    'Choc au sommet entre le champion en titre et son '
                    'dauphin, pour la 12e journée du championnat.',
                nextLabel: 'À suivre',
                next: [
                  (time: '22:45', title: 'Le journal de la nuit'),
                  (time: '23:10', title: 'Grand format · Les volcans'),
                  (time: '00:30', title: 'Météo'),
                ],
              ),
              MiniGuideDetail(
                name: 'Novo19',
                liveLabel: 'En direct',
                time: 'Guide des programmes absent',
                title: 'Novo19',
                meta: 'Généralistes',
              ),
            ],
          ),
        ),
      ],
    ),
  );

  await goldenTest(
    'the options of a live channel',
    fileName: 'live_options',
    builder: () => GoldenTestGroup(
      columns: 1,
      children: [
        GoldenTestScenario(
          name: 'options',
          child: const SizedBox(
            width: LiveOptions.width,
            height: 820,
            child: LiveOptions(
              title: 'Options de la chaîne',
              rows: [
                LiveOptionRow(
                  label: 'Mes chaînes',
                  value: 'Oui · n° 2',
                  on: true,
                ),
                LiveOptionRow(
                  label: 'Version',
                  sub: 'FHD · HD · Secours',
                  value: 'Auto · FHD',
                  selected: true,
                ),
                LiveOptionRow(label: 'Audio', value: 'Français'),
                LiveOptionRow(
                  label: 'Sous-titres',
                  value: 'Français (forcés)',
                  on: true,
                ),
                LiveOptionRow(label: 'Format d’image', value: 'Original'),
                LiveOptionRow(
                  label: 'Informations techniques',
                  value: 'Masquées',
                ),
              ],
            ),
          ),
        ),
        GoldenTestScenario(
          name: 'technical information and subtitles',
          child: const DecoratedBox(
            decoration: _picture,
            child: Padding(
              padding: EdgeInsets.all(40),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 60,
                children: [
                  LiveTechCard(
                    title: 'Informations techniques',
                    lines: [
                      (
                        label: 'Version',
                        value: 'FHD · 1 sur 3 · choix automatique',
                      ),
                      (label: 'Vidéo', value: 'H.264 · 1920×1080 · 50 i/s'),
                      (label: 'Audio', value: 'AAC 2.0 · Français'),
                      (label: 'Mémoire tampon', value: '3,4 s'),
                      (label: 'Source', value: 'Xtream Codes'),
                    ],
                  ),
                  SubtitleLines([
                    'Ce soir, la Rochelle peut prendre la tête',
                    'du championnat.',
                  ]),
                ],
              ),
            ),
          ),
        ),
      ],
    ),
  );

  await goldenTest(
    'a trouble',
    fileName: 'trouble',
    builder: () => GoldenTestGroup(
      columns: 1,
      children: [
        GoldenTestScenario(
          name: 'another device uses the subscription',
          child: const SizedBox(
            width: 1600,
            height: 900,
            child: DecoratedBox(
              decoration: _picture,
              child: TroubleScreen(
                watched: TroubleWatched(
                  logo: ChannelLogo(name: 'M6'),
                  title: '6 · M6',
                  subtitle: 'Kaamelott : Premier Volet · 21:10 – 23:15',
                ),
                title: 'Un autre appareil utilise votre abonnement',
                text:
                    'Votre abonnement permet un seul écran à la fois : la '
                    'lecture s’est arrêtée ici quand un autre appareil a '
                    'démarré.',
                buttons: [
                  GlassButton(
                    label: 'Reprendre ici',
                    selected: true,
                    onPressed: _none,
                  ),
                  GlassButton(
                    label: 'Retour au guide TV',
                    selected: false,
                    onPressed: _none,
                  ),
                  GlassButton.discreet(
                    label: 'Détails',
                    selected: false,
                    onPressed: _none,
                  ),
                ],
                footer: TroubleNote(
                  'Reprendre ici arrêtera la lecture sur l’autre appareil.',
                ),
              ),
            ),
          ),
        ),
        GoldenTestScenario(
          name: 'details',
          child: const SizedBox(
            width: SlidingPanel.width,
            height: 900,
            child: TroubleDetails(
              title: 'Détails',
              text: 'À transmettre à votre fournisseur si le problème dure.',
              lines: [
                (label: 'Chaîne', value: 'TF1 · 3 versions essayées'),
                (label: 'FHD', value: 'Pas de réponse'),
                (label: 'HD 1', value: 'Introuvable'),
                (label: 'HD 2', value: 'Refusée par le serveur'),
                (label: 'Serveur', value: 'Répond normalement'),
                (label: 'Heure', value: '21:47'),
              ],
              hint: 'Retour pour fermer',
            ),
          ),
        ),
      ],
    ),
  );

  await goldenTest(
    'a panel of the guide',
    fileName: 'guide_panel',
    builder: () => GoldenTestGroup(
      columns: 1,
      children: [
        GoldenTestScenario(
          name: 'the pills of a visit, of the countries, of a list',
          child: const Padding(
            padding: EdgeInsets.all(12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 10,
              children: [
                GuidePill(
                  'Brésil',
                  value: 'visite',
                  look: GuidePillLook.chosen,
                  close: true,
                ),
                GuidePill(
                  'Brésil',
                  value: 'visite',
                  look: GuidePillLook.chosen,
                  close: true,
                  selected: true,
                ),
                GuidePill('Pays et régions', value: 'France +2'),
                GuidePill(
                  'Liste',
                  value: 'EU | FRANCE GENERALE',
                  look: GuidePillLook.chosen,
                ),
              ],
            ),
          ),
        ),
        GoldenTestScenario(
          name: 'the countries and regions',
          child: const SizedBox(
            width: PickPanel.width,
            height: 1080,
            child: PickPanel(
              title: 'Pays et régions',
              rows: [
                (
                  label: 'France',
                  sub: 'Affiché',
                  ticked: true,
                  actions: ['Ne plus afficher'],
                ),
                (
                  label: 'International',
                  sub: 'Affiché',
                  ticked: true,
                  actions: ['Ne plus afficher'],
                ),
                (
                  label: 'Afrique',
                  sub: 'Afrique · 312 chaînes',
                  ticked: false,
                  actions: ['Parcourir', 'Toujours afficher'],
                ),
                (
                  label: 'Brésil',
                  sub: 'En visite',
                  ticked: false,
                  actions: ['Terminer la visite', 'Toujours afficher'],
                ),
                (
                  label: 'États-Unis',
                  sub: 'Amériques · 6 110 chaînes',
                  ticked: false,
                  actions: ['Parcourir', 'Toujours afficher'],
                ),
                (
                  label: 'Monde arabe',
                  sub: 'Monde arabe · 1 204 chaînes',
                  ticked: false,
                  actions: ['Parcourir', 'Toujours afficher'],
                ),
                (
                  label: 'Québec',
                  sub: 'Amériques · 1 chaîne',
                  ticked: false,
                  actions: ['Parcourir', 'Toujours afficher'],
                ),
                (
                  label: 'Suisse',
                  sub: 'Europe · 88 chaînes',
                  ticked: false,
                  actions: ['Parcourir', 'Toujours afficher'],
                ),
              ],
              selected: 3,
              action: 1,
              footer: '112 pays et régions',
            ),
          ),
        ),
        GoldenTestScenario(
          name: 'the provider’s lists',
          child: const SizedBox(
            width: PickPanel.width,
            height: 1080,
            child: PickPanel(
              title: 'Listes du fournisseur',
              rows: [
                (
                  label: 'EU | FRANCE GENERALE',
                  sub: '46 chaînes · 105 entrées',
                  ticked: true,
                  actions: [],
                ),
                (
                  label: 'EU | FRANCE SPORT',
                  sub: '38 chaînes · 92 entrées',
                  ticked: false,
                  actions: [],
                ),
                (
                  label: 'VIP | FIFA PLUS',
                  sub: '22 chaînes · 32 entrées',
                  ticked: false,
                  actions: [],
                ),
              ],
              selected: 0,
              footer: '33 listes pour France, International',
            ),
          ),
        ),
      ],
    ),
  );

  await goldenTest(
    'the showcase: banner and cards',
    fileName: 'showcase',
    builder: () => GoldenTestGroup(
      columns: 2,
      children: [
        GoldenTestScenario(
          name: 'banner, without a logo',
          child: const ShowcaseHero(
            title: 'L’Odyssée',
            rating: '8,0',
            info: '2026 · Aventure, Action · 2 h 52',
            badges: ['4K', 'VF'],
            overview:
                'Après la guerre de Troie, Ulysse entreprend un long et '
                'périlleux voyage pour regagner Ithaque, où l’attendent sa '
                'femme Pénélope et son fils Télémaque.',
            progress: 0.41,
            progressLabel: 'Il reste 41 min',
          ),
        ),
        GoldenTestScenario(
          name: 'banner, with a logo',
          child: const ShowcaseHero(
            title: 'Dune',
            logo: _logo,
            info: '2026 · Science-fiction',
          ),
        ),
        GoldenTestScenario(
          name: 'banner, a long name in two',
          child: const ShowcaseHero(
            title: 'Noir comme neige : Chute libre',
            info: '2026 · Crime · 1 h 27',
          ),
        ),
        for (final (name, title, poster) in [
          ('card, a poster only', 'Fjord', _poster),
          ('card, no picture', 'Berserk - La Bataille de Doldrey', null),
        ])
          GoldenTestScenario(
            name: name,
            child: _Room(
              ShowcaseCard(
                title: title,
                image: null,
                poster: poster,
                state: ShowcaseCardState.inRow,
              ),
            ),
          ),
        for (final (name, state, progress) in [
          ('card, selected', ShowcaseCardState.selected, 0.41),
          ('card, in the row', ShowcaseCardState.inRow, null),
          ('card, under the menu', ShowcaseCardState.underMenu, null),
          ('card, next row', ShowcaseCardState.next, null),
        ])
          GoldenTestScenario(
            name: name,
            child: _Room(
              ShowcaseCard(
                title: 'Les Anneaux de pouvoir',
                image: _still,
                state: state,
                progress: progress,
              ),
            ),
          ),
        for (final (name, state) in [
          ('« Tout voir », selected', ShowcaseCardState.selected),
          ('« Tout voir », in the row', ShowcaseCardState.inRow),
        ])
          GoldenTestScenario(
            name: name,
            child: _Room(
              SeeAllCard(
                label: 'Tout voir',
                posters: const [_poster, _poster, _poster],
                state: state,
              ),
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
  Widget build(BuildContext context) => GlassBackdrop(
    background: const DecoratedBox(decoration: _picture),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(40, 30, 40, 70),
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

const List<TitleRating> _ratings = [
  (brand: RatingBrand.imdb, name: 'IMDb', score: '6,6'),
  (brand: RatingBrand.freshTomato, name: 'Rotten Tomatoes', score: '94 %'),
  (brand: RatingBrand.rottenTomato, name: 'Rotten Tomatoes', score: '30 %'),
  (brand: RatingBrand.metacritic, name: 'Metacritic', score: '35'),
  (brand: RatingBrand.tmdb, name: 'TMDB', score: '6,8'),
];
