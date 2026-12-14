# Screen One website

The page people download Screen One from, and its privacy policy. React and
TypeScript, built by Vite into static files that any host can serve.

Its only picture of its own is TMDB's logo (`src/assets/`): the screenshots,
the banner and the logo are read from the rest of the repository
(`docs/readme/`, `design/logo/`), so the site always shows the app as it is.

## Commands

Run them in `site/`, with Node.js 24.

```sh
npm ci                # install the exact versions of package-lock.json
npm run dev           # local server that reloads on every change
npm run build         # type-check, then build into dist/
npm run preview       # serve dist/ as a host would
npm run lint          # oxlint, no warning allowed
npm run licenses      # every dependency against the allowed licenses
```

## Online

GitHub Pages serves the site at <https://ieandre.github.io/screen-one/>.
`.github/workflows/site.yml` builds and deploys it at each change of `main`
that touches it, at each release, or by hand. It deploys only once a release
carries `screen-one.apk` and the Downloader code that leads to it is known
(`scripts/check-online.mjs`): the site never offers a download that does not
exist.

## How it is made

- `src/sections/`: the parts of the page, top to bottom. Hero, Manifesto,
  Pairing (the QR code), Screens (the gallery) and Install.
- `src/i18n/`: every text, in French and in English. The language follows the
  browser and can be switched; the choice is kept in `localStorage`.
- `src/lib/`: the scroll (Lenis), the curves of the app's design system, and
  small hooks.
- `privacy/index.html` and `src/privacy/`: the privacy policy, a second page
  (`privacy/`), in French and in English. `?lang=fr` or `?lang=en` picks its
  language for the visit, as the QR code of the app does. It tells what the
  app really does: change it with the code, and its date with it.
- `src/release.json`, read through `src/config.ts`: the repository, the name
  of the APK and the Downloader code, the few digits typed on a TV in
  Downloader. The code is made with the AFTVnews URL shortener and leads to
  the APK of the latest release; while it is `null`, the site shows a dash
  and stays offline.

Motion follows the scroll, written by hand: each section reads its progress
and sets `transform` and `opacity` directly, without a re-render. Colors,
curves and durations come from the app's design system
(`packages/design_system`). With "reduce motion", every section shows its
final state, without pinning.

The demo values of the Pairing section (`tv.example`, `192.168.1.20`) lead
nowhere: no real address, account or provider ever appears on the site.

## Licenses

The fonts (Inter, Inter Tight, JetBrains Mono) are under the SIL Open Font
License 1.1, through Fontsource. Lenis, React and React DOM are under the MIT
License. `npm run licenses` checks every package, build tools included.
