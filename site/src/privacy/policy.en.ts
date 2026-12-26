import type { Policy } from '../i18n/types'
import { policyLinks } from './links'

/**
 * The privacy policy, in English. It tells what the app really does: change
 * it with the code, and its date with it (`policy.fr.ts` too).
 */
export const policy: Policy = {
  meta: {
    title: 'Privacy — Screen One',
    description:
      'Screen One collects nothing about you: no account, no server, no ads, no analytics. What the app keeps stays on your device.',
  },
  title: 'Privacy',
  updated: 'Updated on December 27, 2026',
  lead: 'Screen One collects nothing about you.',
  leadMore:
    'The app has no account and no server, no ads and no analytics: we receive no data, ever.',
  sections: [
    {
      title: 'What stays on your device',
      blocks: [
        'To work, the app keeps on your device, and only there:',
        {
          list: [
            'your subscription: the server address, the username and the password, encrypted by the system;',
            'the channels, movies, series and TV guide of your provider;',
            'your profiles: their name, their color and their age limit;',
            'what you watched and where you stopped, My list, My channels, recent channels and recent searches;',
            'your settings, the pages of movies and series, and cached pictures.',
          ],
        },
        'This data is sent to no one, neither to us nor anywhere else. Nor is it copied into the Android backup.',
      ],
    },
    {
      title: 'Who the app talks to',
      blocks: [
        'Screen One only connects to these services, and only for what is said here:',
        {
          list: [
            'your provider, to sign in with your credentials, load the channels, movies, series and TV guide, and play the videos. As with any app of this kind, it sees what you watch: its own policy applies;',
            'the addresses your provider gives in its list, for channel logos and posters, and the TV guides or backup servers you add yourself;',
            'TMDB, a database of movies and series, for their pages and pictures. The app sends it the title and year as your list gives them, and the language of the app; never your credentials nor the address of your provider;',
            'IMDb, a database of movies and series, for its ratings. About every three days, the app downloads its file of the ratings of every title. It sends nothing: neither your list nor what you watch;',
            'Wikidata, the free database of Wikimedia, for the ratings of the press. When you open the page of a movie or a series, the app sends it its TMDB number; never your credentials nor the address of your provider;',
            'The Subtitle Database (thesubtitledb.org), for the subtitles found online. When you open the list of the subtitles of a movie or an episode, the app sends it the TMDB number of the title, the season and the episode, and the language of the subtitles. When you choose some, it downloads them; it then does so again each time you play this movie, or an episode of this series. It never sends your credentials nor the address of your provider;',
            'TheIntroDB, a database made by viewers, for the timings of intros, recaps and end credits. When you play an episode, the app sends it the TMDB number of the series, the season, the episode and the length of the video; never your credentials nor the address of your provider. Its answer is not kept after playback. You can turn this off in the settings, under Playback;',
            'XML TV Fr (xmltvfr.fr), a TV guide open to all. If you show the French channels and the guide of your provider has gaps, the app downloads the guide for France from it, when it updates your channels. It sends nothing to it: neither your channels nor what you watch;',
            'GitHub, where the versions of Screen One are published. Once a day, and when you ask in the settings, the app asks it for the number of the latest version, and sends nothing else. If you install a new version, the app downloads it from GitHub.',
          ],
        },
        'As with any website, each of these services sees the IP address of your connection.',
      ],
      links: [
        { label: 'TMDB’s privacy policy', href: policyLinks.tmdb },
        { label: 'IMDb’s privacy policy', href: policyLinks.imdb },
        { label: 'Wikimedia’s privacy policy', href: policyLinks.wikimedia },
        { label: 'The website of The Subtitle Database', href: policyLinks.subtitleDb },
        { label: 'TheIntroDB’s privacy policy', href: policyLinks.theIntroDb },
        { label: 'GitHub’s privacy statement', href: policyLinks.github },
      ],
    },
    {
      title: 'The subscription sent from your phone',
      blocks: [
        'When you scan the QR code of the TV, your phone sends the subscription straight to the TV, over your Wi-Fi, without going through the internet. The TV only waits for it while the QR code is on screen.',
      ],
    },
    {
      title: 'Search by voice',
      blocks: [
        'On the devices that allow it, you can say what you are looking for. The speech service of your device does the listening, and only when you press the microphone. On Google TV and Android TV, that is usually Google: your voice may be sent to it to be understood, and its own policy applies.',
        'Screen One does not hear your voice: the app only receives the text, and uses it as if you had typed it.',
      ],
      links: [{ label: 'Google’s privacy policy', href: policyLinks.google }],
    },
    {
      title: 'What the app does not do',
      blocks: [
        {
          list: [
            'No account to create.',
            'No ads.',
            'No analytics or audience measurement.',
            'No crash reports. If they come one day, they will only be sent with your consent, and this page will say so first.',
            'No selling or sharing of data: we receive none.',
          ],
        },
      ],
    },
    {
      title: 'Permissions',
      blocks: [
        'On Android, the app only asks for access to the internet and to the state of the connection, to reach the services above, to keep the screen on during playback, and to install its own updates, which Android always asks you to confirm. It also asks for the microphone the first time you search by voice, and only uses it for that: you can refuse, and everything else works. It has no access to your files, camera or location.',
      ],
    },
    {
      title: 'Deleting your data',
      blocks: [
        'Everything is on your device: you decide.',
        {
          list: [
            'Deleting a profile erases its progress, My list and its recent channels.',
            'Deleting the subscription, in the settings, erases its channels, movies and series, with My channels, My list and what you watched.',
            'Uninstalling the app erases everything.',
          ],
        },
        'On our side, there is nothing to send you or to erase: we keep no data about you.',
      ],
    },
    {
      title: 'This website',
      blocks: [
        'This website is hosted by GitHub Pages, and the app is downloaded from GitHub. GitHub sees the IP address of visitors, for the security of its service; its own privacy statement applies.',
        'The website sets no cookies and has no analytics and no ads. It loads nothing from elsewhere: its fonts and pictures are its own. It only keeps the language you choose, in your browser.',
        'The Downloader code goes through the URL shortener of AFTVnews, the maker of Downloader, which leads to the app’s file on GitHub.',
      ],
      links: [{ label: 'GitHub’s privacy statement', href: policyLinks.github }],
    },
    {
      title: 'Children',
      blocks: [
        'Screen One collects no data, children’s included. A child profile only limits what is shown.',
      ],
    },
    {
      title: 'Changes',
      blocks: [
        'If this policy changes, so does its date, at the top of the page. Every version of it can still be read on GitHub.',
      ],
      links: [{ label: 'The versions of this policy', href: policyLinks.history }],
    },
    {
      title: 'Contact',
      blocks: [
        'A question? Open an issue on GitHub. Screen One is open source: anyone can read its code and check what this page says.',
      ],
      links: [
        { label: 'Ask a question', href: policyLinks.issues },
        { label: 'Read the source code', href: policyLinks.source },
      ],
    },
  ],
}
