# Logo

The logo of Screen One is **S¹**: a white S with a champagne 1 above it, in
Inter Tight SemiBold (600), the font of the app's titles. These SVG files are
the sources of the logo and of the app icons (`DECISIONS.md`, point 6).

| Folder | What it holds |
|---|---|
| `01-symbole` | S¹ alone: on dark (champagne material or plain), on light, white, black, and a bolder version for small sizes |
| `02-logo` | S¹ then « Screen One », on one line (`horizontal-*`) or stacked (`empile-*`), in the same versions |
| `03-icones-app/source` | The icon: S¹ on its dark tile, square, rounded, maskable, and for small sizes |
| `03-icones-app/android/source` | The layers of the Android adaptive icon, and the Android TV banner |
| `03-icones-app/macos/source` | The macOS icon: the rounded icon on Apple's grid (an 824 px tile, 100 px from each edge of 1024), and its version for small sizes |
| `04-web/favicon.svg` | The favicon |

## Rules

- **Proportions**: the 1 is half as tall as the S, its top level with the
  top of the S. On one line, the S is 1.5 times as tall as the capitals of
  the name, and the space between the 1 and the name is 0.55 times their
  height.
- **Colors**, from `ScreenOneColors`: the S and the name in `text`
  (`#F5F5F7`); the 1 in the champagne material of the main button, from
  `champagneTop` (`#E8C98C`) to `champagneBottom` (`#DBB572`). Under 48 px,
  in print or in embroidery, the 1 is plain `champagne` (`#E3C07E`). On a
  light background: the S in `#0B0B0E`, the 1 in `#9C7838`.
- **Smallest sizes on screen**: the symbol 48 px tall, then its version for
  small sizes down to 16 px; the logo on one line 120 px wide, the stacked
  logo 80 px wide. Below, the symbol alone.
- **Clear space** around the logo: at least the height of the 1.
- **Never**: move, resize or recolor the 1; write « S1 » as text; add a
  glow, a shadow, an outline or a gradient of other colors; write the name in
  capitals; stretch or rotate the logo; set it on a busy picture without a
  dark veil.

## Where the app uses them

| In the app | Made from |
|---|---|
| `ScreenOneLogo` (`packages/design_system`): the logo of the first launch and of the TV guide | `02-logo/horizontal-fond-sombre.svg`, its paths copied into `logo_art.dart` |
| The logo of the page the phone opens | The same paths, its 1 plain |
| Android adaptive icon: `res/drawable/ic_launcher_*.xml`, `res/mipmap-anydpi-v26/` | `03-icones-app/android/source/ic_launcher_*.svg` |
| Android 7 icons: `res/mipmap-*dpi/ic_launcher.png` | `03-icones-app/source/icone-arrondie-apercu.svg`; `icone-carree-petites-tailles.svg` while the S is under 48 px |
| Android TV banner: `res/drawable-xhdpi/tv_banner.png` | `03-icones-app/android/source/tv-banner.svg` |
| Windows icon: `windows/runner/resources/app_icon.ico` | As the Android 7 icons, 16 to 256 px |
| macOS icon: `macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_*.png` | `03-icones-app/macos/source/icone-macos.svg` from 128 px; `icone-macos-petites-tailles.svg` from 16 to 64 px |

## To do

The letters were built from Inter with a tighter spacing, to match Inter
Tight: both fonts draw the same letters, only their spacing differs. The
files are to be made again from the `InterTight.ttf` of `design_system`;
`logo_art.dart` and the icons will then follow.
