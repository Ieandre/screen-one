# Releasing

A version is published by pushing a tag `vX.Y.Z` on a commit of `main`,
equal to the version of `app/pubspec.yaml` (`DECISIONS.md`, point 2). Its
notes, in English, are `docs/releases/vX.Y.Z.md`.

`.github/workflows/release.yml` then builds, with the TMDB key of the
official versions:

| File | For | Signed |
|---|---|---|
| `screen-one.apk` | Android TV, Google TV, Fire TV; 32 and 64-bit | With the release key of the project |
| `screen-one-windows.zip` | Windows 10 and 11, 64-bit | Not yet |
| `screen-one-macos.dmg` | macOS 12 or later; Apple and Intel chips | Not yet: ad hoc only, which Apple chips require |

It publishes the three together in the latest release, then puts the
website up to date. If one of them fails, nothing is published.

## Secrets of the `release` environment

They are in the `release` environment of the repository on GitHub, open to
`v*` tags only, and in no file of the repository. A secret is set from a file
or from what is typed, without showing it:

```sh
gh secret set <NAME> --env release < <file>   # from a file
gh secret set <NAME> --env release            # typed, hidden
```

| Secret | What it is |
|---|---|
| `SCREEN_ONE_KEYSTORE_BASE64` | The release key of the APKs, a `.jks` file, in base64 |
| `SCREEN_ONE_KEYSTORE_PASSWORD` | Its password |
| `TMDB_API_KEY` | The TMDB key of the official versions |

## The macOS app, not signed yet

macOS blocks the app the first time, because Apple has not checked it. The
viewer drags Screen One to Applications, opens it once, then goes to System
Settings, Privacy & Security, and chooses « Open Anyway ».

Signing it with a Developer ID and having Apple notarize it removes this
step. It takes a paid Apple Developer account. The workflow that does it, and
how to set its five secrets, are in the history of this repository: commit
`9e8fbdd`, `.github/workflows/release.yml` and `docs/releases/README.md`.

## Before a release

- The 32-bit APK is checked on the reference box (`CLAUDE.md`).
- The CI of the commit is green: Android, Windows and macOS each build, and
  the Windows and macOS players play the public test videos.
