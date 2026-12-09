// Essai de lecture (étape 0) : ExoPlayer (Jetpack Media3) sur la box, avec les mêmes flux et les mêmes mesures que les
// essais media_kit et fvp.
//
// La vidéo est affichée par une surface native placée sous l'interface Flutter (voir MainActivity.kt) ; Flutter ne
// dessine que l'interface, sur un fond transparent.
//
// La source de test (serveur, identifiants, liste d'entrées) est lue dans un fichier déposé par adb dans le
// dossier privé de l'appli sur la box : rien de tout cela n'est dans le code ni dans l'APK.
// Les journaux masquent le serveur et les identifiants avant d'écrire quoi que ce soit.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import 'auto.dart';

const champagne = Color(0xFFE3C07E);
const fond = Color(0xFF0E0D0B);

const canal = MethodChannel('essai/exo');
const flux = EventChannel('essai/exo/evenements');

/// Modes de sortie vidéo comparés par l'essai : (nom, description, tunnel).
const modes = [
  ('direct', 'surface vidéo à la résolution de la vidéo, sous l’interface (sans tunnel)', false),
  ('tunnel', 'surface vidéo + tunnel : la puce synchronise elle-même l’image et le son', true),
];

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const EssaiApp());
}

class Entree {
  Entree(this.titre, this.type, this.id, this.ext, this.note, [this.lien]);
  final String titre, type, ext, note;
  final int id;

  /// Adresse directe (vidéo d'essai publique) : remplace l'adresse construite à partir de la source.
  final String? lien;
  bool get direct => type == 'live';
  String get typeLisible => switch (type) {
    'live' => 'direct',
    'movie' => 'film',
    _ => 'épisode',
  };
}

class Source {
  Source(
    this.serveur,
    this.utilisateur,
    this.motDePasse,
    this.userAgent,
    this.entrees,
    this.auto, {
    this.frequence = false,
  });

  /// Essai de la fréquence de l'écran adaptée à la vidéo, à la place du scénario habituel.
  final bool frequence;
  final String serveur, utilisateur, motDePasse;
  final String? userAgent;
  final List<Entree> entrees;

  /// Essai automatique : l'appli lit elle-même toute la liste dans chaque mode, puis se ferme.
  final bool auto;

  String url(Entree e) => e.lien ?? '$serveur/${e.type}/$utilisateur/$motDePasse/${e.id}.${e.ext}';

  /// Retire serveur et identifiants d'un texte avant de le journaliser ou de l'afficher.
  String masque(String t) {
    var r = t;
    final hote = Uri.tryParse(serveur)?.host ?? '';
    for (final (s, m) in [(serveur, '<serveur>'), (hote, '<serveur>'), (utilisateur, '<u>'), (motDePasse, '<p>')]) {
      if (s.length >= 3) r = r.replaceAll(s, m);
    }
    return r;
  }

  static Future<(Source?, String)> charger() async {
    final dir = await getExternalStorageDirectory();
    final f = File('${dir?.path}/essai.json');
    if (!await f.exists()) return (null, f.path);
    final j = jsonDecode(await f.readAsString()) as Map<String, dynamic>;
    final entrees = [
      for (final e in j['entrees'] as List)
        Entree(
          e['titre'] as String,
          e['type'] as String,
          (e['id'] ?? 0) as int,
          (e['ext'] ?? '') as String,
          (e['note'] ?? '') as String,
          e['url'] as String?,
        ),
    ];
    var serveur = ((j['serveur'] ?? 'http://public') as String).trim();
    if (!serveur.startsWith('http')) serveur = 'http://$serveur';
    while (serveur.endsWith('/')) {
      serveur = serveur.substring(0, serveur.length - 1);
    }
    resultats = File('${dir?.path}/resultats.jsonl');
    return (
      Source(
        serveur,
        (j['utilisateur'] ?? '') as String,
        (j['motDePasse'] ?? '') as String,
        j['userAgent'] as String?,
        entrees,
        j['auto'] == true,
        frequence: j['frequence'] == true,
      ),
      f.path,
    );
  }
}

/// Mesures écrites aussi dans un fichier de la box (récupéré par adb), au cas où la liaison adb coupe pendant l'essai.
File? resultats;

void journal(String type, Map<String, Object?> d) {
  final ligne = jsonEncode({'evt': type, 'heure': DateTime.now().toIso8601String(), 'moteur': 'exoplayer', ...d});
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

bool estOk(KeyEvent k) =>
    k.logicalKey == LogicalKeyboardKey.select ||
    k.logicalKey == LogicalKeyboardKey.enter ||
    k.logicalKey == LogicalKeyboardKey.numpadEnter ||
    k.logicalKey == LogicalKeyboardKey.gameButtonA;

/// Nom lisible d'une fonction de transfert d'ExoPlayer (C.COLOR_TRANSFER_*).
String transfert(Object? t) => switch (t) {
  6 => 'HDR10 (PQ)',
  7 => 'HLG',
  3 => 'SDR',
  1 => 'linéaire',
  _ => '?',
};

String courtMime(Object? m) => '${m ?? ''}'.replaceFirst(RegExp(r'^(video|audio|application|text)/'), '');

class EssaiApp extends StatelessWidget {
  const EssaiApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(brightness: Brightness.dark, scaffoldBackgroundColor: fond),
    home: const Accueil(),
  );
}

class Accueil extends StatefulWidget {
  const Accueil({super.key});
  @override
  State<Accueil> createState() => _AccueilState();
}

class _AccueilState extends State<Accueil> {
  Source? source;
  String chemin = '';
  bool charge = false;
  int sel = 0;
  int mode = 0;
  String? etatAuto; // texte affiché pendant l'essai automatique
  final scroll = ScrollController();
  final focus = FocusNode();

  @override
  void initState() {
    super.initState();
    Source.charger().then((r) {
      final (src, ch) = r;
      setState(() {
        source = src;
        chemin = ch;
        charge = true;
      });
      if (src != null && src.auto) essaiAutomatique(src);
    });
  }

  /// Lit toute la liste dans chaque mode de sortie, puis ferme l'appli (l'abonnement est libéré).
  Future<void> essaiAutomatique(Source s) async {
    final ecran = await canal.invokeMethod<Object?>('ecran');
    try {
      journal('FICHE', {'fiche': await canal.invokeMethod<Object?>('fiche')});
    } on PlatformException catch (e) {
      journal('FICHE', {'erreur': '$e'});
    }
    journal('DEBUT', {
      'modes': modes.length,
      'entrees': s.entrees.length,
      'systeme': Platform.operatingSystemVersion,
      'ecran': ecran,
    });
    await attendre(3);
    for (var m = 0; m < modes.length; m++) {
      if (!mounted) return;
      setState(() {
        mode = m;
        etatAuto = 'Essai automatique : mode ${m + 1} sur ${modes.length}';
      });
      final fini = await Navigator.of(context).push<bool>(
        PageRouteBuilder(
          pageBuilder: (_, _, _) => Lecture(source: s, index: 0, mode: m, auto: true),
          transitionDuration: Duration.zero,
        ),
      );
      if (fini != true) {
        journal('INTERROMPU', {'mode': modes[m].$1});
        setState(() => etatAuto = 'Essai automatique interrompu');
        return;
      }
      await attendre(2); // le lecteur précédent est libéré
    }
    journal('FIN', {});
    setState(() => etatAuto = 'Essais terminés : l’appli va se fermer');
    await attendre(3);
    await SystemNavigator.pop();
  }

  void deplacer(int d) {
    final n = source?.entrees.length ?? 0;
    if (n == 0) return;
    setState(() => sel = (sel + d).clamp(0, n - 1));
    scroll.animateTo(
      (sel * 74.0 - 180).clamp(0, scroll.position.maxScrollExtent),
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOut,
    );
  }

  Future<void> lancer() async {
    final s = source;
    if (s == null) return;
    await Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (_, _, _) => Lecture(source: s, index: sel, mode: mode),
        transitionDuration: Duration.zero,
      ),
    );
    focus.requestFocus();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final s = source;
    final (rss, pic) = memoire();
    return Scaffold(
      body: Focus(
        focusNode: focus,
        autofocus: true,
        onKeyEvent: (_, k) {
          if (k is! KeyDownEvent && k is! KeyRepeatEvent) return KeyEventResult.ignored;
          if (k.logicalKey == LogicalKeyboardKey.arrowDown) deplacer(1);
          if (k.logicalKey == LogicalKeyboardKey.arrowUp) deplacer(-1);
          if (k is KeyDownEvent && k.logicalKey == LogicalKeyboardKey.arrowRight) {
            setState(() => mode = (mode + 1) % modes.length);
          }
          if (k is KeyDownEvent && k.logicalKey == LogicalKeyboardKey.arrowLeft) {
            setState(() => mode = (mode + modes.length - 1) % modes.length);
          }
          if (k is KeyDownEvent && estOk(k)) lancer();
          return KeyEventResult.handled;
        },
        child: Padding(
          padding: const EdgeInsets.fromLTRB(48, 32, 48, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Essai de lecture — ExoPlayer (Media3)',
                style: TextStyle(fontSize: 26, color: champagne, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 6),
              Text(
                'Mode de sortie (← →) : ${modes[mode].$2}',
                style: const TextStyle(fontSize: 18, color: Color(0xFFE8E4DC)),
              ),
              const SizedBox(height: 4),
              Text(
                'Mémoire de l’appli : $rss Mo (pic $pic Mo) · ↑↓ pour choisir, OK pour lire',
                style: const TextStyle(fontSize: 14, color: Color(0xFF9A948A)),
              ),
              if (etatAuto != null)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text(etatAuto!, style: const TextStyle(fontSize: 20, color: champagne)),
                ),
              const SizedBox(height: 18),
              if (!charge)
                const Text('Chargement…')
              else if (s == null)
                Text(
                  'Fichier de la source introuvable :\n$chemin\n\nIl est déposé par adb depuis le PC.',
                  style: const TextStyle(fontSize: 18),
                )
              else
                Expanded(
                  child: ListView.builder(
                    controller: scroll,
                    itemCount: s.entrees.length,
                    itemExtent: 74,
                    itemBuilder: (_, i) {
                      final e = s.entrees[i];
                      final actif = i == sel;
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        decoration: BoxDecoration(
                          color: actif ? const Color(0xFF2A2620) : const Color(0xFF17150F),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: actif ? champagne : const Color(0x00000000), width: 2),
                        ),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 90,
                              child: Text(
                                e.typeLisible,
                                style: TextStyle(fontSize: 14, color: actif ? champagne : const Color(0xFF9A948A)),
                              ),
                            ),
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    e.titre,
                                    style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w500),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  if (e.note.isNotEmpty)
                                    Text(
                                      e.note,
                                      style: const TextStyle(fontSize: 13, color: Color(0xFF9A948A)),
                                      maxLines: 1,
                                    ),
                                ],
                              ),
                            ),
                            Text('.${e.ext}', style: const TextStyle(fontSize: 13, color: Color(0xFF6E695F))),
                          ],
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class Lecture extends StatefulWidget {
  const Lecture({super.key, required this.source, required this.index, required this.mode, this.auto = false});
  final Source source;
  final int index;
  final int mode;
  final bool auto;
  @override
  State<Lecture> createState() => _LectureState();
}

class _LectureState extends State<Lecture> {
  int generation = 0; // change à chaque ouverture : les événements d'un lecteur précédent sont ignorés
  StreamSubscription<Object?>? abonnement;
  Timer? minuteur, toast;
  late int index = widget.index;
  final chrono = Stopwatch();

  // État reçu du lecteur natif (toutes les 100 ms).
  int pos = 0, tampon = 0, etatLecteur = 1, chutes = 0, duree = 0;
  bool enLecture = false;
  final depuisEtat = Stopwatch(); // temps écoulé depuis le dernier état reçu
  int get posEstimee => enLecture ? pos + depuisEtat.elapsedMilliseconds : pos;

  int? demarrage, premiereImage; // ms entre l'ouverture et la lecture qui avance / la première image affichée
  String? erreur;
  String decVideo = '', decAudio = '';
  Map<Object?, Object?> fmtVideo = {}, fmtAudio = {};
  List<Map<Object?, Object?>> pistesAudio = [], pistesTexte = [];

  Map<String, String> p = {};
  bool stats = true;
  int picSession = 0;
  int pisteAudio = 0;
  int pisteSt = -1; // -1 : sans sous-titres
  String sousTitre = '';
  double delaiSt = 0; // décalage des sous-titres (s), appliqué à l'affichage par Flutter
  final minuteursSt = <Timer>[];
  int cuesImages = 0; // sous-titres en image (PGS…), non affichés par cet essai
  String? message; // confirmation brève (avis noté…)
  bool question = false; // question « l'image était-elle fluide ? » affichée en quittant un film
  bool avisDonne = false;
  final extra = <String, Object?>{}; // mesures de l'essai automatique, ajoutées au bilan
  bool bilanFait = false;
  int bandeau = 0; // 0 : aucun, 1 : opaque, 2 : flou
  String etape = ''; // ce que fait l'essai automatique
  Map<String, int>? releveSt; // textes de sous-titres → position où ils apparaissent, pendant un relevé

  Source get s => widget.source;
  Entree get e => s.entrees[index];
  (String, String, bool) get m => modes[widget.mode];

  @override
  void initState() {
    super.initState();
    abonnement = flux.receiveBroadcastStream().listen(evenement);
    minuteur = Timer.periodic(const Duration(seconds: 1), (_) => releve());
    if (widget.auto) {
      scenario();
    } else {
      ouvrir(index);
    }
  }

  void evenement(Object? x) {
    if (x is! Map || x['gen'] != generation || !mounted) return;
    switch (x['t']) {
      case 'etat':
        pos = x['pos'] as int;
        tampon = x['tampon'] as int;
        etatLecteur = x['etat'] as int;
        enLecture = x['lecture'] as bool;
        chutes = x['chutes'] as int;
        duree = x['duree'] as int;
        depuisEtat
          ..reset()
          ..start();
      case 'demarrage':
        setState(() => demarrage = x['ms'] as int);
        journal('DEMARRAGE', {'titre': e.titre, 'mode': m.$1, 'ms': demarrage});
      case 'premiere_image':
        premiereImage = x['ms'] as int;
      case 'decodeur':
        final nom = '${x['nom']}';
        if (x['piste'] == 'video') {
          decVideo = nom;
        } else {
          decAudio = nom;
        }
        journal('DECODEUR', {'titre': e.titre, 'piste': x['piste'], 'detail': nom});
      case 'format':
        if (x['piste'] == 'video') {
          fmtVideo = x;
        } else {
          fmtAudio = x;
        }
      case 'pistes':
        pistesAudio = [for (final a in x['audio'] as List) (a as Map).cast()];
        pistesTexte = [for (final a in x['texte'] as List) (a as Map).cast()];
      case 'erreur':
        setState(() => erreur = s.masque('${x['code']} : ${x['message']}'));
        journal('ERREUR', {'titre': e.titre, 'texte': erreur});
      case 'cues':
        if (x['image'] == true) cuesImages++;
        recevoirSousTitre('${x['texte'] ?? ''}');
    }
  }

  /// Le décalage des sous-titres est appliqué par Flutter, qui les dessine lui-même.
  void recevoirSousTitre(String t) {
    if (delaiSt <= 0) {
      montrerSousTitre(t);
      return;
    }
    final g = generation;
    minuteursSt.add(
      Timer(Duration(milliseconds: (delaiSt * 1000).round()), () {
        if (mounted && g == generation) montrerSousTitre(t);
      }),
    );
  }

  void montrerSousTitre(String t) {
    final r = releveSt;
    if (r != null && t.isNotEmpty && !r.containsKey(t)) r[t] = posEstimee;
    setState(() => sousTitre = t);
  }

  /// Essai automatique dans le mode de sortie de cette page : chaque entrée de la liste, l'une après l'autre.
  /// Dans le premier mode, les films passent aussi par les sous-titres, un changement de piste audio et un saut.
  Future<void> scenario() async {
    const complet = true; // vidéos d'essai publiques : tout est vérifié dans les deux modes, y compris en tunnel
    var sousTitresTestes = false;
    for (var i = 0; i < s.entrees.length; i++) {
      if (!mounted) return;
      await ouvrir(i);
      etape = 'démarrage';
      if (!await attendreDemarrage()) {
        bilan();
        continue;
      }
      final surv = Surveillance(() => pos)..demarrer();
      etape = 'lecture';
      await attendre(e.direct ? 8 : 10);
      if (!mounted) return;
      if (s.frequence) {
        extra.addAll(await essaiFrequence());
        extra.addAll(surv.arreter());
        bilan();
        continue;
      }
      extra.addAll(await mesurerBandeau());
      if (complet && !e.direct && mounted) {
        if (!sousTitresTestes || e.lien != null) {
          final r = await essaiSousTitres(surv);
          extra.addAll(r);
          sousTitresTestes = ((r['st_textes_vus'] as int?) ?? 0) > 0;
        }
        extra.addAll(await essaiAudio());
        extra.addAll(await essaiSaut(surv));
      }
      if (!mounted) return;
      extra.addAll(surv.arreter());
      bilan();
    }
    if (mounted) Navigator.of(context).pop(true);
  }

  Future<bool> attendreDemarrage() async {
    final c = Stopwatch()..start();
    while (mounted && c.elapsed.inSeconds < 25) {
      if (demarrage != null) return true;
      if (erreur != null) return false;
      await attendre(0.1);
    }
    return false;
  }

  /// Attend que la lecture reparte après [base] (ms) ; rend le temps écoulé, ou null au bout de [secondes].
  Future<int?> attendreReprise(int base, double secondes) async {
    final c = Stopwatch()..start();
    final g = generation;
    while (mounted && g == generation && c.elapsedMilliseconds < secondes * 1000) {
      await attendre(0.04);
      if (enLecture && pos > base + 300) return c.elapsedMilliseconds;
    }
    return null;
  }

  /// Fluidité de l'interface par-dessus la vidéo : 4 s de bandeau opaque, puis 4 s de bandeau flou.
  Future<Map<String, Object?>> mesurerBandeau() async {
    final r = <String, Object?>{};
    for (final flou in [false, true]) {
      if (!mounted) return r;
      etape = flou ? 'bandeau flou' : 'bandeau opaque';
      Images.ouvrir();
      setState(() => bandeau = flou ? 2 : 1);
      await attendre(4);
      if (!mounted) return r;
      setState(() => bandeau = 0);
      await attendre(1.2); // les dernières mesures arrivent par lots
      Images.fermer().forEach((k, v) => r['${flou ? 'osd_flou' : 'osd_opaque'}_$k'] = v);
    }
    return r;
  }

  /// Fréquence de l'écran adaptée à la vidéo (film à 24 i/s -> écran à 24 Hz) : mode obtenu et lecture après le
  /// changement, puis retour au mode d'origine.
  Future<Map<String, Object?>> essaiFrequence() async {
    final f = fmtVideo['fps'];
    final ips = f is double && f > 0 ? f : (double.tryParse(e.note) ?? 0);
    etape = 'fréquence de l’écran';
    final avant = await canal.invokeMapMethod<String, Object?>('ecran');
    final r = await canal.invokeMapMethod<String, Object?>('frequence', {'ips': ips});
    final pos0 = pos;
    await attendre(10);
    final apres = await canal.invokeMapMethod<String, Object?>('ecran');
    final lit = enLecture && pos > pos0 + 4000;
    await canal.invokeMethod('frequence', {'ips': 0.0});
    await attendre(6);
    final retour = await canal.invokeMapMethod<String, Object?>('ecran');
    final res = <String, Object?>{
      'freq_video_ips': ips,
      'freq_choisi': r?['choisi'],
      'freq_preference': r?['preference'],
      'freq_avant_hz': avant?['hz'],
      'freq_apres_hz': apres?['hz'],
      'freq_lecture_continue': lit,
      'freq_retour_hz': retour?['hz'],
      'freq_erreur': erreur,
    };
    journal('FREQUENCE', {'titre': e.titre, 'mode': m.$1, ...res});
    return res;
  }

  /// Saut de 10 minutes : temps avant que la lecture avance de nouveau après le point d'arrivée (45 s au plus).
  Future<Map<String, Object?>> essaiSaut(Surveillance surv) async {
    var cible = pos + 600000;
    if (duree > 0 && cible > duree - 60000) {
      final reste = duree - pos;
      if (reste < 120000) return {'saut': 'film trop court'};
      cible = pos + reste ~/ 2;
    }
    final distance = ((cible - pos) / 60000).toStringAsFixed(1);
    etape = 'saut de 10 min';
    surv.pause = true;
    final c = Stopwatch()..start();
    await canal.invokeMethod('saut', {'ms': cible});
    final ms = await attendreReprise(cible, 45);
    final attente = c.elapsedMilliseconds;
    await attendre(1);
    surv.pause = false;
    journal('SAUT', {
      'titre': e.titre,
      'mode': m.$1,
      'ms': ms,
      'attente_ms': attente,
      'tampon_ms': tampon,
      'distance_min': distance,
    });
    return {'saut_ms': ms, 'saut_min': distance};
  }

  /// Passe à la deuxième piste audio, vérifie que la lecture continue, puis revient à la première.
  Future<Map<String, Object?>> essaiAudio() async {
    final n = pistesAudio.length;
    if (n < 2) return {'audio_pistes': n};
    etape = 'piste audio';
    final avant = pos;
    final r = await canal.invokeMapMethod<String, Object?>('audio', {'i': 1});
    await attendre(4);
    final choisie = pistesAudio.length > 1 && pistesAudio[1]['choisie'] == true;
    final ok = choisie && enLecture && pos > avant + 2000;
    final piste = pistesAudio.length > 1 ? pistesAudio[1] : <Object?, Object?>{};
    await canal.invokeMethod('audio', {'i': 0});
    await attendre(2);
    return {
      'audio_pistes': n,
      'audio_bascule': ok ? 'ok' : 'échec',
      'audio_bascule_codec': courtMime(piste['mime']),
      'audio_bascule_lisible': r?['lisible'],
    };
  }

  /// Relève, pendant [secondes], la position (ms) où chaque texte de sous-titre apparaît pour la première fois.
  Future<Map<String, int>> releverSousTitres(double secondes) async {
    releveSt = {};
    await attendre(secondes);
    final r = releveSt ?? {};
    releveSt = null;
    return r;
  }

  /// Sous-titres : affichage, puis décalage de +0,5 s mesuré en rejouant le même passage.
  Future<Map<String, Object?>> essaiSousTitres(Surveillance surv) async {
    final n = pistesTexte.length;
    if (n == 0) return {'st_pistes': 0};
    var i = pistesTexte.indexWhere((x) => x['force'] != true);
    if (i < 0) i = 0;
    final piste = pistesTexte[i];
    etape = 'sous-titres';
    await canal.invokeMethod('texte', {'i': i});
    await attendre(1);
    final depart = pos;
    final avant = await releverSousTitres(20);
    etape = 'sous-titres décalés de 0,5 s';
    delaiSt = 0.5;
    surv.pause = true;
    await canal.invokeMethod('saut', {'ms': depart});
    final reprise = await attendreReprise(depart, 30);
    surv.pause = false;
    final apres = await releverSousTitres(20);
    delaiSt = 0;
    await canal.invokeMethod('texte', {'i': -1});
    if (mounted) setState(() => sousTitre = '');
    final (ecart, communs) = ecartMedian(avant, apres);
    return {
      'st_pistes': n,
      'st_piste': '${piste['langue']} ${courtMime(piste['codecs'] ?? piste['mime'])}',
      'st_textes_vus': avant.length,
      'st_images': cuesImages,
      'st_reprise_ms': reprise,
      'st_delai_lu': '0.5 (affiché par Flutter)',
      'st_ecart_mesure_ms': ecart,
      'st_textes_communs': communs,
    };
  }

  void releve() {
    final r = <String, String>{};
    if (fmtVideo.isNotEmpty) {
      r['decodeur'] = decVideo;
      r['codec'] = courtMime(fmtVideo['mime']);
      r['w'] = '${fmtVideo['w']}';
      r['h'] = '${fmtVideo['h']}';
      final fps = fmtVideo['fps'];
      r['fps'] = fps is double && fps > 0 ? fps.toStringAsFixed(2) : '';
      r['hdr'] = transfert(fmtVideo['transfert']);
      final debit = fmtVideo['debit'];
      r['debit_kbps'] = debit is int && debit > 0 ? '${debit ~/ 1000}' : '';
    }
    if (fmtAudio.isNotEmpty) {
      r['decodeur_audio'] = decAudio;
      r['audio'] = courtMime(fmtAudio['mime']);
      r['canaux'] = '${fmtAudio['canaux']}';
    }
    r['tampon_ms'] = '$tampon';
    r['chutes'] = '$chutes';
    r['statut'] =
        switch (etatLecteur) {
          1 => 'arrêt',
          2 => 'chargement',
          3 => 'prêt',
          4 => 'fin',
          _ => '?',
        } +
        (enLecture ? ', en lecture' : '');
    r['pistes_audio'] = pistesAudio
        .map(
          (x) =>
              '${x['langue'] ?? '?'} ${courtMime(x['codecs'] ?? x['mime'])}${x['lisible'] == true ? '' : ' (illisible)'}',
        )
        .join(' | ');
    r['sous_titres'] = pistesTexte
        .map(
          (x) => '${x['langue'] ?? '?'} ${courtMime(x['codecs'] ?? x['mime'])}${x['force'] == true ? ' (forcés)' : ''}',
        )
        .join(' | ');
    r['nb_audio'] = '${pistesAudio.length}';
    r['nb_st'] = '${pistesTexte.length}';
    final (rss, pic) = memoire();
    if (rss > picSession) picSession = rss;
    r['rss'] = '$rss';
    r['pic'] = '$pic';
    if (mounted) setState(() => p = r);
  }

  void bilan() {
    if (bilanFait || (!chrono.isRunning && demarrage == null && erreur == null)) return;
    bilanFait = true;
    journal('BILAN', {
      'auto': widget.auto,
      ...extra,
      'mode': m.$1,
      'titre': e.titre,
      'type': e.type,
      'id': e.id,
      'ext': e.ext,
      'demarrage_ms': demarrage,
      'premiere_image_ms': premiereImage,
      'duree_s': chrono.elapsed.inSeconds,
      'erreur': erreur,
      ...p,
      'pic_session_mo': picSession,
    });
  }

  Future<void> ouvrir(int i) async {
    bilan();
    bilanFait = false;
    extra.clear();
    final gen = ++generation;
    for (final t in minuteursSt) {
      t.cancel();
    }
    minuteursSt.clear();
    setState(() {
      index = i;
      pos = 0;
      tampon = 0;
      etatLecteur = 1;
      enLecture = false;
      chutes = 0;
      duree = 0;
      demarrage = null;
      premiereImage = null;
      erreur = null;
      decVideo = '';
      decAudio = '';
      fmtVideo = {};
      fmtAudio = {};
      pistesAudio = [];
      pistesTexte = [];
      p = {};
      picSession = 0;
      pisteAudio = 0;
      pisteSt = -1;
      sousTitre = '';
      delaiSt = 0;
      cuesImages = 0;
      avisDonne = false;
    });
    chrono
      ..reset()
      ..start();
    journal('OUVERTURE', {'titre': e.titre, 'type': e.type, 'id': e.id, 'mode': m.$1});
    await canal.invokeMethod('ouvrir', {
      'gen': gen,
      'url': s.url(e),
      'ua': s.userAgent,
      'tunnel': m.$3,
      'hls': e.ext == 'm3u8',
    });
  }

  /// Entrée voisine du même genre (direct ↔ direct, film ↔ film), pour mesurer le zapping.
  void zapper(int d) {
    final n = s.entrees.length;
    var j = index;
    for (var k = 0; k < n; k++) {
      j = (j + d) % n;
      if (j < 0) j += n;
      if (s.entrees[j].type == e.type) break;
    }
    if (j != index) ouvrir(j);
  }

  Future<void> pisteSuivante({required bool audio}) async {
    if (audio) {
      final n = pistesAudio.length;
      if (n < 2) return;
      pisteAudio = (pisteAudio + 1) % n;
      await canal.invokeMethod('audio', {'i': pisteAudio});
      afficher('Piste audio ${pisteAudio + 1} / $n');
    } else {
      final n = pistesTexte.length;
      if (n == 0) return;
      pisteSt = pisteSt + 1 >= n ? -1 : pisteSt + 1;
      await canal.invokeMethod('texte', {'i': pisteSt});
      setState(() => sousTitre = '');
      afficher(pisteSt < 0 ? 'Sans sous-titres' : 'Sous-titres ${pisteSt + 1} / $n');
    }
  }

  void afficher(String t) {
    toast?.cancel();
    setState(() => message = t);
    toast = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => message = null);
    });
  }

  void noter(String avis) {
    avisDonne = true;
    journal('AVIS', {'titre': e.titre, 'mode': m.$1, 'avis': avis, 'apres_s': chrono.elapsed.inSeconds});
    afficher('Noté : $avis');
  }

  @override
  void dispose() {
    bilan();
    minuteur?.cancel();
    toast?.cancel();
    for (final t in minuteursSt) {
      t.cancel();
    }
    abonnement?.cancel();
    generation++;
    canal.invokeMethod('liberer');
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lignes = <String>[
      '${e.titre}  ·  ${e.typeLisible}  ·  #${e.id}.${e.ext}',
      if (e.note.isNotEmpty) e.note,
      'Mode ${m.$1}  ·  décodeur : ${decVideo.isEmpty ? '—' : decVideo}',
      'Vidéo : ${p['codec'] ?? '—'}  ${(p['w'] ?? '').isEmpty ? '' : '${p['w']} × ${p['h']}'}  ${p['hdr'] ?? ''}  ·  ${p['fps'] ?? '—'} images/s  ·  images perdues : ${p['chutes'] ?? '—'}',
      'Démarrage : ${demarrage == null ? (erreur == null ? 'en cours…' : '—') : '$demarrage ms'}   ·   tampon : ${p['tampon_ms'] ?? '—'} ms   ·   débit : ${p['debit_kbps'] ?? '—'} kb/s',
      'Audio : ${p['audio'] ?? '—'} ${p['canaux'] ?? ''} canaux   ·   décodeur : ${decAudio.isEmpty ? '—' : decAudio}',
      'Pistes audio : ${p['pistes_audio'] ?? ''}',
      'Sous-titres : ${p['sous_titres'] ?? ''}',
      'État : ${p['statut'] ?? '—'}',
      'Mémoire : ${p['rss'] ?? '—'} Mo (pic de l’appli ${p['pic'] ?? '—'} Mo)',
      if (widget.auto) 'Essai automatique : entrée ${index + 1} sur ${s.entrees.length} · $etape',
      if (erreur != null) 'ERREUR : $erreur',
    ];
    final aide = widget.auto
        ? 'Essai automatique en cours · Retour : l’interrompre'
        : e.direct
        ? 'OK : mesures   ↑↓ : chaîne précédente / suivante   ← : « ça saccade »   → : « c’est fluide »   Retour : liste'
        : 'OK : mesures   ↑ : piste audio   ↓ : sous-titres   ← → : −10 s / +30 s   Retour : liste';
    return PopScope(
      canPop: widget.auto || e.direct || avisDonne || question || erreur != null,
      onPopInvokedWithResult: (aQuitte, _) {
        if (!aQuitte) setState(() => question = true);
      },
      child: Focus(
        autofocus: true,
        onKeyEvent: (_, k) {
          if (k is! KeyDownEvent || widget.auto) return KeyEventResult.ignored;
          final key = k.logicalKey;
          if (question) {
            final avis = estOk(k)
                ? 'fluide'
                : key == LogicalKeyboardKey.arrowDown
                ? 'saccades'
                : key == LogicalKeyboardKey.arrowLeft
                ? 'son décalé'
                : null;
            if (avis == null) return KeyEventResult.ignored;
            noter(avis);
            Navigator.of(context).pop();
            return KeyEventResult.handled;
          }
          if (estOk(k)) {
            setState(() => stats = !stats);
          } else if (key == LogicalKeyboardKey.arrowUp) {
            e.direct ? zapper(-1) : pisteSuivante(audio: true);
          } else if (key == LogicalKeyboardKey.arrowDown) {
            e.direct ? zapper(1) : pisteSuivante(audio: false);
          } else if (key == LogicalKeyboardKey.arrowLeft) {
            if (e.direct) {
              noter('saccades');
            } else {
              canal.invokeMethod('saut', {'ms': pos > 10000 ? pos - 10000 : 0});
            }
          } else if (key == LogicalKeyboardKey.arrowRight) {
            if (e.direct) {
              noter('fluide');
            } else {
              canal.invokeMethod('saut', {'ms': pos + 30000});
            }
          } else {
            return KeyEventResult.ignored;
          }
          return KeyEventResult.handled;
        },
        // Fond transparent : la vidéo est dessinée dessous, par sa propre surface.
        child: Scaffold(
          backgroundColor: const Color(0x00000000),
          body: Stack(
            children: [
              if (bandeau > 0) Bandeau(key: ValueKey(bandeau), flou: bandeau == 2),
              if (sousTitre.isNotEmpty)
                Positioned(
                  left: 120,
                  right: 120,
                  bottom: 70,
                  child: Text(
                    sousTitre,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 30,
                      color: Color(0xFFFFFFFF),
                      shadows: [
                        Shadow(blurRadius: 4, color: Color(0xFF000000)),
                        Shadow(blurRadius: 8, color: Color(0xFF000000)),
                      ],
                    ),
                  ),
                ),
              if (stats)
                Positioned(
                  left: 32,
                  top: 28,
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
                    constraints: const BoxConstraints(maxWidth: 860),
                    decoration: BoxDecoration(color: const Color(0xC0000000), borderRadius: BorderRadius.circular(10)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final (i, l) in lignes.indexed)
                          Text(
                            l,
                            style: TextStyle(
                              fontSize: i == 0 ? 18 : 13.5,
                              height: 1.45,
                              color: l.startsWith('ERREUR')
                                  ? const Color(0xFFFF8A80)
                                  : (i == 0 ? champagne : const Color(0xFFE8E4DC)),
                              fontWeight: i == 0 ? FontWeight.w600 : FontWeight.w400,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              if (stats)
                Positioned(
                  left: 32,
                  bottom: 24,
                  child: Text(aide, style: const TextStyle(fontSize: 13, color: Color(0xFFBDB7AC))),
                ),
              if (message != null)
                Positioned(
                  right: 40,
                  top: 32,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                    decoration: BoxDecoration(color: const Color(0xE02A2620), borderRadius: BorderRadius.circular(10)),
                    child: Text(message!, style: const TextStyle(fontSize: 18, color: champagne)),
                  ),
                ),
              if (question)
                Positioned.fill(
                  child: Container(
                    color: const Color(0xB0000000),
                    alignment: Alignment.center,
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(36, 28, 36, 28),
                      decoration: BoxDecoration(
                        color: const Color(0xFF17150F),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Pendant « ${e.titre} », l’image était…',
                            style: const TextStyle(fontSize: 24, color: champagne, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'OK : fluide      ↓ : saccadée      ← : son décalé      Retour : ne pas noter',
                            style: TextStyle(fontSize: 18, color: Color(0xFFE8E4DC)),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
