# Prototype du rangement automatique des chaînes

Il range une vraie liste Xtream Codes comme le fera l'appli à l'import : pays ou région, genre et sous-groupe, versions regroupées, matchs lus dans les noms, TNT numérotée. Il sert à régler l'algorithme sur des données réelles avant de l'écrire en Dart dans l'appli. Les choix qu'il applique sont décrits dans `DECISIONS.md`, partie 6 : « Vérification sur la vraie liste de test », « Prototype du rangement » et « Parti pris : l'appli range ».

Python 3.10 ou plus, sans dépendance.

## Fichiers

- `telecharger_catalogue.py` télécharge le catalogue de l'abonnement de test.
  - Métadonnées seulement : jamais de flux, car l'abonnement n'autorise qu'une connexion.
  - Les identifiants sont lus dans `.env` (`IPTV_URL`, `IPTV_USER`, `IPTV_PASS`) et jamais affichés.
- `rangement.py` est le prototype.
- `dictionnaire.txt` est le dictionnaire maison des chaînes principales (nom officiel, genre, numéro TNT). Son format est décrit en tête du fichier.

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

## Limites connues

- C'est un prototype : constantes en dur dans `rangement.py`.
  - Jour de lecture : `TODAY`.
  - Fuseaux : `LOCAL_UTC`, `SERVER_UTC`, `US_UTC`.
  - Pays détaillés : `DETAILED`.
- Le dictionnaire ne couvre que la France, la Belgique, la Suisse et le Québec.
- La correspondance entre catégories et pays est réglée sur un seul fournisseur. Elle sera à vérifier sur d'autres listes.
