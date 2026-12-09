// Essai de lecture (étape 0) : media_kit (libmpv) sur la box, avec des mesures affichées et journalisées.
//
// La source de test (serveur, identifiants, liste d'entrées) est lue dans un fichier déposé par adb dans le
// dossier privé de l'appli sur la box : rien de tout cela n'est dans le code ni dans l'APK.
// Les journaux masquent le serveur et les identifiants avant d'écrire quoi que ce soit.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:path_provider/path_provider.dart';

import 'auto.dart';

const champagne = Color(0xFFE3C07E);
const fond = Color(0xFF0E0D0B);

/// Modes de sortie vidéo comparés par l'essai.
const modes = [
  ('direct', 'direct : la puce décode et affiche elle-même (mediacodec_embed)',
      VideoControllerConfiguration(vo: 'mediacodec_embed', hwdec: 'mediacodec')),
  ('copie', 'copie : réglage par défaut de media_kit (gpu + mediacodec-copy)', VideoControllerConfiguration()),
  ('copie 1080', 'copie plafonnée à 1920 × 1080 (gpu + mediacodec-copy)',
      VideoControllerConfiguration(vo: 'gpu', hwdec: 'mediacodec-copy', width: 1920, height: 1080)),
];

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  MediaKit.ensureInitialized();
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
  final ligne = jsonEncode({'evt': type, 'heure': DateTime.now().toIso8601String(), 'moteur': 'media_kit', ...d});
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
            const Text('Essai de lecture — media_kit (libmpv)',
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
  late final player = Player(configuration: const PlayerConfiguration(logLevel: MPVLogLevel.warn));
  late final controller = VideoController(player, configuration: modes[widget.mode].$3);
  Timer? sonde;
  final subs = <StreamSubscription>[];
  Timer? minuteur;
  late int index = widget.index;
  final chrono = Stopwatch();
  int? demarrage; // ms entre l'ouverture et la première image en lecture
  String? erreur;
  Map<String, String> p = {};
  bool stats = true;
  int picSession = 0;
  Timer? toast;
  String? message; // confirmation brève (avis noté…)
  bool question = false; // question « l'image était-elle fluide ? » affichée en quittant un film
  bool avisDonne = false;
  final extra = <String, Object?>{}; // mesures de l'essai automatique, ajoutées au bilan
  bool bilanFait = false;
  int bandeau = 0; // 0 : aucun, 1 : opaque, 2 : flou
  String etape = ''; // ce que fait l'essai automatique

  Source get s => widget.source;
  Entree get e => s.entrees[index];
  NativePlayer get mpv => player.platform as NativePlayer;

  static const proprietes = [
    'hwdec-current', 'current-vo', 'video-codec', 'video-params/w', 'video-params/h', 'video-params/pixelformat',
    'container-fps', 'estimated-vf-fps', 'frame-drop-count', 'decoder-frame-drop-count', 'demuxer-cache-duration',
    'video-bitrate', 'audio-codec-name', 'audio-params/channel-count', 'file-format', 'track-list/count',
    'avsync', 'total-avsync-change', 'mistimed-frame-count', 'vo-delayed-frame-count',
  ];

  @override
  void initState() {
    super.initState();
    subs.add(player.stream.error.listen((t) {
      setState(() => erreur = s.masque(t));
      journal('ERREUR', {'titre': e.titre, 'texte': erreur});
    }));
    subs.add(player.stream.log.listen((l) {
      final t = s.masque(l.text.trim());
      print('ESSAI_MPV ${l.level} ${l.prefix}: $t');
      if (l.level == 'error' || l.level == 'fatal') journal('MPV', {'titre': e.titre, 'prefixe': l.prefix, 'texte': t});
    }));
    minuteur = Timer.periodic(const Duration(seconds: 1), (_) => releve());
    () async {
      if (s.userAgent != null) await mpv.setProperty('user-agent', s.userAgent!);
      await mpv.setProperty('cache-on-disk', 'no');
      if (widget.auto) {
        await scenario();
      } else {
        await ouvrir(index);
      }
    }();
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
      final surv = Surveillance(() => player.state.position.inMilliseconds)..demarrer();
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

  /// Saut de 10 minutes : temps avant que la lecture reprenne après la cible.
  Future<Map<String, Object?>> essaiSaut(Surveillance surv) async {
    final duree = player.state.duration;
    final cible = player.state.position + const Duration(minutes: 10);
    if (duree > Duration.zero && cible > duree - const Duration(minutes: 1)) return {'saut': 'film trop court'};
    etape = 'saut de 10 min';
    surv.pause = true;
    final c = Stopwatch()..start();
    await player.seek(cible);
    var ok = false;
    while (mounted && c.elapsed.inSeconds < 20) {
      await attendre(0.04);
      if (player.state.position > cible + const Duration(milliseconds: 300) && !player.state.buffering) {
        ok = true;
        break;
      }
    }
    final ms = c.elapsedMilliseconds;
    await attendre(1);
    surv.pause = false;
    journal('SAUT', {'titre': e.titre, 'mode': modes[widget.mode].$1, 'ms': ok ? ms : null});
    return {'saut_ms': ok ? ms : null};
  }

  /// Passe à une autre piste audio, vérifie qu'elle est prise, puis revient à la première.
  Future<Map<String, Object?>> essaiAudio() async {
    final l = player.state.tracks.audio.where((t) => t.id != 'auto' && t.id != 'no').toList();
    if (l.length < 2) return {'audio_pistes': l.length};
    etape = 'piste audio';
    final avant = await mpv.getProperty('aid');
    final autre = l.firstWhere((t) => t.id != avant, orElse: () => l.last);
    await player.setAudioTrack(autre);
    await attendre(4);
    final apres = await mpv.getProperty('aid');
    final codec = await mpv.getProperty('audio-codec-name');
    final retour = l.where((t) => t.id == avant).toList();
    if (retour.isNotEmpty) await player.setAudioTrack(retour.first);
    await attendre(2);
    return {'audio_pistes': l.length, 'audio_bascule': apres == autre.id ? 'ok' : 'échec', 'audio_bascule_codec': codec};
  }

  /// Relève, pendant [secondes], la position (ms) où chaque texte de sous-titre apparaît pour la première fois.
  Future<Map<String, int>> releverSousTitres(double secondes) async {
    final vus = <String, int>{};
    final c = Stopwatch()..start();
    var precedent = '';
    while (mounted && c.elapsedMilliseconds < secondes * 1000) {
      final t = (await mpv.getProperty('sub-text', waitForInitialization: false)).trim();
      if (t.isNotEmpty && t != precedent && !vus.containsKey(t)) vus[t] = player.state.position.inMilliseconds;
      precedent = t;
      await attendre(0.05);
    }
    return vus;
  }

  /// Sous-titres : affichage, puis décalage de +0,5 s mesuré en rejouant le même passage.
  Future<Map<String, Object?>> essaiSousTitres(Surveillance surv) async {
    final l = player.state.tracks.subtitle.where((t) => t.id != 'auto' && t.id != 'no').toList();
    if (l.isEmpty) return {'st_pistes': 0};
    etape = 'sous-titres';
    await player.setSubtitleTrack(l.first);
    await attendre(1);
    final depart = player.state.position;
    final avant = await releverSousTitres(15);
    etape = 'sous-titres décalés de 0,5 s';
    await mpv.setProperty('sub-delay', '0.5');
    final delaiLu = await mpv.getProperty('sub-delay');
    surv.pause = true;
    await player.seek(depart);
    await attendre(2);
    surv.pause = false;
    final apres = await releverSousTitres(15);
    await mpv.setProperty('sub-delay', '0');
    await player.setSubtitleTrack(SubtitleTrack.no());
    final (ecart, communs) = ecartMedian(avant, apres);
    return {
      'st_pistes': l.length,
      'st_textes_vus': avant.length,
      'st_delai_lu': delaiLu,
      'st_ecart_mesure_ms': ecart,
      'st_textes_communs': communs,
    };
  }

  Future<void> releve() async {
    final r = <String, String>{};
    for (final k in proprietes) {
      try {
        r[k] = await mpv.getProperty(k, waitForInitialization: false);
      } catch (_) {
        r[k] = '';
      }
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
      'moteur': 'media_kit',
      'auto': widget.auto,
      ...extra,
      'mode': modes[widget.mode].$1,
      'titre': e.titre,
      'type': e.type,
      'id': e.id,
      'ext': e.ext,
      'demarrage_ms': demarrage,
      'duree_s': chrono.elapsed.inSeconds,
      'erreur': erreur,
      for (final k in proprietes) k: p[k],
      'rss_mo': p['rss'],
      'pic_session_mo': picSession,
      'pistes_audio': player.state.tracks.audio.where((t) => t.id != 'auto' && t.id != 'no').length,
      'sous_titres': player.state.tracks.subtitle.where((t) => t.id != 'auto' && t.id != 'no').length,
    });
  }

  Future<void> ouvrir(int i) async {
    bilan();
    bilanFait = false;
    extra.clear();
    setState(() {
      index = i;
      demarrage = null;
      erreur = null;
      p = {};
      picSession = 0;
      avisDonne = false;
    });
    chrono
      ..reset()
      ..start();
    journal('OUVERTURE', {'titre': e.titre, 'type': e.type, 'id': e.id});
    await player.open(Media(s.url(e)));
    sondeDemarrage();
  }

  /// Démarrage = première image du NOUVEAU contenu : on attend que l'ancien soit déchargé (plus de vidéo, ou
  /// position remise à zéro), puis que la lecture avance avec une vidéo connue.
  void sondeDemarrage() {
    sonde?.cancel();
    final ouverture = index;
    var ancienDecharge = false;
    sonde = Timer.periodic(const Duration(milliseconds: 40), (t) async {
      if (!mounted || ouverture != index || demarrage != null || erreur != null || chrono.elapsed.inSeconds > 30) {
        t.cancel();
        return;
      }
      final pt = double.tryParse(await mpv.getProperty('playback-time', waitForInitialization: false)) ?? -1;
      final w = await mpv.getProperty('video-params/w', waitForInitialization: false);
      if (!ancienDecharge) {
        ancienDecharge = w.isEmpty || (pt >= 0 && pt < 0.3);
        return;
      }
      if (pt > 0 && w.isNotEmpty && mounted && ouverture == index && demarrage == null) {
        t.cancel();
        setState(() => demarrage = chrono.elapsedMilliseconds);
        journal('DEMARRAGE', {'titre': e.titre, 'mode': modes[widget.mode].$1, 'ms': demarrage});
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

  Future<void> pisteSuivante({required bool audio}) async {
    final t = player.state.tracks;
    if (audio) {
      final l = t.audio.where((x) => x.id != 'auto' && x.id != 'no').toList();
      if (l.length < 2) return;
      final cur = l.indexWhere((x) => x.id == player.state.track.audio.id);
      await player.setAudioTrack(l[(cur + 1) % l.length]);
    } else {
      final l = [SubtitleTrack.no(), ...t.subtitle.where((x) => x.id != 'auto' && x.id != 'no')];
      if (l.length < 2) return;
      final cur = l.indexWhere((x) => x.id == player.state.track.subtitle.id);
      await player.setSubtitleTrack(l[(cur + 1) % l.length]);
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
    journal('AVIS', {
      'moteur': 'media_kit',
      'titre': e.titre,
      'mode': modes[widget.mode].$1,
      'avis': avis,
      'apres_s': chrono.elapsed.inSeconds,
    });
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
    player.dispose();
    super.dispose();
  }

  String piste(dynamic t) {
    final parts = [t.language, t.title, t.codec].where((x) => x != null && '$x'.isNotEmpty).join(' · ');
    return parts.isEmpty ? '${t.id}' : parts;
  }

  @override
  Widget build(BuildContext context) {
    final w = p['video-params/w'] ?? '', h = p['video-params/h'] ?? '';
    final lignes = <String>[
      '${e.titre}  ·  ${e.typeLisible}  ·  #${e.id}.${e.ext}',
      if (e.note.isNotEmpty) e.note,
      'Mode ${modes[widget.mode].$1}  ·  décodage : ${p['hwdec-current']?.isNotEmpty == true ? p['hwdec-current'] : '—'}   ·   sortie : ${p['current-vo'] ?? '—'}',
      'Vidéo : ${p['video-codec'] ?? '—'}  ${w.isEmpty ? '' : '$w × $h'}  ${p['video-params/pixelformat'] ?? ''}',
      'Images/s : source ${p['container-fps'] ?? '—'} · affichées ${p['estimated-vf-fps'] ?? '—'}',
      'Images perdues : ${p['frame-drop-count'] ?? '—'} (décodeur ${p['decoder-frame-drop-count'] ?? '—'})',
      'Démarrage : ${demarrage == null ? (erreur == null ? 'en cours…' : '—') : '$demarrage ms'}   ·   tampon : ${p['demuxer-cache-duration'] ?? '—'} s',
      'Audio : ${p['audio-codec-name'] ?? '—'} ${p['audio-params/channel-count'] ?? ''} canaux   ·   format : ${p['file-format'] ?? '—'}',
      'Pistes audio : ${player.state.tracks.audio.where((t) => t.id != 'auto' && t.id != 'no').map(piste).join(' | ')}',
      'Sous-titres : ${player.state.tracks.subtitle.where((t) => t.id != 'auto' && t.id != 'no').map(piste).join(' | ')}',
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
          } else if (key == LogicalKeyboardKey.arrowLeft && e.direct) {
            noter('saccades');
          } else if (key == LogicalKeyboardKey.arrowRight && e.direct) {
            noter('fluide');
          } else if (key == LogicalKeyboardKey.arrowLeft && !e.direct) {
            player.seek(player.state.position - const Duration(seconds: 10));
          } else if (key == LogicalKeyboardKey.arrowRight && !e.direct) {
            player.seek(player.state.position + const Duration(seconds: 30));
          } else {
            return KeyEventResult.ignored;
          }
          return KeyEventResult.handled;
        },
        child: Scaffold(
          backgroundColor: const Color(0xFF000000),
          body: Stack(children: [
            Positioned.fill(child: Video(controller: controller, controls: NoVideoControls)),
            if (bandeau > 0) Bandeau(key: ValueKey(bandeau), flou: bandeau == 2),
            if (stats)
              Positioned(
                left: 32,
                top: 28,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
                  constraints: const BoxConstraints(maxWidth: 820),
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
