// Essais de l'étape 0 sur la box, enchaînés automatiquement :
//   1. import du catalogue complet dans SQLite, avec la fluidité de l'interface pendant l'import ;
//   2. recherche et parcours des listes dans la base ;
//   3. écran inspiré de l'accueil, parcouru comme à la télécommande, en effets complets puis allégés ;
//   4. petit serveur local du QR code, appelé depuis le PC.
// Aucun identifiant ni aucune adresse de flux : le catalogue déposé par adb ne contient que des métadonnées.
// L'essai ne démarre que si le fichier « go » est présent (sans lui, l'appli sert à mesurer son propre lancement).
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:qr/qr.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;

import 'accueil.dart';
import 'catalogue.dart';

final debutProcessus = DateTime.now();
File? resultats;

void journal(String type, Map<String, Object?> d) {
  final ligne = jsonEncode({'evt': type, 'heure': DateTime.now().toIso8601String(), ...d});
  print('ESSAI_JSON $ligne');
  try {
    resultats?.writeAsStringSync('$ligne\n', mode: FileMode.append, flush: true);
  } catch (_) {}
}

/// Mémoire du processus (Mo) : résidente et pic, lues dans /proc/self/status.
(int, int) memoire() {
  try {
    final s = File('/proc/self/status').readAsStringSync();
    int lire(String cle) => int.parse(RegExp('$cle:\\s+(\\d+)').firstMatch(s)!.group(1)!) ~/ 1024;
    return (lire('VmRSS'), lire('VmHWM'));
  } catch (_) {
    return (0, 0);
  }
}

/// Plus haute mémoire résidente pendant une période (relevé toutes les 200 ms).
class SuiviMemoire {
  Timer? _t;
  int max = 0, debut = 0;
  void demarrer() {
    debut = memoire().$1;
    max = debut;
    _t = Timer.periodic(const Duration(milliseconds: 200), (_) => max = math.max(max, memoire().$1));
  }

  Map<String, Object?> arreter() {
    _t?.cancel();
    return {'memoire_debut_mo': debut, 'memoire_max_mo': math.max(max, memoire().$1), 'memoire_fin_mo': memoire().$1};
  }
}

/// Temps de fabrication des images de l'interface pendant une période.
class Images {
  static final _lot = <FrameTiming>[];
  static bool _actif = false, _branche = false;
  static final _chrono = Stopwatch();

  static void ouvrir() {
    if (!_branche) {
      SchedulerBinding.instance.addTimingsCallback((t) {
        if (_actif) _lot.addAll(t);
      });
      _branche = true;
    }
    _lot.clear();
    _actif = true;
    _chrono
      ..reset()
      ..start();
  }

  static Map<String, Object?> fermer() {
    _actif = false;
    final l = List<FrameTiming>.of(_lot);
    final s = _chrono.elapsedMilliseconds / 1000;
    if (l.isEmpty) return {'images': 0};
    List<double> trie(Duration Function(FrameTiming) f) => l.map((x) => f(x).inMicroseconds / 1000).toList()..sort();
    double q(List<double> v, double p) => v[math.min(v.length - 1, (p * v.length).floor())];
    final build = trie((x) => x.buildDuration), raster = trie((x) => x.rasterDuration);
    double arrondi(double v) => (v * 10).round() / 10;
    final lentes = l
        .where((x) => x.buildDuration.inMicroseconds > 16667 || x.rasterDuration.inMicroseconds > 16667)
        .length;
    return {
      'duree_s': arrondi(s),
      'images': l.length,
      'images_par_s': arrondi(l.length / s),
      'build_p50_ms': arrondi(q(build, .5)),
      'build_p90_ms': arrondi(q(build, .9)),
      'build_p99_ms': arrondi(q(build, .99)),
      'build_max_ms': arrondi(build.last),
      'raster_p50_ms': arrondi(q(raster, .5)),
      'raster_p90_ms': arrondi(q(raster, .9)),
      'raster_p99_ms': arrondi(q(raster, .99)),
      'raster_max_ms': arrondi(raster.last),
      'lentes': lentes,
      'lentes_pct': arrondi(lentes * 100 / l.length),
    };
  }
}

// Fonctions de premier niveau : une fonction créée dans un écran emporterait l'écran entier vers l'autre isolat.
Future<Map<String, Object?>> importerAPart(String dossier, String base) => Isolate.run(() => importer(dossier, base));
Future<Map<String, Object?>> rechercherAPart(String base) => Isolate.run(() => rechercher(base));

Future<void> attendre(double s) => Future<void>.delayed(Duration(milliseconds: (s * 1000).round()));

void main() {
  debutProcessus; // fixe l'heure de départ dès l'entrée dans main
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const EssaiApp());
}

class EssaiApp extends StatelessWidget {
  const EssaiApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(brightness: Brightness.dark, scaffoldBackgroundColor: const Color(0xFF050507)),
    home: const Pilote(),
  );
}

class Pilote extends StatefulWidget {
  const Pilote({super.key});
  @override
  State<Pilote> createState() => _PiloteState();
}

class _PiloteState extends State<Pilote> {
  String etat = 'En attente du fichier « go » (mesure du lancement seulement)';
  String? url; // adresse du serveur local, affichée en QR code
  final premier = FocusNode();
  ({bool complet, bool optimise, bool compose, List<File> fonds, List<File> affiches})? accueil;
  bool enCours = false;
  VoidCallback? fondPret;

  /// Ouverture à froid jusqu'à l'accueil complet : identifiants chiffrés, base, accueil composé avec ses images.
  /// L'âge du processus est lu dans /proc : il compte depuis la création du processus par Android.
  Future<void> essaiDemarrage(String dir) async {
    final r = <String, Object?>{'debut_dart_ms': await ageProcessusMs()};
    // Identifiants chiffrés (Keystore) : lus à chaque ouverture ; écrits au premier passage.
    const coffre = FlutterSecureStorage();
    var c = Stopwatch()..start();
    try {
      final lu = await coffre.read(key: 'essai');
      r['coffre_lecture_ms'] = c.elapsedMilliseconds;
      r['coffre_present'] = lu != null;
      r['coffre_exact'] = lu == 'valeur-essai';
      if (lu == null) {
        c = Stopwatch()..start();
        await coffre.write(key: 'essai', value: 'valeur-essai');
        r['coffre_ecriture_ms'] = c.elapsedMilliseconds;
      }
    } on Exception catch (e) {
      r['coffre_erreur'] = '$e';
    }
    r['coffre_fin_ms'] = await ageProcessusMs();
    final base = '${(await getApplicationSupportDirectory()).path}/catalogue.db';
    r.addAll(await premieresPagesAPart(base));
    r['base_fin_ms'] = await ageProcessusMs();
    List<File> jpg(String sous) =>
        Directory('$dir/images/$sous').listSync().whereType<File>().where((f) => f.path.endsWith('.jpg')).toList()
          ..sort((a, b) => a.path.compareTo(b.path));
    final pret = Completer<void>();
    fondPret = () {
      if (!pret.isCompleted) pret.complete();
    };
    setState(() {
      accueil = (complet: false, optimise: true, compose: true, fonds: jpg('fonds'), affiches: jpg('affiches'));
    });
    await pret.future.timeout(const Duration(seconds: 20));
    r['fond_pret_ms'] = await ageProcessusMs();
    // Les images des cartes visibles sont décodées quand plus aucune n'est en attente.
    final cache = PaintingBinding.instance.imageCache;
    final attente = Stopwatch()..start();
    while ((cache.pendingImageCount > 0 || cache.currentSize == 0) && attente.elapsedMilliseconds < 20000) {
      await WidgetsBinding.instance.endOfFrame;
      await attendre(0.016);
    }
    await WidgetsBinding.instance.endOfFrame;
    r['accueil_complet_ms'] = await ageProcessusMs();
    r['images_chargees'] = cache.currentSize;
    final (rss, _) = memoire();
    r['memoire_mo'] = rss;
    journal('DEMARRAGE', r);
  }

  @override
  void initState() {
    super.initState();
    SchedulerBinding.instance.addPostFrameCallback((_) {
      final ms = DateTime.now().difference(debutProcessus).inMilliseconds;
      demarrer(ms);
    });
  }

  Future<void> demarrer(int premiereImageMs) async {
    final dir = (await getExternalStorageDirectory())!.path;
    if (File('$dir/demarrage').existsSync()) {
      resultats = File('$dir/resultats.jsonl');
      await essaiDemarrage(dir);
      return;
    }
    if (!File('$dir/go').existsSync()) return;
    resultats = File('$dir/resultats.jsonl');
    final (rss, _) = memoire();
    journal('DEBUT', {
      'premiere_image_ms': premiereImageMs,
      'memoire_repos_mo': rss,
      'systeme': Platform.operatingSystemVersion,
    });
    try {
      await attendre(6);
      await essaiImport(dir);
      await essaiRecherche();
      await attendre(6);
      for (final (complet, optimise, compose) in [
        (true, false, false),
        (false, false, false),
        (false, true, true),
        (true, true, true),
      ]) {
        await essaiAccueil(dir, complet, optimise, compose);
      }
      await essaiServeur();
      journal('FIN', {});
    } catch (e, pile) {
      journal('ERREUR', {'etape': etat, 'texte': '$e', 'pile': '$pile'.split('\n').take(6).join(' | ')});
      journal('INTERROMPU', {});
    }
    setState(() => etat = 'Essais terminés : l’appli va se fermer');
    await attendre(3);
    await SystemNavigator.pop();
  }

  late String base;

  Future<void> essaiImport(String dir) async {
    setState(() => etat = 'Import du catalogue (fil séparé) — l’animation doit rester fluide');
    base = '${(await getApplicationSupportDirectory()).path}/catalogue.db';
    // Variables locales : la fonction envoyée à l'isolat ne doit rien capturer de l'écran.
    final dossier = '$dir/catalogue', b = base;
    await attendre(1);
    final mem = SuiviMemoire()..demarrer();
    Images.ouvrir();
    final r = await importerAPart(dossier, b);
    final ui = Images.fermer();
    journal('IMPORT', {...r, ...mem.arreter(), 'interface': ui});
  }

  Future<void> essaiRecherche() async {
    setState(() => etat = 'Recherche et parcours des listes');
    final mem = SuiviMemoire()..demarrer();
    final b = base;
    final r = await rechercherAPart(b);
    journal('RECHERCHE', {...r, ...mem.arreter()});
  }

  Future<void> essaiAccueil(String dir, bool complet, bool optimise, bool compose) async {
    List<File> jpg(String sous) =>
        Directory('$dir/images/$sous').listSync().whereType<File>().where((f) => f.path.endsWith('.jpg')).toList()
          ..sort((a, b) => a.path.compareTo(b.path));
    final niveau = complet
        ? (compose ? 'complet composé' : 'complet')
        : (compose ? 'composé' : (optimise ? 'optimisé' : 'allégé'));
    PaintingBinding.instance.imageCache
      ..clear()
      ..clearLiveImages()
      ..maximumSizeBytes = optimise ? 48 << 20 : 100 << 20;
    setState(() {
      etat = 'Accueil, effets : $niveau';
      accueil = (
        complet: complet,
        optimise: optimise,
        compose: compose,
        fonds: jpg('fonds'),
        affiches: jpg('affiches'),
      );
    });
    await attendre(2.5); // premières images décodées
    premier.requestFocus();
    await attendre(1);
    final mem = SuiviMemoire()..demarrer();
    Images.ouvrir();
    var appuis = 0;
    for (var tour = 0; tour < 2; tour++) {
      appuis += await parcourir(() => mounted);
      premier.requestFocus();
      await attendre(0.6);
    }
    final ui = Images.fermer();
    final cache = PaintingBinding.instance.imageCache;
    journal('ACCUEIL', {
      'niveau': niveau,
      'appuis': appuis,
      ...ui,
      ...mem.arreter(),
      'cache_images_mo': (cache.currentSizeBytes / 1e5).round() / 10,
      'cache_images_n': cache.currentSize,
    });
    setState(() => accueil = null);
    await attendre(6);
  }

  /// Serveur local du QR code : il attend qu'un autre appareil du réseau (ici le PC) ouvre la page puis envoie le
  /// formulaire. Les valeurs reçues ne sont pas journalisées, seulement les noms des champs.
  Future<void> essaiServeur() async {
    final adresses = await NetworkInterface.list(type: InternetAddressType.IPv4);
    final ip = adresses.expand((i) => i.addresses).firstWhere((a) => !a.isLoopback).address;
    final recu = Completer<Map<String, Object?>>();
    final chrono = Stopwatch()..start();
    int? pageMs;
    var requetes = 0;
    Future<Response> gerer(Request req) async {
      requetes++;
      if (req.method == 'GET' && req.url.path.isEmpty) {
        pageMs ??= chrono.elapsedMilliseconds;
        return Response.ok(page, headers: {'content-type': 'text/html; charset=utf-8'});
      }
      if (req.method == 'POST' && req.url.path == 'envoi') {
        final corps = await req.readAsString();
        if (!recu.isCompleted) {
          recu.complete({'champs': Uri.splitQueryString(corps).keys.toList(), 'octets': corps.length});
        }
        return Response.ok(
          'Reçu : vous pouvez revenir à la télévision.',
          headers: {'content-type': 'text/plain; charset=utf-8'},
        );
      }
      return Response.notFound('');
    }

    final serveur = await shelf_io.serve(gerer, InternetAddress.anyIPv4, 8642);
    setState(() {
      etat = 'Serveur local prêt : en attente du PC';
      url = 'http://$ip:${serveur.port}/';
    });
    journal('SERVEUR_PRET', {'adresse': ip, 'port': serveur.port});
    Map<String, Object?> r;
    try {
      r = await recu.future.timeout(const Duration(seconds: 120));
      r['recu'] = true;
    } on TimeoutException {
      r = {'recu': false};
    }
    await attendre(1);
    await serveur.close(force: true);
    journal('SERVEUR', {...r, 'page_ms': pageMs, 'envoi_ms': chrono.elapsedMilliseconds, 'requetes': requetes});
    setState(() => url = null);
  }

  @override
  Widget build(BuildContext context) {
    final a = accueil;
    if (a != null) {
      return Scaffold(
        body: Accueil(
          complet: a.complet,
          optimise: a.optimise,
          compose: a.compose,
          fonds: a.fonds,
          affiches: a.affiches,
          premier: premier,
          surFondPret: fondPret,
        ),
      );
    }
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.fromLTRB(60, 48, 60, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Essais de l’étape 0',
              style: TextStyle(fontSize: 28, color: champagne, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            Text(etat, style: const TextStyle(fontSize: 18, color: blanc)),
            const SizedBox(height: 28),
            if (url == null) const Anneau(),
            if (url != null)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    color: const Color(0xFFFFFFFF),
                    padding: const EdgeInsets.all(12),
                    child: SizedBox.square(dimension: 180, child: CustomPaint(painter: QrDessin(url!))),
                  ),
                  const SizedBox(width: 28),
                  Text(url!, style: const TextStyle(fontSize: 18, color: blanc)),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

/// Animation continue : elle doit rester fluide pendant que l'import tourne dans l'autre fil.
class Anneau extends StatefulWidget {
  const Anneau({super.key});
  @override
  State<Anneau> createState() => _AnneauState();
}

class _AnneauState extends State<Anneau> with SingleTickerProviderStateMixin {
  late final c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600))..repeat();
  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: c,
    builder: (_, _) => Row(
      children: [
        for (var i = 0; i < 12; i++)
          Container(
            width: 26,
            height: 26,
            margin: const EdgeInsets.only(right: 10),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: i == (c.value * 12).floor() ? champagne : const Color(0x26FFFFFF),
            ),
          ),
      ],
    ),
  );
}

/// QR code dessiné module par module (paquet qr), comme le fera design_system.
class QrDessin extends CustomPainter {
  QrDessin(this.texte) : image = QrImage(QrCode(payload: QrPayload.fromString(texte)));
  final String texte;
  final QrImage image;

  @override
  void paint(Canvas canvas, Size size) {
    final n = image.moduleCount;
    final m = size.width / n;
    final p = Paint()..color = const Color(0xFF000000);
    for (var y = 0; y < n; y++) {
      for (var x = 0; x < n; x++) {
        if (image.isDark(y, x)) canvas.drawRect(Rect.fromLTWH(x * m, y * m, m + 0.5, m + 0.5), p);
      }
    }
  }

  @override
  bool shouldRepaint(QrDessin old) => old.texte != texte;
}

const page = '''<!doctype html><html lang="fr"><meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Screen One — essai</title>
<body style="font-family:sans-serif;background:#050507;color:#f5f5f7;padding:24px">
<h1>Ajouter un abonnement</h1>
<form method="post" action="/envoi">
<p><label>Adresse du serveur<br><input name="serveur"></label></p>
<p><label>Nom d’utilisateur<br><input name="utilisateur"></label></p>
<p><label>Mot de passe<br><input name="motdepasse" type="password"></label></p>
<p><button>Envoyer à la télévision</button></p>
</form></body></html>''';

/// Âge du processus en millisecondes depuis sa création par Android (demandé au code Kotlin de l'appli).
Future<int> ageProcessusMs() async => (await const MethodChannel('essai/age').invokeMethod<int>('age'))!;

Future<Map<String, Object?>> premieresPagesAPart(String base) => Isolate.run(() => premieresPages(base));
