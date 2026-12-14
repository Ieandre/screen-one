import 'dart:io';

import 'package:alchemist/alchemist.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

/// Reference images of the settings (`Parametres.dc.html`): made and
/// compared under Linux only, in the CI (`flutter_test_config.dart`).
Future<void> main() async {
  if (!Platform.isLinux) {
    test('reference images of the settings', () {}, skip: 'Linux');
    return;
  }

  await goldenTest(
    'the sections of the settings',
    fileName: 'settings_sections',
    builder: () => GoldenTestGroup(
      columns: 1,
      children: [
        GoldenTestScenario(
          name: 'at rest, shown, selected',
          child: const SizedBox(
            width: 460,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 8,
              children: [
                SettingsSectionTab('Abonnements', onPressed: _none),
                SettingsSectionTab(
                  'Lecture',
                  current: true,
                  selected: false,
                  onPressed: _none,
                ),
                SettingsSectionTab(
                  'Direct et guide TV',
                  current: true,
                  selected: true,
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
    'the settings',
    fileName: 'settings',
    builder: () => GoldenTestGroup(
      columns: 1,
      children: [
        GoldenTestScenario(
          name: '« Abonnements », the sections selected',
          child: _Screen(
            SettingsLayout(
              logo: const ScreenOneLogo.small('Screen One'),
              title: 'Paramètres',
              sections: _sections(current: 0, selected: 0),
              panel: SettingsList(
                items: [
                  SettingsItems.subscription(
                    const SubscriptionHeader(
                      title: 'Votre abonnement',
                      address: 'tv.example.net:8080',
                      facts:
                          'Actif jusqu’au 14 mars 2027 · 2 écrans · Mis à '
                          'jour il y a 2 h',
                    ),
                  ),
                  ..._rows([
                    ('Mettre à jour maintenant', null, SettingEnd.none),
                    (
                      'Mise à jour automatique',
                      'Chaque nuit',
                      SettingEnd.chevron,
                    ),
                    ('Guide TV', 'Celui du fournisseur', SettingEnd.chevron),
                    ('Serveurs de secours', 'Aucun', SettingEnd.chevron),
                    ('Modifier l’abonnement', null, SettingEnd.none),
                  ]),
                  SettingsItems.row(
                    const SettingRow(
                      label: 'Supprimer l’abonnement',
                      end: SettingEnd.none,
                      danger: true,
                      onPressed: _none,
                    ),
                  ),
                  SettingsItems.gap,
                  ..._rows([('Ajouter un abonnement', null, SettingEnd.none)]),
                ],
              ),
            ),
          ),
        ),
        GoldenTestScenario(
          name: '« Profils », an avatar selected',
          child: _Screen(
            SettingsLayout(
              logo: const ScreenOneLogo.small('Screen One'),
              title: 'Paramètres',
              sections: _sections(current: 1),
              panel: SettingsList(
                selected: 0,
                items: [
                  SettingsItems.profiles(
                    const SettingsProfiles([
                      Avatar(
                        name: 'Camille',
                        color: AvatarColor.gold,
                        selected: false,
                        onPressed: _none,
                      ),
                      Avatar(
                        name: 'Sam',
                        color: AvatarColor.blue,
                        selected: true,
                        onPressed: _none,
                      ),
                      Avatar(
                        name: 'Léo',
                        color: AvatarColor.teal,
                        detail: 'Enfant, jusqu’à 10 ans',
                        selected: false,
                        onPressed: _none,
                      ),
                      Avatar.add(
                        label: 'Ajouter',
                        selected: false,
                        onPressed: _none,
                      ),
                    ]),
                  ),
                  SettingsItems.gap,
                  ..._rows([
                    ('Contenus pour adultes', 'Masqués', SettingEnd.lock),
                    ('Changer le code parental', null, SettingEnd.lock),
                  ]),
                ],
              ),
            ),
          ),
        ),
        GoldenTestScenario(
          name: '« Lecture », a choice open',
          child: _Screen(
            SettingsLayout(
              logo: const ScreenOneLogo.small('Screen One'),
              title: 'Paramètres',
              sections: _sections(current: 2),
              panel: SettingsList(
                selected: 3,
                items: _rows([
                  ('Langue de l’audio', 'Français', SettingEnd.chevron),
                  (
                    'Sous-titres',
                    'Si l’audio n’est pas en français',
                    SettingEnd.chevron,
                  ),
                  ('Langue des sous-titres', 'Français', SettingEnd.chevron),
                  ('Taille des sous-titres', 'Moyenne', SettingEnd.chevron),
                  ('Qualité', 'La meilleure possible', SettingEnd.chevron),
                  ('Épisode suivant automatique', null, SettingEnd.switchOn),
                  ('Écran de fin d’épisode', '1 min 40 s', SettingEnd.chevron),
                  (
                    'Adapter la fréquence de l’écran',
                    null,
                    SettingEnd.switchOff,
                  ),
                ], selected: 3),
              ),
              sheet: const SidePanel(
                open: true,
                title: 'Taille des sous-titres',
                choices: [
                  PanelChoice(label: 'Petite', onPressed: _none),
                  PanelChoice(
                    label: 'Moyenne',
                    current: true,
                    selected: true,
                    onPressed: _none,
                  ),
                  PanelChoice(label: 'Grande', onPressed: _none),
                ],
              ),
            ),
          ),
        ),
        GoldenTestScenario(
          name: '« À propos »',
          child: _Screen(
            SettingsLayout(
              logo: const ScreenOneLogo.small('Screen One'),
              title: 'Paramètres',
              sections: _sections(current: 6),
              panel: SettingsList(
                items: [
                  SettingsItems.about(
                    const AboutHeader(
                      logo: ScreenOneLogo.about('Screen One'),
                      version: 'Version 0.1.0',
                      legal:
                          'Screen One ne fournit aucune chaîne ni aucun '
                          'contenu.',
                    ),
                  ),
                  ..._rows([
                    ('Licence', 'MPL-2.0', SettingEnd.chevron),
                    ('Logiciels utilisés', null, SettingEnd.chevron),
                    ('Confidentialité', 'Rien ne quitte', SettingEnd.chevron),
                  ]),
                  SettingsItems.note(
                    const SettingsNote(
                      'Ce produit utilise l’API TMDB mais n’est ni '
                      'approuvé ni certifié par TMDB.',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        GoldenTestScenario(
          name: 'the technical information',
          child: _Screen(
            SettingsLayout(
              logo: const ScreenOneLogo.small('Screen One'),
              title: 'Paramètres',
              sections: _sections(current: 5),
              panel: SettingsList(items: _rows(const [])),
              sheet: const SidePanel(
                open: true,
                title: 'Informations techniques',
                choices: [
                  InfoLines([
                    (label: 'Version', value: '0.1.0'),
                    (label: 'Système', value: 'Android'),
                    (label: 'Lecteur', value: 'ExoPlayer (Media3)'),
                    (label: 'Effets', value: 'Complets'),
                    (label: 'Base de données', value: '64 Mo'),
                  ]),
                ],
              ),
            ),
          ),
        ),
        GoldenTestScenario(
          name: 'the software used, a license read',
          child: _Screen(
            _Licenses(
              software: SettingsList(
                width: LicensesLayout.softwareWidth,
                selected: 1,
                items: [
                  for (final (index, name) in [
                    'cupertino_icons',
                    'dio',
                    'drift',
                    'flutter_riverpod',
                  ].indexed)
                    SettingsItems.tab(
                      SettingsSectionTab(
                        name,
                        current: index == 1,
                        selected: false,
                        onPressed: _none,
                      ),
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
    'the privacy panel, with the QR code of the policy',
    fileName: 'privacy_panel',
    builder: () => GoldenTestGroup(
      columns: 1,
      children: [
        GoldenTestScenario(
          name: 'open',
          child: _Screen(
            SettingsLayout(
              logo: const ScreenOneLogo.small('Screen One'),
              title: 'Paramètres',
              sections: _sections(current: 6),
              panel: SettingsList(items: _rows(const [])),
              sheet: const SidePanel(
                open: true,
                title: 'Confidentialité',
                text:
                    'Vos identifiants restent chiffrés sur cet appareil. '
                    'Screen One n’a ni compte ni serveur : l’appli ne parle '
                    'qu’à votre fournisseur et, pour les fiches des films et '
                    'des séries, à TMDB. La politique complète est sur notre '
                    'site : scannez ce code avec votre téléphone.',
                choices: [
                  PanelQrLink(
                    link: 'https://example.org/screen-one/privacy/?lang=fr',
                    address: 'example.org/screen-one/privacy',
                    semanticLabel: 'QR code de la politique de confidentialité',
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
    'the subtitles, at each size',
    fileName: 'subtitle_sizes',
    builder: () => GoldenTestGroup(
      columns: 1,
      children: [
        for (final size in SubtitleSize.values)
          GoldenTestScenario(
            name: size.name,
            child: SubtitleLines(const ['Où étiez-vous ?'], size: size),
          ),
      ],
    ),
  );
}

void _none() {}

/// The sections of the settings, [current] shown, [selected] selected.
List<Widget> _sections({required int current, int? selected}) => [
  for (final (index, label) in [
    'Abonnements',
    'Profils',
    'Lecture',
    'Direct et guide TV',
    'Langue · Language',
    'Avancé',
    'À propos',
  ].indexed)
    SettingsSectionTab(
      label,
      current: index == current,
      selected: index == selected,
      onPressed: _none,
    ),
];

/// Rows of settings: their label, their value and their end; the one at
/// [selected] selected.
List<SettingsItem> _rows(
  List<(String, String?, SettingEnd)> rows, {
  int? selected,
}) => [
  for (final (index, (label, value, end)) in rows.indexed)
    SettingsItems.row(
      SettingRow(
        label: label,
        value: value,
        end: end,
        selected: index == selected,
        onPressed: _none,
      ),
    ),
];

/// « Logiciels utilisés », with its own controller.
class _Licenses extends StatefulWidget {
  const new({required this.software});

  final Widget software;

  @override
  State<_Licenses> createState() => _LicensesState();
}

class _LicensesState extends State<_Licenses> {
  final _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LicensesLayout(
    logo: const ScreenOneLogo.small('Screen One'),
    title: 'Logiciels utilisés',
    software: widget.software,
    license:
        'MIT License\n\nCopyright (c) 2018 Flutter China\n\nPermission is '
        'hereby granted, free of charge, to any person obtaining a copy of '
        'this software and associated documentation files (the "Software"), '
        'to deal in the Software without restriction.',
    controller: _controller,
  );
}

/// The screen of the TV.
class _Screen extends StatelessWidget {
  const new(this.child);

  final Widget child;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 1920,
    height: 1080,
    child: GlassBackdrop(
      background: const ColoredBox(color: ScreenOneColors.background),
      child: child,
    ),
  );
}
