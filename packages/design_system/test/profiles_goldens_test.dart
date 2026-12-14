import 'dart:io';

import 'package:alchemist/alchemist.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

/// Reference images of the components of the profiles, state by state:
/// made and compared under Linux only, in the CI
/// (`flutter_test_config.dart`).
Future<void> main() async {
  if (!Platform.isLinux) {
    test('reference images', () {}, skip: 'made under Linux only');
    return;
  }
  await goldenTest(
    'the faces of the profiles',
    fileName: 'profile_faces',
    builder: () => GoldenTestGroup(
      columns: 4,
      children: [
        GoldenTestScenario(
          name: 'the profile edited',
          child: const AvatarFace(
            name: 'Camille',
            color: AvatarColor.gold,
            diameter: ProfileEditorLayout.faceDiameter,
          ),
        ),
        GoldenTestScenario(
          name: 'menu, at rest',
          child: const MenuAvatar(
            name: 'Camille',
            color: AvatarColor.gold,
            label: 'Changer de profil',
            onPressed: _none,
          ),
        ),
        GoldenTestScenario(
          name: 'menu, selected',
          child: const SelectedPreview(
            selected: true,
            child: MenuAvatar(
              name: 'Léo',
              color: AvatarColor.teal,
              label: 'Changer de profil',
              onPressed: _none,
            ),
          ),
        ),
        GoldenTestScenario(
          name: 'colors: chosen, selected, at rest',
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 22,
            children: [
              AvatarSwatch(
                color: AvatarColor.red,
                label: 'Rouge',
                chosen: true,
                onPressed: _none,
              ),
              SelectedPreview(
                selected: true,
                child: AvatarSwatch(
                  color: AvatarColor.violet,
                  label: 'Violet',
                  onPressed: _none,
                ),
              ),
              AvatarSwatch(
                color: AvatarColor.blue,
                label: 'Bleu',
                onPressed: _none,
              ),
            ],
          ),
        ),
      ],
    ),
  );

  await goldenTest(
    'the name of a profile',
    fileName: 'profile_name',
    builder: () => GoldenTestGroup(
      columns: 2,
      children: [
        GoldenTestScenario(
          name: 'typed in',
          // Still, for the picture: the caret blinks in the app.
          child: const TickerMode(
            enabled: false,
            child: SizedBox(
              width: 600,
              child: TypedField.name(
                label: 'Nom',
                value: 'Camille',
                active: true,
                onPressed: _none,
              ),
            ),
          ),
        ),
        GoldenTestScenario(
          name: 'selected',
          child: const SelectedPreview(
            selected: true,
            child: SizedBox(
              width: 600,
              child: TypedField.name(
                label: 'Nom',
                value: 'Léo',
                onPressed: _none,
              ),
            ),
          ),
        ),
      ],
    ),
  );

  await goldenTest(
    'the parental code',
    fileName: 'parental_code',
    builder: () => GoldenTestGroup(
      columns: 1,
      children: [
        GoldenTestScenario(
          name: 'a wrong code',
          child: const SizedBox(
            width: 760,
            height: 840,
            child: PinPanel(
              open: true,
              title: 'Code parental',
              filled: 2,
              error: 'Code incorrect',
              pad: PinPad(
                onDigit: _digit,
                onErase: _none,
                eraseLabel: 'Effacer',
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

void _none() {}

void _digit(int _) {}
