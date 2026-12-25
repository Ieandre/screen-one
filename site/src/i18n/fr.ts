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
  },
  hero: {
    tagline: 'Le lecteur IPTV gratuit et open source pour votre TV.',
    scroll: 'Défiler',
    headline: ['Tout votre abonnement.', 'Un seul écran.'],
    body: 'Le direct, les films et les séries, enfin beaux. Gratuit, open source, sans publicité.',
    download: 'Télécharger',
    source: 'Code source',
    tvCode: 'Sur la TV, dans Downloader, tapez',
    screenAlt:
      'L’accueil de Screen One sur une TV : un film en plein écran, puis une rangée de titres.',
  },
  manifesto: {
    text: 'Screen One n’apporte aucune chaîne. Il rend les vôtres',
    accent: 'magnifiques.',
  },
  pairing: {
    title: ['Votre téléphone', 'fait la saisie.'],
    body: 'Scannez le code de la TV, tapez votre abonnement sur votre téléphone. Il passe par votre Wi-Fi, jamais par un serveur.',
    tv: {
      title: 'Ajoutez votre abonnement',
      lead: 'Scannez ce code avec votre téléphone.',
      qrLabel: 'QR code du formulaire',
      waiting: 'En attente du téléphone',
      connected: 'Téléphone connecté',
      received: 'Reçu',
      open: 'Ou ouvrez',
      typeCode: 'puis tapez le code',
      receivedTitle: 'Reçu par la TV',
      privacy: 'Vos identifiants passent par votre Wi-Fi, jamais par un serveur.',
    },
    phone: {
      title: 'Ajouter un abonnement',
      forTv: 'Pour la TV «\u00a0Salon\u00a0».',
      credentials: 'Identifiants',
      link: 'Lien de la liste',
      server: 'Adresse du serveur',
      username: 'Nom d’utilisateur',
      password: 'Mot de passe',
      send: 'Envoyer à la TV',
      localOnly: 'Envoyé à la TV par votre Wi-Fi, sans passer par Internet.',
      sent: 'C’est envoyé',
      next: 'La suite se passe sur la TV.',
    },
  },
  screens: {
    title: ['Pensé pour', 'la télécommande.'],
    hintKeys: '← →',
    hint: 'Essayez avec les flèches du clavier.',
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
        { title: 'Tapez le code', text: 'Le téléchargement commence aussitôt.' },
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
}
