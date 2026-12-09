# Screen One

Free and open-source IPTV player for Android TV, Google TV, Fire TV and Windows, built with Flutter.

Screen One is an empty player: it ships no content and no channel list. Each user adds their own subscription (Xtream Codes, M3U playlist, XMLTV guide).

> **Status:** early development. There is nothing to install yet.

## Platforms

- Android TV and Google TV: Android 7.0 (API 24) or later, 32 and 64 bits
- Fire TV: Fire OS 6 or later
- Windows 10 and 11, 64 bits

## Repository layout

| Path | Content |
|---|---|
| `app/` | The Flutter app: screens, navigation, translations. It assembles the modules. |
| `packages/core` | Models, interfaces, expected errors, redaction, clock. Pure Dart, depends on nothing. |
| `packages/sources` | Xtream Codes, M3U and XMLTV. Pure Dart. |
| `packages/sorting` | Channel sorting, clean titles, badges. Pure Dart. |
| `packages/metadata` | TMDB metadata. Pure Dart. |
| `packages/database` | Local database and search. |
| `packages/design_system` | Components and visual values of the design board. |
| `tool/` | Repository checks: coverage, licenses. |
| `design/` | Sources of the design board. |
| `outils/` | Python prototypes and the secret leak check. |
| `essais/` | Throwaway trial apps of step 0, outside the workspace. |
| `DECISIONS.md` | Every decision, in French. It is the source of truth. |

Modules depend on `core` only, never on each other; only `app` assembles them.

## Building

Flutter 3.50.2 is required: the version is pinned in the root `pubspec.yaml`.

```sh
flutter pub get          # once, at the repository root: one lock file for the whole workspace
cd app && flutter run
```

See [CONTRIBUTING.md](CONTRIBUTING.md) for the checks every change must pass.

## License

[Mozilla Public License 2.0](LICENSE).
