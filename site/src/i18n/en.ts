import { policy } from '../privacy/policy.en'
import type { Dictionary } from './types'

/** The texts of the site in English. Its channels are British ones. */
export const en: Dictionary = {
  language: 'en',
  meta: {
    title: 'Screen One — the free and open-source IPTV player for your TV',
    description:
      'Screen One is a free and open-source IPTV player for Android TV, Google TV, Fire TV, Windows and Mac. Add your subscription: live TV, films and series, sorted and beautiful.',
  },
  skipToDownload: 'Skip to download',
  languageSwitch: { label: 'Lire en français', other: 'fr' },
  nav: {
    home: 'Screen One, back to top',
    homePage: 'Screen One, home',
    download: 'Download',
  },
  hero: {
    tagline: 'The free and open-source IPTV player for your TV.',
    scroll: 'Scroll',
    headline: ['Your whole subscription.', 'One screen.'],
    body: 'Live TV, films and series, beautiful at last. Free, open source, no ads.',
    download: 'Download',
    source: 'Source code',
    tvCode: 'On the TV, in Downloader, type',
    screenAlt: 'The home screen of Screen One on a TV: a film full screen, then a row of titles.',
  },
  manifesto: {
    text: 'Screen One brings no channels. It makes yours',
    accent: 'beautiful.',
  },
  pairing: {
    title: ['Your phone', 'does the typing.'],
    body: 'Scan the code on the TV, type your subscription on your phone. It travels over your Wi-Fi, never through a server.',
    tv: {
      title: 'Add your subscription',
      lead: 'Scan this code with your phone.',
      qrLabel: 'QR code of the form',
      waiting: 'Waiting for the phone',
      connected: 'Phone connected',
      received: 'Received',
      open: 'Or open',
      typeCode: 'then type the code',
      receivedTitle: 'Received by the TV',
      privacy: 'Your credentials go through your Wi-Fi, never through a server.',
    },
    phone: {
      title: 'Add a subscription',
      forTv: 'For the TV “Living room”.',
      credentials: 'Credentials',
      link: 'Playlist link',
      server: 'Server address',
      username: 'User name',
      password: 'Password',
      send: 'Send to the TV',
      localOnly: 'Sent to the TV over your Wi-Fi, without going through the Internet.',
      sent: 'Sent',
      next: 'Carry on with the TV.',
    },
  },
  screens: {
    title: ['Made for', 'the remote.'],
    hintKeys: '← →',
    hint: 'Try it with your arrow keys.',
    previous: 'Previous screen',
    next: 'Next screen',
    items: [
      {
        title: 'Home',
        text: 'One row at a time, and the picture full screen.',
        alt: 'The home screen: a film full screen, then the Action row.',
      },
      {
        title: 'Title page',
        text: 'Rating, runtime, version: all at a glance.',
        alt: 'The page of a film, with its logo, its summary, the Play button and its cast.',
      },
      {
        title: 'Series',
        text: 'Every episode, its thumbnail and how much is left.',
        alt: 'A series: its seasons, then its episodes as thumbnails with their summaries.',
      },
      {
        title: 'Films',
        text: 'Popular, recent, top rated or A to Z.',
        alt: 'The grid of action films, sorted by popularity.',
      },
      {
        title: 'Search',
        text: 'Forgiving of typos, from the first letter.',
        alt: 'Search: the on-screen keyboard and the films found for “avengers”.',
      },
      {
        title: 'Playback',
        text: 'Picks up where you left off, in the right language from the start.',
        alt: 'The player: a paused film, its progress bar and the time it ends.',
      },
    ],
  },
  install: {
    title: 'Get it on your',
    tv: {
      name: 'TV',
      typeCode: 'In Downloader, type',
      steps: [
        { title: 'Install Downloader', text: 'It is free, in your TV’s app store.' },
        { title: 'Type the code', text: 'The download starts right away.' },
        { title: 'Allow the install', text: 'Just once, when your TV asks.' },
      ],
      requirements: 'For Android TV, Google TV and Fire TV, from Android 7.',
      preferFile: 'Rather have the file?',
      download: 'Download the APK',
    },
    pc: {
      name: 'PC',
      download: 'Download for Windows',
      requirements: 'Windows 10 or 11, 64-bit',
      steps: [
        { title: 'Unpack the folder', text: 'Anywhere you like, then open screen_one.exe.' },
        {
          title: 'Allow the first opening',
          text: 'Windows does not know Screen One yet. Choose “More info”, then “Run anyway”.',
        },
      ],
      warning: {
        title: 'Windows protected your PC',
        more: 'More info',
        allow: 'Run anyway',
        refuse: 'Don’t run',
      },
    },
    mac: {
      name: 'Mac',
      download: 'Download for Mac',
      requirements: 'macOS 12 or later, Apple or Intel chip',
      steps: [
        {
          title: 'Drag Screen One to Applications',
          text: 'Then open it: macOS blocks it, as expected.',
        },
        {
          title: 'Allow the first opening',
          text: 'In System Settings, Privacy & Security, choose “Open Anyway”.',
        },
      ],
      warning: {
        title: 'Privacy & Security',
        text: '“Screen One” was blocked to protect your Mac.',
        allow: 'Open Anyway',
      },
    },
  },
  footer: {
    legal: 'Free and open-source player. Screen One provides no channels and no content.',
    tmdb: 'This product uses the TMDB API but is not endorsed or certified by TMDB.',
    source: 'Source code',
    license: 'MPL-2.0 license',
    privacy: 'Privacy',
  },
  privacy: policy,
}
