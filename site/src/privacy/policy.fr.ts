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
      'Ni publicité ni statistiques. Sans compte, tout reste sur votre appareil. Avec un compte, facultatif, votre abonnement est chiffré et nous ne pouvons pas le lire.',
  },
  title: 'Confidentialité',
  updated: 'Mise à jour le 27 décembre 2026',
  lead: 'Sans compte, Screen One ne reçoit rien de vous.',
  leadMore:
    'Le compte est facultatif. Il garde vos profils et votre suivi pour vos autres appareils, et votre abonnement, chiffré : nous ne pouvons pas le lire. Ni publicité, ni statistiques, jamais.',
  sections: [
    {
      title: 'Ce qui reste sur votre appareil',
      blocks: [
        'Pour fonctionner, l’appli garde sur votre appareil, et seulement là si vous n’avez pas de compte Screen One :',
        {
          list: [
            'votre abonnement : l’adresse du serveur, le nom d’utilisateur et le mot de passe, chiffrés par le système ;',
            'les chaînes, les films, les séries et le guide TV de votre fournisseur ;',
            'vos profils : leur nom, leur couleur et leur limite d’âge ;',
            'ce que vous avez regardé et où vous vous êtes arrêté, Ma liste, Mes chaînes, les chaînes et les recherches récentes ;',
            'vos réglages, les fiches des films et des séries, et des images gardées en cache.',
          ],
        },
        'Sans compte, ces données ne sont envoyées à personne, ni à nous ni ailleurs. Elles ne sont jamais copiées dans la sauvegarde d’Android.',
      ],
    },
    {
      title: 'Le compte Screen One, si vous en créez un',
      blocks: [
        'Le compte sert à retrouver votre abonnement et votre suivi sur tous vos appareils. L’appli marche entièrement sans lui. Il est hébergé par Firebase, un service de Google, et contient :',
        {
          list: [
            'votre e-mail, pour vous connecter et vous envoyer un lien si vous oubliez votre mot de passe. Nous ne vous écrivons pour rien d’autre ;',
            'votre abonnement, chiffré sur votre appareil avant l’envoi : ni Google ni nous ne pouvons le lire. Seul votre mot de passe l’ouvre ;',
            'vos profils, ce que vous avez regardé et où vous vous êtes arrêté, Ma liste, Mes chaînes, les pays affichés, et la version choisie pour un film ou une série. Cela n’est pas chiffré par nous : Google l’héberge, et nous pourrions techniquement le lire. Nous ne le faisons pas et ne nous en servons pour rien d’autre que vos appareils ;',
            'pendant dix minutes, quand vous connectez une TV avec votre téléphone, de quoi la connecter, chiffré avec une clé que seuls les deux connaissent.',
          ],
        },
        'Votre mot de passe n’est jamais envoyé, ni à Google ni à nous : seulement une empreinte calculée sur votre appareil. C’est pourquoi, si vous l’oubliez, votre abonnement est à ressaisir une fois.',
        'Ce que contient le compte est gardé en Europe, en Belgique et aux Pays-Bas. Google voit l’adresse IP de vos appareils et traite l’e-mail et la connexion aux États-Unis. Le compte reste jusqu’à ce que vous le supprimiez.',
      ],
      links: [{ label: 'Confidentialité et sécurité dans Firebase', href: policyLinks.firebase }],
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
            'Firebase, de Google, seulement si vous avez un compte Screen One, pour ce qui est dit plus haut ;',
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
            'Pas de compte obligatoire.',
            'Pas de publicité.',
            'Pas de statistiques ni de mesure d’audience.',
            'Pas de rapports de plantage. S’ils arrivent un jour, ils ne partiront qu’avec votre accord, et cette page le dira d’abord.',
            'Pas de vente ni de partage de données.',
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
        'C’est vous qui décidez.',
        {
          list: [
            'Supprimer un profil efface sa progression, Ma liste et ses chaînes récentes.',
            'Supprimer l’abonnement, dans les paramètres, efface ses chaînes, ses films et ses séries, avec Mes chaînes, Ma liste et ce que vous avez regardé.',
            'Désinstaller l’appli efface tout ce qui est sur l’appareil.',
            'Avec un compte, ce que vous supprimez l’est sur tous vos appareils. « Se déconnecter » efface l’appareil et garde le compte.',
            '« Supprimer mon compte », dans les paramètres de l’appli ou à la page Mon compte de ce site, efface aussitôt le compte et tout ce qu’il contient. Vos appareils gardent ce qu’ils ont.',
          ],
        },
        'Sans compte, il n’y a rien de notre côté à vous transmettre ni à effacer. Avec un compte, vous pouvez nous demander une copie de ce qu’il contient.',
      ],
    },
    {
      title: 'Ce site',
      blocks: [
        'Ce site est hébergé par GitHub Pages, et l’appli se télécharge depuis GitHub. GitHub voit l’adresse IP des visiteurs, pour la sécurité de son service ; sa propre déclaration de confidentialité s’applique.',
        'Le site ne dépose aucun cookie et n’a ni statistiques ni publicité. Il ne charge rien d’ailleurs : ses polices et ses images sont les siennes. Il garde seulement la langue que vous choisissez, dans votre navigateur.',
        'La page du compte parle aux services Firebase de Google, sans charger aucun de leurs scripts. Elle vous garde connecté jusqu’à ce que vous fermiez l’onglet.',
        'Le code Downloader passe par le raccourcisseur d’adresses d’AFTVnews, l’éditeur de Downloader, qui mène au fichier de l’appli sur GitHub.',
      ],
      links: [{ label: 'La déclaration de confidentialité de GitHub', href: policyLinks.github }],
    },
    {
      title: 'Enfants',
      blocks: [
        'Un profil enfant ne fait que limiter ce qui s’affiche. Si vous avez un compte, il y est gardé comme les autres profils : son nom, sa couleur, sa limite d’âge et son suivi. Le compte est celui d’un adulte.',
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
