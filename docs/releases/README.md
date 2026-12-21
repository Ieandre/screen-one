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
| `screen-one-macos.dmg` | macOS 12 or later; Apple and Intel chips | With the Developer ID of the project, and notarized by Apple |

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
| `APPLE_DEVELOPER_ID_P12_BASE64` | The « Developer ID Application » certificate and its private key, a `.p12` file, in base64 |
| `APPLE_DEVELOPER_ID_P12_PASSWORD` | The password of the `.p12` file |
| `APPLE_NOTARY_KEY_P8_BASE64` | An App Store Connect API key, a `.p8` file, in base64: Apple notarizes the disk image with it |
| `APPLE_NOTARY_KEY_ID` | The ID of that key |
| `APPLE_NOTARY_ISSUER_ID` | The issuer ID of the App Store Connect account |

### The Developer ID certificate

On the Mac of the account holder:

1. In Xcode, Settings, Accounts, the team, « Manage Certificates… »: add a
   « Developer ID Application » certificate, if there is none.
2. In Keychain Access, « My Certificates »: export « Developer ID
   Application: … » as a `.p12` file, with a password.
3. Then, in a terminal:

   ```sh
   base64 -i developer-id.p12 | gh secret set APPLE_DEVELOPER_ID_P12_BASE64 --env release
   gh secret set APPLE_DEVELOPER_ID_P12_PASSWORD --env release
   rm developer-id.p12
   ```

### The notary key

1. In App Store Connect, Users and Access, Integrations, « App Store Connect
   API », Team Keys: generate a key with the « Developer » role, and download
   its `.p8` file (Apple offers it only once).
2. The page shows the key ID and, above the keys, the issuer ID.
3. Then:

   ```sh
   base64 -i AuthKey_XXXXXXXXXX.p8 | gh secret set APPLE_NOTARY_KEY_P8_BASE64 --env release
   gh secret set APPLE_NOTARY_KEY_ID --env release
   gh secret set APPLE_NOTARY_ISSUER_ID --env release
   ```

   Keep the `.p8` file somewhere safe, out of the repository.

## Before a release

- The 32-bit APK is checked on the reference box (`CLAUDE.md`).
- The CI of the commit is green: Android, Windows and macOS each build, and
  the Windows and macOS players play the public test videos.
