# Contributing

## Setup

1. Install Flutter 3.50.2, the version pinned in the root `pubspec.yaml`.
2. Run `flutter pub get` at the repository root.
3. Enable the repository hooks: `git config core.hooksPath .githooks`.

## Checks

Every pull request runs them in GitHub Actions; run them locally first:

```sh
dart format --output=none --set-exit-if-changed app packages tool
flutter analyze --fatal-infos
cd packages/core && dart test   # pure Dart modules
cd app && flutter test          # the app and the Flutter modules
dart run tool/check_licenses.dart
```

- Analysis uses `very_good_analysis`: zero warnings, infos included.
- Generated code (`*.freezed.dart`) is committed. After changing a model, run `dart run build_runner build -d` in its package; the CI checks that the generated code is up to date.
- Tests use invented data only: no real provider address, credential, or catalog.
- Logic modules (`core`, `sources`, `sorting`, `metadata`, `database`) keep at least 90 % line coverage.
- Golden images are produced and compared on Linux only, in GitHub Actions. Never update them on Windows or macOS: their rendering differs.
- Every dependency, indirect ones included, must be under an allowed license (MIT, BSD, Apache-2.0, MPL-2.0, Zlib).

## Rules the tools do not check

- **Texts:** no displayed text in code. Every text lives in the ARB files of `app/lib/l10n`, always in English and French together.
- **Visual values:** no color, size, spacing, radius or duration in code. They come from `design_system`.
- **Redaction:** no stream URL, credential or server name in a log, an error message, an exception or a crash report. Everything goes through the redaction of `core`.
- **Errors:** expected errors are sealed types of `core`. No empty `catch`, no silently swallowed error, no error code shown to the user.
- **Time:** logic reads the time from the `Clock` of `core`, never from `DateTime.now()`.
- **State:** Riverpod 3 API only. No `StateNotifier`, `StateProvider`, `ChangeNotifierProvider` or `legacy.dart` import.
- **Dependencies:** a new dependency must be maintained, under an allowed license, available in 32 bits, and free of Google services (Fire TV devices have none).

## Git

- `main` only changes through a branch and a pull request, with every check green.
- Commit messages follow [Conventional Commits](https://www.conventionalcommits.org/) (`feat:`, `fix:`, `chore:`…), in English.
- Code, comments, file names and documentation are in English. `DECISIONS.md` stays in French.
