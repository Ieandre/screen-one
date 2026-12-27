<p align="center">
  <img src="docs/readme/banner.webp" alt="Screen One. IPTV, the way it should look. A free and open-source player for your TV. Bring your own subscription." width="100%">
</p>

<p align="center">
  <a href="https://github.com/Ieandre/screen-one/actions/workflows/ci.yml"><img alt="CI" src="https://img.shields.io/github/actions/workflow/status/Ieandre/screen-one/ci.yml?branch=main&style=flat-square&label=CI&labelColor=16161A"></a>
  <a href="LICENSE"><img alt="License: MPL-2.0" src="https://img.shields.io/badge/license-MPL--2.0-E3C07E?style=flat-square&labelColor=16161A"></a>
  <a href="https://flutter.dev"><img alt="Flutter 3.50" src="https://img.shields.io/badge/Flutter-3.50-E3C07E?style=flat-square&logo=flutter&logoColor=F5F5F7&labelColor=16161A"></a>
  <img alt="Android TV, Google TV, Fire TV, Windows, macOS" src="https://img.shields.io/badge/Android%20TV%20%C2%B7%20Google%20TV%20%C2%B7%20Fire%20TV%20%C2%B7%20Windows%20%C2%B7%20macOS-E3C07E?style=flat-square&labelColor=16161A&label=runs%20on">
  <img alt="English and French" src="https://img.shields.io/badge/English%20%C2%B7%20Fran%C3%A7ais-E3C07E?style=flat-square&labelColor=16161A&label=speaks">
</p>

<p align="center">
  <strong>Screen One</strong> is a free and open-source IPTV player for Android TV, Google TV, Fire TV, Windows and macOS.<br>
  It gives your own subscription the finish of the great streaming services.
</p>

<p align="center">
  <a href="#screens">Screens</a> ·
  <a href="#highlights">Highlights</a> ·
  <a href="#smooth-on-modest-hardware">Performance</a> ·
  <a href="#roadmap">Roadmap</a> ·
  <a href="#building-from-source">Building</a> ·
  <a href="#contributing">Contributing</a>
</p>

<br>

> [!NOTE]
> **Screen One ships no content.** It is an empty player: you add your own subscription, as Xtream Codes, an M3U playlist or an XMLTV guide. It does not provide, sell or promote any channel or provider.

> [!IMPORTANT]
> Screen One is in active development. Its latest version is on the [website](https://ieandre.github.io/screen-one/): on a TV, type the code **4682690** in Downloader. Once installed on Android, it finds its new versions by itself and installs them when you confirm; on Windows and macOS, a new version is downloaded from the website. The [roadmap](#roadmap) shows what comes next.

## Screens

<p align="center">
  <img src="docs/readme/screenshots/home-motion.webp" alt="Moving along a row of the home screen with the remote: the artwork of each selected title fills the screen" width="100%">
</p>

### A home like a cinema

The artwork of the selected title fills the screen, and the room goes dark around it. One row at a time: this week's trends that your subscription actually has, what you were watching, your live channels, suggestions after the last title you watched, new arrivals, and your list.

### Every film and series on its own page

Cast, seasons and episodes, similar titles, and the ratings of IMDb, Rotten Tomatoes, Metacritic and TMDB, each in its own scale. The versions your provider lists apart (4K, dubbed, subtitled) come together on a single page.

<p align="center">
  <img src="docs/readme/screenshots/title.webp" alt="The page of a film" width="49%">
  <img src="docs/readme/screenshots/series.webp" alt="The episodes of a series" width="49%">
</p>

### Films and series, genre by genre

Films and Series each have their own page, with a row per genre. At the end of a row, the whole genre opens as a grid, sorted by popularity, date, rating or title.

<p align="center">
  <img src="docs/readme/screenshots/films.webp" alt="The Films page" width="49%">
  <img src="docs/readme/screenshots/grid.webp" alt="All the action films, as a grid" width="49%">
</p>

### A player that steps aside

Controls that fade away fast. Playback resumes where you stopped, picks the audio and subtitles of your language, offers to skip the intro and the recap of an episode, and counts down to the next one. When the video lacks the subtitles you need, one press shows some found online, with nothing to download or sign in to.

<p align="center">
  <img src="docs/readme/screenshots/player.webp" alt="The controls of the player, over a film" width="100%">
</p>

### One search, simple settings

Films, series, actors, channels and tonight's programs in a single search that forgives typos and accents. On Android devices with a speech service, say it instead of typing it. The settings fit in two columns, each choice one press away.

<p align="center">
  <img src="docs/readme/screenshots/search.webp" alt="The search, with the on-screen keyboard" width="49%">
  <img src="docs/readme/screenshots/settings.webp" alt="The playback settings" width="49%">
</p>

## Highlights

- **Live TV, sorted for you.** Thousands of channels are sorted by country as soon as they are imported, and the main ones of more than fifteen countries get their usual numbers. Keep your own numbered list, zap with the remote, and open the TV guide or the mini guide over the picture.
- **Credentials or a plain link.** Xtream Codes or an M3U playlist: both bring channels, films and series, with the episodes gathered by season.
- **A list worth opening.** My List shows what you know of each title beside its poster, with what to play next.
- **A profile for everyone.** Each profile keeps its own list and progress. A kids profile shows only what suits its age, behind a parental code.
- **No jargon.** The screens never say "stream", "EPG" or "M3U". Provider tags such as `FR|`, `[4K]` or `VOSTFR` leave the titles and become discreet badges.
- **Set up from your phone.** Scan the QR code on the TV and type your subscription on your phone, over your home network. Or use the remote, or the keyboard of your computer.
- **Never a broken picture.** Artwork comes from TMDB; when there is none, the app draws a typographic card.
- **Instant.** The app opens on the home screen from its local catalog, and updates it in the background.
- **Errors in plain words.** "Your subscription's server is not responding", with something to do about it. Never "HTTP 403".
- **Made for the remote, at home with a mouse.** Every screen is designed for the D-pad first. On Windows and macOS, the mouse, the keyboard and the window work as you expect: click, right-click, scroll, drag the bar, press Space to pause or F for the full screen.
- **Huge catalogs.** Hundreds of thousands of titles, paged from a local database, never loaded into memory at once.
- **Private.** Everything stays on the device, your subscription details encrypted, unless you choose to create an account.
- **On all your devices, if you want.** A free, optional account brings your subscription, your profiles and your unfinished movies to your other devices. The subscription is encrypted before it leaves: neither we nor the host can read it.

## Smooth on modest hardware

Screen One is measured on a mid-range TV box with a 32-bit system and less than 1 GB of free memory. It must hold these budgets there with margin, and missing one is a blocking bug, like a crash.

| | Budget |
|---|---|
| Navigation with the remote | 60 frames per second, at most 1 late frame in 100 |
| Cold start | 1.5 s to the first frame, 3 s to the full home screen |
| Memory outside playback | 350 MB, pictures included |
| Search | under 50 ms per key |
| Android app, 32-bit | 35 MB |

Each costly effect, such as blur, shadows or continuous motion, has a lighter version for weaker devices. On Android, ExoPlayer plays in tunnel mode on its own hardware plane, for true 4K and HDR; Windows and macOS use mpv, through media_kit.

## Platforms

| Platform | Requires |
|---|---|
| Android TV, Google TV | Android 7.0 (API 24) or later, 32 or 64-bit |
| Fire TV | Fire OS 6 or later (Fire TV devices on Vega OS do not run Android apps) |
| Windows | Windows 10 or 11, 64-bit |
| macOS | macOS 12 or later, Apple or Intel chip |

On Windows, the app comes as a zip: unpack it anywhere and open `screen_one.exe`. It is not signed yet, so Windows SmartScreen warns the first time (« More info », then « Run anyway »). On macOS, it comes as a disk image: drag Screen One to Applications. It is not signed yet either, so macOS blocks it the first time: open it once, then go to System Settings, Privacy & Security, and choose « Open Anyway ».

The app speaks English and French. Films and series details come in the same language, from [TMDB](https://www.themoviedb.org).

## Roadmap

Each step ends on an exit criterion rather than a date, and the riskiest work comes first.

| Step | What it brings | Status |
|:---:|---|---|
| 0 | Technical trials on the reference box: playback, smoothness, import, phone setup | Done |
| 1 | Foundation: workspace, modules, CI, design system | Done |
| 2 | Live TV: first launch, import, channel sorting, TV guide, playback | Done |
| 3 | Films and series: TMDB matching, home, title pages, full player | Done |
| 4 | Profiles, kids profile and parental code, search, settings | Done |
| 5 | Polish and release: built-in updates, smoothness pass, beta on more devices, then the stores | In progress |

**Later:** replay, program reminders, trailers, Dolby and DTS passthrough, MAG and Stalker portals, sync between devices.

## Building from source

Flutter **3.50.2** is required; the version is pinned in the root `pubspec.yaml`.

```sh
git clone https://github.com/Ieandre/screen-one.git
cd screen-one
flutter pub get                 # once, at the root: one lock file for the whole workspace
cd app && flutter run
```

Films and series details need a [TMDB API key](https://developer.themoviedb.org/docs/getting-started). Pass it with `--dart-define-from-file=<file>`, a JSON file that holds `TMDB_API_KEY` and stays out of the repository.

To build the Android apps, 32 and 64-bit:

```sh
cd app && flutter build apk --release --split-per-abi --target-platform android-arm,android-arm64
```

The Windows and macOS versions are built by the CI. On a Mac with Xcode and CocoaPods, `cd app && flutter build macos` builds the macOS one: the first time, `third_party/media_kit_libs_macos_video` downloads its video engine, checked by its SHA-256.

Built this way, the APKs are signed with your debug key, unless `app/android/key.properties` names a release key. Published versions are built by `.github/workflows/release.yml`, from a `vX.Y.Z` tag on `main`: the APK, signed with the release key of the project, kept out of the repository, and the Windows zip and the macOS disk image, not signed yet. The [website](site/) offers the latest ones.

## Architecture

The repository is a Dart pub workspace. Each module has one job, depends on `core` alone, and only `app` assembles them.

```mermaid
%%{init: {"theme": "base", "themeVariables": {"primaryColor": "#16161A", "primaryTextColor": "#F5F5F7", "primaryBorderColor": "#E3C07E", "lineColor": "#9C7838", "fontFamily": "Inter, sans-serif"}}}%%
flowchart TD
  app["app: screens, navigation, translations"]
  sources["sources: Xtream Codes, M3U, XMLTV"]
  sorting["sorting: channels, clean titles, badges"]
  metadata["metadata: TMDB, ratings, subtitles, episode timings"]
  database["database: local catalog, search"]
  player["player: ExoPlayer, media_kit"]
  design["design_system: components, visual values"]
  core["core: models, interfaces, errors, redaction, clock"]
  app --> sources & sorting & metadata & database & player & design
  sources & sorting & metadata & database & player --> core
  app --> core
```

<details>
<summary><strong>Repository layout</strong></summary>

<br>

| Path | Content |
|---|---|
| `app/` | The Flutter app: screens, navigation, translations. It assembles the modules. |
| `packages/core` | Models, interfaces, expected errors, redaction, clock. Pure Dart, depends on nothing. |
| `packages/sources` | Xtream Codes, M3U and XMLTV. Pure Dart. |
| `packages/sorting` | Channel sorting, clean titles, badges. Pure Dart. |
| `packages/metadata` | TMDB metadata, ratings, online subtitles, timings of intros and credits. Pure Dart. |
| `packages/account` | The optional account on Firebase, its encryption and its synchronization. Pure Dart. |
| `packages/database` | Local database and search, on SQLite. |
| `packages/player` | The player interface: ExoPlayer (Media3) on Android, media_kit on Windows and macOS. |
| `packages/design_system` | Components and visual values of the design board. |
| `third_party/` | The video engine of macOS, its licenses and those of Windows. |
| `tool/` | Repository checks: coverage, licenses. |
| `design/` | Sources of the design board, of the logo and of the 3D living room of the website. |
| `docs/readme/` | The pictures of this page, and how to make them again. |
| `outils/` | Python prototypes and the secret leak check. |
| `DECISIONS.md` | Every decision, in French. It is the source of truth. |

</details>

## Privacy

No ads, no analytics. Without an account, Screen One receives nothing about you; the optional account keeps your profiles, what you watched and your subscription, encrypted, on Firebase. The [privacy policy](https://ieandre.github.io/screen-one/privacy/), in French and English, tells what stays on your device and who the app talks to.

## Contributing

Issues and pull requests are welcome. [CONTRIBUTING.md](CONTRIBUTING.md) lists the checks every change must pass and the rules the tools do not check. Every product, design and technical decision is written down, in French, in [DECISIONS.md](DECISIONS.md).

## Acknowledgments

- Films and series details and artwork come from [TMDB](https://www.themoviedb.org). This product uses the TMDB API but is not endorsed or certified by TMDB.
- Information courtesy of IMDb (https://www.imdb.com). Used with permission.
- The ratings of Rotten Tomatoes and Metacritic come from [Wikidata](https://www.wikidata.org). The names and logos of the rating sites belong to their owners, who neither endorse nor certify this product.
- Online subtitles come from [The Subtitle Database](https://thesubtitledb.org).
- The timings of intros, recaps and end credits come from [TheIntroDB](https://theintrodb.org).
- The open guide of [XML TV Fr](https://xmltvfr.fr) fills the gaps in the TV guide of the French channels.
- The screenshots show the app in French, with a real subscription. Artwork and titles belong to their owners.
- Playback relies on [ExoPlayer](https://github.com/androidx/media) (Jetpack Media3), [media_kit](https://github.com/media-kit/media-kit) and [mpv](https://mpv.io), with [FFmpeg](https://ffmpeg.org). On Windows, mpv comes from [mpv-winbuild](https://github.com/zhongfly/mpv-winbuild); on macOS, from [MPVKit](https://github.com/mpvkit/MPVKit). Their licenses are in [`third_party/`](third_party/).
- Type is set in [Inter and Inter Tight](https://rsms.me/inter/), under the SIL Open Font License.

## License

Screen One is under the [Mozilla Public License 2.0](LICENSE). The license grants no rights to the Screen One name or the S¹ logo (section 2.3).
