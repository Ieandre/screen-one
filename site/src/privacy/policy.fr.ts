import type { Policy } from '../i18n/types'
import { policyLinks } from './links'

/**
 * La politique de confidentialité, en français. Elle dit ce que l'appli fait
 * vraiment : à changer avec le code, et sa date avec elle (`policy.en.ts`
 * aussi).
 */
export const policy: Policy = {
  meta: {
    title: 'Confidentialité — Screen One',
    description:
      'Screen One ne collecte rien sur vous : ni compte, ni serveur, ni publicité, ni statistiques. Ce que l’appli garde reste sur votre appareil.',
  },
  title: 'Confidentialité',
  updated: 'Mise à jour le 27 décembre 2026',
  lead: 'Screen One ne collecte rien sur vous.',
  leadMore:
    'L’appli n’a ni compte ni serveur, ni publicité ni statistiques : nous ne recevons aucune donnée, jamais.',
  sections: [
    {
      title: 'Ce qui reste sur votre appareil',
      blocks: [
        'Pour fonctionner, l’appli garde sur votre appareil, et seulement là :',
        {
          list: [
            'votre abonnement : l’adresse du serveur, le nom d’utilisateur et le mot de passe, chiffrés par le système ;',
            'les chaînes, les films, les séries et le guide TV de votre fournisseur ;',
            'vos profils : leur nom, leur couleur et leur limite d’âge ;',
            'ce que vous avez regardé et où vous vous êtes arrêté, Ma liste, Mes chaînes, les chaînes et les recherches récentes ;',
            'vos réglages, les fiches des films et des séries, et des images gardées en cache.',
          ],
        },
        'Ces données ne sont envoyées à personne, ni à nous ni ailleurs. Elles ne sont pas non plus copiées dans la sauvegarde d’Android.',
      ],
    },
    {
      title: 'À qui l’appli parle',
      blocks: [
        'Screen One ne se connecte qu’à ces services, et seulement pour ce qui est dit ici :',
        {
          list: [
            'votre fournisseur, pour se connecter avec vos identifiants, charger les chaînes, les films, les séries et le guide TV, et lire les vidéos. Comme avec toute appli de ce type, il voit ce que vous regardez : sa propre politique s’applique ;',
            'les adresses que votre fournisseur indique dans sa liste, pour les logos des chaînes et les affiches, et les guides TV ou les serveurs de secours que vous ajoutez vous-même ;',
            'TMDB, une base de données de films et de séries, pour leurs fiches et leurs images. L’appli lui envoie le titre et l’année tels que votre liste les donne, et la langue de l’appli ; jamais vos identifiants ni l’adresse de votre fournisseur ;',
            'IMDb, une base de données de films et de séries, pour ses notes. Tous les trois jours environ, l’appli y télécharge le fichier des notes de tous les titres. Elle ne lui envoie rien : ni votre liste, ni ce que vous regardez ;',
            'Wikidata, la base de données libre de Wikimedia, pour les notes de la presse. Quand vous ouvrez la fiche d’un film ou d’une série, l’appli lui envoie son numéro TMDB ; jamais vos identifiants ni l’adresse de votre fournisseur ;',
            'The Subtitle Database (thesubtitledb.org), pour les sous-titres en ligne. Quand vous ouvrez la liste des sous-titres d’un film ou d’un épisode, l’appli lui envoie le numéro TMDB du titre, la saison et l’épisode, et la langue des sous-titres. Quand vous en choisissez, elle les télécharge ; elle le refait ensuite à chaque lecture de ce film, ou d’un épisode de cette série. Elle ne lui envoie jamais vos identifiants ni l’adresse de votre fournisseur ;',
            'TheIntroDB, une base de données faite par des spectateurs, pour les repères des intros, des résumés et des génériques de fin. Quand vous lisez un épisode, l’appli lui envoie le numéro TMDB de la série, la saison, l’épisode et la durée de la vidéo ; jamais vos identifiants ni l’adresse de votre fournisseur. Sa réponse n’est pas gardée après la lecture. Vous pouvez désactiver cela dans les paramètres, à la rubrique Lecture ;',
            'XML TV Fr (xmltvfr.fr), un guide TV ouvert à tous. Si vous affichez les chaînes françaises et que le guide de votre fournisseur a des trous, l’appli y télécharge le guide de la France, au moment où elle met vos chaînes à jour. Elle ne lui envoie rien : ni vos chaînes, ni ce que vous regardez ;',
            'GitHub, où sont publiées les versions de Screen One. Une fois par jour, et quand vous le demandez dans les paramètres, l’appli lui demande le numéro de la dernière version, sans rien envoyer d’autre. Si vous installez une nouvelle version, elle la télécharge depuis GitHub.',
          ],
        },
        'Comme pour tout site, chacun de ces services voit l’adresse IP de votre connexion.',
      ],
      links: [
        { label: 'La politique de confidentialité de TMDB', href: policyLinks.tmdb },
        { label: 'La politique de confidentialité d’IMDb', href: policyLinks.imdb },
        { label: 'La politique de confidentialité de Wikimedia', href: policyLinks.wikimedia },
        { label: 'Le site de The Subtitle Database', href: policyLinks.subtitleDb },
        { label: 'La politique de confidentialité de TheIntroDB', href: policyLinks.theIntroDb },
        { label: 'La déclaration de confidentialité de GitHub', href: policyLinks.github },
      ],
    },
    {
      title: 'L’abonnement envoyé par le téléphone',
      blocks: [
        'Quand vous scannez le QR code de la TV, votre téléphone envoie l’abonnement directement à la TV, par votre Wi-Fi, sans passer par Internet. La TV ne l’attend que tant que le QR code est à l’écran.',
      ],
    },
    {
      title: 'La recherche par la voix',
      blocks: [
        'Sur les appareils qui le permettent, vous pouvez dire ce que vous cherchez. C’est le service vocal de votre appareil qui écoute, et seulement quand vous appuyez sur le micro. Sur Google TV et Android TV, c’est en général Google : votre voix peut lui être envoyée pour être comprise, et sa propre politique s’applique.',
        'Screen One n’entend pas votre voix : l’appli reçoit seulement le texte, et s’en sert comme si vous l’aviez tapé.',
      ],
      links: [{ label: 'Les règles de confidentialité de Google', href: policyLinks.google }],
    },
    {
      title: 'Ce que l’appli ne fait pas',
      blocks: [
        {
          list: [
            'Pas de compte à créer.',
            'Pas de publicité.',
            'Pas de statistiques ni de mesure d’audience.',
            'Pas de rapports de plantage. S’ils arrivent un jour, ils ne partiront qu’avec votre accord, et cette page le dira d’abord.',
            'Pas de vente ni de partage de données : nous n’en recevons aucune.',
          ],
        },
      ],
    },
    {
      title: 'Autorisations',
      blocks: [
        'Sur Android, l’appli demande seulement l’accès à Internet et à l’état de la connexion, pour joindre les services ci-dessus, de garder l’écran allumé pendant la lecture, et d’installer ses propres mises à jour, ce qu’Android vous demande toujours de confirmer. Elle demande aussi le micro la première fois que vous cherchez par la voix, et ne s’en sert que pour cela : vous pouvez refuser, et tout le reste marche. Elle n’a accès ni à vos fichiers, ni à la caméra, ni à votre position.',
      ],
    },
    {
      title: 'Effacer vos données',
      blocks: [
        'Tout est sur votre appareil : c’est vous qui décidez.',
        {
          list: [
            'Supprimer un profil efface sa progression, Ma liste et ses chaînes récentes.',
            'Supprimer l’abonnement, dans les paramètres, efface ses chaînes, ses films et ses séries, avec Mes chaînes, Ma liste et ce que vous avez regardé.',
            'Désinstaller l’appli efface tout.',
          ],
        },
        'De notre côté, il n’y a rien à vous transmettre ni à effacer : nous ne gardons aucune donnée sur vous.',
      ],
    },
    {
      title: 'Ce site',
      blocks: [
        'Ce site est hébergé par GitHub Pages, et l’appli se télécharge depuis GitHub. GitHub voit l’adresse IP des visiteurs, pour la sécurité de son service ; sa propre déclaration de confidentialité s’applique.',
        'Le site ne dépose aucun cookie et n’a ni statistiques ni publicité. Il ne charge rien d’ailleurs : ses polices et ses images sont les siennes. Il garde seulement la langue que vous choisissez, dans votre navigateur.',
        'Le code Downloader passe par le raccourcisseur d’adresses d’AFTVnews, l’éditeur de Downloader, qui mène au fichier de l’appli sur GitHub.',
      ],
      links: [{ label: 'La déclaration de confidentialité de GitHub', href: policyLinks.github }],
    },
    {
      title: 'Enfants',
      blocks: [
        'Screen One ne collecte aucune donnée, celles des enfants comprises. Un profil enfant ne fait que limiter ce qui s’affiche.',
      ],
    },
    {
      title: 'Changements',
      blocks: [
        'Si cette politique change, sa date change aussi, en haut de la page. Chacune de ses versions reste lisible sur GitHub.',
      ],
      links: [{ label: 'Les versions de cette politique', href: policyLinks.history }],
    },
    {
      title: 'Contact',
      blocks: [
        'Une question ? Ouvrez une demande sur GitHub. Screen One est open source : chacun peut lire son code et vérifier ce que dit cette page.',
      ],
      links: [
        { label: 'Poser une question', href: policyLinks.issues },
        { label: 'Lire le code source', href: policyLinks.source },
      ],
    },
  ],
}
