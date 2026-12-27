# Screen One website

The page people download Screen One from, its privacy policy, and the Screen One
account. React and
TypeScript, built by Vite into static files that any host can serve.

The screenshots, the banner and the logo are read from the rest of the
repository (`docs/readme/`, `design/logo/`), so the site always shows the app
as it is.

## Commands

Run them in `site/`, with Node.js 24.

```sh
npm ci                # install the exact versions of package-lock.json
npm run dev           # local server that reloads on every change
npm run build         # type-check, then build into dist/
npm run preview       # serve dist/ as a host would
npm run lint          # oxlint, no warning allowed
npm test              # the encryption of the account, against the values of the app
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

- `src/sections/Visit.tsx`: the home page, a living room in 3D that the scroll
  walks through, and the texts over it.
- `src/scene/`: the living room, drawn by Three.js. `livingRoom.ts` opens it
  and draws each frame; `timeline.ts` says what happens when, in screen
  heights scrolled; `route.ts` holds the path of the camera.
- `src/scene/assets/`: the room, its light and its textures, written by the
  Blender scripts of `design/living-room/`.
- `src/PlainPage.tsx`: the same page without 3D (Hero, Screens and Install). It
  takes over without WebGL, with "reduce motion", with the data saver, or if
  the room cannot load.
- `src/i18n/`: every text, in French and in English. The language follows the
  browser and can be switched; the choice is kept in `localStorage`.
- `src/lib/`: the scroll of the pages without 3D (Lenis), the curves of the app's design system, and
  small hooks.
- `privacy/index.html` and `src/privacy/`: the privacy policy, a second page
  (`privacy/`), in French and in English. `?lang=fr` or `?lang=en` picks its
  language for the visit, as the QR code of the app does. It tells what the
  app really does: change it with the code, and its date with it.
- `account/index.html` and `src/account/`: the account, a third page
  (`account/`): signing in or creating an account, signing in the TV whose QR
  code opened it (`#tv=…`), choosing a new password from the email of Firebase
  (`?mode=resetPassword&oobCode=…`), and « Mon compte ». It talks to Firebase
  through REST, and encrypts as the app does (`packages/account`): never change
  a constant of `keys.ts` or `box.ts` alone. « Se connecter » shows on the other
  pages once `accounts` is `true` in `src/release.json`.
- `src/release.json`, read through `src/config.ts`: the repository, the name
  of the APK and the Downloader code, the few digits typed on a TV in
  Downloader. The code is made with the AFTVnews URL shortener and leads to
  the APK of the latest release; while it is `null`, the site shows a dash
  and stays offline.

Motion follows the scroll, written by hand: it sets `transform` and `opacity`
directly, without a re-render. Colors, curves and durations come from the app's
design system (`packages/design_system`).

The living room must stay smooth everywhere:

- its light is computed in advance, and only the light of the TV is live;
- it loads after the page, and is unpacked away from the page's thread;
- `src/scene/quality.ts` watches the frame rate and lowers the sharpness, then
  the effects, on a device that struggles;
- nothing is drawn while the page is hidden or the room is out of view, and a
  frame allocates nothing.

## Licenses

The fonts (Inter, Inter Tight) are under the SIL Open Font License 1.1, through
Fontsource. Three.js, Lenis, React, React DOM and hash-wasm are under the MIT License. The
models and textures of the living room come from Poly Haven, under CC0.
`npm run licenses` checks every package, build tools included.
