# libmpv in Screen One for macOS

Screen One plays videos with **mpv**, through `Mpv.framework`, a library of
its own, separate from the app: you may replace it with a build of your own
(then sign the app again, for example with `codesign --force --deep -s -`).

`Mpv.framework` is linked by `build_libmpv.sh` (in
`third_party/media_kit_libs_macos_video/macos/libmpv/` of the source of
Screen One) from the static libraries of **MPVKit 1.1.1**, its LGPL build:
https://github.com/mpvkit/MPVKit/releases/tag/1.1.1. MPVKit's build scripts
name the exact version of each source.

## Source code

The source of each part is public, at the address below, and MPVKit's build
scripts, at the release above, say how it was built. On request, for three
years from the date of each release of Screen One, we also send the complete
source of these parts, for no more than the cost of sending it: ask in the
issues of https://github.com/Ieandre/screen-one.

## Parts and licenses

| Part | Version | License | Source |
|---|---|---|---|
| mpv | 0.42.0 | LGPL-2.1-or-later (built without its GPL parts) | https://github.com/mpv-player/mpv |
| FFmpeg | n9.1 | LGPL-2.1-or-later; LGPL-3.0-or-later as built with GnuTLS | https://ffmpeg.org |
| GnuTLS | MPVKit gnutls-build 3.8.11 | LGPL-2.1-or-later | https://gnutls.org |
| Nettle, Hogweed | MPVKit gnutls-build 3.8.11 | LGPL-3.0-or-later (or GPL-2.0-or-later) | https://www.lysator.liu.se/~nisse/nettle/ |
| GMP | MPVKit gnutls-build 3.8.11 | LGPL-3.0-or-later (or GPL-2.0-or-later) | https://gmplib.org |
| OpenSSL | 3.3.5 | Apache-2.0 | https://www.openssl.org |
| libass | MPVKit libass-build 0.17.5 | ISC | https://github.com/libass/libass |
| FreeType | MPVKit libass-build 0.17.5 | FreeType License (FTL) | https://freetype.org |
| FriBidi | MPVKit libass-build 0.17.5 | LGPL-2.1-or-later | https://github.com/fribidi/fribidi |
| HarfBuzz | MPVKit libass-build 0.17.5 | MIT ("Old MIT") | https://github.com/harfbuzz/harfbuzz |
| libunibreak | MPVKit libass-build 0.17.5 | Zlib | https://github.com/adah1972/libunibreak |
| libplacebo | MPVKit libplacebo-build 7.387.0 | LGPL-2.1-or-later | https://code.videolan.org/videolan/libplacebo |
| MoltenVK | MPVKit moltenvk-build 1.4.2 | Apache-2.0 | https://github.com/KhronosGroup/MoltenVK |
| shaderc, glslang, SPIRV-Tools | MPVKit libshaderc-build 2025.5.0 | Apache-2.0; glslang: BSD-3-Clause and others | https://github.com/google/shaderc |
| Little CMS | MPVKit lcms2-build 2.17.0 | MIT | https://github.com/mm2/Little-CMS |
| libdovi | MPVKit libdovi-build 3.3.2 | MIT | https://github.com/quietvoid/dovi_tool |
| dav1d | MPVKit libdav1d-build 1.5.3 | BSD-2-Clause | https://code.videolan.org/videolan/dav1d |
| uavs3d | MPVKit libuavs3d-build 1.2.1-fix | BSD-3-Clause | https://github.com/uavs3/uavs3d |
| uchardet | MPVKit libuchardet-build 0.0.8 | LGPL-2.1-or-later (or MPL-1.1, or GPL-2.0-or-later) | https://www.freedesktop.org/wiki/Software/uchardet/ |
| libbluray | MPVKit libbluray-build 1.4.0 | LGPL-2.1-or-later | https://code.videolan.org/videolan/libbluray |
| LuaJIT | MPVKit libluajit-build 2.1.0-fix | MIT | https://luajit.org |

Portions of this software are copyright © The FreeType Project
(https://freetype.org). All rights reserved.

The full text of each license is in this folder: `LGPL-2.1.txt`,
`LGPL-3.0.txt` (with the GNU GPL version 3 it builds on), `Apache-2.0.txt`,
`MIT.txt`, `BSD-2-Clause.txt`, `BSD-3-Clause.txt`, `ISC.txt`, `Zlib.txt` and
`FTL.txt`. The copyright notices of each part are in its source, at the
addresses above.
