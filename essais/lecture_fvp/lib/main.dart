// Essai de lecture (étape 0) : fvp (libmdk) sur la box, avec les mêmes flux et les mêmes mesures que l'essai media_kit.
//
// La source de test (serveur, identifiants, liste d'entrées) est lue dans un fichier déposé par adb dans le
// dossier privé de l'appli sur la box : rien de tout cela n'est dans le code ni dans l'APK.
// Les journaux masquent le serveur et les identifiants avant d'écrire quoi que ce soit.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart' show Factory;
import 'package:flutter/gestures.dart' show OneSequenceGestureRecognizer;
import 'package:flutter/rendering.dart' show PlatformViewHitTestBehavior;
import 'package:flutter/services.dart';
import 'package:fvp/fvp.dart' as fvp;
import 'package:fvp/mdk.dart' as mdk;
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import 'auto.dart';

const champagne = Color(0xFFE3C07E);
const fond = Color(0xFF0E0D0B);

enum Vue { surface, texture }

/// Modes de sortie vidéo comparés par l'essai : (nom, description, vue, tunnel).
const modes = [
  ('direct', 'direct : la puce décode et affiche elle-même, à la résolution de la vidéo (SurfaceView + tunnel)',
      Vue.surface, true),
  ('surface', 'SurfaceView à la résolution de la vidéo, rendu OpenGL (sans tunnel)', Vue.surface, false),
  ('texture', 'texture Flutter ramenée à 1920 × 1080 (chemin habituel des applis Flutter)', Vue.texture, false),
];

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Enregistre fvp et pose la clé de libmdk offerte aux applis Flutter (sans elle, un QR code peut s'afficher).
  fvp.registerWith();
  runApp(const EssaiApp());
}

class Entree {
  Entree(this.titre, this.type, this.id, this.ext, this.note);
  final String titre, type, ext, note;
  final int id;
  bool get direct => type == 'live';
  String get typeLisible => switch (type) { 'live' => 'direct', 'movie' => 'film', _ => 'épisode' };
}

class Source {
  Source(this.serveur, this.utilisateur, this.motDePasse, this.userAgent, this.entrees, this.auto);
  final String serveur, utilisateur, motDePasse;
  final String? userAgent;
  final List<Entree> entrees;

  /// Essai automatique : l'appli lit elle-même toute la liste dans chaque mode, puis se ferme.
  final bool auto;

  String url(Entree e) => '$serveur/${e.type}/$utilisateur/$motDePasse/${e.id}.${e.ext}';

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
        Entree(e['titre'] as String, e['type'] as String, e['id'] as int, e['ext'] as String, (e['note'] ?? '') as String),
    ];
    var serveur = (j['serveur'] as String).trim();
    if (!serveur.startsWith('http')) serveur = 'http://$serveur';
    while (serveur.endsWith('/')) {
      serveur = serveur.substring(0, serveur.length - 1);
    }
    resultats = File('${dir?.path}/resultats.jsonl');
    return (
      Source(serveur, j['utilisateur'] as String, j['motDePasse'] as String, j['userAgent'] as String?, entrees,
          j['auto'] == true),
      f.path
    );
  }
}

/// Mesures écrites aussi dans un fichier de la box (récupéré par adb), au cas où la liaison adb coupe pendant l'essai.
File? resultats;

void journal(String type, Map<String, Object?> d) {
  final ligne = jsonEncode({'evt': type, 'heure': DateTime.now().toIso8601String(), 'moteur': 'fvp', ...d});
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
    journal('DEBUT', {'modes': modes.length, 'entrees': s.entrees.length, 'systeme': Platform.operatingSystemVersion});
    await attendre(3);
    for (var m = 0; m < modes.length; m++) {
      if (!mounted) return;
      setState(() {
        mode = m;
        etatAuto = 'Essai automatique : mode ${m + 1} sur ${modes.length}';
      });
      final fini = await Navigator.of(context).push<bool>(PageRouteBuilder(
        pageBuilder: (_, _, _) => Lecture(source: s, index: 0, mode: m, auto: true),
        transitionDuration: Duration.zero,
      ));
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
    scroll.animateTo((sel * 74.0 - 180).clamp(0, scroll.position.maxScrollExtent),
        duration: const Duration(milliseconds: 120), curve: Curves.easeOut);
  }

  Future<void> lancer() async {
    final s = source;
    if (s == null) return;
    await Navigator.of(context).push(PageRouteBuilder(
      pageBuilder: (_, _, _) => Lecture(source: s, index: sel, mode: mode),
      transitionDuration: Duration.zero,
    ));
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
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Essai de lecture — fvp (libmdk)',
                style: TextStyle(fontSize: 26, color: champagne, fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            Text('Mode de sortie (← →) : ${modes[mode].$2}',
                style: const TextStyle(fontSize: 18, color: Color(0xFFE8E4DC))),
            const SizedBox(height: 4),
            Text('Mémoire de l’appli : $rss Mo (pic $pic Mo) · ↑↓ pour choisir, OK pour lire',
                style: const TextStyle(fontSize: 14, color: Color(0xFF9A948A))),
            if (etatAuto != null)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(etatAuto!, style: const TextStyle(fontSize: 20, color: champagne)),
              ),
            const SizedBox(height: 18),
            if (!charge)
              const Text('Chargement…')
            else if (s == null)
              Text('Fichier de la source introuvable :\n$chemin\n\nIl est déposé par adb depuis le PC.',
                  style: const TextStyle(fontSize: 18))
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
                      child: Row(children: [
                        SizedBox(
                            width: 90,
                            child: Text(e.typeLisible,
                                style: TextStyle(fontSize: 14, color: actif ? champagne : const Color(0xFF9A948A)))),
                        Expanded(
                          child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(e.titre, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w500), maxLines: 1, overflow: TextOverflow.ellipsis),
                            if (e.note.isNotEmpty)
                              Text(e.note, style: const TextStyle(fontSize: 13, color: Color(0xFF9A948A)), maxLines: 1),
                          ]),
                        ),
                        Text('.${e.ext}', style: const TextStyle(fontSize: 13, color: Color(0xFF6E695F))),
                      ]),
                    );
                  },
                ),
              ),
          ]),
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
  mdk.Player? player;
  int generation = 0; // change à chaque ouverture : clé de la vue vidéo, et garde contre les ouvertures dépassées
  Size? taille; // taille de la vidéo, connue après l'ouverture
  int? texture;
  final subs = <StreamSubscription>[];
  Timer? minuteur, sonde, toast;
  late int index = widget.index;
  final chrono = Stopwatch();
  int? demarrage; // ms entre l'ouverture et la première image en lecture
  String? erreur;
  String decodeur = '';
  final evenements = <String, int>{}; // nombre d'événements de libmdk par catégorie
  Map<String, String> p = {};
  bool stats = true;
  int picSession = 0;
  int pisteAudio = 0;
  int pisteSt = -1; // -1 : sans sous-titres
  String sousTitre = '';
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
  (String, String, Vue, bool) get m => modes[widget.mode];

  @override
  void initState() {
    super.initState();
    mdk.setLogHandler((niveau, texte) {
      if (niveau != mdk.LogLevel.error && niveau != mdk.LogLevel.warning) return;
      final t = s.masque(texte.trim());
      print('ESSAI_MDK ${niveau.name} $t');
      if (niveau == mdk.LogLevel.error) journal('MDK', {'titre': e.titre, 'texte': t});
    });
    minuteur = Timer.periodic(const Duration(seconds: 1), (_) => releve());
    if (widget.auto) {
      scenario();
    } else {
      ouvrir(index);
    }
  }

  /// Essai automatique dans le mode de sortie de cette page : chaque entrée de la liste, l'une après l'autre.
  /// Dans le premier mode, les films passent aussi par un saut, un changement de piste audio et les sous-titres.
  Future<void> scenario() async {
    final complet = widget.mode == 0;
    var sousTitresTestes = false;
    for (var i = 0; i < s.entrees.length; i++) {
      if (!mounted) return;
      await ouvrir(i);
      etape = 'démarrage';
      if (!await attendreDemarrage()) {
        bilan();
        continue;
      }
      final surv = Surveillance(() => player?.position ?? 0)..demarrer();
      etape = 'lecture';
      await attendre(e.direct ? 8 : 10);
      if (!mounted) return;
      extra.addAll(await mesurerBandeau());
      if (complet && !e.direct && mounted) {
        extra.addAll(await essaiSaut(surv));
        extra.addAll(await essaiAudio());
        if (!sousTitresTestes) {
          final r = await essaiSousTitres(surv);
          extra.addAll(r);
          sousTitresTestes = ((r['st_textes_vus'] as int?) ?? 0) > 0;
        }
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

  /// Saut de 10 minutes : temps avant que la lecture avance de nouveau après le point d'arrivée.
  Future<Map<String, Object?>> essaiSaut(Surveillance surv) async {
    final pl = player;
    if (pl == null) return {};
    final duree = pl.mediaInfo.duration;
    final cible = pl.position + 600000;
    if (duree > 0 && cible > duree - 60000) return {'saut': 'film trop court'};
    etape = 'saut de 10 min';
    surv.pause = true;
    final c = Stopwatch()..start();
    final arrivee = await pl.seek(position: cible);
    final base = arrivee >= 0 ? arrivee : cible;
    var ok = false;
    while (mounted && player == pl && c.elapsed.inSeconds < 20) {
      await attendre(0.04);
      if (pl.position > base + 300) {
        ok = true;
        break;
      }
    }
    final ms = c.elapsedMilliseconds;
    await attendre(1);
    surv.pause = false;
    journal('SAUT', {'titre': e.titre, 'mode': m.$1, 'ms': ok ? ms : null, 'arrivee_ms': arrivee, 'cible_ms': cible});
    return {'saut_ms': ok ? ms : null};
  }

  /// Passe à la deuxième piste audio, vérifie que la lecture continue, puis revient à la première.
  Future<Map<String, Object?>> essaiAudio() async {
    final pl = player;
    final n = pl?.mediaInfo.audio?.length ?? 0;
    if (pl == null || n < 2) return {'audio_pistes': n};
    etape = 'piste audio';
    final avant = pl.position;
    pl.activeAudioTracks = [1];
    await attendre(4);
    final ok = player == pl && pl.activeAudioTracks.contains(1) && pl.position > avant + 2000;
    pl.activeAudioTracks = [0];
    await attendre(2);
    return {'audio_pistes': n, 'audio_bascule': ok ? 'ok' : 'échec'};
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
    final pl = player;
    final n = pl?.mediaInfo.subtitle?.length ?? 0;
    if (pl == null || n == 0) return {'st_pistes': n};
    etape = 'sous-titres';
    pl.activeSubtitleTracks = [0];
    await attendre(1);
    final depart = pl.position;
    final avant = await releverSousTitres(15);
    etape = 'sous-titres décalés de 0,5 s';
    pl.setProperty('subtitle.delay', '0.5');
    final delaiLu = pl.getProperty('subtitle.delay');
    surv.pause = true;
    await pl.seek(position: depart);
    await attendre(2);
    surv.pause = false;
    final apres = await releverSousTitres(15);
    pl.setProperty('subtitle.delay', '0');
    pl.activeSubtitleTracks = [];
    final (ecart, communs) = ecartMedian(avant, apres);
    return {
      'st_pistes': n,
      'st_textes_vus': avant.length,
      'st_delai_lu': delaiLu,
      'st_ecart_mesure_ms': ecart,
      'st_textes_communs': communs,
    };
  }

  void releve() {
    final pl = player;
    final r = <String, String>{};
    if (pl != null && taille != null) {
      final info = pl.mediaInfo;
      final v = (info.video?.isNotEmpty ?? false) ? info.video!.first.codec : null;
      final a = (info.audio?.isNotEmpty ?? false) ? info.audio![pisteAudio.clamp(0, info.audio!.length - 1)].codec : null;
      r['codec'] = v?.codec ?? '';
      r['w'] = '${v?.width ?? ''}';
      r['h'] = '${v?.height ?? ''}';
      r['fps'] = v == null ? '' : v.frameRate.toStringAsFixed(2);
      r['pixfmt'] = v?.formatName ?? '';
      r['debit_kbps'] = '${info.bitRate ~/ 1000}';
      r['format'] = info.format ?? '';
      r['audio'] = a?.codec ?? '';
      r['canaux'] = '${a?.channels ?? ''}';
      r['tampon_ms'] = '${pl.buffered()}';
      r['statut'] = '${pl.mediaStatus}';
      r['pistes_audio'] = (info.audio ?? []).map((x) => x.metadata['language'] ?? x.codec.codec).join(' | ');
      r['sous_titres'] =
          (info.subtitle ?? []).map((x) => '${x.metadata['language'] ?? '?'} ${x.codec.codec}').join(' | ');
      r['nb_audio'] = '${info.audio?.length ?? 0}';
      r['nb_st'] = '${info.subtitle?.length ?? 0}';
    }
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
      'duree_s': chrono.elapsed.inSeconds,
      'erreur': erreur,
      'decodeur': decodeur,
      ...p,
      'pic_session_mo': picSession,
      'evenements': evenements,
    });
  }

  void configurer(mdk.Player pl) {
    // Mêmes réglages réseau que l'intégration video_player de fvp.
    pl.setProperty('video.decoder', 'shader_resource=0');
    pl.setProperty('avformat.strict', 'experimental');
    pl.setProperty('avio.reconnect', '1');
    pl.setProperty('avio.reconnect_delay_max', '7');
    pl.setProperty('avformat.extension_picky', '0');
    pl.setProperty('avformat.allowed_segment_extensions', 'ALL');
    if (s.userAgent != null) pl.setProperty('avio.user_agent', s.userAgent!);
    pl.videoDecoders = ['AMediaCodec', 'FFmpeg', 'dav1d'];
  }

  Future<void> ouvrir(int i) async {
    bilan();
    bilanFait = false;
    extra.clear();
    final gen = ++generation;
    final ancien = player;
    for (final x in subs) {
      x.cancel();
    }
    subs.clear();
    sonde?.cancel();
    setState(() {
      player = null;
      taille = null;
      texture = null;
      index = i;
      demarrage = null;
      erreur = null;
      decodeur = '';
      p = {};
      picSession = 0;
      pisteAudio = 0;
      pisteSt = -1;
      sousTitre = '';
      avisDonne = false;
    });
    evenements.clear();
    chrono
      ..reset()
      ..start();
    journal('OUVERTURE', {'titre': e.titre, 'type': e.type, 'id': e.id, 'mode': m.$1});
    if (ancien != null) {
      // La vue vidéo (SurfaceView) disparaît d'abord, puis le lecteur est libéré.
      await Future<void>.delayed(const Duration(milliseconds: 150));
      ancien.onSubtitleText(null);
      await ancien.disposeAsync();
    }
    if (!mounted || gen != generation) return;
    final pl = mdk.Player();
    configurer(pl);
    subs.add(pl.onEvent.listen((ev) {
      evenements.update(ev.category, (n) => n + 1, ifAbsent: () => 1);
      if (ev.category == 'decoder.video') {
        setState(() => decodeur = ev.detail);
        journal('DECODEUR', {'titre': e.titre, 'detail': ev.detail, 'code': ev.error});
      } else if (ev.error < 0 && ev.category != 'reader.buffering') {
        journal('EVENEMENT', {'titre': e.titre, 'categorie': ev.category, 'detail': s.masque(ev.detail), 'code': ev.error});
      }
    }));
    pl.onSubtitleText((debut, fin, textes) {
      if (!mounted || gen != generation) return;
      final t = textes.join('\n').trim();
      final r = releveSt;
      if (r != null && t.isNotEmpty && !r.containsKey(t)) r[t] = pl.position;
      setState(() => sousTitre = t);
    });
    pl.media = s.url(e);
    player = pl;
    final r = await pl.prepare();
    if (!mounted || gen != generation) return;
    if (r < 0 || pl.mediaStatus.test(mdk.MediaStatus.invalid)) {
      setState(() => erreur = 'ouverture impossible (code $r, ${pl.mediaStatus})');
      journal('ERREUR', {'titre': e.titre, 'texte': erreur});
      return;
    }
    final sz = await pl.textureSize;
    if (!mounted || gen != generation) return;
    if (sz == null || sz.width <= 0) {
      setState(() => erreur = 'taille de la vidéo inconnue');
      journal('ERREUR', {'titre': e.titre, 'texte': erreur});
      return;
    }
    int? tex;
    if (m.$3 == Vue.texture) tex = await pl.updateTexture(width: 1920, height: 1080);
    if (!mounted || gen != generation) return;
    setState(() {
      taille = sz;
      texture = tex;
    });
    pl.activeSubtitleTracks = [];
    pl.state = mdk.PlaybackState.playing;
    sondeDemarrage(gen, pl);
  }

  /// Démarrage = la lecture avance : la position dépasse celle de la première image décodée à l'ouverture.
  void sondeDemarrage(int gen, mdk.Player pl) {
    final depart = pl.position;
    sonde = Timer.periodic(const Duration(milliseconds: 40), (t) {
      if (!mounted || gen != generation || demarrage != null || erreur != null || chrono.elapsed.inSeconds > 30) {
        t.cancel();
        return;
      }
      if (pl.state == mdk.PlaybackState.playing && pl.position > depart) {
        t.cancel();
        setState(() => demarrage = chrono.elapsedMilliseconds);
        journal('DEMARRAGE', {'titre': e.titre, 'mode': m.$1, 'ms': demarrage});
      }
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

  void pisteSuivante({required bool audio}) {
    final pl = player;
    if (pl == null || taille == null) return;
    final info = pl.mediaInfo;
    if (audio) {
      final n = info.audio?.length ?? 0;
      if (n < 2) return;
      pisteAudio = (pisteAudio + 1) % n;
      pl.activeAudioTracks = [pisteAudio];
      afficher('Piste audio ${pisteAudio + 1} / $n');
    } else {
      final n = info.subtitle?.length ?? 0;
      if (n == 0) return;
      pisteSt = pisteSt + 1 >= n ? -1 : pisteSt + 1;
      pl.activeSubtitleTracks = pisteSt < 0 ? [] : [pisteSt];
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
    sonde?.cancel();
    toast?.cancel();
    for (final x in subs) {
      x.cancel();
    }
    mdk.setLogHandler(null);
    final pl = player;
    player = null;
    if (pl != null) {
      pl.onSubtitleText(null);
      // Laisse la vue vidéo se détacher avant de libérer le lecteur.
      Future<void>.delayed(const Duration(milliseconds: 150), pl.dispose);
    }
    super.dispose();
  }

  Widget vueVideo() {
    final pl = player, sz = taille;
    if (pl == null || sz == null) return const SizedBox.expand();
    final Widget v;
    if (m.$3 == Vue.texture) {
      final t = texture;
      if (t == null || t < 0) return const SizedBox.expand();
      v = Texture(textureId: t);
    } else {
      // Même vue que l'intégration video_player de fvp (VideoViewType.platformView) : une SurfaceView dont les
      // tampons ont la taille de la vidéo, composée par Android en dehors de l'interface Flutter.
      final params = <String, Object>{
        'player': pl.nativeHandle,
        'width': sz.width.toInt(),
        'height': sz.height.toInt(),
        'tunnel': m.$4,
      };
      v = PlatformViewLink(
        key: ValueKey(generation),
        viewType: 'fvp/video-view',
        surfaceFactory: (context, controller) => AndroidViewSurface(
          controller: controller as AndroidViewController,
          gestureRecognizers: const <Factory<OneSequenceGestureRecognizer>>{},
          hitTestBehavior: PlatformViewHitTestBehavior.transparent,
        ),
        onCreatePlatformView: (params0) {
          final c = PlatformViewsService.initExpensiveAndroidView(
            id: params0.id,
            viewType: 'fvp/video-view',
            layoutDirection: TextDirection.ltr,
            creationParams: params,
            creationParamsCodec: const StandardMessageCodec(),
          );
          c.addOnPlatformViewCreatedListener(params0.onPlatformViewCreated);
          c.create();
          return c;
        },
      );
    }
    return Center(child: AspectRatio(aspectRatio: sz.width / sz.height, child: v));
  }

  @override
  Widget build(BuildContext context) {
    final lignes = <String>[
      '${e.titre}  ·  ${e.typeLisible}  ·  #${e.id}.${e.ext}',
      if (e.note.isNotEmpty) e.note,
      'Mode ${m.$1}  ·  décodeur : ${decodeur.isEmpty ? '—' : decodeur}',
      'Vidéo : ${p['codec'] ?? '—'}  ${(p['w'] ?? '').isEmpty ? '' : '${p['w']} × ${p['h']}'}  ${p['pixfmt'] ?? ''}  ·  ${p['fps'] ?? '—'} images/s',
      'Démarrage : ${demarrage == null ? (erreur == null ? 'en cours…' : '—') : '$demarrage ms'}   ·   tampon : ${p['tampon_ms'] ?? '—'} ms   ·   débit : ${p['debit_kbps'] ?? '—'} kb/s',
      'Audio : ${p['audio'] ?? '—'} ${p['canaux'] ?? ''} canaux   ·   format : ${p['format'] ?? '—'}',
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
          final pl = player;
          if (estOk(k)) {
            setState(() => stats = !stats);
          } else if (key == LogicalKeyboardKey.arrowUp) {
            e.direct ? zapper(-1) : pisteSuivante(audio: true);
          } else if (key == LogicalKeyboardKey.arrowDown) {
            e.direct ? zapper(1) : pisteSuivante(audio: false);
          } else if (key == LogicalKeyboardKey.arrowLeft) {
            if (e.direct) {
              noter('saccades');
            } else if (pl != null) {
              pl.seek(position: pl.position > 10000 ? pl.position - 10000 : 0);
            }
          } else if (key == LogicalKeyboardKey.arrowRight) {
            if (e.direct) {
              noter('fluide');
            } else if (pl != null) {
              pl.seek(position: pl.position + 30000);
            }
          } else {
            return KeyEventResult.ignored;
          }
          return KeyEventResult.handled;
        },
        child: Scaffold(
          backgroundColor: const Color(0xFF000000),
          body: Stack(children: [
            Positioned.fill(child: vueVideo()),
            if (bandeau > 0) Bandeau(key: ValueKey(bandeau), flou: bandeau == 2),
            if (sousTitre.isNotEmpty)
              Positioned(
                left: 120,
                right: 120,
                bottom: 70,
                child: Text(sousTitre,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 30, color: Color(0xFFFFFFFF), shadows: [
                      Shadow(blurRadius: 4, color: Color(0xFF000000)),
                      Shadow(blurRadius: 8, color: Color(0xFF000000)),
                    ])),
              ),
            if (stats)
              Positioned(
                left: 32,
                top: 28,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
                  constraints: const BoxConstraints(maxWidth: 860),
                  decoration: BoxDecoration(color: const Color(0xC0000000), borderRadius: BorderRadius.circular(10)),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    for (final (i, l) in lignes.indexed)
                      Text(l,
                          style: TextStyle(
                              fontSize: i == 0 ? 18 : 13.5,
                              height: 1.45,
                              color: l.startsWith('ERREUR') ? const Color(0xFFFF8A80) : (i == 0 ? champagne : const Color(0xFFE8E4DC)),
                              fontWeight: i == 0 ? FontWeight.w600 : FontWeight.w400)),
                  ]),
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
                    decoration: BoxDecoration(color: const Color(0xFF17150F), borderRadius: BorderRadius.circular(14)),
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Text('Pendant « ${e.titre} », l’image était…',
                          style: const TextStyle(fontSize: 24, color: champagne, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 16),
                      const Text('OK : fluide      ↓ : saccadée      ← : son décalé      Retour : ne pas noter',
                          style: TextStyle(fontSize: 18, color: Color(0xFFE8E4DC))),
                    ]),
                  ),
                ),
              ),
          ]),
        ),
      ),
    );
  }
}
