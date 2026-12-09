// Essai automatique (étape 0) : mesures communes aux deux moteurs de lecture.
//
// Ce fichier est identique dans essais/lecture, essais/lecture_fvp et essais/lecture_exo.
import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

/// Temps processeur consommé par l'appli depuis son lancement (s), lu dans /proc/self/stat.
double tempsProcesseur() {
  try {
    final s = File('/proc/self/stat').readAsStringSync();
    // Après « (nom) », le premier champ est l'état ; utime et stime suivent aux positions 11 et 12 (1/100 s).
    final champs = s.substring(s.lastIndexOf(')') + 2).split(' ');
    return (int.parse(champs[11]) + int.parse(champs[12])) / 100.0;
  } catch (_) {
    return 0;
  }
}

Future<void> attendre(double secondes) => Future<void>.delayed(Duration(milliseconds: (secondes * 1000).round()));

/// Surveille la lecture : arrêts de l'image (position figée au moins 0,5 s) et charge du processeur.
class Surveillance {
  Surveillance(this.position);

  /// Position de lecture en millisecondes.
  final int Function() position;
  Timer? _t;
  int _dernier = -1, _figeDepuis = 0, arrets = 0, figeMs = 0;
  bool pause = false; // pendant un saut ou un retour en arrière volontaire
  final _chrono = Stopwatch();
  double _cpu0 = 0;

  void demarrer() {
    _cpu0 = tempsProcesseur();
    _chrono
      ..reset()
      ..start();
    _dernier = position();
    _t = Timer.periodic(const Duration(milliseconds: 250), (_) {
      final p = position();
      if (pause) {
        _figeDepuis = 0;
      } else if (p == _dernier) {
        _figeDepuis += 250;
        if (_figeDepuis == 500) {
          arrets++;
          figeMs += 500;
        } else if (_figeDepuis > 500) {
          figeMs += 250;
        }
      } else {
        _figeDepuis = 0;
      }
      _dernier = p;
    });
  }

  Map<String, Object?> arreter() {
    _t?.cancel();
    final s = _chrono.elapsedMilliseconds / 1000;
    return {
      'mesure_s': s.round(),
      'arrets': arrets,
      'fige_ms': figeMs,
      'cpu_pct': s > 0 ? ((tempsProcesseur() - _cpu0) / s * 100).round() : null,
    };
  }
}

/// Temps de fabrication des images de l'interface Flutter, regroupés par période de mesure.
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
    return {
      'images': l.length,
      'images_par_s': arrondi(l.length / s),
      'build_p90_ms': arrondi(q(build, .9)),
      'raster_p50_ms': arrondi(q(raster, .5)),
      'raster_p90_ms': arrondi(q(raster, .9)),
      'raster_max_ms': arrondi(raster.last),
      'lentes': l
          .where((x) => x.buildDuration.inMicroseconds > 16667 || x.rasterDuration.inMicroseconds > 16667)
          .length,
    };
  }
}

/// Bandeau animé par-dessus la vidéo, comme les commandes du lecteur : opaque à 92 % ou en verre dépoli (flou).
class Bandeau extends StatefulWidget {
  const Bandeau({super.key, required this.flou});
  final bool flou;
  @override
  State<Bandeau> createState() => _BandeauState();
}

class _BandeauState extends State<Bandeau> with SingleTickerProviderStateMixin {
  late final c = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat();

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final contenu = Container(
      height: 170,
      padding: const EdgeInsets.fromLTRB(48, 22, 48, 22),
      color: widget.flou ? const Color(0x66141418) : const Color(0xEB141418),
      child: AnimatedBuilder(
        animation: c,
        builder: (_, _) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.flou ? 'Bandeau en verre dépoli (flou)' : 'Bandeau opaque',
              style: const TextStyle(fontSize: 22, color: Color(0xFFF5F5F7), fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 14),
            Container(
              height: 6,
              decoration: BoxDecoration(color: const Color(0x33FFFFFF), borderRadius: BorderRadius.circular(3)),
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: c.value,
                child: Container(
                  decoration: BoxDecoration(color: const Color(0xFFE3C07E), borderRadius: BorderRadius.circular(3)),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                for (var i = 0; i < 5; i++)
                  Padding(
                    padding: const EdgeInsets.only(right: 18),
                    child: Transform.scale(
                      scale: i == (c.value * 5).floor() % 5 ? 1.12 : 1.0,
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: i == (c.value * 5).floor() % 5 ? const Color(0xFFF5F5F7) : const Color(0x1FFFFFFF),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: widget.flou
          ? ClipRect(
              child: BackdropFilter(filter: ui.ImageFilter.blur(sigmaX: 14, sigmaY: 14), child: contenu),
            )
          : contenu,
    );
  }
}

/// Médiane des écarts (ms) entre deux relevés « texte de sous-titre → position où il apparaît ».
(int?, int) ecartMedian(Map<String, int> avant, Map<String, int> apres) {
  final d = [
    for (final k in avant.keys)
      if (apres.containsKey(k)) apres[k]! - avant[k]!,
  ]..sort();
  return (d.isEmpty ? null : d[d.length ~/ 2], d.length);
}
