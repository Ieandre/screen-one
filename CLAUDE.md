# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Le projet

Screen One : appli IPTV gratuite et open source (MPL-2.0). C'est un lecteur vide : aucun contenu n'est fourni, chaque utilisateur ajoute son propre abonnement. Elle est écrite en Flutter (Dart), pour Android TV / Google TV, Fire TV sous Fire OS, Windows et macOS, en français et en anglais.

**L'objectif est un code de niveau industriel, prêt pour la production**, que n'importe quel développeur peut reprendre.

**`DECISIONS.md` est la source de vérité.** Chaque choix (technique, produit, design, plan) y est noté avec son statut, ✅ décidé ou ⏳ en cours.
- Lis-le avant de proposer quoi que ce soit, et ne remets pas en cause un point ✅ sans raison nouvelle.
- Une décision n'y entre qu'une fois validée par le porteur du projet.
- Le fichier est en CRLF : fins de ligne à conserver. Fais une copie de sauvegarde avant de le modifier.

**Où en est le projet**
- Le design (point 6) et l'architecture (point 9) sont validés.
- L'étape 0 du plan est terminée (2026-12-09) : lecteur choisi (ExoPlayer sur Android, media_kit sur Windows), budgets fixés (`DECISIONS.md`, points 8 et 9).
- La suite se fait sans la box. Sa fiche détaillée (écran, son, décodeurs, télécommande, mémoire) est dans `donnees-locales/box/`, sur le poste.
- Les étapes 1 (socle) et 2 (le direct) sont dans `main` : espace de travail, modules, compilation automatique (`.github/workflows/ci.yml`), premier lancement, import, rangement, guide TV et lecture du direct. Les choix de l'étape 2 sont validés (`DECISIONS.md`, point 8).
- Les étapes 3 (films et séries) et 4 (profils, recherche, paramètres) sont construites, et leurs choix sont validés (2026-12-14, `DECISIONS.md`, point 8).
- La version 0.1.0 est publiée (2026-12-14). Le site de téléchargement est https://ieandre.github.io/screen-one/ (GitHub Pages, dossier `site/`) ; sur une TV, on tape le code `4682690` dans Downloader.
- Une version se publie en poussant une étiquette `vX.Y.Z` sur `main`, égale à la version de `app/pubspec.yaml` (`DECISIONS.md`, point 2). Sa note, en anglais, est dans `docs/releases/`.
- Chaque version publie trois fichiers : l'APK, le zip Windows et l'image disque macOS (ces deux-là non signés pour l'instant). La marche à suivre et les secrets de l'environnement `release` sont dans `docs/releases/README.md` (validé le 2026-12-22, `DECISIONS.md`, point 2).
- L'étape 5 (finition et sortie) a commencé : la mise à jour intégrée est validée (2026-12-15, `DECISIONS.md`, point 2) et publiée avec la version 0.1.2. Elle reste à essayer pour de vrai au passage à la 0.1.3, sur un appareil qui a la version du site. La taille de la base reste à trancher.
- Le dossier est un dépôt git relié au dépôt GitHub `screen-one`, **public** depuis le 2026-12-11 (créé privé le 2026-12-09). Tout ce qui est envoyé est visible de tous : le contrôle des fuites passe avant chaque commit.
- Nom technique de l'appli : `org.screenone.app` (définitif).
- Les applis d'essai de `essais/` sont jetables : les règles de code ci-dessous ne s'y appliquent pas.

## Règles strictes (le dépôt est public)

- **Secrets** : `.env` contient `TMDB_API_KEY`, `IPTV_URL`, `IPTV_USER` et `IPTV_PASS`.
  - Il n'est jamais versionné ni affiché.
  - L'URL, le nom du fournisseur et les identifiants n'apparaissent nulle part : ni dans un fichier versionné, ni dans `DECISIONS.md`, une maquette publiée, un journal ou la sortie d'une commande.
  - Ne jamais afficher `info.json` ni une URL de flux.
  - La clé qui signe les APK et son mot de passe ne sont jamais versionnés ni affichés. Ils sont sur le poste du porteur du projet, hors du dépôt, et sur GitHub dans l'environnement `release`, avec la clé TMDB des versions officielles.
  - Les noms réels de chaînes, de catégories et de matchs sont permis.
- **Contrôle avant toute publication** (maquette, commit) : `python -I outils/check_secrets.py .env <fichiers…>` doit répondre « aucune fuite ». Le script ne montre jamais les valeurs et sort en code 1 s'il trouve une fuite.
- **Source de test : métadonnées seulement.** N'ouvre jamais de flux : l'abonnement n'autorise qu'une connexion à la fois. C'est le porteur du projet qui lance la lecture sur sa box.
  - Seule exception, accordée pour les essais de l'étape 0 : l'appli d'essai, que tu lances sur sa box, ouvre elle-même les vidéos de la liste d'essai, une à la fois.
  - Ces essais ne se lancent que lorsqu'il a confirmé que l'abonnement est libre.
- **Jamais versionnés** (déjà exclus par `.gitignore`) :
  - les images TMDB (`design/**/images/`) ;
  - le catalogue téléchargé et tout ce qui en sort (`donnees-locales/`).
- **Git** : sur une branche de travail, commit, envoi et ouverture de la pull request se font sans demander (accord du porteur du projet, 2026-12-09), une fois toutes les vérifications passées. Jamais d'envoi direct sur `main`, jamais de fusion : c'est lui qui fusionne.

## Échanges

- Avec le porteur du projet : en français, en le tutoyant. L'interface de l'appli, elle, vouvoie.
- Le code, les commentaires, les noms de fichiers, les messages de commit, le README et le CONTRIBUTING sont en **anglais**. `DECISIONS.md` reste en français.
- Ne vérifie pas les maquettes en image (capture d'écran) sauf s'il le demande.

## Architecture (`DECISIONS.md`, point 9)

Le dépôt est un espace de travail Dart (pub workspace) : un seul `pubspec.lock` à la racine pour tous les modules.

- **`app/`** : l'appli Flutter. Elle contient les écrans, la navigation et les traductions, et c'est elle qui assemble les modules.
- **`packages/core`** (Dart pur) : modèles, interfaces des dépôts et des services, erreurs prévues, journal avec masquage, horloge.
- **`packages/sources`** (Dart pur) : Xtream Codes, M3U, XMLTV.
- **`packages/sorting`** (Dart pur) : rangement des chaînes, titres propres, badges. C'est le portage de `outils/rangement/`, vérifié contre le prototype Python.
- **`packages/metadata`** (Dart pur) : TMDB et les sous-titres en ligne (The Subtitle Database), derrière des interfaces de `core`.
- **`packages/database`** : base locale et recherche.
- **`packages/player`** : interface du lecteur ; ExoPlayer (Media3) sur Android, par un module natif en Kotlin, et media_kit sur Windows et macOS.
- **`packages/design_system`** : les composants de la planche, avec toutes les valeurs visuelles.

Les paquets s'appellent `screen_one_<module>` (`screen_one_core`…), pour ne jamais entrer en conflit avec un paquet de pub.dev. Les modules sont listés un par un dans le `pubspec.yaml` racine : avec un motif (`packages/*`), la couverture des tests échoue sous Windows.

**Sens des dépendances**
- `core` ne dépend de rien.
- Les autres modules dépendent de `core`, jamais les uns des autres. Toute exception doit être notée au point 9.
- Seule `app` assemble les modules.
- Un module en Dart pur n'importe jamais Flutter.

**Dans `app/`**
- Un dossier par partie de l'appli : premier lancement, accueil, films et séries, direct, recherche, lecteur, profils, paramètres.
- Chaque dossier a trois étages : `ui`, `state`, `data`.
- Un écran ne parle jamais directement au réseau ni à la base.

## Bibliothèques retenues

| Besoin | Bibliothèque |
|---|---|
| État des écrans et assemblage | Riverpod 3, avec `riverpod_generator` et `riverpod_lint` |
| Navigation | go_router |
| Lecteur vidéo | ExoPlayer (Media3) sur Android, en mode tunnel ; media_kit sur Windows et macOS, avec un libmpv récent (`third_party/`) |
| Modèles et JSON | freezed, json_serializable |
| Base locale | drift sur `sqlite3` (FTS5) ; pas `sqlite3_flutter_libs`, en fin de vie |
| Identifiants chiffrés | flutter_secure_storage 11 |
| Réseau | dio, version 5.11.1 au moins |
| Guide TV | xml 7, lu au fil de l'eau |
| Serveur du QR code | shelf |
| QR code | paquet `qr`, dessiné dans `design_system` |
| Traductions | gen-l10n (fichiers ARB) |
| Journal | logging |
| Analyse du code | very_good_analysis |
| Tests | mocktail, alchemist, integration_test |

Riverpod : **API 3 uniquement**. Pas de `StateNotifier`, `StateProvider`, `ChangeNotifierProvider` ni d'import `legacy.dart`.

Images : décodées à la taille d'affichage avec les outils de Flutter, et un petit cache disque maison, plafonné. Pas de `cached_network_image`.

Toute nouvelle dépendance doit être entretenue, avoir une licence compatible avec MPL-2.0, fonctionner en 32 bits et ne pas utiliser les services Google, dont les Fire TV sont privées. Propose-la au porteur du projet et note-la au point 9 avant de l'ajouter.

## Règles de code que les outils ne vérifient pas

- **Textes** : aucun texte affiché n'est écrit en dur. Tout passe par les fichiers ARB, et on ajoute toujours le français et l'anglais ensemble.
- **Valeurs visuelles** : aucune couleur, taille, marge, arrondi ou durée en dur. Elles viennent de `design_system`.
- **Masquage** : aucune URL de flux, aucun identifiant ni nom de serveur dans un journal, un message d'erreur, une exception ou un rapport de plantage. Tout passe par le masquage de `core`.
- **Erreurs** :
  - les erreurs prévues sont des types scellés de `core` (abonnement expiré, serveur injoignable…), qui mènent aux écrans « Quand ça ne va pas » ;
  - aucun `catch` vide, aucune erreur avalée en silence ;
  - aucun code d'erreur montré à l'utilisateur.
- **Horloge** : l'heure vient de l'horloge de `core`, jamais de `DateTime.now()` dans la logique.
- **Interfaces** : le lecteur et les métadonnées restent derrière leurs interfaces, pour pouvoir changer de moteur ou de source sans toucher au reste.

## Performance : fluide sur le plus d'appareils possible

C'est une priorité au même rang que le design : une appli premium qui rame n'est pas premium. La box de référence est un appareil de milieu de gamme ; l'appli doit rester fluide sur des appareils bien plus faibles (1 Go de mémoire, puce ancienne). Voir `DECISIONS.md`, point 9, « Performance ».

- **Mesures** : toujours en mode profil, sur l'appareil. Jamais en mode debug ni sur le PC.
  - La fluidité se mesure à l'écran (`dumpsys SurfaceFlinger --timestats`), pas avec les temps de l'appli (`FrameTiming`), qui comptent l'attente de l'écran et exagèrent.
- **Tous les appareils** : la box n'est qu'un repère pour mesurer. Aucune optimisation ne dépend de son modèle (puce, processeur graphique, définition de l'écran). Sur Android, Flutter dessine avec Vulkan, OpenGL ES ou Skia (Android 7 à 9) selon l'appareil : les budgets valent pour les trois.
- **Budgets** (`DECISIONS.md`, point 9), mesurés sur la box. Les dépasser est un défaut bloquant, comme un plantage.
  - Fluidité à la télécommande, à tous les niveaux d'effets, et pendant un travail lourd : 60 images/s, au plus 1 image sur 100 en retard à l'écran.
  - Ouverture à froid : 1,5 s jusqu'au premier affichage, 3 s jusqu'à l'accueil complet.
  - Mémoire hors lecture : 350 Mo au plus, dont 50 Mo pour le cache d'images.
  - Recherche : moins de 50 ms par touche.
  - Import de la liste de test, sans le téléchargement : 45 s au plus.
  - Taille : APK 32 bits de 35 Mo au plus ; base de 80 Mo au plus, hors guide TV.
- **Marge** : la box est le seul appareil d'essai, il n'y aura pas d'appareil plus faible. Elle doit donc tenir les budgets avec de la marge, et pas de justesse, niveau d'effets allégé compris.
- **Construction des écrans** : les listes et les grilles se construisent au fur et à mesure de l'affichage, et seul ce qui change se redessine.
- **Images** : décodées à leur taille d'affichage, avec un cache en mémoire plafonné.
- **Fond préparé** : un grand fond et ses voiles sont assemblés une seule fois en une image. Quand on fait défiler vite, le fond attend qu'on s'arrête (0,3 s) avant de changer. Ce qui ne bouge pas se prépare une fois, au lieu d'être recalculé à chaque image.
- **Verre préparé** : jamais de `BackdropFilter` dans l'interface. Le verre montre le fond des écrans, flouté une seule fois par `GlassBackdrop` (`DECISIONS.md`, point 9). Sur la box, un flou en direct coûte une image en retard à presque chaque appui.
- **Travail lourd** : import, rangement, guide TV et recherche tournent hors du fil de l'interface.
  - La fonction confiée à `Isolate.run` est de premier niveau ou statique. Une fonction créée dans un écran emporte l'écran avec elle, et l'envoi vers l'autre fil échoue.
- **Niveaux d'effets** : l'appli choisit un niveau, complet ou allégé, selon l'appareil.
  - Chaque effet coûteux a sa version allégée : flou, ombre, transparences superposées, animation continue.
  - La navigation reste fluide à tous les niveaux.
  - Bascule automatique : l'appli surveille sa fluidité et passe d'elle-même au niveau allégé si elle voit trop d'images en retard, puis garde ce niveau sur l'appareil.
- **Nouveautés** : une nouvelle dépendance ou fonctionnalité se juge aussi sur son coût en mémoire et en fluidité.

## Contraintes de la box de référence

La box de référence est une Xiaomi TV Box S 3e génération. Ses limites s'appliquent à tout le code.
- **32 bits** : son système est uniquement en 32 bits (`armeabi-v7a`). Chaque bibliothèque native doit exister en 32 bits.
- **Mémoire** : 1,9 Go en tout, dont environ 860 Mo libres.
- **Android** : 7.0 (API 24) au minimum.
- **Catalogue** : il compte souvent des centaines de milliers de titres (la liste de test compte environ 160 000 films et 66 000 séries). Il est paginé dans SQLite et n'est jamais chargé entièrement en mémoire.
- **Navigation** : à la télécommande d'abord, avec une gestion explicite du focus (Focus, Shortcuts, Actions).
- **Identifiants** : chiffrés.
  - Si le Keystore échoue sur une box, l'appli propose de ressaisir l'abonnement au lieu de planter.
  - La sauvegarde Android est désactivée (`allowBackup=false`).
- **Données personnelles** : chaque donnée personnelle porte un identifiant stable et sa date de modification. Chaque source a son propre identifiant, indépendant de son URL.

## Tests et vérifications

**Couverture**
- La logique (`core`, `sources`, `sorting`, `metadata`, `database`) est couverte à au moins 90 %.
- Les parcours à la télécommande sont simulés avec `sendKeyEvent`.

**Images de référence des composants**
- Elles sont produites et comparées **uniquement sous Linux, dans GitHub Actions**.
- Ne lance jamais `--update-goldens` sur ce poste Windows : son rendu diffère.

**Version 32 bits**
- Les émulateurs de la compilation automatique sont en 64 bits.
- La version 32 bits se vérifie donc sur la box, avant chaque sortie.

**Compilation automatique**
- Elle vérifie à chaque pull request :
  - la mise en forme ;
  - l'analyse (zéro avertissement, informations comprises) ;
  - les tests et la couverture ;
  - les images de référence ;
  - les licences de toutes les dépendances, indirectes comprises ;
  - les APK `armeabi-v7a` et `arm64-v8a`, et les versions Windows et macOS, qui lisent chacune les vidéos d'essai publiques.
- Si une vérification échoue, la modification n'entre pas.

**Git**
- Branche `main` : on passe toujours par une branche et une pull request.
- Les commits sont en anglais, au format Conventional Commits (`feat:`, `fix:`…).
- C'est le porteur du projet qui décide de fusionner.

Avant de dire qu'une modification est finie, ces vérifications doivent passer (ce sont celles de la compilation automatique) :

```sh
flutter pub get                                              # à la racine : un seul pubspec.lock pour tout
dart format --output=none --set-exit-if-changed app packages tool
flutter analyze --fatal-infos                                # à la racine : analyse tout l'espace de travail
cd packages/core && dart test --coverage-path=coverage/lcov.info   # module en Dart pur
dart run tool/check_coverage.dart packages/core/coverage/lcov.info 90
cd app && flutter test                                       # appli et modules Flutter
dart run tool/check_licenses.dart                            # licences de toutes les dépendances
```

- Le contrôle des fuites tourne tout seul avant chaque commit (`.githooks/pre-commit`, activé par `git config core.hooksPath .githooks`).
- Les traductions sont générées par `flutter pub get` dans `app/lib/l10n/` et ne sont pas versionnées.
- Les modèles freezed (`*.freezed.dart`) sont générés par `dart run build_runner build -d`, lancé dans le module, et versionnés. La compilation automatique vérifie qu'ils sont à jour. La couverture ne les compte pas.
- Les données réelles (`donnees-locales/`) servent à vérifier le code en local, jamais dans un test versionné : les tests utilisent des données inventées.

## Design

- Les maquettes sont sur un canevas Design publié sur claude.ai (artifact `b6b9457f-9f97-4541-9535-3a4150a7c390`).
- Leurs sources sont dans `design/planche-nom-couleur/project/` : un fichier `.dc.html` par tableau, et `canvas.json` (pages, tableaux, modes d'emploi).
- **La planche des composants fait foi** (`Comp*.dc.html`, page « Composants ») : couleurs, typographie, tailles, arrondis, durées d'animation. En cas d'écart entre deux maquettes, c'est elle qui tranche. `design_system` la reproduit.
- Le style à respecter est décrit dans `DECISIONS.md`, point 6, « Langage visuel ».
- Sur Android, la vidéo a son propre plan sous l'interface Flutter : rien ne peut la flouter. Ce qui est posé sur la vidéo est en verre translucide sans flou.
- Pour publier une modification d'une maquette :
  1. relis la version en ligne (`get_artifact`, puis `list_files`) ;
  2. lance le contrôle des fuites ;
  3. publie avec `publish_files` en mode patch (`as` = `project/<fichier>`).

## Commandes (poste Windows, Git Bash)

**Les outils** sont dans `C:/Project-gitlab/tools/` : Flutter, le SDK Android en ligne de commande et un JDK 21 portable.
- Flutter reçoit son JDK par `flutter config --jdk-dir`. Ne modifie pas le `JAVA_HOME` du poste : d'autres projets l'utilisent.
- Le poste n'a pas les droits d'administrateur, donc la version Windows ne peut pas y être compilée. Elle l'est par GitHub Actions, comme la version macOS. Le développement courant se fait sur la box.

```sh
export PATH="/c/Project-gitlab/tools/flutter/bin:$PATH"
ADB=/c/Project-gitlab/tools/android-sdk/platform-tools/adb.exe

# Appli : APK 32 et 64 bits (Android TV), comme la compilation automatique
cd app && flutter build apk --release --split-per-abi --target-platform android-arm,android-arm64

# Essais de lecture de l'étape 0 : essais/lecture (media_kit), essais/lecture_fvp (fvp), essais/lecture_exo (ExoPlayer, retenu)
# Essais de fluidité, d'import, d'ouverture et du serveur du QR code : essais/etape0
cd essais/lecture && flutter analyze
flutter build apk --profile --target-platform android-arm   # APK 32 bits pour la box
"$ADB" connect <ip:port>                                     # box en débogage sans fil

# Prototype du rangement (Python 3.10+, sans dépendance) : voir outils/rangement/LISEZMOI.md
python -I outils/rangement/telecharger_catalogue.py .env donnees-locales/xc get_live_categories get_live_streams
python -I outils/rangement/rangement.py donnees-locales/xc donnees-locales/iptv-org/channels.json \
    outils/rangement/dictionnaire.txt donnees-locales/catalog_reel.json donnees-locales/rapport_rangement.txt
```

**Les applis d'essai ne contiennent aucun identifiant.**
- Elles lisent la source de test dans un `essai.json` déposé par adb dans leur dossier privé sur la box : `/sdcard/Android/data/<paquet>/files/`.
- La copie locale d'`essai.json` est effacée juste après le dépôt.
- Les mesures sont écrites dans `resultats.jsonl`, au même endroit.
