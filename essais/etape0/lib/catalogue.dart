// Essai de l'étape 0 : import du catalogue complet dans SQLite (FTS5), puis vitesse de recherche et de parcours.
//
// Tout tourne dans un isolat séparé (Isolate.run) : le fil de l'interface reste libre pendant l'import.
// Les fichiers JSON du catalogue sont lus au fil de l'eau : un seul titre à la fois est décodé, jamais le tableau entier.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:sqlite3/sqlite3.dart';

int? entier(Object? v) => switch (v) {
  int() => v,
  double() => v.toInt(),
  String() => int.tryParse(v.trim()),
  _ => null,
};

double? reel(Object? v) => switch (v) {
  num() => v.toDouble(),
  String() => double.tryParse(v.trim()),
  _ => null,
};

/// Lit un tableau JSON d'objets sans le charger en entier : chaque objet de premier niveau est découpé dans le flux
/// d'octets, décodé seul, puis passé à [traiter]. Rend le nombre d'octets lus.
int lireObjets(File f, void Function(Map<String, Object?>) traiter) {
  final decode = const Utf8Decoder(allowMalformed: true).fuse(const JsonDecoder());
  final raf = f.openSync();
  final bloc = Uint8List(1 << 18);
  final morceau = BytesBuilder();
  var profondeur = 0, total = 0;
  var chaine = false, echappe = false, enObjet = false;
  try {
    while (true) {
      final lu = raf.readIntoSync(bloc);
      if (lu <= 0) break;
      total += lu;
      var debut = 0;
      for (var i = 0; i < lu; i++) {
        final c = bloc[i];
        if (chaine) {
          if (echappe) {
            echappe = false;
          } else if (c == 0x5C) {
            echappe = true;
          } else if (c == 0x22) {
            chaine = false;
          }
          continue;
        }
        switch (c) {
          case 0x22:
            chaine = true;
          case 0x7B || 0x5B:
            profondeur++;
            if (profondeur == 2 && c == 0x7B) {
              enObjet = true;
              debut = i;
            }
          case 0x7D || 0x5D:
            if (profondeur == 2 && enObjet) {
              final Uint8List o;
              if (morceau.isEmpty) {
                o = Uint8List.sublistView(bloc, debut, i + 1);
              } else {
                morceau.add(Uint8List.sublistView(bloc, debut, i + 1));
                o = morceau.takeBytes();
              }
              final v = decode.convert(o);
              if (v is Map<String, Object?>) traiter(v);
              enObjet = false;
            }
            profondeur--;
        }
      }
      if (enObjet) morceau.add(Uint8List.sublistView(bloc, debut, lu));
    }
  } finally {
    raf.closeSync();
  }
  return total;
}

/// Importe le catalogue (direct, films, séries) dans une base neuve, puis construit l'index de recherche.
Map<String, Object?> importer(String dossier, String base) {
  for (final s in ['', '-wal', '-shm']) {
    final f = File('$base$s');
    if (f.existsSync()) f.deleteSync();
  }
  final total = Stopwatch()..start();
  final db = sqlite3.open(base);
  final r = <String, Object?>{};
  try {
    db
      ..execute('PRAGMA journal_mode=WAL')
      ..execute('PRAGMA synchronous=OFF')
      ..execute('PRAGMA temp_store=MEMORY')
      ..execute('PRAGMA cache_size=-8192')
      ..execute(
        'CREATE TABLE categories(type INTEGER NOT NULL, id TEXT NOT NULL, nom TEXT NOT NULL, '
        'PRIMARY KEY(type, id)) WITHOUT ROWID',
      )
      ..execute(
        'CREATE TABLE titres(id INTEGER PRIMARY KEY, type INTEGER NOT NULL, flux_id INTEGER NOT NULL, '
        'nom TEXT NOT NULL, categorie TEXT, ajout INTEGER, note REAL, image TEXT, ext TEXT)',
      );
    final cat = db.prepare('INSERT OR IGNORE INTO categories VALUES (?, ?, ?)');
    final ins = db.prepare(
      'INSERT INTO titres(type, flux_id, nom, categorie, ajout, note, image, ext) '
      'VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
    );
    for (final (type, nomType, flux, cats, champId, champAjout, champImage) in [
      (0, 'direct', 'get_live_streams.json', 'get_live_categories.json', 'stream_id', 'added', 'stream_icon'),
      (1, 'films', 'get_vod_streams.json', 'get_vod_categories.json', 'stream_id', 'added', 'stream_icon'),
      (2, 'series', 'get_series.json', 'get_series_categories.json', 'series_id', 'last_modified', 'cover'),
    ]) {
      final c = Stopwatch()..start();
      var n = 0, ignores = 0;
      db.execute('BEGIN');
      lireObjets(File('$dossier/$cats'), (o) => cat.execute([type, '${o['category_id']}', '${o['category_name']}']));
      final octets = lireObjets(File('$dossier/$flux'), (o) {
        final id = entier(o[champId]);
        final nom = o['name'];
        if (id == null || nom is! String) {
          ignores++;
          return;
        }
        final image = o[champImage], ext = o['container_extension'];
        ins.execute([
          type,
          id,
          nom,
          '${o['category_id']}',
          entier(o[champAjout]),
          reel(o['rating']),
          image is String && image.isNotEmpty ? image : null,
          ext is String ? ext : null,
        ]);
        if (++n % 5000 == 0) {
          db
            ..execute('COMMIT')
            ..execute('BEGIN');
        }
      });
      db.execute('COMMIT');
      r['${nomType}_titres'] = n;
      r['${nomType}_ignores'] = ignores;
      r['${nomType}_mo'] = (octets / 1e5).round() / 10;
      r['${nomType}_ms'] = c.elapsedMilliseconds;
    }
    cat.close();
    ins.close();

    var c = Stopwatch()..start();
    db
      ..execute(
        "CREATE VIRTUAL TABLE titres_fts USING fts5(nom, content='titres', content_rowid='id', "
        "tokenize='unicode61 remove_diacritics 2', prefix='2 3')",
      )
      ..execute("INSERT INTO titres_fts(titres_fts) VALUES('rebuild')");
    r['recherche_index_ms'] = c.elapsedMilliseconds;

    c = Stopwatch()..start();
    db
      ..execute('CREATE INDEX titres_categorie ON titres(type, categorie, ajout DESC)')
      ..execute('CREATE INDEX titres_recents ON titres(type, ajout DESC)')
      ..execute('ANALYZE')
      ..execute('PRAGMA wal_checkpoint(TRUNCATE)');
    r['index_parcours_ms'] = c.elapsedMilliseconds;
  } finally {
    db.close();
  }
  r['total_ms'] = total.elapsedMilliseconds;
  r['base_mo'] = (File(base).lengthSync() / 1e5).round() / 10;
  return r;
}

/// Expression FTS5 pour une saisie : chaque mot devient un préfixe ("the tal" → "the"* "tal"*).
String expression(String saisie) => saisie
    .toLowerCase()
    .split(RegExp(r'[^\p{L}\p{N}]+', unicode: true))
    .where((m) => m.isNotEmpty)
    .map((m) => '"$m"*')
    .join(' ');

/// Durée (ms, au dixième) d'une requête : première exécution, puis médiane de cinq.
(double, double, int) chronometrer(PreparedStatement st, List<Object?> params) {
  double une() {
    final c = Stopwatch()..start();
    st.select(params);
    return c.elapsedMicroseconds / 1000;
  }

  final n = st.select(params).length;
  final premiere = une();
  final v = [for (var i = 0; i < 5; i++) une()]..sort();
  double arrondi(double x) => (x * 10).round() / 10;
  return (arrondi(premiere), arrondi(v[2]), n);
}

/// Recherche (saisie lettre par lettre, puis requêtes variées) et parcours des listes (pages de 60 titres).
Map<String, Object?> rechercher(String base) {
  final db = sqlite3.open(base, mode: OpenMode.readOnly);
  final r = <String, Object?>{};
  try {
    final st = db.prepare(
      'SELECT t.id, t.type, t.nom FROM titres_fts JOIN titres t ON t.id = titres_fts.rowid '
      'WHERE titres_fts MATCH ? ORDER BY titres_fts.rank LIMIT 50',
    );
    final requetes = <Map<String, Object?>>[];
    for (final q in [
      'av', 'ave', 'aven', 'aveng', 'avenge', 'avenger', 'avengers', // saisie lettre par lettre
      'th', 'the tal', 'joyau', 'ete', 'spider man', 'star wars', 'la casa de', 'harry pot', 'tf1', 'zzzz',
    ]) {
      final (premiere, mediane, n) = chronometrer(st, [expression(q)]);
      requetes.add({'q': q, 'ms': mediane, 'premiere_ms': premiere, 'n': n});
    }
    st.close();
    r['requetes'] = requetes;

    final cMenu = Stopwatch()..start();
    final menu = db.select(
      'SELECT categorie, count(*) AS n FROM titres WHERE type = 1 GROUP BY categorie ORDER BY n DESC',
    );
    r['menu_categories_ms'] = cMenu.elapsedMilliseconds;
    r['categories_films'] = menu.length;
    final grande = menu.first['categorie'] as String;
    r['plus_grande_categorie_titres'] = menu.first['n'];
    final page = db.prepare(
      'SELECT id, nom, image FROM titres WHERE type = 1 AND categorie = ? '
      'ORDER BY ajout DESC LIMIT 60 OFFSET ?',
    );
    for (final offset in [0, 1200]) {
      final (premiere, mediane, n) = chronometrer(page, [grande, offset]);
      r['page_categorie_$offset'] = {'ms': mediane, 'premiere_ms': premiere, 'n': n};
    }
    page.close();
    final recents = db.prepare(
      'SELECT id, nom, image FROM titres WHERE type = 1 ORDER BY ajout DESC LIMIT 60 OFFSET ?',
    );
    for (final offset in [0, 6000]) {
      final (premiere, mediane, n) = chronometrer(recents, [offset]);
      r['page_recents_$offset'] = {'ms': mediane, 'premiere_ms': premiere, 'n': n};
    }
    recents.close();
  } finally {
    db.close();
  }
  return r;
}

/// Premières pages de l'accueil, lues à l'ouverture de l'appli : ouverture de la base, puis 20 titres par rangée.
Map<String, Object?> premieresPages(String base) {
  final c = Stopwatch()..start();
  final db = sqlite3.open(base, mode: OpenMode.readOnly);
  final r = <String, Object?>{'base_ouverture_ms': c.elapsedMicroseconds / 1000};
  for (final (nom, type) in [('films', 1), ('series', 2), ('direct', 0)]) {
    final d = Stopwatch()..start();
    final lignes = db.select('SELECT id, nom, image FROM titres WHERE type = ? ORDER BY ajout DESC LIMIT 20', [type]);
    r['page_${nom}_ms'] = d.elapsedMicroseconds / 1000;
    r['page_${nom}_n'] = lignes.length;
  }
  db.close();
  r['base_total_ms'] = c.elapsedMicroseconds / 1000;
  return r;
}
