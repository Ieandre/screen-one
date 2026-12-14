# The pictures of the README

| File | Made from |
|---|---|
| `banner.webp` | `source/banner.html`, which shows `source/banner-shot.webp` |
| `social-preview.png` | The same page, at the size GitHub asks for |
| `screenshots/*.webp` | Screen captures of the app on the reference box |
| `screenshots/home-motion.webp` | A screen recording of the box |

The screenshots come from the app itself, in French, with a real subscription
(`DECISIONS.md`, point 9). The banner follows the colors and the type of
`design_system`, and the rules of the logo (`design/logo/README.md`).

## Capturing

With the box connected to `adb`:

```sh
adb exec-out screencap -p > title.png
adb shell screenrecord --size 1280x720 --bit-rate 10000000 --time-limit 13 /sdcard/Download/home-motion.mp4
adb pull /sdcard/Download/home-motion.mp4 && adb shell rm /sdcard/Download/home-motion.mp4
ffmpeg -ss 0.6 -t 10.4 -i home-motion.mp4 -an -c:v libx264 -crf 12 cut/home-motion.mp4
```

- **The video of the player is black in a capture**: in tunnel mode, it goes
  straight to the hardware of the box. In « Options de lecture », change the
  speed once, then back to 1×: the stream leaves the tunnel mode, and the
  picture shows in the captures.
- **Before keeping a capture**, check that nothing shows the address of the
  server, a credential or the name of the provider. The « Abonnements »
  section of the settings shows the address of the server: never capture it.

## Building

```sh
python docs/readme/source/build_images.py <folder of the captures>
```

The script rounds the corners of the screenshots, renders the banner with
Google Chrome, and turns the recordings into animated WebP with FFmpeg. Its
first lines tell what it expects.

GitHub does not read `social-preview.png` from the repository: upload it in
the repository's settings, under « Social preview ».
