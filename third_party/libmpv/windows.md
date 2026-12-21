# libmpv in Screen One for Windows

Screen One plays videos with **mpv**, through `libmpv-2.dll`, a library of
its own, separate from the app: you may replace it with a build of your own.

`libmpv-2.dll` is the LGPL build of **mpv-winbuild**, version
`20261209-git-afd386480c` (`mpv-dev-lgpl-x86_64-20261209-git-afd386480c.7z`):
https://github.com/zhongfly/mpv-winbuild. It is mpv `v0.42.0-269-gafd386480`,
built without its GPL parts, with FFmpeg and the libraries that
mpv-winbuild-cmake links into its LGPL build, statically:
https://github.com/shinchiro/mpv-winbuild-cmake (its README lists them, with
their sources). A copy of the archive is kept in the release
`libmpv-20261209-afd386480c` of https://github.com/Ieandre/screen-one.

## Source code

The source of each part is public, at the addresses above and below. On
request, for three years from the date of each release of Screen One, we
also send the complete source of these parts, for no more than the cost of
sending it: ask in the issues of https://github.com/Ieandre/screen-one.

## Main parts and licenses

| Part | License | Source |
|---|---|---|
| mpv | LGPL-2.1-or-later (built without its GPL parts) | https://github.com/mpv-player/mpv |
| FFmpeg | LGPL-3.0-or-later | https://ffmpeg.org |
| curl | curl License | https://curl.se |
| libass | ISC | https://github.com/libass/libass |
| FreeType | FreeType License (FTL) | https://freetype.org |
| FriBidi | LGPL-2.1-or-later | https://github.com/fribidi/fribidi |
| HarfBuzz | MIT ("Old MIT") | https://github.com/harfbuzz/harfbuzz |
| libunibreak | Zlib | https://github.com/adah1972/libunibreak |
| libplacebo | LGPL-2.1-or-later | https://code.videolan.org/videolan/libplacebo |
| shaderc, glslang, SPIRV-Cross, Vulkan loader | Apache-2.0; glslang: BSD-3-Clause and others | https://github.com/google/shaderc |
| Little CMS | MIT | https://github.com/mm2/Little-CMS |
| uchardet | LGPL-2.1-or-later (or MPL-1.1, or GPL-2.0-or-later) | https://www.freedesktop.org/wiki/Software/uchardet/ |
| libbluray, libudfread | LGPL-2.1-or-later | https://code.videolan.org/videolan/libbluray |
| libxml2 | MIT | https://gitlab.gnome.org/GNOME/libxml2 |
| libjpeg-turbo | BSD-3-Clause, IJG, Zlib | https://libjpeg-turbo.org |
| libpng | libpng License | http://www.libpng.org |
| LuaJIT | MIT | https://luajit.org |
| zimg | WTFPL | https://github.com/sekrit-twc/zimg |
| soxr | LGPL-2.1-or-later | https://sourceforge.net/projects/soxr/ |

Beside it, from media_kit_libs_windows_video
(https://github.com/media-kit/media-kit): ANGLE (`libEGL.dll`,
`libGLESv2.dll`, BSD-3-Clause, https://chromium.googlesource.com/angle/angle),
SwiftShader (`vk_swiftshader.dll`, Apache-2.0,
https://github.com/google/swiftshader), the Vulkan loader (`vulkan-1.dll`,
Apache-2.0) and Microsoft's `d3dcompiler_47.dll` (redistributable).

Portions of this software are copyright © The FreeType Project
(https://freetype.org). All rights reserved.

The full text of each license is in this folder: `LGPL-2.1.txt`,
`LGPL-3.0.txt` (with the GNU GPL version 3 it builds on), `Apache-2.0.txt`,
`MIT.txt`, `BSD-2-Clause.txt`, `BSD-3-Clause.txt`, `ISC.txt`, `Zlib.txt`,
`FTL.txt`, `curl.txt`, `IJG.txt`, `libpng-2.0.txt` and `WTFPL.txt`. The
copyright notices of each part are in its source, at the addresses above.
