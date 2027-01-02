# Prototype du rangement automatique des chaînes

Il range une vraie liste Xtream Codes comme le fera l'appli à l'import : pays ou région, genre et sous-groupe, versions regroupées, matchs lus dans les noms, chaînes principales numérotées (la TNT en France). Il sert à régler l'algorithme sur des données réelles avant de l'écrire en Dart dans l'appli. Les choix qu'il applique sont décrits dans `DECISIONS.md`, partie 6 : « Vérification sur la vraie liste de test », « Prototype du rangement » et « Parti pris : l'appli range ».

Python 3.10 ou plus, sans dépendance.

## Fichiers

- `telecharger_catalogue.py` télécharge le catalogue de l'abonnement de test.
  - Métadonnées seulement : jamais de flux, car l'abonnement n'autorise qu'une connexion.
  - Les identifiants sont lus dans `.env` (`IPTV_URL`, `IPTV_USER`, `IPTV_PASS`) et jamais affichés.
- `rangement.py` est le prototype.
- `dictionnaire.txt` est le dictionnaire maison des chaînes principales (nom officiel, genre, numéro dans le pays : la TNT en France). Son format est décrit en tête du fichier. `packages/sorting` le reprend entrée par entrée : un test vérifie qu'ils sont identiques.

## Utilisation

Les données téléchargées et les sorties vont dans `donnees-locales/`, qui est exclu de git.

```sh
python -I outils/rangement/telecharger_catalogue.py .env donnees-locales/xc get_live_categories get_live_streams
# Base ouverte iptv-org (licence Unlicense) : https://iptv-org.github.io/api/channels.json → donnees-locales/iptv-org/channels.json
python -I outils/rangement/rangement.py donnees-locales/xc donnees-locales/iptv-org/channels.json \
    outils/rangement/dictionnaire.txt donnees-locales/catalog_reel.json donnees-locales/rapport_rangement.txt
```

- `catalog_reel.json` alimente les maquettes du direct et du guide TV. L'option `--riches <direct.json>` marque les chaînes qui ont des programmes réels dans la maquette.
- `rapport_rangement.txt` donne, pour chaque pays détaillé :
  - les chaînes restées dans « Autres » ;
  - les sous-groupes trouvés ;
  - les matchs lus ;
  - les chaînes du dictionnaire introuvables dans la liste.

## Vérification du portage en Dart

Le rangement de l'appli (`packages/sorting`) est le portage de ce prototype. Il est comparé au prototype de deux façons :
- sur une liste inventée (`packages/sorting/test/fixtures/sorting`), dans la compilation automatique ;
- sur la vraie liste, en local seulement.

Python 3.12, comme la compilation automatique.

```sh
# Ce que le prototype fait de la vraie liste
python -I packages/sorting/tool/prototype_dump.py donnees-locales/xc donnees-locales/sorting/prototype.json \
    donnees-locales/iptv-org/channels.json
# Comparaison avec le portage
cd packages/sorting
SORTING_LIST=../../donnees-locales/xc SORTING_REFERENCES=../../donnees-locales/iptv-org/channels.json \
    SORTING_PROTOTYPE=../../donnees-locales/sorting/prototype.json dart test test/prototype_test.dart
```

Après une modification du prototype ou de la liste inventée, il faut refaire le résultat attendu. La compilation automatique vérifie qu'il est à jour.

```sh
python -I packages/sorting/tool/prototype_dump.py packages/sorting/test/fixtures/sorting \
    packages/sorting/test/fixtures/sorting/prototype.json
```

Écarts voulus du portage :
- **Heure d'été américaine** : le portage lit les dates américaines (« Dec 7 7:00 PM ») à l'heure d'été quand elle s'applique. Le prototype les lit toujours à l'heure d'hiver.
- **Année des dates américaines** : le portage prend l'année la plus récente qui ne place pas le match à plus de deux mois. Le prototype prend toujours l'année en cours.
- **Accents** : le portage ne rend leurs accents aux mots français (Télé, Cinéma…) que dans les pays francophones.
- **Heure des matchs** : le portage la donne en UTC, d'après le décalage de l'horloge du serveur. Le prototype la donne en minutes depuis minuit, heure de Paris.

## Limites connues

- C'est un prototype : constantes en dur dans `rangement.py`.
  - Jour de lecture : `TODAY`.
  - Fuseaux : `LOCAL_UTC`, `SERVER_UTC`, `US_UTC`.
  - Pays détaillés : `DETAILED`.
- Le dictionnaire couvre la France, la Belgique, la Suisse, le Québec et 15 autres pays (voir sa partie « autres pays »). Les autres pays n'ont que les références d'iptv-org.
- Il ne lit que la forme d'un seul fournisseur (« EU | FRANCE SPORTS », « FR| TF1 »). Le portage en Dart garde ce résultat pour cette forme, et apprend celle des autres listes (`list_reading.dart` pour les chaînes, `title_reading.dart` pour les films et séries).
