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
      'No ads and no analytics. Without an account, everything stays on your device. With one, which is optional, your subscription is encrypted and we cannot read it.',
  },
  title: 'Privacy',
  updated: 'Updated on December 27, 2026',
  lead: 'Without an account, Screen One receives nothing about you.',
  leadMore:
    'The account is optional. It keeps your profiles and what you watch for your other devices, and your subscription, encrypted: we cannot read it. No ads and no analytics, ever.',
  sections: [
    {
      title: 'What stays on your device',
      blocks: [
        'To work, the app keeps on your device, and only there if you have no Screen One account:',
        {
          list: [
            'your subscription: the server address, the username and the password, encrypted by the system;',
            'the channels, movies, series and TV guide of your provider;',
            'your profiles: their name, their color and their age limit;',
            'what you watched and where you stopped, My list, My channels, recent channels and recent searches;',
            'your settings, the pages of movies and series, and cached pictures.',
          ],
        },
        'Without an account, this data is sent to no one, neither to us nor anywhere else. It is never copied into the Android backup.',
      ],
    },
    {
      title: 'The Screen One account, if you create one',
      blocks: [
        'The account brings your subscription and what you watch to all your devices. The app works entirely without it. It is hosted by Firebase, a service of Google, and holds:',
        {
          list: [
            'your email, to sign you in and to send you a link if you forget your password. We write to you for nothing else;',
            'your subscription, encrypted on your device before it is sent: neither Google nor we can read it. Only your password opens it;',
            'your profiles, what you watched and where you stopped, My list, My channels, the countries shown, and the version chosen for a movie or a series. We do not encrypt this: Google hosts it, and we could technically read it. We do not, and use it for nothing but your devices;',
            'for ten minutes, when you sign a TV in with your phone, what signs it in, encrypted with a key only the two of them know.',
          ],
        },
        'Your password is never sent, neither to Google nor to us: only a fingerprint computed on your device. That is why, if you forget it, you enter your subscription again once.',
        'What the account holds is kept in Europe, in Belgium and the Netherlands. Google sees the IP address of your devices, and processes the email and the sign-in in the United States. The account stays until you delete it.',
      ],
      links: [{ label: 'Privacy and security in Firebase', href: policyLinks.firebase }],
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
            'Firebase, by Google, only if you have a Screen One account, for what is said above;',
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
            'No account required.',
            'No ads.',
            'No analytics or audience measurement.',
            'No crash reports. If they come one day, they will only be sent with your consent, and this page will say so first.',
            'No selling or sharing of data.',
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
        'You decide.',
        {
          list: [
            'Deleting a profile erases its progress, My list and its recent channels.',
            'Deleting the subscription, in the settings, erases its channels, movies and series, with My channels, My list and what you watched.',
            'Uninstalling the app erases everything on the device.',
            'With an account, what you delete is deleted on all your devices. “Sign out” erases the device and keeps the account.',
            '“Delete my account”, in the settings of the app or on the My account page of this website, erases the account and all it holds at once. Your devices keep what they have.',
          ],
        },
        'Without an account, there is nothing on our side to send you or to erase. With one, you can ask us for a copy of what it holds.',
      ],
    },
    {
      title: 'This website',
      blocks: [
        'This website is hosted by GitHub Pages, and the app is downloaded from GitHub. GitHub sees the IP address of visitors, for the security of its service; its own privacy statement applies.',
        'The website sets no cookies and has no analytics and no ads. It loads nothing from elsewhere: its fonts and pictures are its own. It only keeps the language you choose, in your browser.',
        'The account page talks to the Firebase services of Google, without loading any of their scripts. It keeps you signed in until you close the tab.',
        'The Downloader code goes through the URL shortener of AFTVnews, the maker of Downloader, which leads to the app’s file on GitHub.',
      ],
      links: [{ label: 'GitHub’s privacy statement', href: policyLinks.github }],
    },
    {
      title: 'Children',
      blocks: [
        'A child profile only limits what is shown. If you have an account, it is kept there as the other profiles are: its name, its color, its age limit and what it watched. The account is an adult’s.',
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
