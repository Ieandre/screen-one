# Third-party parts

What Screen One ships of others, besides its Dart and Flutter packages
(`tool/check_licenses.dart` checks those).

| Path | Content |
|---|---|
| `libmpv/windows.md` | The notice of the video engine of Windows, `libmpv-2.dll`: its parts, their licenses and where their source is. Installed as `licenses/libmpv.md`, next to `screen_one.exe` (`app/windows/CMakeLists.txt`). |
| `libmpv/macos.md` | The notice of the video engine of macOS, `Mpv.framework`. Installed in `Mpv.framework/Resources/Licenses/libmpv.md`. |
| `licenses/` | The full text of each license these notices name, from the SPDX license list. Installed beside each notice. |
| `media_kit_libs_macos_video/` | The video engine of macOS: it stands in for the package of the same name on pub.dev, whose libmpv dates from 2023 (mpv 0.36, FFmpeg 6.0). |

## The video engine of macOS

`media_kit_video` looks for a package named `media_kit_libs_macos_video` in
`pubspec.lock`, and links `Mpv.framework` from it. This package has that
name, and its framework comes from the LGPL build of
[MPVKit](https://github.com/mpvkit/MPVKit): mpv 0.42 and FFmpeg 9.1.

MPVKit ships static libraries only. When CocoaPods reads
`macos/media_kit_libs_macos_video.podspec`, `macos/libmpv/build_libmpv.sh`:

1. downloads the parts `macos/libmpv/libmpv.lock` lists, once, into
   `~/Library/Caches/org.screenone.build/libmpv` (or
   `SCREEN_ONE_LIBMPV_CACHE`), and checks each by its SHA-256;
2. links them into one dynamic library, `Mpv.framework`, for Apple and Intel
   chips, that shows mpv's functions only: it stays a separate file, which
   anyone can replace, as the LGPL asks;
3. puts the notice and the licenses in it, and wraps it in
   `macos/Frameworks/Mpv.xcframework`, which git ignores.

It runs again only when the lock file, the script, the notice or the
licenses change.

### Moving to a new MPVKit

1. In the new release of MPVKit, its `Package.swift` names each part of the
   LGPL build (the targets `_MPVKit` and `_FFmpeg`), with its address and
   checksum: the checksum of a binary target is the SHA-256 of its zip.
2. Write them in `libmpv.lock`, `Libmpv` first; add or remove parts as the
   new release does, and the system libraries in `build_libmpv.sh` if its
   `linkerSettings` change.
3. Update the versions in `libmpv/macos.md`.
4. The CI builds the app on macOS and plays the public test videos with it.
