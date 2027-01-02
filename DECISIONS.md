# Journal des décisions — Application IPTV premium

Application gratuite de lecture IPTV (films, séries, direct) avec une interface de niveau Netflix / Prime Video.
L'application est un lecteur vide : aucun contenu n'est fourni, chaque utilisateur saisit sa propre source.

**Destinée à une distribution publique et internationale** : chaque décision doit tenir compte de la diversité des appareils, des règles des stores, des licences et du RGPD.

## Boussole produit

> « Ce qui m'agace le plus, c'est l'interface qui fait vraiment super cheap. J'ai l'impression d'être un bidouilleur, et ça casse toute l'expérience utilisateur. Je veux avoir le même sentiment que quand j'utilise Netflix. »

> « Ce qui m'intéresse, c'est que l'interface fasse vraiment super quali. Au même niveau que Netflix, etc. Je veux avoir l'impression d'utiliser Netflix, Amazon Prime, etc. »

Toute décision est jugée à cette aune : **l'utilisateur ne doit jamais avoir l'impression d'utiliser un outil de bidouilleur.** Niveau de finition visé : celui de Netflix et Prime Video (avec une identité propre, sans copier leurs marques).

**Principes**
1. **Aucun jargon IPTV à l'écran** : pas de « Xtream », « M3U », « EPG », « stream ». On dit « Ajouter mon abonnement », « Guide TV ». Les réglages techniques sont rangés dans « Avancé ».
2. **Titres propres** : les préfixes et étiquettes des fournisseurs (`FR|`, `[4K]`, `VOSTFR`, émojis…) sont retirés du titre et affichés sous forme de badges discrets (4K, HDR, FR, VOSTFR, MULTI ; « FR » remplace « VF » depuis le 2026-12-26, point 8, « Pistes d'un titre »).
3. **Jamais d'image cassée ni d'écran vide** : image TMDB en priorité ; à défaut, une carte typographique soignée générée par l'application.
4. **Instantané** : l'application s'ouvre directement sur l'accueil grâce au cache local ; les mises à jour se font en arrière-plan. Squelettes de chargement plutôt que roues qui tournent.
5. **Fluidité mesurable** : 60 images/s pour la navigation sur la box de référence, critère d'acceptation de chaque écran.
6. **Erreurs en langage humain** : « Le serveur de votre abonnement ne répond pas » avec une action proposée, jamais « HTTP 403 » ; les détails techniques restent accessibles via « Détails ».
7. **Premier lancement soigné** : accueil, ajout de l'abonnement par QR code, import du catalogue montré visuellement (les affiches apparaissent), jamais un compteur « 34512 / 50000 ».
8. **Lecteur discret** : commandes épurées qui disparaissent vite.

| # | Sujet | Statut |
|---|-------|--------|
| 1 | Technologie et plateformes | ✅ Décidé (2026-12-07) |
| 2 | Distribution, modèle économique et cadre légal | ✅ Décidé (2026-12-07) |
| 3 | Sources (Xtream Codes, M3U, multi-fournisseurs) | ✅ Décidé (2026-12-07) |
| 4 | Fonctionnalités V1 / versions suivantes | ✅ Décidé (2026-12-07) |
| 5 | Métadonnées (TMDB, langue) | ✅ Décidé (2026-12-07) — recommandations validées par défaut |
| 6 | Design (nom, identité, écrans clés) | ✅ Décidé (2026-12-08) |
| 7 | Synchronisation entre appareils | ✅ Décidé (2026-12-07) — aucune en V1 ; compte Screen One ensuite (2026-12-27) |
| 8 | Plan de développement | ✅ Décidé (2026-12-07) — étape 0 terminée (2026-12-09) |
| 9 | Architecture et qualité du code | ✅ Décidé (2026-12-08) |

---

## 1. Technologie et plateformes — ✅ Décidé

**Plateformes cibles**
- PC Windows
- Appareils Android TV / Google TV (box, clés HDMI)
- Amazon Fire TV sous Fire OS (voir point 2)
- ✅ (2026-12-21, validé par le porteur du projet) Mac : macOS 12 ou plus récent, puces Apple et Intel. Le porteur du projet a un Mac et un compte de développeur Apple.
- Plus tard, si besoin : Linux, mobile (sans réécriture)

**Appareil de test de référence** : box du porteur du projet (achetée environ 60 €), **Xiaomi TV Box S 3e génération** (modèle MiTV-AFMU0). Relevé par adb le 2026-12-07 :
- Google TV, Android 14 (API 34) ; Amlogic S905X5M, GPU Mali-G310 (OpenGL ES 3.2, Vulkan 1.3).
- **Système uniquement en 32 bits** (`armeabi-v7a`), alors que la puce est en 64 bits : l'APK `armeabi-v7a` est indispensable, et chaque bibliothèque native (lecteur compris) doit exister en 32 bits.
- Mémoire : 1,9 Go au total, environ 860 Mo disponibles au repos.
- Interface rendue en 1920 × 1080 à densité 2 (soit 960 × 540 points logiques), sortie HDMI en 4K. Vérifié à l'étape 0 (2026-12-08) : avec ExoPlayer, la vidéo a son propre plan et s'affiche en vraie 4K, avec le HDR10 ; l'interface, elle, reste en 1920 × 1080.
- Décodage matériel : H.264, HEVC, AV1, MPEG-2, Dolby Vision (entre autres).
- Stockage : 26 Go, dont 23 Go libres.

**Technologie retenue : Flutter (Dart) ; lecteur ExoPlayer (Media3) sur Android, media_kit (libmpv) sur Windows et macOS** (lecteur revu le 2026-12-08, voir plus bas et point 8 ; macOS ajouté le 2026-12-21)
- Un seul code pour Windows et Android TV.
- ~~Même moteur de lecture (mpv) sur toutes les plateformes~~ : principe abandonné le 2026-12-08. Sur la box, seul ExoPlayer affiche la vraie 4K et le HDR (essais de l'étape 0, point 8). Les deux lecteurs restent derrière l'interface de `packages/player`.
- Décodage matériel : Direct3D 11 sur Windows (media_kit), MediaCodec sur Android (ExoPlayer).
- ⚠️ **Risque relevé le 2026-12-07** : media_kit est en « maintenance limitée » depuis novembre 2025 (annonce épinglée de son auteur, issue #1337 : plus d'ingénieur à plein temps, seulement les correctifs critiques). Dernière version publiée il y a environ 11 mois ; le dépôt reçoit encore des commits non publiés. Parades :
  - le lecteur est isolé derrière une interface propre à l'appli, pour pouvoir changer de moteur sans toucher au reste ;
  - l'étape 0 du plan (point 8) compare media_kit à un repli, **fvp** (moteur libmdk, extension sous licence BSD-3, décodage matériel, Windows et Android).
  - Depuis le 2026-12-08, media_kit ne sert plus que pour Windows ; le risque est réduit d'autant.
  - **Licence de libmdk vérifiée le 2026-12-08** : moteur propriétaire à code fermé, gratuit pour les applis Flutter (une clé est fournie avec fvp, usage commercial permis). C'est compatible avec une appli sous MPL-2.0, mais l'appli dépendrait alors d'un composant fermé tenu par une seule personne, qui peut changer ses conditions, et elle ne pourrait pas entrer dans F-Droid. Ce coût est à peser contre la maintenance limitée de media_kit.
  - **fvp écarté** le 2026-12-08, après l'essai sur la box : démarrages lents, appli figée pendant l'essai, composant fermé.

**Alternatives écartées**
- Kotlin Multiplatform + Compose : deux lecteurs différents (ExoPlayer / VLC) à maintenir et une partie de l'interface en double.
- Deux applications séparées (web pour PC + native Android TV) : deux fois plus de travail.

**Principes découlant de ce choix**
- Interface pensée **télécommande d'abord** : tout se pilote avec flèches / OK / retour (gestion explicite du focus). Sur PC, clavier + souris.
  - **Touche Retour** ✅ (2026-12-09, décision du porteur du projet) : dans une page, Retour remonte au menu du haut, sur la page en cours (comme dans les maquettes). Dans le menu, Retour ramène sur l'Accueil ; dans le menu de l'Accueil, il quitte l'appli, comme sur Google TV et Netflix. Les maquettes ne permettaient jamais de quitter avec Retour, ce que Google demande en principe aux applis TV. Sur PC, Échap et Retour arrière (effacement) jouent le rôle de Retour.
  - **Souris et clavier sur ordinateur** ✅ (2026-12-25, demandé par le porteur du projet, sans maquette) : une seule interface pour tous les appareils, et une vraie prise en main à la souris. Rien ne change sur une TV.
    - Survoler une case la sélectionne sans faire glisser la rangée ; un seul clic ouvre ; un clic droit propose ce qu'on peut en faire (Ma liste, Marquer comme vu, Mes chaînes). La molette, le pavé tactile et les flèches aux bords font défiler.
    - Retour : un bouton rond en haut à gauche dès qu'une souris sert, et le bouton Précédent de la souris. Échap ne ferme jamais l'appli sur ordinateur : la fenêtre a son propre bouton.
    - Lecture : bouger la souris montre les commandes, le curseur se cache avec elles. Clic : pause (films et séries) ; double-clic ou F : plein écran, F11 partout ; Échap quitte d'abord le plein écran ; Espace : pause ; molette et M : volume. La barre se clique et se fait glisser. Le volume est celui de l'appli ; il vaut jusqu'à sa fermeture.
    - Saisie : de vrais champs de texte (coller, sélectionner), sans le clavier de l'écran. L'abonnement se saisit d'abord à l'ordinateur ; le téléphone et son QR code restent proposés.
    - Fenêtre : elle se rouvre où elle a été fermée, 960 × 540 au moins. Une vidéo continue quand la fenêtre est réduite ou couverte ; sur une TV, quitter l'appli l'arrête toujours.
- **Appareils modestes visés** : beaucoup d'appareils Android TV ont 1 à 2 Go de RAM et un système 32 bits même sur une puce 64 bits.
  - APK pour `armeabi-v7a` et `arm64-v8a` ; Android 7.0 (API 24) au minimum (voir point 9).
  - Images décodées à leur taille d'affichage, cache d'images borné, chargement paresseux.
  - Catalogue stocké dans une base locale (SQLite) et paginé, jamais chargé entièrement en mémoire (un catalogue IPTV peut dépasser 50 000 titres).
- Identifiants des sources stockés de façon chiffrée (Windows Credential Manager / Android Keystore / trousseau de macOS).
- Interface multilingue (i18n) prévue dès le départ.

---

## 2. Distribution, modèle économique et cadre légal — ✅ Décidé

**Modèle économique : non décidé, options gardées ouvertes**
- Position de départ : 100 % gratuit, sans publicité ni fonction payante. L'usage de TMDB reste ainsi non commercial (licence gratuite).
- Architecture : le fournisseur de métadonnées est isolé derrière une interface, pour pouvoir passer à une licence TMDB commerciale ou à une autre source sans tout réécrire.
- Dons : à faire valider par TMDB avant de les activer.

**Canaux de distribution**
- APK direct (socle) avec mise à jour intégrée à l'application : indépendant des stores.
  - Page de téléchargement (validée le 2026-12-14) : un site React dans `site/`, hébergé par GitHub Pages (https://ieandre.github.io/screen-one/). Il se met en ligne seul, mais seulement quand une version publiée porte `screen-one.apk` et que le code Downloader existe : le site ne propose jamais un téléchargement qui n'existe pas.
    - ✅ (2026-12-27, validé par le porteur du projet ; remplace la page faite de sections) L'accueil du site est **un salon en 3D qu'on traverse en faisant défiler** : le nom de l'appli en lettres lumineuses autour de la TV, les affiches qui tournoient puis entrent dans l'écran, la télécommande, l'ordinateur, puis l'installation sur TV, PC ou Mac. L'appli n'est pas que pour la TV : le salon montre aussi l'ordinateur.
    - Phrase d'accroche : « Tout votre abonnement. Une seule appli. »
    - ✅ (2026-12-27, validé par le porteur du projet) **Le film qui vous suit** : la TV montre un film en pause, puis l'ordinateur le montre à la même minute. « Commencé sur la TV. Repris ici. », avec une phrase sur le compte gratuit. Ni « synchronisé » ni « en temps réel » : la reprise part à la pause ou à la sortie, et arrive quand on ouvre l'appli ailleurs.
    - Retirées, car inutiles aux visiteurs : « Screen One n'apporte aucune chaîne » et « Votre téléphone fait la saisie ».
    - Pas d'écran de chargement à part (2026-12-27, validé par le porteur du projet) : un trait de lumière se remplit pendant que le salon se charge, puis devient la TV qui s'allume.
    - Une page simple, sans 3D, prend le relais sans WebGL, avec « réduire les animations », avec l'économie de données, ou si le salon ne se charge pas.
  - Sur la TV : le **code Downloader `4682690`** (raccourcisseur gratuit d'AFTVnews, l'éditeur de Downloader), qui mène au dernier APK publié, validé et créé le 2026-12-14. Il reste le même à chaque nouvelle version. Le site l'affiche en grand.
  - **Signature** (validée le 2026-12-14) : une seule clé pour tous les APK publiés, créée le 2026-12-14 (RSA 4096, valable jusqu'en 2054, alias `screen-one`). Android n'accepte une mise à jour que si elle porte la même signature : la perdre empêcherait toute mise à jour. Elle n'est jamais versionnée. Elle est rangée sur le poste du porteur du projet, hors du dépôt, avec une copie de secours à sa charge. Sur GitHub, une copie est dans les secrets de l'environnement `release`, réservé aux étiquettes `v*`. Sans elle (pull requests, versions d'essai), l'APK est signé avec la clé de debug.
  - **Publication d'une version** (validée le 2026-12-14) : le porteur du projet pousse une étiquette `vX.Y.Z` sur un commit de `main`, égale à la version de `app/pubspec.yaml`. La compilation automatique (`.github/workflows/release.yml`) fabrique alors **un seul APK pour tous les appareils** (32 et 64 bits), signé avec la clé, vérifie sa signature, le publie sur GitHub sous le nom `screen-one.apk` comme dernière version, puis met le site à jour. Les autres publications du dépôt (moteur libmpv de la version Windows) ne sont jamais marquées « dernière version » : l'adresse du dernier APK, celle du site et du code Downloader, n'en dépend pas.
    - ✅ (2026-12-21, validé par le porteur du projet) La même étiquette publie aussi les versions pour ordinateur, dans la même version GitHub : `screen-one-windows.zip` et `screen-one-macos.dmg` (voir « Ordinateurs » plus bas). Les trois sont fabriqués ensemble, avec la clé TMDB des versions officielles ; si l'un échoue, rien n'est publié. Le site ne se met en ligne que si la dernière version porte les trois. La marche à suivre et les secrets de l'environnement `release` (clé des APK, clé TMDB) sont dans `docs/releases/README.md`.
  - **Mise à jour intégrée** ✅ (validée le 2026-12-15, publiée avec la version 0.1.2), sur Android seulement :
    - **Où l'appli l'apprend** : la dernière version publiée sur GitHub, par son API, 30 s après l'ouverture, puis une fois par jour tant que l'appli reste ouverte, et quand on le demande. Seul le numéro de la dernière version est demandé ; rien n'est envoyé.
    - **Ce qu'elle dit** : une fois par version, en bas des pages, « Screen One 0.1.2 est disponible : Paramètres › À propos ». Pas sur un écran posé au-dessus des pages (vidéo, fiche), ni sur les Paramètres. Dans « À propos », la première ligne « Rechercher une mise à jour » devient « Installer la mise à jour », avec la version.
    - **L'installation** : un panneau dit la taille et que les abonnements, les profils et les réglages sont gardés. « Télécharger et installer » télécharge l'APK dans le cache de l'appli (l'avancement s'affiche sur la ligne), vérifie sa taille et son SHA-256, donnés par GitHub, puis l'installateur d'Android demande de confirmer. La première fois, Android demande aussi d'autoriser Screen One à installer des applis. Ce qui a été téléchargé est effacé à l'ouverture suivante.
    - **Seule une copie signée avec la clé des versions publiées se met à jour** : l'appli vérifie l'empreinte de son certificat avant de télécharger, car Android refuserait de remplacer une autre copie (version de développement, et plus tard celles des stores). Une telle copie, ou une installation refusée par Android, est renvoyée au site par un QR code.
    - Une erreur se dit en une ligne, puis s'explique dans le panneau, avec « Réessayer » : serveur injoignable, fichier abîmé, place manquante, installation refusée.
    - Nouvelle autorisation Android : `REQUEST_INSTALL_PACKAGES`. La politique de confidentialité la cite, avec la demande faite à GitHub.
    - Stores (plus tard) : Google Play interdit qu'une appli se mette à jour seule. Leurs versions n'auront ni cette autorisation ni la mise à jour intégrée (variante de compilation à prévoir).
    - Windows et macOS : pas de mise à jour intégrée pour l'instant. Une nouvelle version se télécharge sur le site.
    - À vérifier : une vraie mise à jour, d'une version publiée à la suivante, sur un appareil Android qui a la version du site. La box a une version signée avec la clé de debug : elle ne peut pas se mettre à jour ainsi. La première occasion sera le passage de la 0.1.2 à la 0.1.3.
- Google Play (Android TV / Google TV).
- Amazon Appstore (Fire TV).
- **Ordinateurs** ✅ (2026-12-21, validé par le porteur du projet) : d'abord par le site, comme l'APK. ✅ (2026-12-25, validé par le porteur du projet ; remplace les deux boutons sous celui de l'APK) Le titre de la section d'installation choisit l'appareil : « Installez-le sur votre TV / PC / Mac », ouvert sur TV. La suite ne parle que de cet appareil : le code Downloader et ses étapes, ou le téléchargement et la première ouverture, avec un dessin de l'avertissement du système.
  - Windows : un zip, **non signé pour l'instant** (`screen-one-windows.zip`) : on le décompresse où l'on veut et on ouvre `screen_one.exe`. SmartScreen avertit la première fois (« Informations complémentaires », puis « Exécuter quand même »). Plus tard : installeur signé, Microsoft Store à confirmer.
  - Mac : une image disque (`screen-one-macos.dmg`), **non signée pour l'instant**, comme la version Windows (✅ 2026-12-22, validé par le porteur du projet ; remplace le choix du 2026-12-21, signée et notarisée). On glisse Screen One dans Applications. macOS bloque la première ouverture : il faut aller dans Réglages Système, Confidentialité et sécurité, « Ouvrir quand même ». Le site le dit dans la partie Mac de la section d'installation.
    - Plus tard : signature avec un Developer ID et notarisation par Apple, qui suppriment ce blocage mais demandent un compte Apple Developer payant. La publication signée est déjà écrite, dans l'historique du dépôt (commit `9e8fbdd`). Mac App Store ensuite.

**Fire TV : uniquement les appareils sous Fire OS** (basé sur Android : Fire TV Cube, téléviseurs Fire TV, anciennes clés).
Les appareils sous **Vega OS** (Linux, non Android : Fire TV Stick 4K Select, Fire TV Stick HD 2026 et futures clés) n'exécutent pas d'applications Android : hors périmètre, il faudrait une application séparée.

**Code open source** (pour l'instant)
- Licence : **MPL-2.0**. Les fichiers modifiés restent open source, le reste peut être fermé : une édition premium reste possible plus tard. Compatible avec l'App Store d'Apple.
- Écartées : MIT / Apache (aucune protection), GPL-3.0 (incompatible avec l'App Store d'Apple, version fermée impossible dès qu'il y a des contributions externes).
- La protection contre les copies rebaptisées vient de la **marque** (nom + logo, dépôt à envisager), pas de la licence du code.

**Public : international, français + anglais dès la V1**
- Langue des métadonnées (TMDB) alignée sur celle de l'interface, avec repli sur l'anglais.
- Préférences de langue pour les pistes audio et les sous-titres.
- Politique de confidentialité et mentions légales dans les deux langues.

**Règles non négociables**
- Aucun contenu ni source préconfigurée, aucune promotion de fournisseurs IPTV.
- Nom et identité visuelle sans ressemblance avec Netflix, Prime Video ou d'autres marques.
- TMDB : logo + mention « non approuvé ni certifié par TMDB ».
- Politique de confidentialité (RGPD, exigée par les stores). Rapports de plantage et statistiques uniquement avec consentement.
  - ✅ (2026-12-14, validé par le porteur du projet) La politique complète, en français et en anglais, est une page du site : https://ieandre.github.io/screen-one/privacy/ (textes dans `site/src/privacy/`). Elle dit ce que l'appli fait vraiment : elle change avec le code, et sa date avec elle. Contact par une demande (issue) sur GitHub, sans adresse personnelle.
- Les identifiants et URL des sources ne quittent jamais l'appareil **en clair** (sauf vers le fournisseur lui-même).
  - ✅ (2026-12-27, validé par le porteur du projet) « En clair » est ajouté pour le compte Screen One (point 7) : l'abonnement est chiffré sur l'appareil avant l'envoi, et notre serveur ne peut pas le lire. Sans compte, rien ne change : il ne quitte pas l'appareil.

---

## 3. Sources — ✅ Décidé

**Source de test du porteur du projet** : Xtream Codes (URL de serveur en HTTP, sans port explicite, + nom d'utilisateur + mot de passe).
Les identifiants de test ne sont **jamais** versionnés : fichier local ignoré par git (le dépôt sera public).

**Décisions**
- Formats V1 : API Xtream Codes (prioritaire) + M3U/M3U8 + guide TV XMLTV. Portails MAG / Stalker en V2.
- ✅ (2026-12-25, validé par le porteur du projet) **Import des listes M3U** :
  - un simple lien donne les chaînes, les films et les séries. Les épisodes (« Nom S01 E02 ») sont regroupés en séries et en saisons ; un épisode dont le nom ne se lit pas va dans les films ;
  - **les adresses sont coupées en deux** : le début et les paramètres, qui portent les identifiants, vont dans le coffre chiffré, une fois par début commun ; la base ne garde que la fin (`12345.mkv`). Aucune nouvelle dépendance. Limite connue : une liste qui donne un jeton différent à chaque vidéo remplit le coffre ;
  - **guide TV** : celui que la liste annonce est pris de lui-même. Sinon, si la France est affichée, le guide de secours remplit les chaînes françaises, reconnues aussi par leur nom. Les autres restent sans programme, et un guide s'ajoute dans Paramètres.
- Détection d'un lien M3U de type Xtream (`get.php?username=…&password=…`) → bascule proposée vers l'API Xtream.
- Plusieurs sources enregistrées, une seule active, bascule rapide ; favoris et historique propres à chaque source.
- Ajout d'une source sur TV par QR code (mini serveur local sur la box, saisie sur le téléphone, aucun cloud) ou à la télécommande.
- Import complet dans SQLite avec progression, puis rafraîchissement en arrière-plan ; rangée « Nouveautés » à partir des dates d'ajout.
- Guide TV : XMLTV lu au fil de l'eau, fenêtre d'hier à J+3, complété par l'API Xtream.
  - ✅ (2026-12-22, demandé par le porteur du projet) **Guide de secours automatique** : quand le guide du fournisseur a des trous sur les chaînes françaises, l'appli les comble d'elle-même avec un guide ouvert à tous, **XML TV Fr** (xmltvfr.fr). Constaté ce jour-là : le guide du fournisseur de test s'arrêtait dans la nuit pour TF1, France 2, M6…
  - ✅ (validé le 2026-12-22) Les règles :
    - il ne fait que combler : un programme du fournisseur n'est jamais remplacé, et un programme de secours est coupé là où il le rencontre. Un guide ajouté à la main (« Autre adresse ») n'est jamais complété ;
    - il n'est téléchargé (9 Mo) que si la France est affichée et qu'au moins 3 chaînes numérotées de la TNT n'ont pas de programme pendant plus de 2 h sur les 12 h à venir. Un jour normal, il en manque une : rien n'est téléchargé. Le site dit que sa bande passante lui coûte cher ;
    - il est lu à la mise à jour des chaînes, une fois par nuit ; s'il ne répond pas, le guide du fournisseur reste tel quel ;
    - mesuré sur la liste de test, à l'antenne le 22 décembre à 18 h : 23 chaînes de la TNT sur 23 (5 sans lui), 235 chaînes françaises sur 267 (59 sans lui). Sur le PC, le lire prend 1,8 s, contre 3,2 s pour celui du fournisseur ; à mesurer sur la box ;
    - le site ne publie aucune condition d'utilisation, ni pour ni contre : prévenir son auteur avant la prochaine version. Les autres pays n'ont pas de guide de secours.
- Infos d'abonnement affichées (expiration, connexions simultanées).
- Compatibilité : User-Agent personnalisable, en-têtes `#EXTVLCOPT`, HTTP non chiffré autorisé.
- Saisie d'URL tolérante : avec ou sans `http://`, avec ou sans port, avec ou sans `/` final.
- Changement de domaine du fournisseur : l'URL est modifiable sans perdre favoris, historique et progression (la source a son propre identifiant, indépendant de l'URL).
- Plusieurs URL de secours par source, avec bascule automatique si le serveur principal ne répond pas.

---

## 4. Fonctionnalités — ✅ Décidé

Principe : une V1 plus restreinte mais parfaitement finie plutôt qu'une V1 large et inégale.

**V1**
- *Accueil* : écran « Qui regarde ? », menu en haut masqué qui apparaît en remontant (Recherche, Accueil, Films, Séries, Direct, Ma liste, puis l'engrenage des Paramètres ; voir « Maquette des paramètres »), voir point 6, grande bannière (image de fond, logo du titre, synopsis, Lecture / Infos), rangées Reprendre, Nouveautés, Ma liste, genres, **Tendances de la semaine disponibles dans le catalogue**.
- *Films et séries* : fiche complète (casting avec photos, note, durée, genres, titres similaires présents dans le catalogue), séries par saison avec vignette et résumé par épisode, progression par épisode, **regroupement des versions** (FR / VOSTFR / MULTI / 4K → une seule fiche avec choix de version), filtrage des catégories par langue, masquage et réorganisation des catégories.
- *Lecteur* : commandes, avance / recul, reprise automatique, pistes audio et sous-titres avec choix automatique selon la langue préférée, sous-titres en ligne (prévus en V2, avancés le 2026-12-26), style des sous-titres, épisode suivant automatique avec compte à rebours, « Passer l'intro » (prévu en V2, avancé le 2026-12-26), format d'image, vitesse, infos techniques.
- *Direct* : chaînes par catégorie avec programme en cours, guide TV en grille, zapping haut / bas, retour à la chaîne précédente, mini-guide en surimpression, Mes chaînes (liste numérotée qui tient lieu de favoris, voir section 6), rangement automatique des chaînes à l'import.
- *Recherche* : recherche unique (films, séries, chaînes) tolérante aux fautes et aux accents, clavier à l'écran adapté à la télécommande, recherche par la voix là où l'appareil le permet (prévue en V2, avancée le 2026-12-22).
- *Profils* : plusieurs profils avec avatar (liste et progression propres), profil enfant filtré par classification d'âge, catégories adultes masquées par défaut et déverrouillées par code PIN.
- *Application* : mises à jour intégrées (APK direct), rapports de plantage avec consentement.

**V2**
Replay, rappels de programmes, bandes-annonces (bannière et fiche), « Reprendre » sur l'écran d'accueil Google TV, son Dolby / DTS transmis à l'ampli, mini-lecteur flottant sur PC, recherche par acteur / réalisateur, import / export des réglages, portails MAG / Stalker, compte Screen One et synchronisation entre appareils (voir point 7).

**Plus tard ou jamais**
Plusieurs chaînes à l'écran, enregistrement, Chromecast, téléchargement hors connexion (non).

---

## 5. Métadonnées — ✅ Décidé (recommandations validées par défaut)

- **Source** : TMDB (films, séries, épisodes, casting, classifications d'âge, tendances, recommandations, **logos de titres** pour la bannière).
- **Association catalogue ↔ TMDB** : identifiant TMDB fourni par le fournisseur si présent ; sinon titre nettoyé + année → recherche TMDB avec score de confiance ; sous le seuil, on garde les infos du fournisseur bien présentées (mieux vaut une fiche sobre qu'une fiche fausse).
- **Correction manuelle** en V1 : « Ce n'est pas le bon film ? », correction mémorisée.
- **Sans serveur** : tout se fait sur l'appareil. Enrichissement prioritaire de ce qui est à l'écran, le reste en arrière-plan à un rythme modéré (limites de débit TMDB). Résultats gardés définitivement en base locale.
- **Langue** : celle de l'interface, repli sur l'anglais. Affiches dans la langue de l'utilisateur, sinon sans texte.
- ✅ (2026-12-26, validé par le porteur du projet) **Sous-titres en ligne : The Subtitle Database** (thesubtitledb.org), seul. Gratuit, sans clé ni compte : l'utilisateur n'a rien à créer.
  - Limites (doc lue le 2026-12-26) : recherches libres, 1 000 téléchargements par heure sans clé.
  - Essais (2026-12-26) : avec le numéro TMDB, des sous-titres français lisibles pour 29 titres sur 29 ; et pour deux films dans 13 autres langues, 26 sur 26. Environ 0,3 s pour chercher, 0,7 s pour télécharger.
  - Écartés : OpenSubtitles (5 téléchargements par jour sans compte, forfait à 20 $ par mois) ; SubDL (50 par jour pour toute l'appli avec la clé gratuite, forfait à 5 $ par mois, clé dans l'appli) ; Wyzie (interdit de livrer sa clé dans une appli). SubDL payant est le remplaçant prévu si le service ferme.
  - Risques connus : service ouvert vers août 2026, tenu par on ne sait qui ; des fichiers viennent de ses utilisateurs, d'autres sont repris de sites comme OpenSubtitles.org.
  - Conditions (lues le 2026-12-27 : `api.thesubtitledb.org/llms.txt` et la page « The mission » du site) : API libre et gratuite, sans clé ; aucune page de conditions trouvée. Une seule obligation : afficher « This product uses the TSDB API but is not endorsed by or affiliated with TSDB », avec leur adresse. C'est dans « À propos ».
  - Isolé derrière une interface de `core`, comme TMDB. Crédité dans « À propos ».
- ✅ (2026-12-26, validé par le porteur du projet) **Repères des épisodes : TheIntroDB** (theintrodb.org), une base faite par des spectateurs. Elle dit où sont le résumé, l'intro et le générique de fin d'un épisode, à partir du numéro TMDB de la série.
  - Écartée : IntroDB (introdb.app). Ses conditions sont plus larges, mais elle demande l'identifiant IMDb et ne dit pas sur quelle durée de vidéo un épisode a été minuté.
  - Conditions (lues le 2026-12-26) : usage gratuit et non commercial, demandes faites depuis l'appareil de l'utilisateur, sans clé. Les réponses ne se gardent que le temps de la lecture : **jamais en base ni sur le disque**. Une édition payante demanderait leur accord écrit.
  - Couverture : sur 24 séries essayées, la plupart très connues, le générique de fin était connu pour 21 et l'intro pour 15.
  - Isolée derrière une interface de `core`, comme TMDB. Créditée dans « À propos ».
- ✅ (2026-12-27, validé par le porteur du projet) **Notes d'IMDb : le fichier public** `title.ratings.tsv.gz` (8,8 Mo, 1,7 million de titres), téléchargé par chaque appareil tous les 3 jours. L'appli en garde 5 Mo : les 630 000 titres qui ont au moins 50 votes.
  - Conditions : usage « personnel et non commercial », avec leur phrase de crédit dans « À propos ». Zone grise assumée par le porteur du projet : chaque appareil télécharge sa propre copie, l'appli ne redistribue rien. Une édition payante l'interdirait.
  - Le numéro IMDb d'un titre vient de TMDB, une demande par titre, en arrière-plan, les plus populaires d'abord. En attendant, la note TMDB s'affiche.
- ✅ (2026-12-27, validé par le porteur du projet) **Notes de la presse : Wikidata**, domaine public, à l'ouverture d'une fiche ; gardées 7 jours.
  - Couverture mesurée (2026-12-26, 45 films par tranche de votes IMDb) : Rotten Tomatoes 100 % des films à plus de 100 000 votes, 86 % de 25 000 à 100 000, 80 % de 5 000 à 25 000, 33 % en dessous ; Metacritic 100, 77, 33 et 4 %.
  - Séries : presque rien dans Wikidata (4 % au plus). Wikipédia a leurs notes, mais saison par saison ; en tirer une note de la série serait une moyenne maison. ⏳ Une note par saison reste à décider.
  - Écartés : MDBList (un compte par utilisateur, ou 20 € par mois et un serveur), OMDb (1 000 demandes par jour pour toute l'appli), Letterboxd (accès sur demande), AlloCiné (aucun accès officiel).
- **Classification d'âge** selon le pays de l'utilisateur (alimente le profil enfant).
- **Images** : toujours à la taille d'affichage (jamais l'original sur box), cache disque plafonné.
- **Logos des chaînes** : V1 = logo du fournisseur sur une carte uniforme + repli typographique ; base de logos ouverte à évaluer en V2.
- **Clé d'API TMDB** : absente du dépôt public, injectée à la compilation des versions officielles ; option « Utiliser ma propre clé » dans « Avancé » en filet de sécurité.

---

## 6. Design — ✅ Décidé (2026-12-08)

**Direction validée : structure Netflix, finition Apple TV**
- Structure Netflix : grande bannière puis rangées, efficace pour parcourir des dizaines de milliers de titres.
- Finition Apple TV : retenue, grandes images, effet de relief à la sélection, typographie soignée.
- La maquette proposera deux directions visuelles (A : plus dense et énergique, B : plus aérée et cinématographique).

**Langage visuel** ✅ (2026-12-08, appliqué à toutes les maquettes)
- Retour du porteur du projet : le premier lancement et le premier rangement faisaient « cheap, trop générés par IA, génériques ». En cause, des codes devenus banals : petits sur-titres en capitales espacées (« ÉTAPE 1 SUR 3 »), pastilles numérotées, carré « S1 » qui brille, faisceau et poussières animés, cartes grises à bord fin, coches dorées dans des ronds, tuiles de chiffres dorés, squelettes qui scintillent.
- **Typographie** : titres en Inter Tight 600, grands, interlettrage serré ; texte courant en Inter. Plus de Manrope ni de capitales espacées : les petits libellés sont en minuscules.
- **Logo** ✅ (2026-12-13, kit fourni par le porteur du projet) : **S¹**, un S blanc et un 1 champagne en exposant, suivi de « Screen One » en blanc, en Inter Tight 600. Il remplace le petit écran au format cinéma (2,39:1) retenu le 2026-12-08.
  - Sources SVG et règles d'usage dans `design/logo/` : le 1 fait la moitié de la hauteur du S, aligné en haut ; le S fait 1,5 fois la hauteur des capitales du nom ; zone de protection égale à la hauteur du 1 ; ni lueur, ni ombre, ni contour.
  - Le 1 prend la matière champagne du bouton principal (`#E8C98C` vers `#DBB572`) ; sous 48 px, il passe en aplat `#E3C07E`. En dessous de 120 px de large, on n'utilise que le symbole.
  - Dans l'appli, le logo est dessiné à partir des tracés du kit (`ScreenOneLogo`, dans `design_system`), et non tapé en texte : il est identique partout.
  - Icônes : icône adaptative Android avec sa couche monochrome (icônes à thème d'Android 13), icônes PNG pour Android 7, bannière du lanceur Android TV (elle manquait), icône Windows de 16 à 256 px.
  - Point ouvert : les lettres du kit sont construites à partir d'Inter resserré ; elles seront refaites avec le fichier Inter Tight de l'appli.
- **Matière** : pas de cartes à bordure ni de halos dorés ; des filets fins pour séparer ; du verre dépoli pour les panneaux et les boutons secondaires. La sélection est blanche et s'avance ; un choix fait (pays coché, onglet actif) se signale par une teinte champagne ou un trait, jamais par une case dorée.
- **Boutons** : principal en matière champagne (celui des fiches) ; secondaire en verre, blanc à la sélection ; les boutons « ▶ Démo » des maquettes en pointillés discrets.
- **Textes** : un titre court et affirmatif ; une phrase seulement si elle sert à agir ; aucune explication du fonctionnement à l'écran (les annotations des maquettes vont dans les modes d'emploi du canevas) ; pas de sous-titre qui répète un libellé.
- **« La salle s'éteint »** : pendant la configuration, l'image d'un film reste derrière les étapes et s'assombrit à chacune ; à la fin du premier rangement, elle revient en plein écran avec « Bonne séance », comme quand la projection commence.

**Maquette de l'accueil** (canevas « Screen One — Design », page « Maquette accueil » ; sources dans `design/planche-nom-couleur/project/`)
- Direction A « Vitrine » : grande bannière fixe, menu latéral rétractable, nombreuses rangées serrées, Top 10 numéroté, sélection agrandie avec contour blanc.
- Direction B « Salle de projection » : image plein écran du titre sélectionné (fondu et lent zoom), une rangée à la fois avec grandes vignettes, effet de relief et reflet à la sélection, menu masqué en haut.
- Contenus réels : titres tendance de la semaine sur TMDB (images, logos, résumés). Badges et progressions inventés pour la démonstration.
- Images téléchargées dans `design/maquette-accueil/images/` (exclues de git). Clé TMDB dans `.env` (exclu de git).
- ✅ **Direction B « Salle de projection » retenue telle quelle (2026-12-07)**, menu masqué en haut compris (il apparaît en remontant depuis la première rangée).
- Espacement (2026-12-08, retour du porteur du projet) : le titre d'une rangée reste à au moins 12 px de l'élément sélectionné, une fois grossi et soulevé. Écart de 38 px sur l'accueil et sur Films et Séries, de 34 px dans la recherche.
- À vérifier sur la vraie TV pendant le développement : visibilité de la sélection à 3 m (ajouter un liseré clair si l'effet de relief seul ne suffit pas).
- Risque technique à lever dès les premiers jours : fluidité des fonds plein écran sur la box Xiaomi (préchargement, images à la bonne taille, changement de fond seulement quand la sélection s'arrête).

**Quand une image manque** (même canevas, page « Quand une image manque » ; tableaux `ImagesProposition` et `ImagesCas`) : ✅ **validée (2026-12-22)**
- Constaté sur la liste de test : sur les 80 derniers films français, 12 n'ont pas de logo utilisable et 2 pas d'image de fond ; un titre pas encore reconnu n'a que l'affiche du fournisseur, et 4 % des films n'ont même pas d'affiche.
- **Seulement l'affiche** : elle devient l'image de fond, nette à droite, et se fond à gauche dans ses propres couleurs, floutées. Même principe sur les cartes, le bandeau et la fiche. L'image est composée une seule fois, comme les autres fonds.
- **Pas de logo** : le nom prend une taille selon sa longueur ; ce qui suit « : » ou un tiret passe en dessous, plus petit.
- **Aucune image** : une couleur sombre, toujours la même pour un titre, et son nom. Aussi pour les affiches des grilles et de la recherche.
- Les chaînes ne changent pas : sans image, leur carte reste sombre, avec leur logo ou leur nom.
- Limite acceptée : une affiche qui porte son titre en haut ou au milieu le montre deux fois.

**Maquette Films, Séries et Ma liste** (même canevas, page « Films, séries et Ma liste » ; 2026-12-08) : ✅ **validée**
- Films et Séries : même écran que l'accueil B, avec des rangées par genre.
  - Rangées : Tendances de la semaine, Nouveautés, puis une par genre (Films : Action, Comédie, Science-fiction, Animation ; Séries : Drame, Crime, Science-fiction et fantastique).
  - L'onglet Accueil reste : l'accueil sert à découvrir, Films et Séries à chercher par genre.
- Au bout de chaque rangée de genre, une tuile « Tout voir » (trois affiches en éventail) ouvre la grille du genre.
  - Affiches sur 8 colonnes. Le titre et « ★ note · année » n'apparaissent que sous l'affiche sélectionnée.
  - Tris en haut à droite : Populaires (ordre TMDB), Récents, Mieux notés (les titres sans note, sous 50 votes, en dernier), A à Z (sans tenir compte des accents). Le tri choisi est gardé pour chaque genre.
  - Changer de tri fait glisser les affiches jusqu'à leur nouvelle place.
  - Le fond prend la couleur dominante de l'affiche sélectionnée, assombrie, en fondu.
- Ma liste : elle a désormais son propre écran, voir « Maquette de Ma liste ».
- Navigation : en haut depuis la première rangée ou depuis les tris, le menu ; Échap dans une grille de genre revient aux rangées.
- Aucun compteur de titres, comme au premier lancement.
- Contenus réels : titres populaires TMDB de chaque genre, gardés seulement s'ils sont dans la liste de test (titre ou titre original, année à un an près). Badges 4K/HD et VF/VOSTFR d'après la liste. Les rangées Tendances et Nouveautés reprennent les titres de l'accueil B.
- Dans la maquette, les affiches d'une grille sont regroupées en une seule image. L'application les chargera une à une, à la taille d'affichage, avec un cache.
- Images téléchargées dans `design/maquette-films/images/` (exclues de git).

**Maquette de Ma liste** (même canevas, page « Ma liste » ; 2026-12-22) : ✅ **validée**
- Elle remplace la grille du 2026-12-08, trop proche de Films et Séries. Pour chaque titre sélectionné, on voit l'affiche en grand et l'essentiel de sa fiche : note, année, durée ou nombre de saisons, genres, résumé. Un titre seul ne dit pas toujours de quoi il s'agit.
- **La mise en page dépend du nombre de titres**, tous onglets confondus :
  - jusqu'à 6 : une file de très grandes affiches. Celle qui est sélectionnée s'ouvre, sa fiche à côté, et les autres s'écartent ;
  - de 7 à 10 : un mur de 5 colonnes, tout visible d'un coup, avec la fiche à gauche ;
  - à partir de 11 : un mur de 6 colonnes, qui défile.
  - Le choix se fait en arrivant sur l'écran : il ne change pas pendant qu'on retire des titres.
- **Ordre** : à continuer, à voir, déjà vus ; dans chaque groupe, le dernier ajouté d'abord. La file nomme les groupes quand il y en a plusieurs. Les titres déjà vus sont assombris.
- **Boutons** : « Lecture », « Reprendre » ou « Revoir » lance la lecture directement (avec l'épisode pour une série) ; ✓ retire le titre.
  - Un titre retiré reste en place, assombri, tant qu'on ne l'a pas quitté : on peut le remettre d'un appui.
- **Télécommande** : OK sur une affiche ouvre la fiche complète. Dans la file, les boutons sont en dessous (↓) ; sur le mur, à gauche de la première colonne (←). Retour ramène à la première affiche, puis au menu.
- **Onglets** Tout, Films, Séries en haut à droite. S'il n'y a rien du genre choisi, une notification le dit et l'onglet ne change pas.
- **Vide** : « Ma liste est vide », « Ajoutez un film ou une série avec + sur sa fiche. », un bouton « Voir les films » et trois affiches du catalogue.

**Maquette de la recherche** (même canevas, page « Recherche » ; 2026-12-08) : ✅ **validée**
- Une seule recherche, ouverte par la loupe du menu : films, séries, acteurs et réalisateurs, chaînes, programmes de ce soir et pays.
- Même clavier que la recherche du guide TV : lettres et chiffres sur 6 colonnes, puis Espace et Effacer. Pas de touches accentuées, puisque les accents sont ignorés. Sur PC, on tape directement au clavier.
- Le champ est en haut, sur toute la largeur, souligné de champagne. Les résultats sont à droite, en rangées ; la rangée qui correspond le mieux passe en premier.
  - Films et Séries : affiches, avec le titre, la note et l'année sous l'affiche sélectionnée.
  - Acteurs et réalisateurs ✅ (2026-12-08, demande du porteur du projet) : photo ronde, nom et rôle (Acteur, Actrice, Réalisateur, Réalisatrice, Créateur, Créatrice ; termes neutres si le genre n'est pas renseigné sur TMDB). Entrée ouvre la page de la personne : sa photo et son nom à la place du clavier, puis ses films et séries **disponibles dans la liste**, les plus populaires d'abord. Échap revient aux résultats.
    - Dans l'application : recherche de la personne sur TMDB, puis sa filmographie croisée avec les titres de la liste déjà rapprochés de TMDB. On ne montre que les personnes qui ont au moins un titre disponible.
    - Dans la maquette : les 4 premiers rôles, la réalisation (films) et la création (séries) des 165 titres, soit 758 personnes.
  - Chaînes : logo, numéro de Mes chaînes et programme en cours avec sa progression. Mes chaînes et vos pays d'abord ; pour une chaîne étrangère, le pays avant le programme.
    - ✅ (2027-01-02, validé par le porteur du projet ; à construire) **Toutes les chaînes trouvées**, sans s'arrêter aux 12 premières : avec « bein », la bonne chaîne pouvait rester introuvable. Celles de Mes chaînes et de vos pays passent toujours devant, même si une chaîne étrangère a un nom plus exact (« beIN SPORTS 6 » avant « beIN SPORTS MAX 6 »). À égalité, l'ordre des numéros : 10 après 9.
  - Ce soir à la TV, dès 3 lettres : image du programme (ou logo de la chaîne), chaîne et heure, ou « En direct ». Les chaînes 24 h/24 n'y figurent pas.
  - Pays et régions : ouvre la visite du pays dans le guide TV.
- Tolérance :
  - accents et majuscules ignorés ; le titre original est reconnu (« lord of the rings ») ; un numéro trouve la chaîne de Mes chaînes qui le porte ;
  - un mot est cherché au début des mots du titre, ou à l'intérieur d'un mot dès 4 lettres : « dune » ne trouve pas *Anatomie d'une chute*, ni « tom » *Grey's Anatomy* ;
  - fautes de frappe : 1 erreur admise dès 4 lettres, 2 dès 6, seulement quand rien ne correspond exactement, pour éviter les résultats parasites.
- Avant de taper : Recherches récentes (Entrée relance la recherche) et Tendances. Sans résultat : « Aucun résultat pour « … ». »
- Entrée : la fiche d'un film ou d'une série ; une chaîne ou un programme en cours se lance ; un programme à venir ouvre le guide TV à son horaire (pas de rappel en V1).
- Données : les 165 films et séries des autres maquettes, les 2 534 chaînes et les programmes du guide TV (lundi, 21:47).
- Sur la vraie liste (environ 160 000 films et 66 000 séries), la recherche passera par un index de la base locale ; sa vitesse est à mesurer sur la box (étape 1).

**Maquette des paramètres** (même canevas, page « Paramètres » ; 2026-12-08) : ✅ **validée**
- Accès : un engrenage en dernière position du menu du haut (Recherche, Accueil, Films, Séries, Direct, Ma liste, engrenage). L'avatar du profil, en haut à droite, est atteignable depuis le menu (→ après l'engrenage) et ouvre « Qui regarde ? ».
- Écran en deux colonnes : les rubriques à gauche, leurs réglages à droite. Entrée sur un réglage ouvre ses choix dans un volet latéral, coche champagne sur le choix en cours ; les interrupteurs basculent directement. Lignes sans fond, seule la sélection est blanche.
- Rubriques :
  - Abonnements : adresse, expiration, écrans simultanés et dernière mise à jour ; Mettre à jour maintenant ; mise à jour automatique (chaque nuit par défaut) ; guide TV ; modifier, supprimer (confirmation placée sur Annuler) ; ajouter un abonnement (même parcours qu'au premier lancement) ;
  - Profils : les avatars, Entrée pour modifier, « + » pour ajouter ; contenus pour adultes et changement du code parental, derrière le code (cadenas sur la ligne) ;
  - Lecture : langue de l'audio, sous-titres (quand, langue, taille), qualité, épisode suivant automatique, écran de fin d'épisode (1 min 40 avant la fin par défaut, ou désactivé), intro et résumé ;
  - Direct et guide TV : Mes chaînes, pays et régions, sens du zapping, ouverture sur l'accueil ou sur la dernière chaîne regardée, son d'ouverture, refaire le premier rangement ;
  - Langue · Language : le nom de la rubrique est écrit dans les deux langues, pour la retrouver quelle que soit la langue affichée ;
  - Avancé : décodage matériel, réserve avant lecture (courte, normale, longue), rapports de plantage (désactivés par défaut), « Ma propre clé TMDB », vider le cache des images, informations techniques ;
  - À propos : version, « ne fournit aucune chaîne ni aucun contenu », recherche de mise à jour, licence MPL-2.0, logiciels utilisés, confidentialité, mention TMDB complète (le logo officiel ira dans l'appli).
- Trois réglages ajoutés à cette occasion et validés : sens du zapping, ouverture sur la dernière chaîne regardée, réserve avant lecture.

**Maquette « Quand ça ne va pas »** (même canevas, page « Quand ça ne va pas » ; 2026-12-08) : ✅ **validée**
- Même présentation pour toutes les erreurs : l'image de ce qu'on voulait regarder, floutée ou figée et assombrie ; en haut à gauche, ce qu'on regardait (logo et numéro de la chaîne, ou logo du titre) ; à gauche, un titre qui dit ce qui se passe, une phrase qui dit pourquoi et quoi faire, puis 2 à 4 boutons. Le premier bouton est le plus utile et il est sélectionné d'office.
- On dit d'où vient le problème : la chaîne, le fichier, la connexion de la box, le serveur du fournisseur ou l'abonnement.
- Aucun code d'erreur à l'écran. « Détails », dernier bouton, ouvre un volet avec les informations techniques à transmettre au fournisseur.
- Quand c'est utile, l'appli réessaie seule (« Nouvel essai automatique dans 30 s », avec une fine barre qui se remplit), et la lecture repart sans rien demander.
- Les six cas :
  - **Chaîne en panne** : si une version ne répond pas, l'appli passe seule à la suivante, avec une notification (déjà dans la maquette du direct). Cet écran n'apparaît que si aucune version ne marche : « TF1 ne répond pas », Réessayer, Revenir à la chaîne précédente, Guide TV. Nouvel essai toutes les 30 s ; ↑ ↓ zappent toujours.
  - **Film illisible** : pas de changement de version sans demander, puisque la langue ou la qualité peuvent changer. L'écran propose la version la plus proche (même audio d'abord), Autres versions et Retour à la fiche ; la version choisie est retenue pour le titre, la position de reprise est gardée.
  - **Connexion perdue** pendant la lecture : l'image se fige ; après quelques secondes sans données, l'écran apparaît. Nouvel essai toutes les 5 à 10 s, puis reprise automatique au même endroit. Boutons : Réessayer maintenant, Réglages réseau (ceux de la box ou de Windows), Retour à la fiche.
  - **Serveur du fournisseur injoignable** : internet fonctionne, mais ni l'adresse principale ni les adresses de secours ne répondent. Films, séries et guide TV restent consultables grâce à la base locale (« Parcourir en attendant ») ; la lecture démarre seule au retour du serveur.
  - **Abonnement expiré** : à l'ouverture, avec la date de fin. Renouveler chez le fournisseur avec les mêmes identifiants suffit, l'appli le voit seule (vérification à chaque ouverture, puis toutes les heures). Profils, Ma liste et réglages sont gardés. Boutons : Vérifier à nouveau, Changer d'abonnement. Sept jours avant la fin, une notification discrète à l'ouverture (« Votre abonnement expire dans 5 jours »), une fois par jour.
  - **Un autre appareil a pris la place** : abonnement à un seul écran, coupé par un autre appareil (cas de la liste de test). « Reprendre ici », avec la conséquence écrite dessous : l'autre appareil sera coupé. Chez un fournisseur qui refuse la deuxième connexion au lieu de couper la première, le texte devient « Arrêtez la lecture sur l'autre appareil, puis réessayez ».
- Pour savoir d'où vient la panne : le système dit si la box a accès à internet ; les informations du compte (expiration, écrans utilisés) disent si l'abonnement est en cause ; sinon, une réponse « introuvable » met en cause le fichier ou la chaîne, et une absence de réponse le serveur.
- Déjà traités ailleurs : recherche sans résultat (Recherche), Ma liste vide (Films, Séries et Ma liste), guide TV absent (Premier lancement).

**Planche des composants** (même canevas, page « Composants » ; 2026-12-08) : ✅ **validée**, avec la règle ci-dessous
- La référence pour coder l'appli (étape 1, « composants du design ») : chaque élément qui revient d'un écran à l'autre, au repos et à la sélection, avec ses valeurs. Elles sont relevées dans les maquettes validées ; en cas d'écart entre deux maquettes, la planche tranche.
- Cinq tableaux :
  - **Couleurs et texte** : fond `#050507`, fond d'image absente `#141418`, verre, bouton au repos (blanc 10 à 12 %), sélection `#F5F5F7` avec texte `#0B0B0E`, voile noir 45 %, champagne `#E3C07E`, matière champagne `#E8C98C` → `#DBB572`, alerte `#FF6B63` (`#C4302B` sur blanc) ; texte à 100, 74, 62 et 50 % ; échelle typographique (titre d'écran Inter Tight 600 64/72, volet 40/48, rangée 30, texte Inter 23 à 26, boutons 21 à 25, secondaire 20, petits libellés 17 à 19 en minuscules, adresses en JetBrains Mono).
  - **Formes, espaces et mouvement** : marges de 120 px (accueil, catalogue, recherche, paramètres) et 96 px (lecteur, direct), rien d'important à moins de 54 px du haut ou du bas ; arrondis (moitié de la hauteur pour les boutons et le menu, 18, 16, 14, 12, 10 pour les affiches) ; écart titre de rangée / sélection ; sélection blanche qui s'avance (×1,05 à ×1,10) ; durées : 320 à 620 ms en `cubic-bezier(.2, .8, .2, 1)` pour déplacer et agrandir, 160 à 240 ms pour les couleurs, 460 à 560 ms pour les volets ; verre (flou 28 px, repli opaque à 92 % sur la box).
  - **Boutons et commandes** : bouton principal champagne (et sa variante « Reprendre » avec mini-barre), bouton en verre, bouton discret (« Détails »), boutons ronds de la fiche et du lecteur, interrupteurs, menu du haut, onglets et tris, clavier à l'écran, code parental.
  - **Affiches, vignettes et avatars** : affiche au repos, sélectionnée (titre, note et année dessous) et dans une autre rangée ; vignettes d'épisode ; carte de logo de chaîne et son repli typographique ; avatars (repos, sélection, profil enfant, ajout) ; badges de version et note.
  - **Listes, volets et messages** : lignes de réglage (valeur, interrupteur, cadenas, suppression), choix dans un volet, barre de lecture et progressions fines, notification, indicateur du menu, anneau de chargement (seulement pour se connecter à un flux), champ de recherche.

**Maquette des fiches film et série** (même canevas, page « Fiches film et série » ; 2026-12-07) : ✅ **validée** après la révision de l'en-tête et des boutons
- Même décor que l'accueil B : image plein écran du titre (lent zoom), logo du titre, puis la note, année, genres, durée, classification et badges de la version choisie, et résumé sur 3 lignes. Pour un film, l'accroche TMDB (« Défiez les dieux. ») en champagne sous le logo. Réalisation, création et acteurs ne sont pas dans l'en-tête : on les trouve dans Distribution et Informations.
- Retour du porteur du projet (2026-12-07) : l'en-tête manquait d'air et les boutons « faisaient cheap ». Corrections :
  - espacement plus généreux (24 à 56 px entre les blocs) ;
  - plus de ligne de progression séparée : elle est intégrée au bouton principal.
- Boutons, sur le modèle Apple TV / Disney+ :
  - **bouton principal** : rectangle arrondi champagne avec un léger dégradé de matière et un reflet en haut. Il affiche « Lecture », ou pour une série commencée « Reprendre » avec, en dessous, une mini-barre et « S3 · É2 · Il reste 41 min ». À la sélection, il s'agrandit et diffuse un halo doré ;
  - **actions secondaires** : boutons ronds en verre dépoli, icône seule ; à la sélection, le bouton devient blanc et son libellé apparaît en dessous.
    - Version (icône de calques) : ouvre un panneau latéral qui liste les versions regroupées, avec audio et sous-titres ; l'une est marquée « Recommandée » (langue préférée et meilleure qualité lisible par l'appareil) et une coche indique la version choisie.
    - Ma liste (+ / ✓).
    - « ⋯ » : marquer comme vu, corriger la fiche (la correction manuelle de la V1), informations techniques ; pour une série, en plus, revoir l'épisode depuis le début et marquer la saison comme vue.
  - Risque à surveiller sur la box : le flou du verre dépoli coûte cher. Repli possible sur un fond translucide sans flou.
- En descendant, la page glisse vers le haut, le fond s'assombrit et un petit logo du titre reste en haut à gauche.
  - Film : Distribution (photos rondes, nom et personnage), Titres similaires (vignettes de l'accueil), Informations.
  - Série : onglets de saison (changer d'onglet change les épisodes affichés), épisodes en vignettes 16:9 avec numéro, durée, titre, résumé sur 3 lignes, mention « Vu » et barre de progression ; la sélection part sur l'épisode en cours. Puis Distribution et Informations.
- Bloc Informations : genres, réalisation ou création, classification, source, version, audio, sous-titres et « Note TMDB : 8,0 sur 10 · 5 903 votes ». Ce libellé crédite TMDB sur la fiche ; la mention complète exigée par ses conditions d'utilisation ira dans Paramètres › À propos.
- **Notes** ✅ (2026-12-27, validé par le porteur du projet ; remplace la note TMDB seule du 2026-12-08) : la fiche montre toutes les notes connues, chacune avec sa source et son échelle, sur une ligne sous « 2026 · Aventure… » : IMDb, Rotten Tomatoes, Metacritic, TMDB. Aucune moyenne maison.
  - Une note absente ne laisse pas de trou. Une note sous 50 votes est cachée : dans la liste de test, 803 films ont 10/10 sur TMDB, presque toujours sur une poignée de votes.
  - **Logos** : chaque source se reconnaît à son vrai logo, sans son nom. Rotten Tomatoes a deux symboles : la tomate à partir de 60 %, la tache verte en dessous. Les logos gardent leurs couleurs et leurs formes : c'est la seule exception à la palette de la planche.
  - **Risque accepté** : ce sont des marques déposées. TMDB autorise le sien ; IMDb et Rotten Tomatoes demandent qu'on ait leur accord ; Metacritic ne publie pas de règle. Si un propriétaire se plaint, `RatingsLine.showLogos` remplace partout les logos par les noms.
  - **Ailleurs** (affiches, accueil, recherche, « Ma liste ») : l'étoile champagne et une seule note, celle d'IMDb, sinon celle de TMDB.
  - **« Mieux notés »** suit cette note. Un titre n'arrive en tête qu'avec 50 votes sur TMDB ou 5 000 sur IMDb : avec 50 votes IMDb, le classement commencerait par des films inconnus notés 9,8.
  - Maquettes : page « Notes » du canevas. Écartés : les notes en bas à droite, en deux étages sous le titre, sous le résumé, à la suite des boutons.
- La version choisie est mémorisée pour le titre ; les préférences générales de langue et de qualité seront dans Paramètres › Lecture.
- Contenus réels TMDB : *L'Odyssée* (Christopher Nolan, 2026) et *Les Anneaux de pouvoir* (3 saisons, 24 épisodes). Versions, badges, progression et nom de la source inventés pour la démonstration.
- Les noms de personnages viennent de TMDB tels quels, souvent en anglais (« Odysseus »), ainsi que les éventuelles coquilles des résumés d'épisodes.
- L'accueil B a été aligné : progression des *Anneaux de pouvoir* à 41 %, cohérente avec « Il reste 41 min » sur un épisode de 69 min.
- Images téléchargées dans `design/maquette-fiches/images/` (exclues de git).
- ✅ **Vouvoiement** dans les textes de l'interface (2026-12-07) : la TV est partagée par tout le foyer, et le ton reste sobre, à la hauteur de la finition visée. Les maquettes ne tutoient nulle part : les premières évitent les deux formes, celle du premier lancement vouvoie déjà.

**Maquette du lecteur** (même canevas, page « Lecteur » ; 2026-12-07) : ✅ **validée**
- Deux écrans : lecture en cours (*Les Anneaux de pouvoir*, S3 · É2 à 28:12) et fin d'épisode. La « vidéo » est une image plein écran de l'épisode avec un lent zoom.
- Démarrage : notification « Reprise à 28:12 » (reprise automatique, sans question).
- Commandes discrètes, masquées au bout de 5 s :
  - en haut à gauche, le logo de la série et « S3 · É2 · titre » ; en haut à droite, l'heure et « Fin à 22:27 » (tient compte de la vitesse) ;
  - en bas, la barre de progression (partie déjà chargée en gris clair, partie lue en champagne), le temps écoulé et le temps restant ;
  - en dessous, à gauche, lecture/pause, reculer, avancer ; à droite, Épisodes, Audio et sous-titres, Épisode suivant, Options. Même famille que les boutons des fiches : ronds en verre dépoli, qui s'élargissent à la sélection pour afficher leur libellé.
    - ✅ (2026-12-14, validé par le porteur du projet) **dans le lecteur, le bouton choisi s'élargit d'un coup** : il prend sa taille de sélection (agrandi de 8 %, son libellé affiché) dès l'image qui suit l'appui, sans glisser ni grossir peu à peu ; seule sa couleur passe au blanc, en 0,2 s. Les boutons des fiches gardent leur animation.
      - Pourquoi : pendant la lecture, la télé suit la cadence du film, 24 images/s (fréquence de l'écran adaptée au film, point 8). Le bouton qui grossissait et s'élargissait en 0,32 s poussait ses voisins par à-coups : le porteur du projet trouvait la navigation pas fluide.
      - Mesuré sur la box (épisode de série, appuis ← → toutes les 0,6 s) : le calcul d'une image prend 9 ms en médiane, pour 42 ms disponibles ; la lenteur ne venait pas du code. Couper l'adaptation de la fréquence ne résout rien : à 60 Hz, pendant le décodage de la vidéo, 9 % des images sont en retard.
- Télécommande :
  - commandes masquées : une flèche les rappelle sans déplacer la lecture ; Entrée met en pause ;
  - sur la barre : gauche/droite pour reculer/avancer, avec des pas qui grandissent si on appuie plusieurs fois de suite (10 s, puis 30 s, 1 min, 2 min, 5 min) ; une bulle au-dessus du curseur affiche le temps visé et le saut (« +1 min ») ; bas pour atteindre les boutons ;
  - Échap ferme un panneau, puis masque les commandes, puis revient à la fiche.
- En pause, les commandes restent affichées et l'image s'assombrit légèrement.
- Panneau Audio et sous-titres : deux colonnes (pistes audio avec le format, sous-titres avec la variante « Complets » / « Sourds et malentendants »), coche sur le choix en cours, confirmation par une notification. Les sous-titres remontent quand les commandes sont affichées, pour ne jamais être cachés.
- **Synchroniser les sous-titres** (ajout du 2026-12-08) : ✅ **validé**. Corrige un décalage fixe entre le texte et la voix, fréquent quand le fournisseur a retouché la vidéo sans recaler les sous-titres.
  - Accès : ligne « Synchroniser » sous la liste des sous-titres, seulement quand des sous-titres sont affichés ; elle indique le réglage en cours (« Synchronisés », « Affichés 0,4 s plus tard »).
  - Entrée remplace le panneau par une barre en bas de l'écran ; la vidéo continue (elle reprend si elle était en pause), les sous-titres restent visibles juste au-dessus.
  - Chaque côté de la barre décrit ce qu'on constate : « Le texte arrive après la voix » à gauche (←), « Le texte arrive avant la voix » à droite (→). La voix sert de repère, pas l'image.
  - 0,1 s par appui, 0,5 s en restant appuyé, jusqu'à 30 s dans chaque sens. Le curseur est plus sensible près du centre, où se trouvent les petits décalages. Le réglage est écrit en clair sous la barre.
  - ↓ : Réécouter (5 s en arrière) et Remettre à zéro. Entrée valide, Retour annule et rend la valeur d'avant.
  - Réglage retenu pour le film, ou pour toute la série (les épisodes viennent en général de la même source).
  - Hors V1 : le décalage qui grandit au fil du film (sous-titres faits pour une autre version) ; le son décalé par rapport à l'image. En direct, le retard des sous-titres tapés en direct n'est pas corrigeable.
  - Vérifié sur la box (2026-12-08) : ExoPlayer n'a pas de réglage de décalage. Les sous-titres sont dessinés par Flutter, qui applique le décalage : 0,5 s demandé, 0,49 s mesuré. Retarder est simple ; avancer demandera de lire les sous-titres en avance (dans `packages/player`).
- Panneau Options : format d'image (Original, Remplir l'écran, Étirer), vitesse (0,75× à 1,5×), informations techniques (codec, résolution, HDR, audio, débit, mémoire tampon, décodage, source) affichées par-dessus la vidéo.
- Tiroir Épisodes : la saison en vignettes 16:9 (« Vu », « En cours », durée) ; on change d'épisode sans quitter le lecteur.
- Fin d'épisode, sur le modèle Netflix / Apple TV :
  - pendant le générique, la vidéo se réduit dans un cadre arrondi en haut à gauche, sur un fond flouté tiré de l'épisode suivant ;
  - à droite, une carte « Épisode suivant » (image, numéro, durée, titre, résumé) avec « Lire maintenant », dont le fond se remplit pendant le compte à rebours de 10 s, et « Regarder le générique » pour rester sur l'épisode ;
  - à la fin du compte à rebours, l'épisode suivant démarre seul.
- Limite propre à l'IPTV : les sources ne disent pas où commence le générique. L'écran de fin apparaît donc à une durée fixe avant la fin (100 s dans la maquette ; valeur par défaut à régler, désactivable dans Paramètres › Lecture).
- ✅ (2026-12-26, validé par le porteur du projet ; sans maquette, à sa demande) **Passer l'intro et le résumé** :
  - Un bouton « Passer l'intro » ou « Passer le résumé », à droite au-dessus de la barre, tant que le passage dure. Commandes masquées, OK le presse au lieu de mettre en pause ; commandes affichées, on l'atteint par ↑ depuis la barre.
  - Paramètres › Lecture, « Intro et résumé » : bouton pour passer (par défaut), passés automatiquement, ou désactivé. Désactivé, rien n'est demandé à TheIntroDB. Passée automatiquement, une intro sur laquelle on revient n'est plus que proposée.
  - L'écran de fin d'épisode apparaît au début du générique quand il est connu. L'heure fixe des paramètres ne sert plus que de repli.
  - Seulement pour les séries, et quand la série est rapprochée de TMDB.
  - ⏳ Détails à valider : les repères ne servent que si la durée de la vidéo est à 15 s près celle sur laquelle ils ont été pris (au-delà, c'est un autre montage) ; un passage envoyé par une seule personne est ignoré ; un générique annoncé avant les trois quarts de l'épisode aussi. La marge de 15 s reste à vérifier sur la liste de test.
- Risques à vérifier sur la box : réduction animée de la vidéo et fond flouté (repli : fondu simple sans flou), verre dépoli des boutons (même repli que les fiches).
- Sur Android, la vidéo a son propre plan, sous l'interface (choix du lecteur, 2026-12-08) : rien de ce qui est posé sur la vidéo ne peut la flouter. Les boutons et panneaux du lecteur posés sur la vidéo sont donc en verre translucide sans flou (le repli ci-dessus). La réduction de la vidéo dans un cadre arrondi reste à essayer.
- ✅ (2026-12-26, validé par le porteur du projet ; sans maquette, à sa demande) **Sous-titres en ligne**, pour les films et les séries :
  - Une partie « En ligne » dans la colonne des sous-titres, sous ceux de la vidéo. Entrée sur l'un d'eux l'affiche : rien à télécharger ni à importer.
  - La recherche part à l'ouverture du panneau, dans la langue des sous-titres ; « Autres langues » cherche dans les autres.
  - L'appli dessine ces sous-titres elle-même, à l'heure de la vidéo : le flux n'est pas rouvert (une seule connexion par abonnement). « Synchroniser » s'y applique.
  - Seulement quand le titre est rapproché de TMDB : une recherche par le nom peut donner ceux d'un autre film.
  - ⏳ Détails à valider : trois choix par langue au plus, chacun avec un calage différent, celui que partagent le plus de fichiers en premier ; un fichier illisible ou dans une autre langue que celle annoncée est remplacé par le suivant ; le choix est gardé par film ou par série, et l'épisode suivant cherche les siens dans la même langue ; rien n'est gardé sur le disque.
  - ⏳ À vérifier sur la box : le calage sur de vraies vidéos, et la fluidité.
- Images plein écran des épisodes dans `design/maquette-lecteur/images/` (exclues de git). Pistes, sous-titres, débits et phrase de sous-titre inventés pour la démonstration.

**Chaînes en grand nombre : ce qu'on trouve dans une vraie liste** (recherche du 2026-12-07)
- Les fournisseurs annoncent de 8 000 à plus de 20 000 entrées sur plus de 60 pays. Les catégories (`group-title`) sont plates, souvent des centaines, préfixées par le pays (« FR| SPORTS », « FR| CINEMA FHD », « BE| BELGIUM NL »).
- Une même chaîne revient en plusieurs entrées : 4K, FHD, HD, SD, HEVC, « secours ».
- S'y ajoutent :
  - des séparateurs décoratifs (« ##### FRANCE ##### ») ;
  - des canaux d'événements dont le nom porte le match (« EVENT 03 : Ligue 2 · Saint-Étienne vs Grenoble @ 20:45 ») ;
  - des chaînes 24/7 consacrées à une seule série ;
  - des chaînes pour adultes mêlées au reste.
- Il n'existe pas de norme M3U formelle : les préfixes (FR|, FR:, [FR]), les exposants (ᴴᴰ, ᵁᴴᴰ) et la casse varient d'un fournisseur à l'autre.
- Ce que font les utilisateurs aujourd'hui :
  - favoris et masquage de groupes. TiviMate peut masquer, renommer et déplacer les groupes ; OTT Navigator a un éditeur de chaînes ;
  - nettoyage hors de l'appli, avec des outils dédiés (Threadfin, m3u4u, IPTVBoss) ;
  - sur Emby et Jellyfin, des demandes d'une hiérarchie pays › fournisseur › chaîne et de la fusion des doublons. Kodi et Emby fusionnent déjà les doublons ; l'outil majmun fusionne les variantes de qualité.

**Vérification sur la vraie liste de test** (abonnement du porteur du projet, catalogue lu le 2026-12-07 ; métadonnées seulement, aucun flux ouvert ; données brutes dans `donnees-locales/`, exclu de git)
- Taille : 28 942 entrées de direct en 455 catégories, plus 163 709 films et 65 866 séries. La simulation de la maquette (22 073 entrées, 343 catégories) était du bon ordre de grandeur.
- **Catégories du direct** :
  - de la forme « EU | FRANCE SPORTS » : le préfixe est un continent (EU, AM, AS, AR, AF) et le pays est écrit en toutes lettres ;
  - s'y ajoutent des catégories thématiques sans pays (« VIP | UEFA PPV »), des catégories 24/7 par langue (« 24/7 | FRENCH »), une catégorie adultes et une fausse chaîne « Account Information » ;
  - genres écrits avec des fautes (ENTERTAIMENT, ENTERTANMENT, ENTARTENMANT, DOCUMENTRIES) : la reconnaissance des mots-clés doit tolérer les fautes ;
  - préfixe des chaînes (« FR| ») : un code pays la plupart du temps, mais pas toujours (AR = arabe, SW = Suède, AF = Afrique, PPV, VIP, EXYU, CAR = Caraïbes).
  - **Conséquences** :
    - le pays se lit d'abord dans le nom de la catégorie, le préfixe de chaîne sert d'appoint ;
    - le volet Pays devient « Pays et régions » : Monde arabe, Afrique, Ex-Yougoslavie, Amérique latine et Caraïbes y figurent à côté des pays.
- **France** : 1 740 entrées dans 26 catégories (dont 63 séparateurs), qui donnent 1 137 chaînes une fois les versions regroupées. Hors canaux d'événements, cela fait 579 chaînes.
  - Versions : UHD, FHD, HD, SD et HEVC, plus des copies de secours notées [BK] ou [BK1] ; jusqu'à 8 entrées pour une chaîne. Confirme le regroupement des versions et la bascule automatique.
  - Séparateurs : 802 fausses chaînes sur toute la liste (« ✦●✦| GENERAL FHD |✦●✦ ») ; elles annoncent parfois un sous-groupe (« FR DAZN LALIGA »), ce qui peut servir à nommer les sous-groupes.
  - TNT : 24 chaînes sur 25 trouvées (Novo19 absente). L'étape Mes chaînes doit gérer une TNT incomplète : le numéro reste libre et l'écran l'indique.
  - Chaînes décalées (« TF1 +1 ») : une chaîne à part, pas une version.
- **Regroupement** : l'identifiant de guide ne suffit pas comme clé. Toutes les France 3 régionales et les BFM locales partagent celui de la chaîne nationale, et une chaîne porte celui d'une autre. La clé est le nom nettoyé ; l'identifiant de guide ne sert qu'à rapprocher deux noms presque identiques (faute de frappe).
- **Événements** : 2 363 canaux « EVENT ONLY » sans guide ni nom de match au moment de la lecture, et 1 623 noms qui portent le match et l'heure (« PPV| UEFA 04 [Marseille vs Levski Sofia 17:45pm] »), sans fuseau.
  - **Conséquences** :
    - relire les noms des canaux d'événements régulièrement (toutes les 15 à 30 min) ;
    - lire le format « [A vs B 17:45pm] » ;
    - interpréter l'heure dans le fuseau du serveur (fourni par l'API), avec un réglage de décalage si besoin ;
    - les canaux sans match annoncé restent repliés dans un sous-groupe « En attente ».
- **Guide TV** : 28 % seulement des entrées ont un identifiant de guide, mais la couverture est bonne sur les chaînes qui comptent :
  - France : généralistes 80/101, info 47/58, jeunesse 73/81, documentaires 98/112, régions 38/39 ;
  - aucun guide pour les canaux d'événements ;
  - le XMLTV complet pèse 76 Mo, non compressé. Confirme la lecture au fil de l'eau, en ne gardant que les chaînes des pays affichés.
- Logos : 99,7 % des entrées en ont un (hébergé par le fournisseur). Le repli typographique sera rare ; la correction des logos trop sombres reste utile.
- Replay : 113 entrées françaises (TF1, France 2…) proposent 2 jours de rattrapage. Confirme l'intérêt du replay prévu en V2.
- Adultes : une catégorie dédiée et un préfixe « XXX| » : détection simple.
- **Films et séries** :
  - catégories par langue (« [FR] FILMS », « [FR] SERIES VF ») et non par pays. Les langues de la configuration (français) déterminent les films et séries affichés ;
  - 16 970 films français : nom au format « FR| Titre - 2025 [VOSTFR] » ;
  - VF et VOSTFR sont deux entrées à regrouper en une fiche avec deux versions (même principe que le panneau Version validé) ;
  - étiquettes [4K], [HDCAM] et [HDTS] : ces deux dernières signalent un enregistrement de mauvaise qualité, à afficher comme tel dans le panneau Version ;
  - les affiches de la liste sont déjà des images TMDB (98 %) : les rangées s'affichent sans appel à TMDB ;
  - **la fiche détaillée d'un film fournit l'identifiant TMDB exact et la vraie définition de l'image** (exemple : 1280×532 pour un film sans mention de qualité). L'association TMDB par titre n'est donc qu'un repli. L'appel se fait à l'ouverture d'une fiche, pas pour tout le catalogue ;
  - séries : la liste fournit déjà résumé, genre, date et note ; les épisodes portent un identifiant TMDB ;
  - les catégories « Récemment ajouté » du fournisseur sont remplacées par notre rangée Nouveautés (dates d'ajout).
- **Base iptv-org** : licence Unlicense (domaine public), compatible MPL-2.0, 32 062 chaînes.
  - 44 % des identifiants de guide de la liste y figurent ; 49 % des chaînes françaises hors événements y sont retrouvées (par identifiant ou par nom).
  - Utile pour l'identité et le pays d'une chaîne, pas pour le genre : ses catégories sont inégales (TF1 en « entertainment », France 2 en « general », 44 chaînes sans catégorie).
  - Ordre retenu pour le genre (révisé après le prototype ci-dessous) :
    1. un petit dictionnaire maison des chaînes principales de chaque pays : le plus sûr pour les chaînes qu'il connaît ;
    2. la catégorie du fournisseur (mots-clés tolérants aux fautes) ;
    3. les marques et mots du nom de la chaîne (Discovery, Cartoon, ESPN, Globo, News…). Indispensable quand la catégorie ne dit rien : le Brésil arrive en deux catégories, « BRAZIL HD » et « BRAZIL FHD » ;
    4. iptv-org en dernier recours.

**Prototype du rangement, appliqué à toute la liste de test** (2026-12-07 ; `outils/rangement/`, lancé sur les données de `donnees-locales/`)
- Résultat : 28 942 entrées et 449 catégories deviennent 23 823 chaînes, 13 genres et 112 pays et régions.
  - 806 séparateurs retirés et 4 138 doublons regroupés en versions.
  - 89 % des chaînes ont un genre. Il vient de la catégorie pour environ 84 % d'entre elles, du nom pour 4 %, d'iptv-org pour 1 % et du dictionnaire pour 1 % ; le reste va dans « Autres ».
  - 173 chaînes pour adultes reconnues ; 24 chaînes de la TNT sur 25.
- **Événements** : 7 949 canaux d'événements. 2 989 annoncent un match, dont 394 ce soir.
  - Trois écritures de l'horaire sont lues :
    - « (2026-12-07 19:00:00) », la plus courante, en heure universelle ;
    - « 17:45pm » ou « 8pm », dans le fuseau du serveur ;
    - « Dec 7 7:00 PM », en heure de l'Est américain.
  - Toutes sont converties à l'heure de Paris.
  - Hors match, le canal annonce le prochain (« demain à 01:00 ») ou le dernier, terminé.
- **Pièges rencontrés**, que le rangement doit gérer :
  - doubles préfixes (« CA| (FR) TVA », « INT| Latin-Arg| ESPN ») ;
  - secours notés « [back-up] » ;
  - « [no Event] » à la place d'un match ;
  - qualité collée au titre du match (« FHD Eubank Jr vs Benn »).
  - Le rapprochement des fautes de frappe ne doit jamais fusionner deux noms qui ne diffèrent que par le numéro (Sky Sport 1 et Sky Sport 2).
- Écriture des marques rétablie (« Bein Sports MAX4 » devient « beIN SPORTS MAX 4 »).
- Sous-groupes trouvés sans intervention : Généralistes › Globo, Record, SBT pour le Brésil ; Événements › DAZN, Prime Video, Canal+ Live ; Autres › Religieuses.

**Parti pris : l'appli range, l'utilisateur ne fait que choisir** : ✅ **validé** (2026-12-07)
- **Rangement automatique à l'import**, sans rien demander :
  - le pays est lu dans le nom de la catégorie, le préfixe de la chaîne servant d'appoint ;
  - les noms sont nettoyés (préfixes, exposants, mentions de qualité) et les séparateurs retirés ;
  - **les versions d'une même chaîne sont regroupées en une seule**. Si un flux ne répond pas, l'appli bascule seule sur la version suivante (4K → FHD…) et le signale par une notification ;
  - 13 genres fixes, dont Événements et 24/7, avec des sous-groupes par marque quand un genre est gros (Sport › beIN SPORTS, Cinéma › Ciné+) ;
  - événements : compétition, match et horaire sont lus dans le nom du canal. Hors match, le canal affiche le match à venir, ou « Pas d'événement » ;
  - chaînes pour adultes masquées, visibles avec le code parental ;
  - références : la base ouverte iptv-org (licence Unlicense, domaine public) pour l'identité et le pays des chaînes, un dictionnaire maison pour le genre des chaînes principales ;
  - résultat sur la vraie liste de test : 23 823 chaînes, 13 genres et 112 pays et régions, avec 89 % des chaînes classées (voir le prototype ci-dessus).
- **Premier rangement** : un écran juste après l'import, en 4 étapes.
  1. Ce qui a été fait, avec quatre exemples avant/après.
  2. Les pays et régions à afficher. Le pays de l'appareil et International (canaux sans pays, surtout les grands événements sportifs) sont pré-cochés ; les autres pays de sa langue sont proposés (en France : Belgique, Suisse et Québec) ; les autres sont listés du plus fourni au moins fourni (point 8, « Au-delà de la France »). Ce choix ne ferme rien : voir « Regarder un autre pays » plus bas.
  3. Mes chaînes.
  4. « Bonne séance » : l'image d'un film revient en plein écran, avec trois astuces d'une ligne (zapper, aller à un numéro, rechercher).
  - Présentation refaite le 2026-12-08 : les chiffres du rangement en composition typographique (23 823 chaînes, 13 genres, 112 pays, puis une ligne par nettoyage) plutôt qu'en tuiles ; avant/après sans carte ; pays et Mes chaînes sans bordures ; plus d'indicateur d'étapes.
- **Mes chaînes remplace les favoris.** C'est la liste de zapping par défaut, numérotée comme sur une box :
  - pré-remplie avec la TNT dans l'ordre officiel (numérotation en vigueur depuis le 6 juin 2025 : 1 TF1 … 25 RMC Life) ; hors de France, avec les grandes chaînes du pays de l'appareil (point 8, « Au-delà de la France ») ;
  - les ajouts prennent les numéros à partir du 26, ou du numéro qui suit la dernière chaîne du pays ;
  - une chaîne de la TNT absente de la liste laisse son numéro libre, et l'écran le dit (Novo19 dans la liste de test) ;
  - un numéro affiché à côté d'une chaîne signifie qu'elle est dans Mes chaînes ;
  - une chaîne retirée libère son numéro, une chaîne ajoutée prend le suivant.
- **Navigation** :
  - au-dessus du guide, une rangée de collections : Rechercher, Mes chaînes, Récentes, les genres (› = sous-groupes, Entrée pour affiner), Pays et régions, Listes du fournisseur (les catégories d'origine, pour qui y tient) ;
  - saisie d'un numéro sur la télécommande, avec le nom de la chaîne affiché pendant la saisie ;
  - recherche dès la première lettre (clavier à l'écran ou physique) **dans toute la liste**, quels que soient les pays affichés. Elle montre les chaînes (celles de vos pays d'abord), puis les programmes de ce soir à partir de 3 lettres. Un pays qui correspond (« bres ») apparaît en tête, avec Parcourir ;
  - Page suivante / précédente (5 chaînes), compteur « Chaîne 13 sur 32 » et barre de défilement ;
  - le choix des pays s'applique aux genres, jamais à Mes chaînes ni aux Récentes. Un petit code pays signale les chaînes étrangères.
- **Regarder un autre pays sans changer ses réglages** (cas : France et Belgique affichées, envie d'une chaîne brésilienne) :
  - par la recherche : « globo » trouve les chaînes brésiliennes ; « bres » propose le pays Brésil, avec Parcourir ;
  - par le volet Pays et régions : tous les pays et régions de la liste, les vôtres d'abord, puis par ordre alphabétique, avec le continent et le nombre de chaînes. Une lettre saute au pays suivant qui commence par elle. Le pays sélectionné propose deux actions : **Parcourir** ou **Toujours afficher** (et Ne plus afficher pour un pays déjà coché) ;
  - Parcourir ouvre une **visite** : les genres ne montrent plus que ce pays, et une pastille « Brésil · visite ✕ » en tête de rangée ramène à vos pays. Rien n'est enregistré ;
  - Toujours afficher ajoute le pays à vos pays, sans quitter le volet.
- **Chaînes sans guide** : « Programme non communiqué ». Elles se regardent normalement.
- **Performance** : seules les lignes visibles du guide et du mini-guide sont construites. C'est indispensable avec des milliers de chaînes.

**La télé : la mosaïque** (même canevas, page « Télé ») : ✅ **direction choisie par le porteur du projet** (2027-01-02), parmi trois. Elle remplace le guide TV en grille validé le 2026-12-07, qui reste celui de l'appli tant que la mosaïque n'est pas construite.
- **Trois distances, deux touches** : OK rapproche, Retour éloigne. Les familles (Mes chaînes, Récentes, genres, autres pays, listes du fournisseur), la mosaïque (quinze chaînes à l'écran, chacune à une place fixe, avec l'image de son programme), l'image en plein écran.
- **La mosaïque montre toujours le direct** : ni grille horaire, ni onglets de moment (« Maintenant », « Ensuite », « Demain soir », « Mercredi soir », essayés puis retirés), ni bouton « Ce soir ». La suite d'une chaîne se lit quand on la sélectionne, et avec → en plein écran. Conséquence acceptée : on ne compare plus la soirée de plusieurs chaînes.
- **Les familles** ✅ (2027-01-02, validé par le porteur du projet) : Mes chaînes et Récentes occupent seules la première rangée, en grand, avec l'image de ce qui passe sur chaque chaîne. Pas de tuile « Matchs ce soir », essayée puis retirée : les matchs viennent des noms des canaux du fournisseur, et la tuile aurait souvent été vide ou incomplète.
- **Rangée du bas des familles** ✅ (2027-01-02, validé par le porteur du projet) : 24/7 (absent s'il n'y a aucune chaîne de ce genre), Un autre pays, Les listes du fournisseur. Une chaîne 24/7 sans programme affiche « En continu, jour et nuit ». Pas de famille « Autres » : ce que le rangement n'a pas su classer se trouve par la recherche et dans les listes du fournisseur.
- **Canaux d'événements** ✅ (2027-01-02, validé par le porteur du projet) : ils rejoignent Sport, après les chaînes habituelles, avec le match en titre quand le fournisseur l'écrit. Ceux qui n'annoncent rien sont cachés. Ni affiche par rencontre, ni regroupement des canaux d'un même match.
- **Recherche** ✅ (2027-01-02, validé par le porteur du projet) : une loupe en haut à gauche, au même endroit dans les familles et dans la mosaïque. ↑ depuis la première rangée y mène, ↑ encore ouvre le menu. Elle ouvre la recherche de l'appli, la seule, avec les chaînes, les programmes et les pays en premier ; Retour ramène à la même chaîne. Le nom de la famille, à côté, est un simple titre.
- Écartées : « Une chaîne, une ligne » (peu de chaînes visibles à la fois) et « Selon l'envie » (dépend du guide, que 28 % seulement des entrées ont).
- ⏳ Détails à valider :
  - en plein écran, → montre la suite de la soirée et OK ouvre les réglages de l'image ; aujourd'hui, → ouvre les options et OK le mini-guide, qui disparaîtrait ;
  - un programme à venir trouvé par la recherche ouvrait le guide à son heure : il ouvrirait un volet avec son horaire et sa chaîne ;
  - dans Sport, les matchs en cours passent avant ceux à venir, qui montrent leur heure et ouvrent un volet au lieu de lancer la chaîne ;
  - les noms des canaux d'événements sont relus toutes les 30 minutes quand l'appli est ouverte, pour que les matchs du soir y soient ;
  - sans image, une teinte sombre propre à chaque chaîne, au lieu de la même carte sombre pour toutes.
- À essayer sur la box avant de construire : la vidéo qui continue dans sa vignette quand on quitte le plein écran (à défaut, l'image du programme), et la fluidité de la mosaïque.

**Maquette du direct et du guide TV, version à grande échelle** (même canevas, page « Direct et guide TV » ; 2026-12-07) : ✅ **validée**, avec le premier rangement
- Trois écrans : le premier rangement, le guide TV (lundi soir, 21:47) et le direct en plein écran (France 2) avec le mini-guide en surimpression.
- **Guide TV** :
  - c'est la page Direct du menu. ✅ À l'ouverture (2026-12-08, validé par le porteur du projet) : la grille à l'heure actuelle, sélection sur **la dernière chaîne regardée**, dans la liste d'où elle a été lancée (Mes chaînes par défaut). Entrée la relance, comme sur une box, et l'on voit d'un coup d'œil ce qui passe ailleurs. La toute première fois : la chaîne n° 1 de Mes chaînes ;
  - en haut, comme l'accueil B : l'image du programme sélectionné en grand. À gauche, son état (« En direct », « À 22:05 », « Cette nuit », « Terminé », « Pas de guide »), l'horaire, la durée, la chaîne avec son numéro, le titre, l'épisode, le genre, la signalétique, le résumé et le temps restant ;
  - l'image de fond ne change que lorsque la sélection s'arrête (450 ms), pour ménager la box ;
  - la rangée de collections, puis le menu au-dessus ;
  - grille de 2 h 30 visible (de 20:00 à 02:00 en tout), avec une ligne champagne pour l'heure actuelle. Les cases en cours ont une fine barre de progression, celles déjà passées sont estompées, et le titre reste lisible même si le programme a commencé avant le bord gauche ;
  - navigation : depuis un programme en direct, ↑ ↓ restent sur le direct des autres chaînes ; Échap revient à maintenant ; Entrée sur un programme lance la chaîne ;
  - Mes chaînes : sur le logo d'une chaîne, Entrée l'ajoute (avec son numéro) ou la retire ;
  - Événements › Ce soir : les matchs pas encore terminés, triés par heure de début ;
  - Pays et régions, visite d'un pays et recherche dans toute la liste : voir « Regarder un autre pays » plus haut.
- **Direct en plein écran** :
  - bandeau en bas, masqué au bout de 5 s : carte du logo et numéro (ou genre › sous-groupe), « En direct », horaire, titre, épisode ou genre, signalétique et « Inédit », progression et temps restant, puis les deux programmes à suivre. En haut, la liste en cours (« Mes chaînes · Chaîne 2 sur 31 ») et l'heure ;
  - ↑ ↓ : chaîne suivante ou précédente, en boucle, dans la liste d'où l'on vient (↑ = numéro supérieur, comme sur une télécommande de TV ; sens réglable). Un anneau de chargement couvre le temps de connexion au flux ;
  - chiffres : aller à un numéro de Mes chaînes ;
  - ← : retour à la chaîne précédente (bascule entre les deux dernières) ;
  - → : options de la chaîne (Mes chaînes, Version, audio, sous-titres, format d'image, informations techniques). Version : « Auto » par défaut ou choix manuel ; une version en panne bascule sur la suivante ;
  - Entrée : mini-guide. À gauche, la liste des chaînes avec le programme en cours et sa progression ; à droite, l'image, le résumé et les trois programmes à suivre de la chaîne sélectionnée. ← ouvre les genres puis les sous-groupes ; → puis Entrée sur l'étoile ajoute à Mes chaînes ; Entrée lance la chaîne, et le zapping continue dans cette liste ;
  - sur ordinateur, des boutons ronds sous le bandeau, pour la souris : volume, mini-guide, dernière chaîne regardée, chaîne précédente et suivante, options, plein écran (2026-12-25 ; il y en avait trois de prévus).
- **Logos des chaînes** : toujours sur la même carte sombre. Un logo trop sombre pour le fond (luminance moyenne < 0,2) voit ses parties grises ou noires passer en blanc ; ses couleurs sont gardées (le point rouge de France 2 reste rouge). Sans logo, le nom de la chaîne s'affiche en typographie. C'est le cas de nombreuses chaînes de la maquette, qui n'utilise pas les logos du fournisseur.
- **Images des programmes** (proposition) : celles du guide XMLTV quand il en fournit, sinon une association TMDB pour les films et séries (même principe que le catalogue). À défaut, le logo de la chaîne sur un fond sombre neutre.
- Risques à vérifier sur la box : fluidité de la grille avec des milliers de chaînes (virtualisation) et temps de zapping réel des flux.
- Contenus de démonstration :
  - **la vraie liste de test, rangée par le prototype** : 2 534 chaînes détaillées (France, International, Belgique, Suisse, Québec, Brésil). Les 106 autres pays et régions figurent dans le volet avec leur nombre de chaînes ;
  - noms des chaînes, des catégories et des matchs tels que la liste les donne : le porteur du projet accepte qu'ils figurent dans le dépôt public (2026-12-07). Ni l'adresse ni les identifiants du fournisseur n'y figurent ;
  - 17 chaînes ont des programmes et des images réels (TMDB). Les autres tirent leurs programmes d'une réserve TMDB, avec des titres génériques en portugais pour le Brésil. Les chaînes en langue étrangère, ou sans guide dans la liste, affichent « Pas de guide » ;
  - les matchs viennent des noms des canaux (128 ce soir dans les pays détaillés) ; les horaires des autres programmes sont inventés. Les logos TMDB remplacent ceux du fournisseur ;
  - images dans `design/maquette-direct/images/` (exclues de git).

**Maquette du premier lancement** (même canevas, page « Premier lancement » ; 2026-12-07) : ✅ **validée** ; présentation refaite le 2026-12-08 (voir « Langage visuel »)
- Deux écrans : la TV, avec tout le parcours pilotable au clavier, et le téléphone, avec le formulaire que la TV lui sert (cliquable). Les boutons en pointillés « ▶ Démo » simulent ce qui se passe hors de la TV.
- **Bienvenue** :
  - des images de films en plein écran, en fondu enchaîné avec un lent zoom ; en bas à gauche, le logo en grand, « Commencer » et la langue de l'appareil (la changer bascule l'écran aussitôt) ;
  - pas de phrase d'accroche : choix du porteur du projet (2026-12-08), sur le modèle du premier écran d'une Apple TV ;
  - une seule ligne en bas : « Lecteur gratuit et open source. Screen One ne fournit aucune chaîne ni aucun contenu. » (règle non négociable du point 2, attendue par les stores). Le titre du film affiché est rappelé à droite.
- **Ajouter l'abonnement** :
  - le QR code sur une plaque blanche ; à côté, l'état (« En attente du téléphone », « Téléphone connecté », « Reçu »), puis l'adresse locale et un code à 4 chiffres pour un téléphone sans appareil photo ;
  - le formulaire est servi par la TV elle-même, sur le Wi-Fi : les identifiants ne passent par aucun serveur ;
  - à droite, « Reçu par la TV » : des lignes vides qui se remplissent à la réception ;
  - sur le téléphone : onglets Identifiants et Lien de la liste, bouton « Coller » sur chaque champ, œil pour afficher le mot de passe, champs manquants signalés, puis « C'est envoyé ». Le formulaire ne répond que tant que la TV affiche le QR code ;
  - à défaut, saisie à la télécommande : mêmes onglets, clavier à l'écran (chiffres, lettres, « : / . - _ @ », raccourcis « http:// », « .com » et « .net », majuscules), clavier physique sur PC. Sur PC, cet écran propose directement la saisie au clavier ;
  - aucun jargon : « Identifiants » et « Lien de la liste », jamais Xtream ni M3U.
- **Vérification** : les lignes se cochent une à une, séparées par des filets ; le titre devient « Abonnement reconnu ».
  - Lignes : serveur, identifiants, date d'expiration, écrans simultanés dits en clair (« un deuxième appareil coupe le premier »), contenu.
  - Adresse tolérante : « http:// » est ajouté s'il manque, avec un message.
  - Un lien qui contient les identifiants est reconnu et traité comme des identifiants, pour avoir aussi films, séries et guide TV.
  - Un simple lien dit ce qu'il ne fournit pas : guide TV à ajouter, expiration et écrans non communiqués.
  - ✅ (2026-12-25, validé par le porteur du projet ; remplace « Ce lien ne suffit pas encore ») Un simple lien est vérifié, enregistré puis importé comme des identifiants (point 3, « Import des listes M3U »).
  - Erreurs en clair (« Il manque le nom d'utilisateur », « Cette adresse ne ressemble pas à celle d'un serveur »), et la sélection va sur le champ en cause.
- **Import** :
  - un mur d'affiches plat, qui dérive lentement, se remplit à des places dispersées, films puis séries. Les cases encore vides restent sombres, sans animation ;
  - à gauche, quatre lignes d'état, sans compteur : Chaînes (leur nombre dès qu'elles sont prêtes), Films, Séries, Guide TV, chacune « Ensuite », « En cours » ou « Prêt » ;
  - l'import ne bloque pas : on enchaîne sur les profils, et un discret indicateur en haut à droite suit l'import en arrière-plan.
- **Profils** :
  - grands avatars ronds en 8 couleurs mates et profondes, éclairés d'une lumière douce, avec l'initiale ; anneau blanc sur la sélection. Pas d'illustrations : l'identité reste propre, sans rappeler Netflix ;
  - nom (majuscule automatique, 14 caractères au plus, doublons refusés), couleur, profil enfant : Non, jusqu'à 10 ans ou jusqu'à 12 ans. La classification d'âge suit le pays de l'appareil, et quitter un profil enfant demande le code parental ;
  - jusqu'à 6 profils ; Entrée sur un profil pour le modifier ou le supprimer ;
  - « Plus tard » crée un seul profil, « Principal ».
- **Dernière étape** : une transition courte (« Vos pays et vos chaînes. »), puis le premier rangement (écran 1 de la page Direct et guide TV). Elle remplace « Tout est en place », dont le récapitulatif était superflu et le titre trompeur (il restait une étape).
- **« Qui regarde ? »** aux lancements suivants : avatars agrandis, anneau blanc sur la sélection, l'image d'un titre très floue en fond. L'écran n'apparaît qu'à partir de deux profils.
- Contenus de démonstration :
  - adresse, identifiants, date d'expiration et QR code fictifs : domaine réservé `.example`, QR code non lisible ;
  - affiches TMDB de l'accueil et des fiches ;
  - nombres de chaînes et d'entrées tirés de la vraie liste de test.
- Questions sur les profils tranchées par défaut, comme dans la maquette validée (2026-12-07) :
  - profils tous égaux, sans profil propriétaire ;
  - un seul code parental pour l'appareil, pas de code par profil ;
  - pas de réglage de démarrage direct sur un profil en V1 : « Qui regarde ? » s'affiche dès deux profils.

**Maquette de l'ouverture** (même canevas, page « Ouverture » ; 2026-12-13) : ✅ **validée** telle que montrée (« go implémente », 2026-12-13)
- Trois tableaux : l'ouverture vers l'accueil, la toute première ouverture vers Bienvenue, et l'attente longue après une mise à jour de l'appli. Les boutons en pointillés « ▶ Démo » rejouent l'ouverture, ou la montrent au ralenti.
- L'appli prend le relais de l'écran de lancement d'Android sans saut : **S¹ seul au milieu**, à la même taille et à la même place. Le nom sort ensuite de derrière le 1 (0,65 s), et le logo attend là que le premier écran soit prêt.
- Une fois l'écran prêt, le logo **glisse jusqu'à sa place sur cet écran** (0,95 s) : en petit en haut à gauche de l'accueil, ou en grand en bas à gauche de Bienvenue. Pendant ce temps, l'écran s'allume sous lui et se pose (il passe de 104 % à 100 %).
- Attente longue : après 2 s, une fine ligne champagne sous le logo se remplit, avec « Mise à jour de Screen One ». Elle ne s'affiche que si l'appli sait pourquoi l'attente est longue et où elle en est.
- **Son de l'ouverture** ✅ (2026-12-27, validé par le porteur du projet ; remplace « Pas de son ») : « Lever de rideau », en deux parties. Un souffle (harpe, cymbale, cordes qui montent) part quand le nom sort ; le coup, tout l'orchestre, tombe quand le logo s'élance.
  - **Les deux parties sont deux fichiers** : si le premier écran tarde, le silence entre les deux s'allonge et le coup tombe quand même avec le logo. Au-delà de 4 s d'attente (une mise à jour du catalogue), il ne joue plus : il surprendrait.
  - **Le logo part d'un trait sur le coup**, puis se pose en douceur (0,95 s) : il remplace le départ lent de la maquette, qui ne pouvait répondre à aucun instant précis.
  - **Synchronisation** : l'appli mesure le retard de la sortie audio de l'appareil et fait attendre l'image d'autant (0,25 s au plus). À vérifier sur la box, à l'œil et à l'oreille.
  - Il joue à chaque ouverture à froid. Il se coupe dans Paramètres › Direct et guide TV › « Son d'ouverture ». Il ne joue jamais quand l'appli s'ouvre sur la dernière chaîne regardée, ni quand les animations sont désactivées sur l'appareil.
  - Il est fait de vrais instruments, ceux de VSCO 2 Community Edition (domaine public, CC0) : `design/opening-sound/` le refabrique à l'identique. L'appli le joue avec les outils de chaque système (AudioTrack, AVAudioEngine, XAudio2), sans nouvelle dépendance.
- Trois questions restaient ouvertes ; elles sont tranchées comme dans la maquette, sans réponse explicite du porteur du projet : le logo glisse jusqu'à sa place (plutôt qu'un fondu), la mention de la mise à jour s'affiche, et l'ouverture est muette (ce dernier point a changé le 2026-12-27, voir « Son de l'ouverture »).

**Planche de choix** (`design/planche-nom-couleur/`) : simple banc d'essai du nom et de la couleur, volontairement plat (pas d'images réelles, pas d'animations, pas de profondeur). **Elle ne représente pas le rendu final.**

**Nom**

Critères fixés par le porteur du projet :
- un nom **concret**, compris immédiatement sans explication (comme Netflix, Prime Video, Apple TV), mais qui ne sonne pas comme une application IPTV générique (« Stream Player », « XTV Pro »…) ;
- un nom qui couvre **tout** le contenu (chaînes TV en direct, séries, films), pas seulement le cinéma.

**Nom retenu : Screen One** ✅ (2026-12-08, après la vérification faite par le porteur du projet)
- « Screen » = l'écran de la TV autant que celui du cinéma ; « One » = tout au même endroit (direct, séries, films), ou l'écran numéro un.
- Prononçable dans les deux langues. Logo : S¹ suivi du nom (2026-12-13, point 6), à la place du petit écran au format cinéma retenu le 2026-12-08.
- Points qui restaient à vérifier (vérifiés par le porteur du projet le 2026-12-08) : marque (mots courants, donc protection plus faible : l'identité reposera aussi sur le logo), ancienne collection de téléfilms de la BBC portant ce nom, disponibilité du nom de domaine (`.app`, `.tv`).

- 1re série rejetée (trop abstraite) : Kinora, Soirée, Nocturne, Obscura.
- 2e série (trop orientée cinéma, sauf Screen One) :
  - **Ciné Club** : compris en français, en anglais et dans les langues latines ; amateurs de films + exclusivité. Aucune application homonyme trouvée.
  - **Screen One** : la « salle 1 » d'un cinéma. Aucune application homonyme trouvée (ScreenHits TV et ScreenPlus existent).
  - **Front Row** : le premier rang, les meilleures places. Ancien nom d'un logiciel Apple abandonné en 2011 : marque Apple à vérifier.
  - **Lounge TV** : le salon, l'espace VIP. Pas d'application à ce nom exact, mais une APK « Live Lounge » douteuse existe : risque d'association.
- Écartés : Vesper (VesperTV existe), Orama (proche de « ORA: IPTV Player »), Velvet (plateforme audio), Loge (« Loge IPTV Player » existe), Sofa TV (trop proche de SofaPlay), tout nom en « -flix » (Netflix), « IPTV » dans le nom (jargon).
- Les recherches de l'assistant étaient sommaires (web uniquement) ; la vérification avant adoption (bases de marques, stores, nom de domaine) a été faite par le porteur du projet le 2026-12-08.

**Couleur d'accent : or champagne `#E3C07E`** ✅ (teinte exacte ajustable pendant la maquette)
- Autres finalistes écartés : Cuivre `#E08A5C`, Lavande `#B7A8FF`, Blanc sobre `#F2F2F2`.
- Usage : interface surtout monochrome (sélection en blanc, à la manière d'Apple TV) ; l'accent est réservé au logo, aux barres de progression, au bouton principal, à l'étoile de la note et, en teinte légère, aux choix faits (pays cochés, onglet actif).
- Couleurs évitées car associées à des concurrents : rouge (Netflix), bleu cyan ou roi (Prime Video, Disney+, Max), vert vif (Hulu), jaune ambré saturé (Plex), orange vif (Crunchyroll), violet vif (Twitch).

---

## 7. Synchronisation entre appareils — ✅ Décidé (2026-12-07)

**V1 : aucune synchronisation.** Chaque appareil (box, Fire TV, PC) se configure seul : abonnements, profils, Mes chaînes, progression et Ma liste lui sont propres. L'ajout d'un abonnement par QR code (point 3) rend cette configuration rapide.

**Ensuite : le compte Screen One** ✅ (2026-12-27, validé par le porteur du projet ; remplace les deux pistes prévues pour la V2)
- **But** : retrouver son abonnement et son suivi sur tous ses appareils (Android TV, Fire TV, Windows, macOS), comme sur n'importe quelle plateforme.
- **Facultatif** : l'appli marche entièrement sans compte.
- **E-mail et mot de passe**. Sur une TV, on scanne un QR code et on se connecte sur le téléphone ; sur un ordinateur, on tape au clavier.
- **Ce que le serveur peut lire** : le suivi (profils, reprises, Ma liste, Mes chaînes), comme un service ordinaire.
- **Ce qu'il ne peut pas lire** : l'abonnement (adresse, identifiant, mot de passe). Il est chiffré sur l'appareil, et seul le mot de passe du compte l'ouvre.
- **Une seule règle** : le mot de passe ouvre tout. Si on l'oublie, un lien reçu par e-mail permet d'en choisir un nouveau ; on retrouve son suivi, et on ressaisit son abonnement une fois. Les autres appareils demandent de se reconnecter.
- **Jamais de doublon** : l'abonnement ressaisi remplit celui que le compte connaît déjà, et le suivi y reste attaché. Le même abonnement ajouté sur deux appareils avant la création du compte est réuni en un seul ; la comparaison se fait sur l'appareil.
- **Pourquoi revenir sur le refus d'un serveur à nous** (2026-12-07) : la raison principale était le stockage des identifiants IPTV de tous les utilisateurs. Chiffrés avec une clé que nous n'avons pas, un piratage du serveur ne les livre pas en clair, et nous ne pouvons les fournir à personne. Cela suppose un mot de passe solide : un mot de passe faible peut se deviner. Le coût et le RGPD restent à notre charge.

**Hébergement : Firebase, offre gratuite** ✅ (2026-12-27, validé par le porteur du projet, qui veut 0 €)
- Sans carte bancaire ni nom de domaine. Limites lues ce jour-là : 50 000 comptes actifs par mois ; 1 Go, 20 000 écritures et 50 000 lectures par jour ; 150 e-mails de mot de passe oublié par jour.
- Capacité estimée, à mesurer : environ 1 000 personnes actives par jour, si une reprise s'envoie à la pause et à la sortie, et non toutes les 15 s.
- Le suivi est gardé en Europe (région `eur3`, Belgique et Pays-Bas) ; les e-mails et la connexion sont traités aux États-Unis. La politique de confidentialité le dira.
- L'appli n'envoie jamais le vrai mot de passe, ni à Google ni à nous : il protège l'abonnement. La page « Nouveau mot de passe » est donc sur notre site.
- Isolé derrière une interface de `core`, comme TMDB, pour pouvoir en changer. Si le service ne répond pas, l'appli continue avec ce que garde l'appareil.
- Écartés : Cloudflare (pas d'e-mails aux utilisateurs dans l'offre gratuite), Supabase (projet mis en pause après une semaine sans activité, pas de sauvegarde automatique).
- Essai du 2026-12-27, sur le vrai service avec des comptes inventés, effacés ensuite : la connexion d'une TV par QR code marche sans serveur payant, avec le site d'un côté et le code de l'appli de l'autre.
- ⏳ À vérifier : l'accès depuis une Fire TV, et la fluidité sur la box pendant un échange.

**Parcours** ✅ (2026-12-27, validé par le porteur du projet ; sans maquette, à sa demande)
- **Bienvenue** : « J'ai déjà un compte », à côté de « Commencer ». Une fois connecté, on passe à l'import, puis à « Qui regarde ? » : l'abonnement, les profils, les pays et Mes chaînes sont déjà là.
- **Fin du premier lancement** : le compte est proposé après Mes chaînes, avant « Bonne séance », avec « Plus tard ». L'appli ne le repropose jamais.
- **Paramètres › Compte** : sans compte, « Créer un compte » et « Se connecter » ; avec un compte, l'e-mail, changer le mot de passe, se déconnecter, supprimer le compte.
  - Créer un compte y envoie tout ce que l'appareil garde.
  - Se connecter à un compte existant réunit les deux : deux profils du même nom n'en font qu'un, les autres s'ajoutent, rien n'est perdu.
  - Se déconnecter ramène l'appareil à « Bienvenue » ; tout reste dans le compte.
  - Supprimer le compte l'efface du serveur ; l'appareil garde tout et continue sans compte.
- **Site** : un bouton discret « Se connecter », visible à la sortie de la version qui gère les comptes. Une fois connecté, il devient « Mon compte » (2026-12-27). Trois pages : se connecter ou créer un compte, nouveau mot de passe, « Mon compte » (e-mail, profils, mot de passe, déconnexion, suppression). L'abonnement ne s'y voit et ne s'y saisit jamais. Aucun script venu d'ailleurs sur ces pages.
- **QR code de la TV** : le téléphone demande « Connecter cette TV à votre compte ? », avec un code court affiché aussi sur la TV, puis dit de regarder la TV.

⏳ **Construit le 2026-12-27, détails à valider par le porteur du projet**
- **Ce qui se partage** : l'abonnement, les profils, les reprises, Ma liste, la version choisie d'un titre, les pays affichés et Mes chaînes. Jamais le catalogue, les images, le niveau d'effets ni le volume.
- **Quand** : 5 s après l'ouverture, 20 s après un changement (une vidéo s'envoie à la pause ou à la sortie), en quittant l'appli, puis toutes les 30 minutes. Pendant une vidéo, rien ne change à l'écran.
- **Un compte sans connexion** : on ne peut pas se déconnecter tant que les derniers changements ne sont pas partis, pour ne rien perdre.
- **Mot de passe changé ailleurs** : à l'ouverture suivante, l'appareil propose une fois de se reconnecter ; il garde tout.
- **Plus de six profils** : réunir deux appareils peut dépasser la limite ; tous restent, et on ne peut plus en ajouter.
- **Site** : une seule page, `account/`, fait les trois écrans. On y reste connecté jusqu'à la fermeture de l'onglet, car l'adresse de GitHub Pages est partagée entre plusieurs sites. Le chiffrement utilise `hash-wasm` 4.13 (MIT) et celui du navigateur ; un test le compare à l'appli à chaque pull request.

⏳ **Reste à décider ou à faire**
- Partager aussi le code parental et les langues, ou non.
- Les abonnements qui n'autorisent qu'une lecture à la fois : prévenir, ou non, qu'un autre appareil est en train de lire.
- Dès que Firebase le permet : l'e-mail de mot de passe oublié doit mener à notre page `account/`. Avec la page de Google, le nouveau mot de passe n'ouvrirait pas le compte. Le 2026-12-27, Firebase refuse ce réglage à notre projet, sans donner de raison ; d'autres projets ont le même refus, et l'un d'eux a pu le faire après avoir écrit au support. ✅ (2026-12-27, décidé par le porteur du projet) La version avec les comptes sort sans attendre ; le suivi est dans le ticket GitHub #105.
- Le RGPD : la politique de confidentialité est réécrite ; l'export des données se fait sur demande. Avis d'un juriste avant l'ouverture au public.

**Écarté** :
- un serveur qui peut lire les abonnements (2026-12-27) : il éviterait de ressaisir l'abonnement après un mot de passe oublié, mais nous détiendrions ceux de tous les utilisateurs (responsabilité juridique, cible d'attaque) ;
- un code de secours à noter, ou l'envoi de l'abonnement par un autre appareil après un mot de passe oublié (2026-12-27) : trop compliqué pour un cas rare ;
- le transfert local sur le même Wi-Fi : une copie ponctuelle, les appareils divergent ensuite ;
- la synchro par le cloud de l'utilisateur (Google Drive, Nextcloud) : un compte ailleurs à relier, une vérification de Google à passer ;
- Trakt comme synchronisation principale : il ne couvre ni les chaînes ni la configuration, et depuis 2025 un compte gratuit ne peut connecter qu'une appli tierce à la fois. Il reste possible en option pour la progression des films et séries.

**Précaution dès la V1** (sans effet visible) : chaque donnée personnelle porte un identifiant stable et sa date de modification. Films et épisodes sont repérés par leur identifiant TMDB, les chaînes par l'identifiant de la source (indépendant de l'URL, point 3). La synchro de la V2 pourra alors se brancher sans migration.

---

## 8. Plan de développement — ✅ Décidé (2026-12-07)

Pas de dates : chaque étape se termine sur un critère de sortie. Le plus risqué passe en premier.

**Étape 0 — Essais techniques** (sur la box Xiaomi et sur le PC), pour lever les risques avant d'écrire l'appli :
- ✅ lecture (2026-12-08) : chaîne en direct, zapping, film 4K HEVC en décodage matériel, pistes audio et sous-titres, version 32 bits ; media_kit, fvp puis ExoPlayer sur les mêmes flux (point 1) ;
- ✅ fluidité (2026-12-08) : un écran inspiré de l'accueil B (fond plein écran en fondu, rangée avec effet de relief) à 60 images/s sur la box ;
- ✅ import (2026-12-08) de toute la liste de test dans SQLite sur la box : durée, mémoire, vitesse de recherche ;
- ✅ serveur (2026-12-08) : mini serveur local et QR code joignables depuis un autre appareil du réseau (essayé depuis le PC) ;
- la version Windows : compilée par GitHub Actions dès que la compilation automatique existe (étape 1), puis lancée sur le PC (voir « Poste de développement »).
- Les flux sont lancés par le porteur du projet sur son propre appareil, une connexion à la fois ; l'assistant reste aux métadonnées.
- Exception accordée par le porteur du projet le 2026-12-08, pour les essais de l'étape 0 seulement : les essais sont automatiques. L'appli d'essai, installée et lancée par l'assistant sur la box du porteur du projet, ouvre elle-même les vidéos de la liste d'essai, une à la fois, pendant que l'abonnement est laissé libre ; serveur et identifiants restent masqués dans les journaux. Hors de ces essais, la règle ci-dessus s'applique.
- Sortie : lecteur choisi, budget de performance de la box connu. ✅ Atteinte le 2026-12-09 : lecteur choisi, budgets fixés (point 9).

**Résultats de l'essai de lecture automatique** (2026-12-08, box de référence, 13 entrées de la liste de test : 7 chaînes et 6 films ou épisodes) : ✅ lecteur choisi (voir « Lecteur retenu » ci-dessous)
- Sortie de la box : 3840 × 2160 à 60 Hz, HDR pris en charge. Mémoire de l'appli d'essai pendant la lecture 4K : 160 à 200 Mo.
- **media_kit, mode « direct »** (`mediacodec_embed`) :
  - 13 entrées lues sur 13, sans plantage ; démarrage d'une chaîne en 1,4 s, zapping en 1,4 s, films en 1,8 s (médianes) ;
  - décodage par la puce pour tout (H.264, HEVC, 4K) ; interface par-dessus la vidéo à 52 images/s avec un bandeau opaque ;
  - **mais la vidéo passe par l'image de l'interface, qui est en 1920 × 1080** : un film 4K est décodé en 4K puis affiché en 1080p agrandi, et le HDR n'est vraisemblablement pas transmis au téléviseur.
- **media_kit, modes « copie »** : interface sous 10 images/s en HD et en 4K, son décalé de plusieurs secondes. À écarter.
- **fvp, mode « direct »** (SurfaceView avec tunnel) :
  - **la vidéo a son propre plan à l'écran, en vraie 4K (3840 × 2160)** ; le film 4K est en 10 bits (HDR probable) ;
  - démarrage plus lent : 3,1 s pour TF1, 8 à 9 s en HEVC, 19 s en HLS ; une chaîne n'a pas démarré en 25 s ;
  - changement de piste audio en échec ; interface par-dessus la vidéo fluide avec le bandeau opaque ; avec le flou, environ une image sur cinq est sautée ;
  - **l'appli s'est figée** au passage du premier film 4K au second, après un saut : arrêtée à distance après 20 min. Les modes « surface » et « texture » n'ont pas été essayés.
- Communs aux deux : le saut de 10 minutes dans les films 4K n'a pas abouti en 20 s (2 à 3 s en HD) ; le flou sous le bandeau fait perdre des images (à garder pour le niveau d'effets complet seulement, voir point 9).
- Non conclu : décalage des sous-titres. Le réglage est accepté par les deux, mais rien n'a pu être mesuré : le film 4K a bien 7 pistes de sous-titres en texte (SRT), mais sa lecture restait bloquée après le saut, fait juste avant. La 4K et le HDR restent à juger à l'œil.
- Conclusion provisoire : aucun des deux ne remplit tous les critères. media_kit est rapide et fiable mais n'affiche pas la vraie 4K ; fvp l'affiche mais est lent et s'est figé.
- Lecture des chiffres d'images par seconde : ils sont comptés sur 5,2 s (4 s d'animation du bandeau puis 1,2 s de pause). 46 images/s veut donc dire 60 images/s pendant l'animation, c'est-à-dire parfaitement fluide ; media_kit affiche plus parce que chaque image de la vidéo passe aussi par Flutter.

**Troisième essai : ExoPlayer** (Jetpack Media3 1.11.1, licence Apache 2.0, sans services Google ; même soir, appli d'essai `essais/lecture_exo`). La vidéo a sa propre surface Android, sous l'interface Flutter, qui est transparente ; aucune vue native n'est glissée dans Flutter. Deux modes : « direct » (surface) et « tunnel » (la puce synchronise elle-même l'image et le son).
- **Vraie 4K et HDR** : les films 4K sont affichés en 3840 × 2160 sur un plan matériel et reconnus en HDR10 ; l'écran accepte HDR10, HLG et HDR10+. En mode tunnel, la vidéo passe entièrement par le circuit matériel de la box.
- **Mode tunnel** :
  - 12 entrées lues sur 13 ; démarrage de TF1 en 1,8 s, zapping en 2,1 s, films en 2,8 s (médianes) ;
  - 2 arrêts de l'image en tout, aucune image perdue ; processeur 56 à 62 % ; mémoire de l'appli 165 à 190 Mo (tampon plafonné à 64 Mo).
- **Mode direct** : 13 entrées sur 13, mais des démarrages plus lents et irréguliers (TF1 3,5 s, certaines chaînes jusqu'à 8,8 s).
- **Interface par-dessus la vidéo** : fluide avec le bandeau opaque (0 à 2 images lentes par entrée) ; le flou fait perdre des images.
- **Sous-titres** : les sous-titres en texte (SRT) arrivent dans Flutter, qui les dessine ; un décalage de 0,5 s a été mesuré à 0,49 s. ExoPlayer n'a pas de réglage de décalage : c'est Flutter qui l'applique. Retarder est simple ; avancer demandera de lire les sous-titres en avance.
- **Points faibles** :
  - le saut de 10 minutes dans les films 4K n'aboutit pas, comme avec les deux autres lecteurs. Ici le lecteur s'arrête en erreur (« bloqué depuis 10 s »), sans planter l'appli ;
  - le film mp4 « The Talent » démarre en 13,6 s en mode direct, et pas du tout en mode tunnel.
  - Piste à vérifier : l'abonnement n'accepte qu'une connexion à la fois, et ExoPlayer ouvrirait la nouvelle connexion avant que l'ancienne soit fermée.
- **Non vérifié** :
  - le changement de piste audio, fait alors que le lecteur était bloqué ;
  - le saut, l'audio et les sous-titres en mode tunnel.
- **Conséquences pour le design** :
  - la vidéo n'est plus dans l'image de Flutter : l'interface ne peut pas la flouter. Par-dessus la vidéo, il faudra du verre translucide sans flou, le repli déjà prévu ;
  - la réduction de la vidéo dans un cadre arrondi, pendant le générique, est à essayer.
- **Windows** : ExoPlayer n'existe que sur Android. Windows garderait media_kit.

**Lecteur retenu** ✅ (2026-12-08, validé par le porteur du projet)
- Android TV, Google TV et Fire TV : **ExoPlayer** (Jetpack Media3), en mode tunnel. La vidéo est sur sa propre surface, sous l'interface Flutter transparente.
- Windows : **media_kit**.
- Les deux sont derrière l'interface de `packages/player`.
- Le dernier essai proposé (mode tunnel complet) n'a pas été fait. Ses points passent au développement du lecteur :
  - le saut dans les films 4K : savoir si c'est le serveur ou le lecteur qui bloque. Avec des vidéos publiques, le lecteur saute en 2 à 2,5 s : c'est donc très probablement le serveur de l'abonnement, à confirmer avec lui ;
  - le changement de piste audio en mode tunnel : réussi de MP3 vers AC3, refusé d'une piste AAC vers une autre (`AUDIO_TRACK_INIT_FAILED`). Le lecteur se repliera sans tunnel quand une piste audio ne démarre pas ;
  - une seule connexion à la fois : fermer l'ancienne avant d'ouvrir la nouvelle (saut, mp4 dont l'index est à la fin) ;
  - un démarrage plus rapide (réglage du tampon de départ) ;
  - les sous-titres avancés, et pas seulement retardés ;
  - les sous-titres en image (PGS), dessinés par Flutter : ExoPlayer les rend bien en images (vérifié) ; reste à les passer à Flutter.
  - ✅ (2026-12-09, validé par le porteur du projet) adapter la fréquence de l'écran au film (24 Hz pour un film à 24 images/s, comme au cinéma, au lieu de saccades à 60 Hz). Activé par défaut, avec un réglage pour le couper : certaines télés affichent un écran noir une à deux secondes au changement. L'essai montre que la box le fait sur demande de l'appli, en direct comme en tunnel (voir « Essais de la nuit »).

**Résultats des essais sans flux** (2026-12-08, box de référence, mode profil, appli d'essai `essais/etape0`)
- Processeur graphique de la box : Mali-G310 (entrée de gamme) ; Flutter dessine avec Impeller (Vulkan), l'interface en 1920 × 1080.
- **Lancement à froid** d'une appli Flutter jusqu'à la première image : 0,85 à 0,98 s (1,4 à 2,7 s juste après l'installation). Mémoire au repos : 140 à 165 Mo.
- **Import du catalogue complet** (28 942 chaînes, 163 709 films, 65 866 séries ; 112 Mo de JSON) :
  - 24 s en tout, dont 4,4 s pour l'index de recherche (FTS5) ; base de 53 Mo ;
  - lecture au fil de l'eau, un titre à la fois : la mémoire ne monte que de 35 Mo ;
  - fait dans un fil séparé : l'interface reste à 60 images/s, sans aucune image en retard.
- **Recherche** (50 premiers résultats, classés) :
  - 2 à 13 ms par touche dès 3 lettres ;
  - à 2 lettres, la recherche peut coûter 290 ms (« th ») : il faudra la traiter à part (sans classement, ou à partir de 3 lettres) ;
  - une page de 60 titres d'une catégorie : moins de 2 ms ;
  - le compte des titres par catégorie coûte 70 ms : il sera calculé à l'import.
- **Serveur du QR code** : joignable depuis le PC ; la page et l'envoi du formulaire répondent en 20 à 60 ms.
- **Accueil parcouru à la télécommande** (242 appuis en 33 s, dont des touches maintenues), quatre niveaux :
  - effets complets (flou du verre, ombres des cartes) ; mémoire jusqu'à 510 Mo ;
  - allégés (sans flou ni ombre) ; mémoire jusqu'à 480 Mo ;
  - optimisés (le fond ne change que lorsque la sélection s'arrête, fond décodé en 1280 px, voiles réduits, cache d'images plafonné à 48 Mo) ; mémoire 290 Mo ;
  - **composés** : comme optimisés, plus le fond et ses deux voiles dessinés une seule fois dans une seule image, et des images filtrées plus simplement ; mémoire 283 Mo.
  - Le premier comptage des images en retard, fait par l'appli (images préparées ou dessinées en plus de 16,7 ms), donnait 29 à 35 % en effets complets et 0,5 % en composés. **Ce comptage exagère** : le temps de dessin mesuré par l'appli comprend l'attente de l'écran. La mesure qui compte est celle de l'écran (voir « Essais de la nuit » ci-dessous).
- Enseignements pour le code :
  - sur cette box, la limite vient du processeur graphique : chaque couche plein écran (fond, voile, fondu) coûte cher, et un flou en direct encore plus. On prépare donc une seule fois ce qui ne bouge pas (fond et voiles, verre flouté, ombres), au lieu de le recalculer à chaque image ;
  - un travail confié à un autre fil (`Isolate.run`) doit partir d'une fonction de premier niveau : une fonction créée dans un écran emporte l'écran avec elle, et l'envoi échoue.

**Essais de la nuit du 8 au 9 décembre** (box de référence, en automatique, sans l'abonnement ; notes et mesures dans `donnees-locales/etape0-nuit/`, non versionné)
- **Mesure à l'écran** : la box compte elle-même les images affichées (`dumpsys SurfaceFlinger --timestats`). Une image en retard est une image affichée 33 ms ou plus après la précédente, pendant un mouvement. C'est désormais la mesure du budget de fluidité (point 9).
- **Accueil : images en retard à l'écran**, selon la façon de dessiner de Flutter (forcée dans l'appli d'essai pour imiter les autres appareils) :

| Niveau d'effets | Vulkan (la box) | OpenGL ES | Skia (Android 7 à 9) | Mémoire au plus fort |
|---|---|---|---|---|
| Complets, sans fond préparé | 0,8 à 1,2 % | 0,9 % | 1,3 à 1,9 % | 510 à 690 Mo |
| Allégés, sans fond préparé | 0,7 à 1,0 % | 0,8 % | 0,6 à 1,0 % | 480 à 665 Mo |
| Fond préparé | 0,3 à 0,4 % | 0,6 % | 0,4 % | 257 à 326 Mo |
| Fond préparé et effets complets (flou du verre en direct, ombres) | 0,5 % | — | 0,4 % | 319 à 344 Mo |

  - Avec le fond préparé, même les effets complets tiennent le budget, avec de la marge, quel que soit le moteur. Sans lui, l'ancien moteur Skia dépasse le budget et la mémoire double.
  - Pendant l'import du catalogue, aucune image en retard, quel que soit le moteur.
- **Ouverture jusqu'à l'accueil complet** (base remplie ; fond préparé et images des cartes visibles décodés) : 1,45 à 1,5 s (1,9 s au premier lancement). Dans le détail : 0,73 s avant que Dart démarre, 0,22 à 0,25 s pour lire les identifiants chiffrés, 0,03 s pour ouvrir la base et lire les premières pages, 0,2 s pour le fond préparé, 0,25 s pour les images. Mémoire : 210 à 220 Mo.
- **Identifiants chiffrés** (`flutter_secure_storage` 11, Keystore) : écriture puis relecture exacte après redémarrage de l'appli. La lecture prend 0,22 à 0,25 s : elle se fera en même temps que l'ouverture de la base.
- **Lecteur ExoPlayer avec des vidéos d'essai publiques** (10 vidéos, en mode direct puis en tunnel) :
  - 20 lectures sur 20 ; décodage par la puce : HEVC 4K HDR10, Dolby Vision 8.1 (affiché en HDR10 : le téléviseur n'a pas le Dolby Vision), AV1 4K 10 bits, H.264 4K ;
  - saut lointain sur un serveur ordinaire : 5 min dans un film 4K en 2,0 s (direct) et 2,4 s (tunnel) ; 10 min dans un film 1080p en 2,5 s (tunnel ; échec en direct, serveur lent) ;
  - changement de piste audio : voir « Lecteur retenu » ci-dessus ;
  - sous-titres PGS reçus en images ; CEA-608 reçus ; SRT et ASS : non concluant ici (extraits sans dialogue pendant la mesure ; le SRT était déjà vérifié avec l'abonnement).
- **Fréquence de l'écran adaptée au film** : l'appli demande le mode de l'écran dont la fréquence est celle du film. 24 images/s donnent 24 Hz, 30 donnent 30 Hz, 60 donnent 60 Hz, puis retour à 59,94 Hz en sortant. Réussi en direct comme en tunnel ; la lecture continue dans 7 cas sur 8 (le 8e : serveur lent). Le réglage de Google TV (« sans coupure seulement ») ne l'empêche pas.
- **Fiche de la box**, relevée pour travailler sans elle (détails dans `donnees-locales/box/`, non versionné) :
  - Amlogic S905X5M, Mali-G310 (Vulkan 1.3, OpenGL ES 3.2), système 32 bits seulement, Android 14 ;
  - 1,9 Go de mémoire, environ 700 Mo libres ; tas Java de 256 Mo ;
  - écran 4K et 1080p, de 23,98 à 60 Hz ; HDR10, HLG et HDR10+ ;
  - décodeurs matériels HEVC et AV1 en 4K à 60 images/s, VP9 en 4K, H.264 en 4K à 30 images/s, Dolby Vision ; MPEG-2 et VC-1 en 1080p ;
  - son : envoi direct au téléviseur ou à l'ampli accepté pour AC3, E-AC3 (Atmos compris), DTS, DTS-HD, TrueHD et AC4 ;
  - télécommande : flèches, OK, retour, accueil, menu, réglages, volume, assistant et touches d'applis.
- Pour le code : sous Android 14, une appli ne peut plus lire `/proc/uptime` ; l'âge du processus vient de `Process.getStartElapsedRealtime()`.

**Étape 1 — Socle**
- Dépôt sur **GitHub** (MPL-2.0), compilation automatique (GitHub Actions) : APK `armeabi-v7a` et `arm64-v8a`, version Windows.
  - ✅ (2026-12-09, décision du porteur du projet) Le dépôt est **privé pour commencer** ; il deviendra public sur son feu vert.
  - ✅ (2026-12-11, décision du porteur du projet) Le dépôt est **public** depuis le 2026-12-11. Avant l'annonce, tout l'historique (chaque version de chaque fichier, les messages de commit et les textes des pull requests) est passé au contrôle des fuites : aucune fuite. La compilation automatique y est gratuite et sans limite de minutes (le plafond de l'offre privée avait été atteint le 2026-12-10).
  - Tant qu'il était privé, avec l'offre gratuite de GitHub : la compilation automatique est limitée à environ 2 000 minutes par mois (une minute sous Windows compte double ; elle est illimitée pour un dépôt public), et GitHub n'y protège pas la branche `main`. La règle « une branche et une pull request » est donc tenue par discipline, et la protection s'active au passage en public.
- ✅ (2026-12-09) Nom technique de l'appli (identifiant Android, définitif une fois sur les stores) : `org.screenone.app`.
- Modules : sources (Xtream, M3U, XMLTV), base locale, métadonnées, lecteur, rangement ; navigation à la télécommande ; français et anglais ; composants du design.
  - ✅ (2026-12-09, accord du porteur du projet) Le module des métadonnées (TMDB) est reporté à l'étape 3, la première à s'en servir (films et séries) : il est construit avec les écrans qui l'utilisent. L'étape 1 se termine sans lui.
- Identifiant stable et date de modification sur chaque donnée personnelle (précaution du point 7).
- Portage du rangement en Dart, vérifié contre le prototype Python : sur un jeu d'essai inventé dans la compilation automatique, sur la vraie liste en local uniquement (elle ne quitte pas `donnees-locales/`).
  - ✅ (2026-12-09) Fait (`packages/sorting`). Sur la vraie liste, le portage donne le même résultat que le prototype : 23 996 chaînes (23 823 hors adultes), regroupées de la même façon. Le rangement prend environ 1,3 s sur le PC ; reste à le mesurer sur la box.
  - Écarts voulus avec le prototype : les dates américaines (« Dec 7 7:00 PM ») sont lues à l'heure d'été quand elle s'applique (60 matchs de la liste de test avancés d'une heure) ; l'année d'une date américaine est la plus récente qui ne place pas le match à plus de deux mois ; les accents des mots français (Télé, Cinéma…) ne sont rendus que dans les pays francophones ; l'heure des matchs est donnée en heure universelle, d'après le décalage de l'horloge du serveur.
  - Erreur corrigée dans le prototype et dans le portage : la catégorie « EU | UKRAINE » était lue comme le Royaume-Uni. 54 chaînes retrouvent leur pays : la liste de test compte désormais 113 pays et régions.

**Étape 2 — Le direct, premier usage réel** : premier lancement, import, premier rangement, chaînes, lecture, zapping, Mes chaînes, guide TV.
- Sortie : le porteur du projet l'utilise chez lui à la place de son appli actuelle.
- Le direct passe avant les films : c'est l'usage de tous les jours, et il éprouve d'un coup la source, le rangement et le lecteur.
- ✅ (2026-12-11, validés par le porteur du projet) Choix faits pendant l'étape 2 (pull requests #35 à #39) :
  - **Options d'une chaîne** :
    - la fiche technique dit « Vidéo » et n'a pas de ligne « Débit », à mesurer sur la box ; la source y est notée « Xtream Codes », jamais l'adresse du serveur ;
    - la version, l'audio et les sous-titres choisis reviennent par défaut quand on change de chaîne, en attendant les préférences des paramètres ;
    - l'appli nomme 32 langues ; les autres prennent le nom donné par le flux, ou « Piste 2 ».
  - **Écrans « Quand ça ne va pas »** :
    - « Détails » ne montre ni code d'erreur ni adresse du serveur ;
    - textes ajustés par rapport aux maquettes : « L'appareil » au lieu de « La box », « Le guide TV reste consultable », « Vos chaînes et vos réglages sont gardés » ;
    - l'abonnement suspendu et les identifiants refusés, sans maquette, prennent la mise en page de l'abonnement expiré ;
    - si l'appareil ne sait pas dire s'il a internet et que le serveur ne répond pas, l'écran est « Connexion perdue » ;
    - « Parcourir en attendant » mène au guide ; « Changer d'abonnement » mène aux paramètres ;
    - un autre appareil qui coupe la chaîne en cours de route donne « a pris la place » ; s'il bloque dès le départ, l'écran dit « Arrêtez la lecture sur l'autre appareil ».
  - **Pays et listes du fournisseur** :
    - pas de flou sous le volet, seulement un voile sombre ;
    - les pays choisis s'affichent dans l'ordre du premier rangement, les autres par nom, sans tenir compte des accents ;
    - seules apparaissent les listes du fournisseur qui ont des chaînes des pays choisis (ou du pays visité), sans les chaînes adultes ;
    - la pastille « Listes du fournisseur » est toujours affichée ;
    - taper une lettre ne mène qu'aux pays pas encore affichés ;
    - si une visite se termine sur une liste du pays visité, le guide revient à « Mes chaînes » ;
    - le mini-guide ne montre pas les listes du fournisseur.
  - **Ouverture et mise à jour** :
    - l'appli s'ouvre sur « Direct » tant que l'accueil n'existe pas (étape 3), et Retour finit là avant de quitter l'appli ;
    - la mise à jour du catalogue se fait chaque nuit à 4 h (ou à la première ouverture qui suit) et porte sur tout le catalogue, films et séries compris ;
    - elle peut tourner pendant qu'une chaîne passe : elle n'ouvre aucun flux, mais elle partage la connexion ;
    - rien ne s'affiche à l'écran pendant la mise à jour.
  - **Vérification de l'abonnement** :
    - en haut à gauche de l'écran, seulement « Votre abonnement », sans l'adresse du serveur, sur un fond uni ;
    - si le serveur ne répond pas à l'ouverture, l'appli s'ouvre normalement ;
    - si une chaîne est lancée avant la réponse, c'est l'écran de panne de la chaîne qui prévient ;
    - la vérification toutes les heures ne se fait que tant que l'abonnement est arrêté ;
    - l'avertissement de fin (sept jours avant) dit « aujourd'hui » et « demain » les deux derniers jours.
  - Reportés : la recherche d'un pays (étape 4, avec la recherche) et les boutons à la souris du bandeau (faits le 2026-12-25, point 1).

**Étape 3 — Films et séries** : rapprochement TMDB, accueil B, fiches, regroupement des versions, lecteur complet (reprise, pistes automatiques, épisode suivant).
- ✅ (2026-12-14, validé par le porteur du projet) **L'ouverture**, construite d'après sa maquette (point 6) :
  - **Relais d'Android** : avant Android 12 (Fire TV), le fond de lancement montre S¹ seul au milieu, à 60,5 dp de haut ; à partir d'Android 12 (la box), l'écran de lancement du système montre le même S¹ et disparaît sans fondu quand l'appli dessine sa première image. Flutter reprend alors le même dessin au même endroit.
  - **Ce que l'ouverture attend** avant de se lever :
    - le premier écran, construit ;
    - sur l'accueil, Films et Séries : les rangées lues, 1,5 s au plus (la patience déjà en place pour les rangées), puis les images visibles, 1,2 s de plus au plus ;
    - les films et séries regroupés, quand ils doivent l'être après une mise à jour de l'appli : environ 45 s sur la box, une seule fois. La ligne et « Mise à jour de Screen One » suivent alors le vrai avancement ;
    - pour savoir s'ils doivent l'être, l'appli attend 3 s au plus, puis s'ouvre quand même : une base qui ne répond pas ne doit pas bloquer l'ouverture.
  - **Télécommande** : sans effet tant que l'ouverture couvre l'écran, qu'on ne voit pas encore. Pendant que l'ouverture se lève, l'écran répond, et un appui termine aussitôt le mouvement.
  - **Petit logo en haut à gauche de l'accueil, de Films et de Séries**, comme dans les maquettes B et Catalogue : le logo de l'ouverture s'y pose. Il manquait jusqu'ici.
  - **Niveaux d'effets** : au niveau allégé, l'écran ne se pose pas (pas de zoom). Si l'appareil demande de réduire les animations, l'ouverture se fait en simple fondu, sans glissement.
  - **Durée** : la sortie du nom dure 0,65 s ; sur un appareil rapide, où l'accueil serait prêt plus tôt, elle peut retarder l'accueil d'autant au plus.
  - À mesurer sur la box : raccord sans saut avec l'écran de lancement d'Android, fluidité du glissement, et ouverture à froid jusqu'à l'accueil complet (budget de 3 s).
- ✅ (2026-12-14, validé par le porteur du projet) Choix faits pendant l'étape 3 (pull requests #41 à #46) :
  - **Regroupement des versions et rapprochement avec TMDB** :
    - une œuvre par titre propre et par année, deux années de suite au plus ; dans le doute, deux fiches pour un titre plutôt qu'une fiche pour deux titres ; les entrées adultes sont écartées ;
    - le rapprochement demande une confiance de 0,8 au moins ; si deux candidats sont trop proches, il n'y a pas de rapprochement : une fiche sobre plutôt qu'une fiche fausse ;
    - l'identifiant TMDB donné par le fournisseur fait foi (pour une série, une fois que TMDB confirme que c'est la même œuvre) ; une fiche corrigée à la main l'emporte toujours ;
    - le rapprochement tourne en arrière-plan, quelques œuvres par seconde, les dernières ajoutées d'abord ; une œuvre non trouvée garde les informations du fournisseur et n'est pas recherchée de nouveau ;
    - les fiches TMDB sont gardées 7 jours sur l'appareil, les tendances 12 heures ;
    - la clé TMDB n'est pas dans le dépôt : les versions officielles la reçoivent à la compilation ; sans elle, les fiches montrent ce que donne le fournisseur.
  - **Fiches** :
    - la note s'affiche à partir de 50 votes ;
    - « Lecture » ou « Reprendre » avec le temps restant ; une série reprend l'épisode en cours, ou celui qui suit le dernier fini ;
    - options : marquer comme vu, revoir l'épisode depuis le début, marquer une saison comme vue, corriger la fiche, fiche technique sans adresse.
  - **Lecteur** :
    - la position est gardée toutes les 15 s, à la pause, au changement d'épisode et en sortant ;
    - les pistes sont choisies dans la langue de l'appli ; le décalage des sous-titres est gardé par film ou par série ;
    - une vidéo qui ne démarre pas mène aux écrans « Quand ça ne va pas », comme une chaîne.
  - **Accueil** :
    - l'appli s'ouvre désormais sur l'accueil, et Retour finit là avant de quitter l'appli ;
    - rangées, dans l'ordre : À la une ce soir, Reprendre la lecture, Nouveautés films, Nouveautés séries, Ma liste, Séries à dévorer ; une rangée vide n'apparaît pas ; 20 titres par rangée, 40 pour Ma liste ;
    - « À la une ce soir » : les tendances TMDB de la semaine que le catalogue contient, un film puis une série ;
    - « Séries à dévorer » : les séries les mieux notées, avec 50 votes au moins ;
    - « Reprendre la lecture » : les films et les épisodes commencés et pas finis, le dernier regardé d'abord ;
    - une série dont le dernier épisode vu est fini y reste, à sa place, avec l'épisode suivant (« S1 · É4 », barre vide) ; elle n'en sort qu'après le dernier épisode de la série. L'épisode suivant se lit sur la page de la série gardée sur l'appareil, sans connexion (2026-12-17) ;
    - OK sur une carte ouvre la fiche (la maquette lançait la lecture) ;
    - le logo, la durée et les genres du bandeau viennent de la fiche TMDB, demandée pour le titre sélectionné ; les cartes montrent aussi leur logo (voir « Logos des cartes ») ;
    - « Reprendre la lecture » et « Ma liste » sont relues en revenant sur l'accueil.
  - **Films et Séries** :
    - rangées : Tendances de la semaine, Nouveautés, puis les genres du point 6, les plus populaires d'abord : 20 titres, puis « Tout voir » ;
    - un film n'a de genre qu'une fois rapproché de TMDB (le fournisseur ne donne les genres que des séries) : avant, il n'apparaît pas dans les rangées de genre ;
    - le tri de la grille d'un genre est gardé tant que l'appli tourne, pas d'une ouverture à l'autre ;
    - la grille est lue par pages de 48 titres, quatre lignes en avance ;
    - la couleur derrière la grille est la teinte moyenne de l'affiche sélectionnée, assombrie.
  - **Ma liste** : écran refait le 2026-12-22 (point 6, « Maquette de Ma liste »). Précisions :
    - une série dont le dernier épisode regardé est terminé est « à continuer » tant qu'il reste un épisode ; elle est « déjà vue » après le dernier. Si ses épisodes ne sont pas encore connus, elle est « à continuer » ;
    - si la lecture ne peut pas partir de cet écran (le fournisseur ne donne pas les épisodes), le bouton ouvre la fiche ;
    - un titre remis dans la liste reprend sa place exacte ;
    - sur l'accueil, la rangée « Ma liste » ne change pas : le dernier ajouté d'abord.
- ✅ (2026-12-14, validé par le porteur du projet) Passe d'essais sur la box (pull request #46) :
  - **Grilles et rangées** : l'ordre de chaque œuvre (popularité, note, date de sortie) est gardé dans la base, avec un index par ordre. Une page de grille se lit en 0,05 à 0,2 s sur la box, au lieu de 0,3 à 11 s.
  - **Versions d'une œuvre** : gardées sous une forme compacte (55 Mo → 9 Mo pour la liste de test). La mise à jour de la base (version 12) regroupe une fois les œuvres : environ 45 s sur la box, une seule fois, pendant lesquelles l'accueil reste vide.
  - **Images** :
    - la dernière demandée passe d'abord (c'est celle qu'on regarde), six téléchargements à la fois ;
    - l'index du cache est lu une fois au lancement, et une image s'affiche avant d'être notée dans l'index ;
    - sur la box, une image arrive en 0,27 s la moitié du temps (0,63 s avant) et en 0,7 s au plus 9 fois sur 10 (3,2 s avant).
  - **Fond en retard** : si l'image du fond du titre sélectionné n'est pas arrivée au bout de 0,3 s, l'écran passe au fond uni au lieu de garder celui du titre précédent.
  - **Rangées dans l'ordre** : aucune rangée n'arrive au-dessus de la sélection. Une rangée encore en lecture retient celles du dessous, 1,5 s au plus ; passé ce délai, elles s'affichent sans l'attendre.
  - **Tendances** : renouvelées après 12 heures, comme avant, mais celles gardées s'affichent tout de suite, même plus anciennes ; les nouvelles servent à l'ouverture suivante. Avant, la première ouverture de la journée attendait le réseau, puis « À la une ce soir » apparaissait au-dessus de l'accueil déjà affiché.
  - **Rapprochement** :
    - films et séries alternent par groupes de 50 ; les rangées se mettent à jour après 20, 50 et 100 œuvres rapprochées, puis toutes les 500 ;
    - un candidat TMDB sorti plus de 60 jours après l'ajout du titre chez le fournisseur est écarté : c'est le cas d'une suite prise pour le premier film. Les rapprochements déjà faits restent tels quels.
  - **Genres** : écrits dans la langue de l'appli, à partir des genres de la fiche TMDB.
  - **Doublons** : un titre TMDB que le fournisseur propose deux fois n'apparaît qu'une fois dans les rangées et les grilles.
  - **Logos** : un logo trop sombre pour se lire sur le fond est remplacé par le nom du titre.
  - **« Menu »** : l'indication en haut de l'écran disparaît quand on descend dans une grille, et revient en remontant.
  - **Cartes qui grandissent** : l'image n'est lissée que pendant l'animation, ce qui soulage le processeur graphique.
  - **Ouverture à froid** : premier affichage en 1,0 à 1,1 s, accueil complet en 2,5 s environ (8 s avant). La première ouverture après une installation prend 3 s.
  - **Mémoire** : 149 Mo après avoir parcouru l'accueil et la page Films (budget : 350 Mo).
  - **Journal** : chaque échec d'une donnée lue par un écran est écrit dans le journal, avec le même masquage, une seule fois par erreur. Avant, un écran qui n'en lisait que la valeur perdait l'erreur sans trace. C'est ainsi qu'une longue série s'ouvrait sans saisons ni épisodes : sa page, lue sur un autre fil, emportait le client du fournisseur et ses connexions ouvertes, et l'envoi échouait.
  - Restent ouverts :
    - ✅ (2026-12-14, décision du porteur du projet) **fluidité des rangées de l'accueil, acceptée telle quelle** : elle dépasse le budget de 1 % d'images en retard (appuis espacés de 0,6 s, images déjà chargées) : 1,2 à 1,8 % au niveau d'effets complet, 0,8 à 1,7 % au niveau allégé ; 2,4 % juste après l'ouverture, pendant que les images arrivent. Essayée sur la box, la navigation est jugée fluide : le dépassement est acceptable, et aucun travail de plus n'est prévu dessus.
      - Ce que montrent les traces : le dessin suit le rythme de l'écran, avec des pointes. À chaque sélection, le fond change en fondu pendant 0,95 s, avec son zoom continu, et ce fondu chevauche l'animation des cartes de l'appui suivant.
      - Pistes gardées en réserve : un fondu du fond plus court, pas de zoom pendant qu'on navigue, la bascule automatique ci-dessous.
      - Essais écartés : dessiner les cartes sans découpe (pire, 3,1 à 3,6 %) ; afficher le bandeau sans fondu (aucun gain) ;
    - la bascule automatique vers le niveau d'effets allégé (point 9, « Performance ») n'est pas encore construite : l'appli reste au niveau complet sur tous les appareils ;
    - taille de la base : environ 120 Mo hors guide TV pour la liste de test, pour un budget de 80 Mo. Les films et les séries sont gardés deux fois (catalogue reçu et œuvres regroupées), et l'index de recherche pèse environ 17 Mo. À trancher ;
    - après la mise à jour, le fichier de la base garde sa taille (263 Mo sur la box) tant qu'il n'est pas compacté.
- ✅ (2026-12-27, validé par le porteur du projet) **Une fiche par titre, partout ; les langues sont des versions de cette fiche.** Un fournisseur nomme une même série « Les Soprano » dans une liste et « The Sopranos » dans une autre : cela faisait deux fiches, deux cartes dans « Reprendre la lecture » et deux progressions, dont une introuvable par la recherche.
  - Les fiches rapprochées du même titre TMDB n'en font plus qu'une, pour les films comme pour les séries, avec les versions et les langues de toutes. Elle s'affiche dès qu'une de ses listes est dans une langue affichée. Sur la liste de test, environ 580 fiches en double disparaissent.
  - La progression, Ma liste et les choix faits sur la fiche (version, sous-titres) sont communs : le plus récent l'emporte. Rien n'est réécrit ni perdu.
  - **Deux fiches de même nom restent séparées** (« What If », « The Bodyguard ») : leurs années ou leurs affiches les distinguent, et une recherche par le nom ne suffit pas à les réunir. Il faut l'identifiant donné par le fournisseur, ou « Corriger la fiche ».
  - **« Corriger la fiche »** porte sur la version affichée : si elle était d'un autre titre, elle quitte la fiche et la sienne s'ouvre. Les données gardées restent sur la fiche d'origine.
  - **Rapprochement en priorité** : une œuvre est rapprochée dès l'ouverture de sa fiche (4 s d'attente au plus) ; celles déjà regardées ou dans Ma liste passent avant les autres.
  - Limite : deux noms ne se réunissent qu'une fois tous deux rapprochés de TMDB.
  - Base : version 20. La mise à jour réunit une fois les fiches déjà rapprochées (1,4 s sur le Mac, avec la vraie liste). À mesurer sur la box.

**Étape 4 — Profils et recherche** : profils, profil enfant et code parental, « Qui regarde ? », recherche unique.
- ✅ (2026-12-14, validé par le porteur du projet) **Profils**, construits d'après les maquettes « Profils » et « Qui regarde ? » (point 6) :
  - **Ce que chaque profil garde à part** : la progression (« Reprendre la lecture », épisodes vus), Ma liste, les choix faits sur une fiche (version, fiche corrigée, décalage des sous-titres) et les chaînes « Récentes » du direct. **Commun à l'appareil** : l'abonnement, Mes chaînes, les pays choisis, les messages déjà vus, le cache des images, le réglage des contenus pour adultes et le code parental (un seul code pour tout l'appareil).
  - **Données** : chaque profil a un identifiant stable, tiré au hasard, et sa date de modification (point 7). Supprimer un profil efface aussi ce qu'il gardait. Six profils au plus, un nom de 14 caractères au plus, huit couleurs d'avatar.
  - **Mise à jour de la base (version 13)** : ce qui était déjà gardé (progression, Ma liste, choix, Récentes) passe à un premier profil « Principal » (« Main » en anglais), sans rien perdre. Ce profil n'est créé que s'il y avait quelque chose à garder ; sinon, l'appli le crée à l'ouverture suivante.
  - **Premier lancement** : « Créer les profils » ouvre la création du premier profil, puis la liste, d'où l'on en ajoute d'autres avant « Continuer ». « Plus tard » crée « Principal » sans rien dire : l'écran suivant appartient au premier rangement. Si le premier lancement est quitté avant, « Principal » est créé à l'ouverture suivante.
  - ✅ (2026-12-22, validé par le porteur du projet) **Configuration quittée en route** : si l'appli est fermée avant « Bonne séance », elle rouvre là où l'on s'était arrêté (import, profils, dernière étape, pays ou Mes chaînes), avant « Qui regarde ? ». L'étape atteinte est gardée pour chaque abonnement. Si les chaînes ne sont pas arrivées et que l'on choisit « Plus tard », l'appli s'ouvre normalement, puis propose la dernière étape à l'ouverture suivant leur arrivée. Sans profil créé, elle rouvre sur l'import, et « Principal » n'est plus créé d'office à ce moment-là. « Refaire le premier rangement », lui, ne se reprend pas.
  - **« Qui regarde ? »** : à l'ouverture, à partir de deux profils. Le profil sélectionné au départ est le dernier choisi. L'ouverture (point 6) se termine par un fondu, sans poser le logo, puis « Qui regarde ? » s'affiche ; une fois le profil choisi, l'accueil se construit pour lui. Le fond est l'image de « À la une ce soir », floutée une seule fois. Retour y quitte l'appli.
  - **Avatar du menu** : en haut à droite, après l'engrenage, atteint par → depuis l'engrenage ; OK ouvre « Qui regarde ? », ↓ revient à la page. Changer de profil relit les rangées et ce que garde le profil, sans redémarrer.
  - **Gestion des profils** : « Gérer les profils » s'ouvre depuis « Qui regarde ? ». Ajouter, modifier (nom au clavier à l'écran, couleur, profil enfant) et supprimer. La suppression demande confirmation, la sélection sur « Annuler ». Le dernier profil ne peut pas être supprimé : le bouton n'apparaît pas.
  - **Profil enfant** : « Non », « Jusqu'à 10 ans » ou « Jusqu'à 12 ans ».
    - Films et séries : seuls les titres classés pour son âge s'affichent, partout (accueil, Films, Séries, grilles des genres, Ma liste, fiches, titres similaires, Reprendre la lecture). **Un titre dont la classification n'est pas connue ne s'affiche pas**, y compris un titre non rapproché de TMDB : mieux vaut un titre caché à tort qu'un titre montré à tort.
    - La classification est celle du pays de l'appareil ; si l'appareil ne le dit pas, la France en français et les États-Unis en anglais.
    - Les classifications sont demandées à TMDB en arrière-plan, seulement si l'appareil a un profil enfant, les titres les plus populaires d'abord ; les rangées se mettent à jour au fur et à mesure. Un titre sans classification est redemandé après 30 jours.
    - Direct : « Jusqu'à 10 ans » ne montre que la famille Jeunesse, sans les listes du fournisseur ; « Jusqu'à 12 ans » montre tout sauf les chaînes pour adultes, qui restent cachées même déverrouillées.
    - Quitter un profil enfant, ou gérer les profils depuis lui, demande le code parental. Créer un profil enfant sans code fait d'abord créer le code.
  - **Contenus pour adultes** : masqués par défaut (catégories du fournisseur et chaînes rangées en Adultes). « Contenus pour adultes » dans « Gérer les profils » demande le code, ou le fait créer, puis propose « Masqués » ou « Visibles ». Le réglage vaut pour tout l'appareil, sauf les profils enfants.
  - **Code parental** : quatre chiffres, saisis au pavé à l'écran ou aux chiffres de la télécommande. Gardé chiffré par le système (Keystore sur Android, comme l'abonnement), jamais en clair. Il n'est pas haché : avec 10 000 codes possibles, un hachage ne protège rien, et il demanderait une nouvelle dépendance. Si le système ne peut plus le lire, l'appli fait créer un nouveau code au lieu de planter. « Changer le code parental » demande l'ancien.
  - **Réutilisables par les Paramètres** : les panneaux du code parental et des contenus pour adultes sont des composants à part.
  - Le filtre enfant de la recherche et la section « Profils » des Paramètres : voir « Liens entre profils, paramètres et recherche », plus bas.
  - À mesurer sur la box : fluidité de « Qui regarde ? », de la gestion des profils et du clavier ; temps de lecture des rangées pour un profil enfant ; temps des demandes de classification en arrière-plan.

- ✅ (2026-12-14, validé par le porteur du projet) **Paramètres**, construits d'après leur maquette (`Parametres.dc.html`) :
  - **L'écran** : deux colonnes, les sections à gauche, leurs réglages à droite. Un choix s'ouvre dans un panneau sur le côté, avec la coche champagne sur la valeur en cours ; un interrupteur bascule tout de suite. Les rangées n'ont pas de fond, seule la sélection est blanche.
    - Télécommande : ↑ et ↓ passent d'une section à l'autre, → ou OK va à ses réglages, ← et Retour reviennent ; ↑ depuis le haut va au menu. Retour ferme d'abord le panneau.
    - La section « Profils » : voir « Liens entre profils, paramètres et recherche », plus bas.
  - **Où ils sont gardés** : ce sont des réglages de l'appareil, dans la base (table `setting_values`, version 14 de la base, après celle des profils). Chaque réglage a une clé stable et sa date de modification (point 7).
  - **Plusieurs abonnements** :
    - un seul est utilisé à la fois, noté dans les réglages. Sans choix, c'est le premier abonnement Xtream, sinon le premier. L'abonnement déjà gardé devient donc celui utilisé, sans migration ni perte : ses données étaient déjà rangées par abonnement ;
    - « Changer d'abonnement » (dès qu'il y en a deux) bascule tout de suite. Ce qui manque de son catalogue s'importe en arrière-plan, sinon il se met à jour s'il est dû ;
    - « Ajouter un abonnement » reprend le parcours du premier lancement (saisie, vérification, import, premier rangement) ;
    - « Modifier l'abonnement » reprend la même saisie et garde le même identifiant, les serveurs de secours, l'identifiant de navigateur et le guide : l'adresse change sans perte. La liste se réimporte en arrière-plan, puis on revient aux paramètres ;
    - « Supprimer l'abonnement » demande confirmation, la sélection sur « Annuler ». Il efface l'abonnement et tout ce que l'appareil garde pour lui : catalogue, guide, chaînes, Mes chaînes, pays, Ma liste et ce qui a été regardé. Le texte de confirmation le dit : la maquette disait Mes chaînes gardées, mais elles appartiennent à l'abonnement. L'effacement attend la fin d'un import en cours. Sans abonnement restant, l'appli revient à « Bienvenue ».
  - **L'abonnement utilisé** : son serveur sous « Votre abonnement » (jamais d'identifiants), sa fin, ses écrans simultanés et sa dernière mise à jour.
    - « Mettre à jour maintenant » réimporte tout, avec un message au début et à la fin ;
    - « Mise à jour automatique », par abonnement : chaque nuit (par défaut, comme avant), à chaque ouverture, ou seulement à la demande. Seul l'abonnement utilisé se met à jour ;
    - « Guide TV » : celui du fournisseur, ou une adresse saisie, lue à sa place. Il se relit tout de suite ;
    - « Serveurs de secours » : ajoutés après le serveur principal, retirés après confirmation. Ils servent quand le principal ne répond pas, comme les serveurs de l'abonnement jusqu'ici.
  - **Lecture** : langue de l'audio (français, version originale, anglais ; d'autres langues ci-dessous), sous-titres (jamais, si l'audio n'est pas dans leur langue, toujours), leur langue, leur taille, qualité, épisode suivant automatique, écran de fin d'épisode (1 min, 1 min 40 par défaut, 2 min 30, ou jamais), adaptation de la fréquence de l'écran (activée par défaut ; montrée sur Android seulement, mpv l'ignore).
    - Ils agissent sur le lecteur des films et des séries, et sur le direct. Sur une chaîne, le son diffusé reste, sauf si une langue de l'audio est choisie ; les sous-titres suivent le réglage dès que la chaîne joue.
    - Taille des sous-titres : petite, moyenne et grande valent 0,8, 1 et 1,25 fois la taille de la planche, dans le lecteur comme sur une chaîne.
    - La langue de l'audio oriente aussi la version recommandée d'un film : en version originale, la VO et la VOST passent d'abord.
    - ✅ (2026-12-16, validé par le porteur du projet) **Plus de langues** : l'audio et les sous-titres proposent 14 langues (français, anglais, allemand, espagnol, italien, portugais, néerlandais, arabe, turc, polonais, grec, suédois, danois, norvégien), en plus de la version originale. Le panneau de choix défile quand ses choix ne tiennent pas, et garde le choix sélectionné en vue.
      - Sans choix, l'audio et les sous-titres suivent la langue de l'appareil quand l'interface ne la parle pas (un appareil en espagnol : audio et sous-titres en espagnol), sinon celle de l'interface.
      - Les films et séries montrés sont ceux de la langue de l'appareil quand l'interface ne la parle pas, sinon de l'interface ; si la liste n'en a pas, ceux de l'interface, puis tous. Les textes et images de TMDB restent dans la langue de l'interface.
      - ✅ (2026-12-26, validé par le porteur du projet) **La langue de l'audio ne cache plus de titres.** Elle décidait jusqu'ici des films et séries montrés : choisir l'anglais faisait disparaître « Les Soprano », rangée en VF, qui contient pourtant la version originale. Elle ne choisit plus que le son et la version recommandée.
    - ✅ (2026-12-26, validé par le porteur du projet) **Pistes d'un titre** : le fournisseur ne dit pas tout ce que contient un fichier. L'appli n'affirme donc que ce qu'elle sait.
      - Le badge d'une liste française est « FR », et non plus « VF » ; la ligne « Sous-titres » de la fiche disparaît quand rien n'est annoncé, au lieu de dire « Aucun ».
      - Changer le son pendant la lecture remet les sous-titres selon le réglage (les complets, et non plus les forcés, quand on passe du français à l'anglais), sauf s'ils ont été choisis à la main.
      - À faire ensuite : retenir les vraies pistes d'une vidéo dès sa première lecture, et les montrer sur la fiche.
    - Qualité : « HD » vise 720 lignes au plus, « SD » 576. ExoPlayer plafonne la définition. Sur une chaîne, les versions dans la qualité passent d'abord et les autres restent en secours ; pour un film, les copies 4K passent après. mpv ne plafonne pas la définition d'un flux.
    - Sans épisode suivant automatique, l'écran de fin reste, sans compte à rebours : OK lance l'épisode suivant.
  - **Direct et guide TV** :
    - « Mes chaînes » et « Pays et régions » ouvrent les écrans du premier rangement, avec un seul bouton « Terminé » ; Retour enregistre aussi et revient ;
    - sens du zapping : seules les flèches s'inversent, les touches de chaîne de la télécommande ne changent pas ;
    - ouvrir Screen One sur l'accueil (par défaut) ou sur la dernière chaîne regardée ;
    - avec « Qui regarde ? » (deux profils ou plus), c'est la dernière chaîne regardée par le profil choisi qui s'ouvre ; quand « Qui regarde ? » est ouvert depuis l'avatar du menu, choisir un profil mène à la page d'ouverture, jamais à une chaîne ;
    - « Refaire le premier rangement ».
  - **Langue · Language** : français ou anglais, appliqué tout de suite.
  - **Avancé** :
    - décodage matériel, activé par défaut. Désactivé, ExoPlayer prend d'abord les décodeurs logiciels, et mpv n'utilise plus la puce ;
    - réserve avant lecture : courte (0,5 s avant de démarrer), normale (celle d'ExoPlayer) ou longue (4 s), pour une connexion instable ;
    - identifiant de navigateur (User-Agent) de l'abonnement utilisé : celui de l'appli, ou un texte saisi ;
    - « Ma propre clé TMDB » : gardée chiffrée, jamais réaffichée ; elle remplace celle de l'appli ;
    - « Vider le cache des images », avec la place qu'il prend ;
    - « Informations techniques » : version, système, lecteur, niveau d'effets, taille de la base et du cache ;
    - pas de réglage des rapports de plantage : ils n'existent pas encore (étape 5), et un interrupteur qui ne fait rien n'est pas montré.
  - **À propos** : logo, version, « ne fournit aucune chaîne ni aucun contenu », licence MPL-2.0, « Logiciels utilisés » (la licence de chaque dépendance, lue dans l'appli), « Confidentialité » et la mention TMDB complète.
    - « Confidentialité » montre un court texte vrai : identifiants chiffrés sur l'appareil, ce que garde le compte Screen One quand il y en a un (2026-12-27), et à qui l'appli parle : au fournisseur, à TMDB, à IMDb, à Wikidata, à The Subtitle Database, à TheIntroDB, à XML TV Fr et à GitHub. Sous ce texte, un QR code et l'adresse du site mènent à la politique complète, dans la langue de l'appli (2026-12-14) ;
    - « Rechercher une mise à jour » est la première ligne d'« À propos » ; elle vient avec la mise à jour intégrée (point 2, 2026-12-15).
  - **À mesurer sur la box** : fluidité de la page (budget de 1 % d'images en retard), ouverture sur la dernière chaîne, effet réel de la qualité, du décodage matériel, de la réserve et de la fréquence de l'écran, vidage du cache, 32 bits.
- ✅ (2026-12-14, validé par le porteur du projet) **Recherche**, construite d'après sa maquette (point 6) :
  - **Où elle tourne** : la recherche a son propre fil, à part de l'interface, avec sa propre connexion à la base. Elle garde en mémoire les mots des titres, les chaînes et les programmes de ce soir. Quand on tape vite, seule la dernière lettre est cherchée.
  - **Index des titres** : un nouvel index des œuvres, rempli à chaque import et à chaque rapprochement : le titre du fournisseur, les titres TMDB dans toutes les langues gardées et le titre original. L'ancien index du catalogue (environ 17 Mo) ne sert plus à l'appli ; il pourra être supprimé pour gagner de la place (voir la taille de la base, étape 3).
  - **Comment elle cherche** :
    - 1 lettre : les titres qui commencent par elle ; 2 lettres : le début du titre, mots collés ; dès 3 lettres : le début du titre et le début de chaque mot ;
    - à l'intérieur d'un mot dès 4 lettres, et les fautes de frappe (1 dès 4 lettres, 2 dès 6) seulement quand rien ne correspond exactement, comme prévu ;
    - la recherche s'arrête dès que 12 titres répondent mieux que ce qui reste à essayer ;
    - les accents des lettres latines sont ignorés ; ceux du grec ou du cyrillique sont gardés.
  - **Mêmes langues que Films et Séries** : la recherche ne montre que les titres des langues affichées. Les titres pour adultes sont exclus.
  - **Champ** : texte en 44 px, comme le champ de la planche des composants (la maquette dit 54 px ; la planche fait foi).
  - **Acteurs et réalisateurs** : la recherche TMDB part dès 3 lettres, une fois qu'on arrête de taper (0,4 s). Les 8 personnes les plus connues sont regardées ; le rôle affiché vient des titres disponibles ; les apparitions « dans son propre rôle » ne comptent pas. Sans réseau, la rangée n'apparaît pas.
  - **Recherches récentes** : les 8 dernières, gardées sur l'appareil. Une recherche est gardée quand on ouvre un de ses résultats. Elles ont un identifiant stable et leur date (point 7) ; chaque profil a les siennes (voir « Liens entre profils, paramètres et recherche », plus bas).
  - **Tendances** : les tendances de la semaine que la liste contient, un film puis une série.
  - **Entrée** :
    - une chaîne de Mes chaînes se lance dans Mes chaînes, une autre dans son genre ; une chaîne étrangère lance la visite de son pays ;
    - un programme à venir ouvre le guide TV sur sa chaîne, à son heure ; un pays ouvre sa visite dans le guide.
  - **Cartes des chaînes** : la barre de progression de la planche, plutôt que le trait de 4 px de la maquette.
  - **Base** : la version 15 (nouvel index, recherches récentes), après celles des profils (13) et des paramètres (14).
  - Restent ouverts :
    - vitesse sur la box (budget : moins de 50 ms par touche). Sur le PC, avec une liste inventée de 226 000 titres : 7 à 23 ms par touche ;
    - taille de l'index sur la vraie liste (25 Mo avec la liste inventée).
- ✅ (2026-12-22, validé par le porteur du projet sur la box) **Recherche par la voix** :
  - **Où** : un micro remplace la loupe, à gauche du champ. ↑ depuis la première rangée du clavier y mène, ↑ encore va au menu.
  - **Comment** : OK lance l'écoute. Un halo champagne entoure le micro et grandit avec la voix (fixe au niveau d'effets allégé) ; les mots s'écrivent dans le champ, puis la recherche part et la sélection va aux résultats. OK arrête et cherche ce qui est déjà compris ; Retour ou une flèche annule. Sans résultat, la sélection reste sur le micro.
  - **Qui écoute** : le service vocal d'Android (`SpeechRecognizer`), sans nouvelle dépendance. L'appli ne reçoit que le texte. Le système demande l'accès au micro à la première utilisation ; un refus n'empêche rien d'autre.
  - **Écran d'écoute de Google écarté** : essayé sur la box, il comprend la voix mais ne rend pas le texte à l'appli, et il se pose par-dessus notre champ.
  - **Sans service vocal** (PC, et en principe les Fire TV, où Amazon réserve le micro à Alexa) : la loupe reste. À vérifier sur une Fire TV pendant la bêta.
- ✅ (2026-12-14, validé par le porteur du projet) **Liens entre profils, paramètres et recherche**, une fois les trois branches réunies :
  - **Section « Profils » des Paramètres**, entre « Abonnements » et « Lecture », comme la maquette :
    - les avatars côte à côte, puis « Ajouter » tant qu'il reste de la place. À six profils, ils rétrécissent pour tenir dans la colonne ;
    - ← et → passent d'un avatar à l'autre, ← depuis le premier revient aux sections. OK ouvre la modification du profil, ou la création ; Retour revient sur le même avatar ;
    - puis « Contenus pour adultes » et « Changer le code parental », derrière le code (cadenas), comme dans « Gérer les profils ». Les deux choix des contenus pour adultes s'ouvrent dans le panneau des Paramètres ;
    - depuis un profil enfant, modifier un profil demande le code, une fois par visite des Paramètres ;
    - « Gérer les profils » reste ouvert depuis « Qui regarde ? ».
  - **Recherche d'un profil enfant** :
    - films et séries : seuls les titres classés pour son âge, comme partout ailleurs (un titre dont la classification n'est pas connue ne s'affiche pas), y compris ceux d'un acteur ou d'un réalisateur. Les tendances l'étaient déjà ;
    - « Jusqu'à 10 ans » : seules les chaînes Jeunesse et leurs programmes de ce soir, et aucun pays à visiter ;
    - « Jusqu'à 12 ans » : les chaînes comme pour un adulte. Les chaînes pour adultes restent hors de la recherche pour tous les profils.
  - **Recherches récentes par profil** : chaque profil garde ses 8 dernières.
    - Version 16 de la base : celles déjà gardées passent au dernier profil choisi ; sans profil, elles sont effacées.
    - Supprimer un profil efface aussi ses recherches.
  - À mesurer sur la box : fluidité de la section « Profils » ; vitesse de la recherche d'un profil enfant (le filtre d'âge s'ajoute à chaque recherche de titres).

**Étape 5 — Finition et sortie** : passe de fluidité sur la box, erreurs en clair partout, rapports de plantage avec consentement, mise à jour intégrée de l'APK, politique de confidentialité en français et en anglais, mention TMDB, bêta sur d'autres appareils (dont une Fire TV sous Fire OS), puis stores.
- ✅ (2026-12-15, validé par le porteur du projet) **Au-delà de la France** : l'appli sert aussi bien un utilisateur d'un autre pays.
  - **Dictionnaire des chaînes** (`outils/rangement/dictionnaire.txt`, repris par `packages/sorting`, un test vérifie qu'ils sont identiques) : aux chaînes principales de la France, de la Belgique, de la Suisse et du Québec s'ajoutent celles de 15 pays : Royaume-Uni, Allemagne, Italie, Espagne, Portugal, Pays-Bas, Suède, Danemark, Norvège, Pologne, Grèce, Turquie, Brésil, États-Unis et Canada anglophone. Sur la vraie liste de test, rien ne change pour la France, la Belgique, la Suisse et l'international.
  - **Numéro dans le pays** : la numérotation officielle quand le pays en a une (TNT en France, Freeview au Royaume-Uni, TNT en Italie et au Portugal), sinon l'ordre habituel, la première chaîne publique d'abord (1 Das Erste en Allemagne, 1 La 1 en Espagne, 1 ABC aux États-Unis…). Il remplace le numéro TNT, réservé jusqu'ici à la France ; la colonne de la base garde son nom (`tnt_number`), sans changer de version.
  - Le Québec a sa propre numérotation (validée le 2026-12-16) : 1 ICI Radio-Canada Télé, 2 TVA, 3 Noovo, 4 Télé-Québec.
  - Chaque pays a ses chaînes payantes suggérées pour Mes chaînes (les 12 de la France, inchangées ; Sky au Royaume-Uni, en Allemagne et en Italie…).
  - **Pays de l'appareil** : il vient du réglage de langue et de région du système (le français au Canada donne le Québec). Au premier rangement, il est coché d'office avec International, et les autres pays de sa langue sont proposés juste après. Si la liste ne l'a pas, le premier pays de sa langue qu'elle contient est coché. Les exemples avant/après montrent d'abord ses chaînes.
  - **Mes chaînes** commence par les chaînes numérotées du pays de l'appareil (la TNT en France, sans changement) ; les ajouts suivent, à partir du numéro qui vient après la dernière.
  - Un pays sans numérotation prend celle du voisin de même langue (validé le 2026-12-16) : TNT pour la Belgique et la Suisse francophones, Allemagne pour la Suisse alémanique et l'Autriche, Italie pour la Suisse italienne, Pays-Bas pour la Belgique néerlandophone. À défaut, le premier pays numéroté parmi ceux affichés.
  - Sans aucune numérotation, Mes chaînes commence vide (validé le 2026-12-16) : l'écran propose les chaînes généralistes des pays affichés, numérotées à partir du 1.
- ⏳ (2026-12-21, à valider par le porteur du projet ; sans maquette, à sa demande) **Rangées de Films, de Séries et de l'accueil** : des rangées plus variées, tirées de ce que l'appareil garde déjà (aucune donnée nouvelle, la base ne change pas de version). Elles remplacent les rangées de Films et Séries de l'étape 3.
  - **Un titre dans une seule rangée** par page : la première où il tombe, de haut en bas. Sur l'accueil aussi, sauf « Reprendre la lecture » et « Ma liste », qui gardent tous leurs titres. Avant, une tendance, ou un film d'action et de science-fiction, revenait dans plusieurs rangées.
  - **Pas de version filmée en salle** (CAM, TS) dans les rangées, quand l'œuvre n'en a pas d'autre ; elle reste dans la grille du genre et sur sa fiche. Sur la liste de test, 2 des 20 derniers films des listes françaises l'étaient.
  - **« Nouveautés » des films** : seulement ceux sortis cette année ou les deux précédentes (date TMDB, sinon année du fournisseur) ; une année inconnue n'écarte pas. Le fournisseur ajoute aussi de vieux films : 4 de 2015-2016 parmi les 20 derniers des listes françaises et anglaises. Rien ne change pour les séries : une vieille série reçoit de nouveaux épisodes.
  - **Films** : Tendances, Nouveautés, Action, Les incontournables, Comédie, Cinéma français, Thriller, Pépites à découvrir, Science-fiction, Les années 80 (ou 90, ou 2000), Animation, Horreur, En 4K.
  - **Séries** : Tendances, Nouveautés, Drame, Les incontournables, Crime, Séries coréennes, Comédie, Anime, Science-fiction et fantastique, Séries françaises, Mystère, Pépites à découvrir.
  - Les genres gardent leur « Tout voir » ; les thèmes n'en ont pas.
  - **Les thèmes** :
    - « Les incontournables » : les mieux notés parmi les plus notés (2 000 votes au moins pour un film, 500 pour une série). Chaque jour, 20 tirés parmi les 96 premiers ;
    - « Pépites à découvrir » : note de 7 au moins, avec peu de votes (100 à 1 500 pour un film, 50 à 400 pour une série), sans documentaires, concerts ni émissions. Tirées chaque jour de la même façon ;
    - « Cinéma français », « Séries françaises », « Séries coréennes » : d'après la langue d'origine TMDB, les plus populaires d'abord. « Anime » : les séries d'animation en japonais ;
    - « Les années 80 », « 90 », « 2000 » : une décennie par jour, les plus populaires d'abord ;
    - « En 4K » : les films qui ont une version 4K, les plus populaires d'abord. Pas pour les séries : 34 séries en 4K sur 6 562 dans les listes françaises de la liste de test ;
    - un thème ne s'affiche qu'avec 10 titres au moins ;
    - un thème ne regarde que les 2 000 premières œuvres de son ordre. Sur le PC, avec 160 000 films inventés, un thème se lit en 2 à 19 ms, comme une rangée de genre (10 ms).
  - **À mesurer sur la box** : le temps d'affichage des pages Films (13 rangées au lieu de 6) et Séries (12 au lieu de 5). Les rangées sont lues par la base, sur son propre fil : la fluidité ne devrait pas changer.
  - Gardées pour plus tard : les genres rangés selon les goûts du profil, « Nouveaux épisodes » des séries suivies, « Films de Noël », les sagas.
- ⏳ (2026-12-21, à valider par le porteur du projet ; sans maquette) **Accueil : En direct, « Parce que vous avez regardé… », thème du jour, bandeau complet** :
  - **Ordre des rangées** : À la une ce soir, Reprendre la lecture, En direct, Parce que vous avez regardé…, Nouveautés films, Nouveautés séries, Ma liste, Séries à dévorer, thème du jour.
  - **« En direct »** : les chaînes que le profil a regardées dernièrement (12 au plus, comme « Récentes »), sinon les 20 premières de « Mes chaînes ».
    - Une carte montre l'image du programme en cours (fond sombre quand le guide n'en donne pas), le logo de la chaîne et l'avancement du programme. C'est la carte des titres, sans nouvelle valeur visuelle.
    - Le bandeau : le titre du programme, la chaîne et l'horaire, le résumé, « Il reste 15 min ».
    - OK lance la chaîne, et on zappe dans la liste d'où vient la rangée (Récentes ou Mes chaînes). Retour mène au guide, comme depuis la recherche.
    - Comme le direct, la rangée n'existe qu'avec un abonnement ajouté par identifiants.
  - **« Parce que vous avez regardé *titre* »** : les titres du catalogue que TMDB recommande après le dernier titre regardé, film ou série, dans les langues affichées, sans les titres regardés dernièrement.
    - Il en faut 5. Sinon, la rangée suit le titre regardé juste avant, parmi les 5 derniers ; sinon, elle ne s'affiche pas.
    - La fiche d'une série n'a toujours pas de « Titres similaires ».
  - **Thème du jour**, en bas : un thème de Films et Séries, un autre chaque jour, un film puis une série. Dans l'ordre : Les incontournables (films), Séries coréennes, Pépites à découvrir (films), Anime, Les années 80, 90 ou 2000, Les incontournables (séries), Cinéma français, Pépites à découvrir (séries), En 4K, Séries françaises. Quand celui du jour a moins de 10 titres, c'est le suivant.
  - **Bandeau complet tout de suite**, sur l'accueil, Films et Séries : quand la sélection s'arrête sur une carte, l'appli demande la fiche TMDB des cartes voisines (gauche, droite, dessus, dessous). Arrivé sur l'une d'elles, le bandeau s'affiche d'un coup, logo, durée et genres compris. Cela fait jusqu'à 4 fiches de plus par arrêt ; une fiche déjà gardée est relue dans la base, sans réseau.
  - **Logos des cartes** ✅ (2027-01-02, choisi par le porteur du projet ; remplace « une carte ne montre le logo que si la fiche est déjà gardée ») : toutes les cartes à l'écran montrent le logo de leur titre, et plus seulement celles où l'on est déjà passé.
    - Quand la télécommande s'arrête, l'appli demande les fiches qui manquent, une à la fois : d'abord la rangée sélectionnée, puis celle du dessous. Elle s'interrompt dès qu'on bouge, et attend la fin de l'ouverture.
    - Une carte montre son logo dès que la fiche est gardée, et garde son nom jusqu'à ce que l'image soit là.
    - Une longue réponse de TMDB est décodée hors du fil de l'interface.
    - Un titre sans logo, ou dont le logo est trop sombre, garde son nom.
  - **À mesurer sur la box** :
    - l'ouverture à froid jusqu'à l'accueil complet (budget 3 s), avec trois rangées de plus ;
    - la fluidité dans les rangées : une fiche demandée en avance est décodée sur le fil de l'interface.
  - Écarté par le porteur du projet (2026-12-21) : les touches Menu et Lecture sur les cartes. La fiche de la box (point 8) cite une touche Menu, mais elle vient d'un fichier générique du système : la télécommande n'en a probablement pas.
- ✅ (2026-12-22, demandé par le porteur du projet) **Guide TV : trouver une chaîne sans fouiller, et ne plus perdre sa place** :
  - **Recherche** : une loupe, première de la rangée du guide, ouvre la recherche de l'appli.
  - **Ouverture** : le guide s'ouvre sur la dernière chaîne regardée, dans la liste d'où elle a été lancée (déjà décidé au point 6). Après un zapping, il revient sur la chaîne qu'on regarde, et non sur celle du départ.
  - **Image du programme** : en grand derrière le guide quand le guide TV en fournit une ; sinon, le logo de la chaîne, comme avant.
  - **Retour** : depuis la grille, il revient à maintenant, puis à la rangée des genres, puis au menu.
  - **Place gardée** : chaque liste se retrouve là où on l'a laissée quand on change de genre.
  - ⏳ Détails à valider :
    - une seule recherche, celle de l'appli, au lieu de la recherche propre au guide de la maquette. Ouverte depuis le guide, elle repart de zéro, montre les chaînes, les programmes et les pays avant les films et les séries, et Retour ramène au guide ;
    - « Récentes » repart toujours du haut : la dernière chaîne regardée y est la première. Une liste du fournisseur choisie dans son volet aussi ;
    - changer de pays oublie les places gardées ;
    - une chaîne retirée de sa liste est cherchée dans Mes chaînes, puis dans son genre au retour d'une lecture ;
    - une image de moins de 640 px de large, ou presque aussi haute que large, n'est pas agrandie : le logo reste ;
    - l'image ne bouge pas (pas de lent zoom), car la grille défile par-dessus ;
    - l'association avec TMDB pour les programmes sans image (proposition du point 6) n'est pas faite.
  - **À mesurer sur la box** : la fluidité du guide avec les images en grand. L'image et ses voiles sont assemblés une seule fois, et elle attend que la sélection s'arrête (0,3 s).

**Poste de développement** (PC Windows du porteur du projet) : SDK Flutter, SDK Android en ligne de commande (sans Android Studio) et JDK 21 portable, installés dans un dossier d'outils local. Le `JAVA_HOME` du poste, utilisé par d'autres projets, n'est pas modifié : Flutter reçoit son JDK par `flutter config --jdk-dir`. Le poste n'a pas les droits d'administrateur : Visual Studio (charge « Développement Desktop en C++ ») et le mode développeur de Windows, nécessaires pour compiler la version Windows, n'y sont pas installables. La version Windows est donc compilée par GitHub Actions et seulement lancée sur le PC ; le développement courant se fait sur la box, avec le rechargement à chaud par le réseau.

---

## 9. Architecture et qualité du code — ✅ Décidé (2026-12-08)

Objectif fixé par le porteur du projet (2026-12-08) : un code de niveau industriel, prêt pour la production, que n'importe quel développeur peut reprendre. La qualité repose sur des vérifications automatiques plutôt que sur des règles écrites ; `CLAUDE.md` n'en garde que le résumé. Les applis d'essai de l'étape 0 (`essais/`), jetables, sont retirées du dépôt ✅ (2026-12-27, validé par le porteur du projet) : leurs résultats sont au point 8, et leur code reste dans l'historique git (commit `160b0f4`).

**Langue du code**
- Anglais pour le code, les commentaires, les noms de fichiers, les messages de commit et la documentation technique du dépôt (README, CONTRIBUTING) : projet open source international.
  - ✅ (2026-12-14, choix du porteur du projet) **README** : une bannière aux couleurs et à la typographie de l'appli, puis de vraies captures de l'appli sur la box, en français, avec son abonnement, et une image animée de l'accueil. Les affiches et les images TMDB qui y paraissent sont admises, par exception à la règle qui garde les images TMDB hors du dépôt (celles des maquettes restent exclues). Avant de garder une capture : aucune adresse de serveur, aucun identifiant ni nom de fournisseur à l'écran ; la section « Abonnements » des paramètres montre l'adresse du serveur et n'est jamais capturée. Sources des images et fabrication dans `docs/readme/`.
- Français pour `DECISIONS.md` et les échanges avec le porteur du projet. L'appli reste en français et en anglais.

**Versions de référence** (relevées le 2026-12-08)
- Flutter 3.50 (stable) et Dart 3.14. La version de Flutter est fixée dans le dépôt, la même sur le poste et dans la compilation automatique ; on la monte volontairement, une version à la fois, avec toutes les vérifications.
- Android 7.0 (API 24) au minimum : c'est le plancher de Flutter et du stockage chiffré. Cela tranche la « version minimale d'Android à fixer » du point 1 ; seules les très anciennes Fire TV (Fire OS 5) sont exclues.

**Organisation du code** : un seul dépôt, découpé en modules indépendants (espace de travail Dart : une seule liste de dépendances pour tous)
- `app/` : l'appli Flutter (écrans, navigation, traductions, assemblage des modules).
- `packages/` :
  - `core` (Dart pur) : modèles (chaîne, film, série, épisode, profil, abonnement), interfaces des dépôts et des services, erreurs prévues, journal avec masquage, horloge ;
  - `sources` (Dart pur) : Xtream Codes, M3U, XMLTV ;
  - `sorting` (Dart pur) : rangement des chaînes, titres propres et badges ; portage du prototype `outils/rangement/` ;
    - ✅ (2026-12-09, validé par le porteur du projet) La base iptv-org est **intégrée à l'appli**, réduite aux champs utiles (3 Mo, 0,5 Mo une fois compressée), et mise à jour avec elle : le rangement marche hors ligne et ne dépend d'aucun serveur extérieur.
  - `metadata` (Dart pur) : TMDB, derrière l'interface définie dans `core` ;
  - `database` : base locale et recherche ;
  - `player` : interface du lecteur ; ExoPlayer sur Android, par un module natif en Kotlin, et media_kit sur Windows et macOS ;
  - `design_system` : les composants de la planche, avec leurs valeurs (couleurs, tailles, arrondis, durées).
- ✅ (2026-12-09, validé par le porteur du projet) Les paquets s'appellent `screen_one_<module>` (`screen_one_core`, `screen_one_sources`…), pour ne jamais entrer en conflit avec un paquet de pub.dev du même nom.
- Sens des dépendances : `core` ne dépend de rien ; les autres modules dépendent de `core` et pas les uns des autres (toute exception est notée ici) ; seule `app` les assemble. Les modules en Dart pur n'importent pas Flutter : ils se testent vite et sans écran.
- Dans `app/`, un dossier par partie de l'appli (premier lancement, accueil, films et séries, direct, recherche, lecteur, profils, paramètres), chacun en trois étages : `ui` (écrans et éléments), `state` (état de l'écran), `data` (accès aux dépôts). Un écran ne parle jamais directement au réseau ni à la base.
- Le travail lourd (import, rangement, guide TV, recherche) tourne hors du fil de l'interface, pour garder 60 images/s.

**Briques retenues** (état vérifié sur pub.dev et GitHub le 2026-12-08)
- **État des écrans et assemblage : Riverpod 3** (`flutter_riverpod`, avec son générateur et `riverpod_lint`). Un seul outil pour fournir les services aux écrans et les mettre à jour quand une donnée change ; facile à tester, chaque service se remplace par une doublure. Risques : un auteur principal et une API qui change souvent (3.0 en 2025, 4.0 annoncée) ; les assistants de code écrivent volontiers l'ancienne API 2.x, d'où une règle dans `CLAUDE.md`.
- **Navigation : go_router**, tenu par l'équipe Flutter. Il garde l'état de chaque rubrique du menu (`StatefulShellRoute`). Déclaré « complet » : corrections seulement, mais une version majeure tous les 3 à 9 mois. Le focus à la télécommande reste géré par Flutter lui-même (Focus, Shortcuts, Actions).
- **Modèles immuables et lecture du JSON : freezed et json_serializable** (Google). Standard de fait. Risque : freezed a changé de version majeure deux fois en 18 mois et a le même auteur que Riverpod.
- **Base locale : drift sur sqlite3**. SQLite récent fourni avec l'appli, en 32 et 64 bits et sur Windows, avec la recherche plein texte FTS5 (accents ignorés, recherche par trigrammes). Tourne dans son propre fil d'exécution.
  - Au démarrage, l'appli vérifie la version de SQLite et la présence de FTS5 : Dart peut se replier en silence sur le SQLite du système.
  - La tolérance aux fautes de frappe se construit au-dessus (trigrammes) : FTS5 ne la fait pas seul.
  - Risque : un auteur principal, soutenu par des sponsors. `sqlite3_flutter_libs` est en fin de vie : ne pas l'ajouter.
- **Identifiants chiffrés : flutter_secure_storage 11** (clé dans le Keystore d'Android, gestionnaire d'identifiants de Windows). Seule option sérieuse, activement entretenue.
  - Le Keystore échoue sur certaines box Android TV : l'appli propose alors de ressaisir l'abonnement au lieu de planter. Sauvegarde Android désactivée (`allowBackup=false`).
  - La version Windows demande les bibliothèques ATL de Visual Studio : à vérifier dans la compilation automatique.
- ✅ (2026-12-27, validé par le porteur du projet) **Chiffrement du compte : `cryptography`** 2.9 (Apache-2.0, Dart pur, 32 bits, sans services Google ; dernière version en novembre 2025). Le compte est dans son propre module, `packages/account`, derrière une interface de `core` : aucune bibliothèque de Google, l'appli parle à Firebase par ses services REST.
  - Le mot de passe passe par Argon2id (64 Mo, 3 passes), puis donne deux clés : celle que Firebase reçoit à la place du mot de passe, et celle qui ferme la clé de l'abonnement (AES-256-GCM). Vérifié contre une autre implémentation, celle que le site utiliserait.
  - La box ne fait jamais ce calcul : sur une TV, le mot de passe se tape sur le téléphone.
  - Le mot de passe a 10 caractères au moins.
- **Réseau : dio** (5.11.1 au moins, qui corrige une fuite de mémoire sur les gros téléchargements). User-Agent propre à chaque source, redirections, réception en flux, annulation (zapping rapide), bascule vers les adresses de secours ; HTTP non chiffré permis.
- **Guide TV : xml 7**, lu au fil de l'eau.
- **Images : outils de Flutter** (décodage à la taille d'affichage) **et petit cache disque maison**, plafonné, indexé dans la base. ✅ (2026-12-10, validé par le porteur du projet) Plafond du cache disque : **200 Mo** ; les images vues le moins récemment s'effacent d'abord. `cached_network_image` est écarté : deux ans sans version jusqu'en 2026, et il embarque un second moteur SQLite.
- **Serveur local du QR code : shelf** (équipe Dart). Le QR code est calculé par le paquet `qr` et dessiné dans `design_system` (`qr_flutter` est en sommeil depuis 2024).
- ✅ (2026-12-10, validé par le porteur du projet) **Dossier de l'appli : path_provider** (équipe Flutter, licence BSD, 32 bits, sans services Google). Il donne le dossier privé de l'appli, où sont la base et, plus tard, le cache des images. Il était déjà présent par `flutter_secure_storage`.
- **Traductions : gen-l10n**, l'outil officiel de Flutter (fichiers ARB). Une clé absente est une erreur de compilation ; une traduction manquante bloque la compilation automatique.
- **Journal : logging** (équipe Dart). Tout message passe par le masquage de `core`.
- **Rapports de plantage** (étape 5) : `sentry_flutter`, démarré seulement après consentement ; URL et identifiants retirés avant l'envoi. Serveur à choisir à l'étape 5 (GlitchTip, libre, est compatible).
- **Lecteur** (choisi à l'étape 0, 2026-12-08) :
  - Android : **ExoPlayer** (`androidx.media3`). Licence Apache 2.0, entretenu par Google dans AndroidX, sans services Google, fonctionne en 32 bits. Il est intégré par un module natif maison dans `packages/player`.
  - Windows : **media_kit**.
    - ✅ (2026-12-09, validé par le porteur du projet) **Moteur libmpv récent, à la place de celui fourni par media_kit.** Celui de `media_kit_libs_windows_video` date du 2023-09-24 et son dépôt de compilation est archivé depuis octobre 2024 : trop vieux pour lire des flux venus d'internet. L'appli embarque à la place la version LGPL de **mpv-winbuild** (zhongfly), compilée chaque jour : mpv sans ses parties GPL, FFmpeg sans `--enable-gpl` et sans partie « non libre ». L'ensemble est sous LGPL v3, compatible avec MPL-2.0 tant que la DLL reste séparée et remplaçable.
    - Version fixée et vérifiée par son empreinte SHA-256 (`app/windows/libmpv.cmake`) ; on ne la change que volontairement, par une pull request. mpv-winbuild ne garde ses versions qu'environ un mois : l'archive retenue est copiée dans une « release » du dépôt `screen-one`, où la compilation la prend.
    - Première version : `20261209-git-afd386480c`, en x86_64 de base (sans exiger AVX2). La DLL pèse 103 Mo : cela compte pour la version Windows, pas pour l'APK.
    - L'appli parle à mpv directement, jamais par le `open` de media_kit : il écrit les adresses des flux, donc les identifiants, dans un fichier temporaire.
    - Licences (fait le 2026-12-21) : la notice de libmpv (`third_party/libmpv/windows.md` : ses parties, leurs licences, où trouver leur code source, et une offre écrite de l'envoyer) et le texte de chaque licence (`third_party/licenses/`) sont installés dans `licenses/`, à côté de `screen_one.exe`, comme le demande la LGPL.
    - Certificats HTTPS (vérifié le 2026-12-21) : `tls-verify=yes`, avec le magasin de certificats de Windows. Un essai de la compilation automatique ouvre des adresses au certificat invalide et attend un refus (`app/integration_test/player_test.dart`).
    - À revoir : la bibliothèque d'affichage ANGLE fournie par media_kit (2021 ; elle ne lit que les dessins de l'appli, pas les flux).
  - macOS : **media_kit** aussi. ⏳ (2026-12-21, proposé au porteur du projet ; la pull request qui ajoute la version macOS l'applique)
    - **Moteur libmpv récent**, pour la même raison que sous Windows : celui de `media_kit_libs_macos_video` (pub.dev, libmpv-darwin-build v0.6.0) est mpv 0.36 avec FFmpeg 6.0, de 2023. L'appli prend la version LGPL de **MPVKit** 1.1.1 (github.com/mpvkit/MPVKit, publiée le 2026-12-14) : mpv 0.42.0 et FFmpeg 9.1, sans parties GPL.
    - MPVKit ne fournit que des bibliothèques statiques. `third_party/media_kit_libs_macos_video`, un paquet du même nom que celui de pub.dev (c'est ce nom que `media_kit_video` cherche), télécharge ses parties, vérifie chacune par son SHA-256 (`libmpv.lock`) et les assemble en une seule bibliothèque dynamique, `Mpv.framework`, pour les puces Apple et Intel. Elle reste un fichier séparé et remplaçable, comme le demande la LGPL. Sa notice (`third_party/libmpv/macos.md`) et les textes des licences sont dedans.
    - Certificats HTTPS : FFmpeg y passe par GnuTLS, qui ne lit pas le magasin de certificats de macOS. Le lecteur donne donc `tls-verify=yes` et `tls-ca-file=/etc/ssl/cert.pem`, la liste des autorités de macOS. Même essai que sous Windows.
    - Image : sur la puce graphique, par OpenGL, comme `media_kit_video` le fait. Sur un Mac sans OpenGL accéléré (une machine virtuelle, dont celle de la compilation automatique), `media_kit_video` arrête l'appli : le lecteur le vérifie avant et dessine alors l'image avec le processeur. La compilation automatique essaie donc ce second chemin ; le premier s'essaie sur un vrai Mac.
    - Identifiants : flutter_secure_storage, dans le trousseau de session, sans le « trousseau à protection des données », qui demanderait un profil de provisionnement. L'appli est isolée (« App Sandbox ») ; elle a le droit d'ouvrir des connexions et d'en recevoir (serveur du QR code).
    - ✅ (2026-12-26, validé par le porteur du projet) **Une seule entrée du trousseau par version.** Sans certificat Apple, macOS prend chaque version pour une autre appli, et demande le mot de passe du Mac pour chaque entrée faite par la précédente. L'appli garde donc tous ses secrets dans une seule entrée, lue une fois à l'ouverture. Après une mise à jour, la nouvelle version recopie celle de l'ancienne dans la sienne : macOS le demande à ce moment-là, puis plus jusqu'à la mise à jour suivante. Refuser vide tout, sans autre question, et l'abonnement est à ressaisir.
      - Une version ne peut pas toujours supprimer l'entrée d'une autre (macOS 15 le refuse), mais elle peut en remplacer le contenu sans question, sauf par un contenu vide : il reste une entrée sans secret (`{}`) par ancienne version.
      - Écarté : un fichier chiffré hors du trousseau, dont la clé serait rangée à côté. La signature avec un Developer ID (point 2) supprimera cette demande.
  - Mise en couches sur Android : l'activité dessine Flutter sur une surface transparente, au-dessus de la surface vidéo. Pas de « platform view ».
- Aucune dépendance aux services Google : les Fire TV n'en ont pas.
- ✅ (2026-12-09, validé par le porteur du projet) **Pas de Material** : depuis Flutter 3.50, les composants Material sont un paquet à part (`material_ui`). Le design de l'appli est entièrement sur mesure (`design_system`) : l'appli s'appuie sur les briques de base de Flutter (`WidgetsApp`) et n'ajoute pas ce paquet.
- ✅ (2026-12-14, validé par le porteur du projet) **Site de téléchargement** (`site/`, à part de l'appli) : **React** et TypeScript, compilés par **Vite** (licences MIT) ; défilement fluide par **Lenis** (MIT), hors du salon en 3D ; polices Inter et Inter Tight hébergées avec le site par **Fontsource** (OFL-1.1). Pas de bibliothèque d'animation : les mouvements sont écrits à la main. Toutes ses dépendances, outils compris, sont comparées à la liste autorisée par `npm run licenses`, qui admet aussi ISC (une variante courte de MIT).
  - ✅ (2026-12-27, validé par le porteur du projet) Le salon en 3D est dessiné par **Three.js** (MIT, avec ses types `@types/three`, MIT), chargé à part, après la page. Sa lumière est calculée d'avance dans Blender ; seule celle de la TV est calculée en direct. Le rendu baisse de lui-même en finesse si l'appareil peine. Les modèles et les matières viennent de Poly Haven (CC0) ; les scripts qui fabriquent la pièce sont dans `design/living-room/`.

**Écartés**
- Bloc : beaucoup plus de code pour le même résultat, et son analyse ne tourne qu'en ligne de commande.
- auto_route : signes d'abandon (presque aucune correction en 2026).
- isar (abandonné), ObjectBox (cœur fermé), sqflite (le SQLite du système est trop ancien pour la recherche par trigrammes, au moins jusqu'à Android 13).
- cronet_http (services Google), custom_lint (archivé en mars 2026, remplacé par le nouveau système d'extensions de l'analyseur).

**Performance : fluide sur le plus d'appareils possible** (2026-12-08, demande du porteur du projet)
- Priorité au même rang que le design : une appli premium qui rame n'est pas premium. L'objectif est la fluidité sur le plus d'appareils possible, pas seulement sur la box de référence, qui est un appareil de milieu de gamme (2 Go, puce de 2024).
- Un seul appareil d'essai, la box de référence : le porteur du projet ne souhaite pas d'appareil « plancher » plus faible (2026-12-08). Pour viser quand même les appareils plus modestes :
  - la box doit tenir les budgets avec de la marge, et pas seulement de justesse ;
  - le niveau d'effets allégé est lui aussi mesuré sur la box ;
  - la bêta de l'étape 5 (dont les 12 testeurs exigés par Google Play pour un compte personnel) sert à vérifier sur d'autres appareils.
- Effets adaptés à l'appareil : au démarrage, l'appli évalue l'appareil (mémoire, processeur graphique) et choisit un niveau d'effets, complet ou allégé (verre opaque au lieu du flou, transitions plus simples, images plus petites). La navigation reste fluide à tous les niveaux ; seuls les effets décoratifs s'allègent. C'est la suite logique du « repli opaque sur la box » de la planche des composants.
- **Bascule automatique** ✅ (2026-12-08, validée par le porteur du projet) : l'appli surveille sa propre fluidité pendant l'utilisation. Si elle voit trop d'images en retard sur un appareil, elle passe d'elle-même au niveau d'effets allégé, sans rien demander à l'utilisateur, et garde ce niveau sur cet appareil. C'est le filet de sécurité pour les appareils qui n'auront jamais été essayés.
- **Tous les appareils** ✅ (2026-12-08, rappel du porteur du projet) : la box n'est qu'un repère pour mesurer. L'appli vise tous les appareils pris en charge, des clés d'entrée de gamme aux téléviseurs haut de gamme et aux PC Windows. Aucune optimisation ne dépend du modèle de la box (sa puce, son processeur graphique, la définition de son écran).
  - Sur Android, Flutter dessine de trois façons selon l'appareil : Vulkan (c'est le cas de la box), OpenGL ES (appareils sans Vulkan fiable) et l'ancien moteur Skia (Android 7 à 9, dont les Fire TV sous Fire OS 7). Les budgets valent pour les trois.
- **Budgets** ✅ (2026-12-08, validés par le porteur du projet), mesurés en mode profil sur la box de référence (résultats de l'étape 0, point 8). Ils sont vérifiés sur la box avant chaque sortie, avec de la marge ; un dépassement est un défaut bloquant, comme un plantage. Seule exception, acceptée par le porteur du projet le 2026-12-14 : la fluidité des rangées de l'accueil (point 8, étape 3, passe d'essais sur la box).
  - Fluidité à la télécommande, à tous les niveaux d'effets : 60 images/s, au plus 1 image sur 100 en retard, mesurée à l'écran (une image affichée 33 ms ou plus après la précédente pendant un mouvement ; point 8, « Essais de la nuit »). Mesuré avec le fond préparé : 3 à 6 sur 1 000, quel que soit le niveau d'effets ou le moteur de dessin.
  - Fluidité pendant un travail lourd (import, rangement, guide TV) : la même. Mesuré : aucune image en retard pendant l'import.
  - Ouverture à froid : 1,5 s jusqu'au premier affichage ; 3 s jusqu'à l'accueil complet, avec ses images. Mesuré : 0,9 s jusqu'au premier affichage ; 1,5 s jusqu'à l'accueil complet (appli d'essai de l'étape 0).
  - Mémoire de l'appli hors lecture vidéo : 350 Mo au plus, dont 50 Mo au plus pour les images gardées en mémoire. Mesuré : 283 Mo. Pendant la lecture : budget fixé en écrivant le lecteur.
  - Recherche : résultats en moins de 50 ms par touche. Mesuré : 2 à 13 ms dès 3 lettres ; à 2 lettres, jusqu'à 290 ms, cas à traiter à part (par exemple sans classement).
  - Import de la liste de test, téléchargement non compris : 45 s au plus. Mesuré : 24 s.
  - Taille : APK 32 bits de 35 Mo au plus ; base de 80 Mo au plus pour la liste de test, hors guide TV. Mesuré : 28 Mo (appli d'essai), 53 Mo.
- **Fond préparé** ✅ (2026-12-08, validé par le porteur du projet) : sur l'accueil, et partout où un grand fond change, le fond et ses voiles sont assemblés une seule fois en une image. Quand on fait défiler vite, le fond attend qu'on s'arrête (0,3 s) avant de changer. Le même principe vaut pour tout ce qui ne bouge pas : préparé une fois, pas recalculé à chaque image. Sur le fond préparé, les effets complets (flou du verre en direct, ombres) tiennent le budget (essais de la nuit, point 8).
- **Verre préparé** ✅ (2026-12-09, choix du porteur du projet) : le verre dépoli ne floute plus l'écran à chaque image. Le fond des écrans est flouté une seule fois, chaque fois qu'il change, en une petite image (au quart de sa taille, ce que le flou rend invisible) ; chaque verre en montre la partie qui se trouve sous lui. Ce qui est posé entre le fond et le verre (rangées, textes) n'apparaît pas dans le flou.
  - Pourquoi : sur la box, le flou en direct coûtait une image en retard à presque chaque appui de la télécommande, même réduit au minimum, car c'est la lecture de l'écran sous le verre qui coûte, pas le flou. Les essais de la nuit (point 8) appuyaient en continu, ce qui cachait ce coût.
  - Mesuré sur la box (squelette de l'appli, menu en verre affiché, appuis espacés de 0,6 s) : 9,2 % d'images en retard avec le flou en direct, 0,13 % avec le verre préparé, autant que sans verre. En ouvrant et fermant le menu : 1,5 % avant, 0,06 % après. Ouverture à froid 0,9 s, mémoire 94 Mo.
- Règles de code (reprises dans `CLAUDE.md`) :
  - mesurer en mode profil, sur l'appareil, jamais en mode debug ni sur le PC ;
  - listes et grilles construites au fur et à mesure de l'affichage ; seul ce qui change se redessine ;
  - images décodées à leur taille d'affichage, cache en mémoire plafonné ;
  - travail lourd hors du fil de l'interface ;
  - chaque effet coûteux (flou, ombre, transparences superposées, animation continue) a sa version allégée ;
  - toute nouvelle dépendance ou fonctionnalité est jugée aussi sur son coût en mémoire et en fluidité.

**Vérifications automatiques**
- Mise en forme `dart format` ; analyse stricte avec `very_good_analysis` (règles figées par version, montée volontaire) et `riverpod_lint`. Zéro avertissement, informations comprises.
- Tests :
  - logique (`core`, `sources`, `sorting`, `metadata`, `database`) : tests unitaires, au moins 90 % des lignes couvertes ; le rangement est comparé au prototype Python (point 8) ;
  - composants : chaque état de la planche (repos, sélection…) a une image de référence, produite et comparée uniquement sous Linux dans GitHub (`alchemist`), avec les vraies polices intégrées au dépôt ; jamais d'image de référence produite sous Windows, dont le rendu diffère ;
  - écrans : parcours à la télécommande simulés (flèches, OK, retour) ;
  - parcours complets : `integration_test` sur un émulateur Android TV dans GitHub (64 bits seulement) ; la version 32 bits se vérifie sur la box avant chaque sortie ;
  - doublures de test : `mocktail`.
- Compilation automatique (GitHub Actions) à chaque pull request : mise en forme, analyse, tests et couverture, images de référence, licences de toutes les dépendances (indirectes comprises) comparées à une liste autorisée (MIT, ISC, BSD, Apache-2.0, MPL-2.0, Zlib, OFL pour les polices…), APK `armeabi-v7a` et `arm64-v8a`, versions Windows et macOS (chacune lit les vidéos d'essai publiques), site de téléchargement (analyse, compilation, licences). Si un point échoue, la modification n'entre pas.
  - ✅ (2026-12-26) Les vérifications et les compilations tournent en même temps ; un seul résultat les résume, `CI passed`.
  - ✅ (2026-12-26) Une pull request qui ne touche que la documentation, les maquettes ou le site ne compile pas l'appli.
  - ✅ (2026-12-26) `main` ne revérifie pas des fichiers strictement identiques à ceux d'une pull request déjà au vert, sauf si les caches ou la compilation automatique changent.
  - ✅ (2026-12-26) Un seul Mac par exécution : GitHub en manque souvent, et en attendre un deuxième coûte plus de temps qu'il n'en fait gagner.
- Contrôle des fuites (`outils/check_secrets.py`) lancé automatiquement avant chaque commit, sur le poste : le `.env` n'existe que là.
- Fluidité : chaque écran est mesuré en mode profil sur la box (voir « Performance » ci-dessus).
- Pour Claude : mise en forme et analyse lancées automatiquement après chaque fichier modifié.

**Façon de travailler (git)**
- Branche `main` protégée : chaque changement passe par une branche et une pull request, avec la compilation automatique au vert (`CI passed`). Le porteur du projet peut passer outre, par exemple quand GitHub n'a pas de Mac libre.
- Messages de commit en anglais au format Conventional Commits (`feat:`, `fix:`…) ; versions numérotées selon SemVer ; journal des changements tiré des commits.
- Chaque pull request est relue (revue de code par Claude) ; la fusion reste décidée par le porteur du projet.

**Règles que les outils ne vérifient pas** (reprises dans `CLAUDE.md`)
- Aucun texte affiché écrit en dur : tout passe par les traductions, le français et l'anglais ajoutés ensemble.
- Aucune valeur visuelle en dur : couleurs, tailles, arrondis et durées viennent de `design_system`.
- Aucune URL de flux, aucun identifiant ni nom de serveur dans un journal, un message d'erreur ou un rapport de plantage.
- Les erreurs prévues sont des types (abonnement expiré, serveur injoignable…) qui mènent aux écrans « Quand ça ne va pas » ; aucune erreur avalée en silence.
- L'heure est fournie par une horloge remplaçable, pour des tests reproductibles.
- Toute nouvelle dépendance se justifie (entretenue, licence compatible, 32 bits, sans services Google) et se note ici.
- Riverpod 3 uniquement : pas d'ancienne API (`StateNotifier`, `StateProvider`, `ChangeNotifierProvider`).
