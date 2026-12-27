import { account } from '../account/texts.fr'
import { policy } from '../privacy/policy.fr'
import type { Dictionary } from './types'

/** Les textes du site en français. L'interface vouvoie, comme l'appli. */
export const fr: Dictionary = {
  language: 'fr',
  meta: {
    title: 'Screen One — le lecteur IPTV gratuit et open source pour votre TV',
    description:
      'Screen One est un lecteur IPTV gratuit et open source pour Android TV, Google TV, Fire TV, Windows et Mac. Ajoutez votre abonnement : le direct, les films et les séries, rangés et beaux.',
  },
  skipToDownload: 'Aller au téléchargement',
  languageSwitch: { label: 'Read in English', other: 'en' },
  nav: {
    home: 'Screen One, retour en haut',
    homePage: 'Screen One, accueil',
    download: 'Télécharger',
    account: 'Se connecter',
    myAccount: 'Mon compte',
  },
  hero: {
    tagline: 'Le lecteur IPTV gratuit et open source, pour la TV et l’ordinateur.',
    scroll: 'Défiler',
    headline: ['Tout votre abonnement.', 'Une seule appli.'],
    body: 'Le direct, les films et les séries, enfin beaux. Gratuit, open source, sans publicité.',
    download: 'Télécharger',
    source: 'Code source',
    tvCode: 'Sur la TV, dans Downloader, tapez',
    screenAlt:
      'L’accueil de Screen One sur une TV : un film en plein écran, puis une rangée de titres.',
  },
  screens: {
    title: ['Pensé pour', 'la télécommande.'],
    hintKeys: '← →',
    hint: 'Essayez avec les flèches du clavier.',
    places: {
      tv: ['Sur votre TV,', 'à la télécommande.'],
      pc: ['Sur votre ordinateur,', 'au clavier et à la souris.'],
    },
    follows: {
      place: ['Commencé sur la TV.', 'Repris ici.'],
      title: 'Le même film, à la même minute',
      text: 'Avec un compte gratuit, votre abonnement, vos profils et vos films en cours vous suivent.',
    },
    previous: 'Écran précédent',
    next: 'Écran suivant',
    items: [
      {
        title: 'Accueil',
        text: 'Une rangée à la fois, et l’image en grand.',
        alt: 'L’accueil : L’Odyssée en plein écran, puis la rangée Action.',
      },
      {
        title: 'Fiche',
        text: 'La note, la durée, la version : tout d’un coup d’œil.',
        alt: 'La fiche d’un film, avec son logo, son résumé, le bouton Lecture et la distribution.',
      },
      {
        title: 'Séries',
        text: 'Chaque épisode, sa vignette et ce qu’il en reste.',
        alt: 'Une série : les saisons, puis les épisodes en vignettes avec leur résumé.',
      },
      {
        title: 'Films',
        text: 'Populaires, récents, mieux notés ou de A à Z.',
        alt: 'La grille des films d’action, triée par popularité.',
      },
      {
        title: 'Recherche',
        text: 'Tolérante aux fautes, dès la première lettre.',
        alt: 'La recherche : le clavier à l’écran et les films trouvés pour « avengers ».',
      },
      {
        title: 'Lecture',
        text: 'Reprise là où vous en étiez, la bonne langue dès le départ.',
        alt: 'Le lecteur : un film en pause, sa barre de progression et l’heure de fin.',
      },
    ],
  },
  install: {
    title: 'Installez-le sur votre',
    tv: {
      name: 'TV',
      typeCode: 'Dans Downloader, tapez',
      steps: [
        { title: 'Installez Downloader', text: 'Il est gratuit, dans le store de votre TV.' },
        { title: 'Tapez le code', code: true, text: 'Le téléchargement commence aussitôt.' },
        { title: 'Autorisez l’installation', text: 'Une seule fois, quand la TV le demande.' },
      ],
      requirements: 'Pour Android TV, Google TV et Fire TV, dès Android 7.',
      preferFile: 'Vous préférez le fichier\u00a0?',
      download: 'Télécharger l’APK',
    },
    pc: {
      name: 'PC',
      download: 'Télécharger pour Windows',
      requirements: 'Windows 10 ou 11, 64 bits',
      steps: [
        { title: 'Décompressez le dossier', text: 'Où vous voulez, puis ouvrez screen_one.exe.' },
        {
          title: 'Autorisez la première ouverture',
          text: 'Windows ne connaît pas encore Screen One. Choisissez «\u00a0Informations complémentaires\u00a0», puis «\u00a0Exécuter quand même\u00a0».',
        },
      ],
      warning: {
        title: 'Windows a protégé votre ordinateur',
        more: 'Informations complémentaires',
        allow: 'Exécuter quand même',
        refuse: 'Ne pas exécuter',
      },
    },
    mac: {
      name: 'Mac',
      download: 'Télécharger pour Mac',
      requirements: 'macOS 12 ou plus récent, puce Apple ou Intel',
      steps: [
        {
          title: 'Glissez Screen One dans Applications',
          text: 'Puis ouvrez-le\u00a0: macOS le bloque, c’est normal.',
        },
        {
          title: 'Autorisez la première ouverture',
          text: 'Dans Réglages Système, Confidentialité et sécurité, choisissez «\u00a0Ouvrir quand même\u00a0».',
        },
      ],
      warning: {
        title: 'Confidentialité et sécurité',
        text: '«\u00a0Screen One\u00a0» a été bloqué pour protéger votre Mac.',
        allow: 'Ouvrir quand même',
      },
    },
  },
  footer: {
    legal: 'Lecteur gratuit et open source. Screen One ne fournit aucune chaîne ni aucun contenu.',
    tmdb: 'Ce produit utilise l’API TMDB mais n’est ni approuvé ni certifié par TMDB.',
    source: 'Code source',
    license: 'Licence MPL-2.0',
    privacy: 'Confidentialité',
  },
  privacy: policy,
  account,
}
