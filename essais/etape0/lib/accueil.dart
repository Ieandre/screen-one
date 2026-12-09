// Essai de l'étape 0 : un écran inspiré de l'accueil B (fond plein écran en fondu, rangées dont la carte choisie
// s'avance), parcouru automatiquement comme à la télécommande. Deux niveaux d'effets : complet et allégé.
import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

const champagne = Color(0xFFE3C07E);
const blanc = Color(0xFFF5F5F7);

class Accueil extends StatefulWidget {
  const Accueil({
    super.key,
    required this.complet,
    required this.optimise,
    required this.compose,
    required this.fonds,
    required this.affiches,
    required this.premier,
    this.surFondPret,
  });

  /// Appelé quand le premier fond préparé est affiché (niveau composé).
  final VoidCallback? surFondPret;
  final bool complet;

  /// Niveau optimisé : fond changé seulement quand le focus s'arrête, fond décodé en 1280 px, dégradés réduits.
  final bool optimise;

  /// Niveau composé (en plus d'optimisé) : le fond et ses deux voiles sont dessinés une seule fois dans une texture
  /// de 1280 × 720, puis affichés en une seule couche ; images en qualité de filtrage basse.
  final bool compose;
  final List<File> fonds, affiches;
  final FocusNode premier; // première carte : le parcours automatique part d'elle
  @override
  State<Accueil> createState() => _AccueilState();
}

class _AccueilState extends State<Accueil> {
  late File fond = widget.fonds.first;
  String titre = '';
  int ligne = 0;

  static const hauteursLignes = [170.0, 220.0, 220.0];

  Timer? attente;
  ui.Image? fondCompose;
  int generationFond = 0;

  @override
  void initState() {
    super.initState();
    if (widget.compose) composer(fond);
  }

  Future<void> composer(File f) async {
    final g = ++generationFond;
    final image = await composerFond(f);
    if (!mounted || g != generationFond) {
      image.dispose();
      return;
    }
    final ancien = fondCompose;
    setState(() => fondCompose = image);
    if (ancien == null) widget.surFondPret?.call();
    // L'ancienne texture sert encore pendant le fondu.
    if (ancien != null) Future<void>.delayed(const Duration(seconds: 1), ancien.dispose);
  }

  void choisir(int l, File image, String t) {
    if (l != ligne || t != titre) {
      setState(() {
        ligne = l;
        titre = t;
      });
    }
    attente?.cancel();
    if (!widget.optimise) {
      if (image.path != fond.path) setState(() => fond = image);
      return;
    }
    attente = Timer(const Duration(milliseconds: 300), () {
      if (!mounted || image.path == fond.path) return;
      if (widget.compose) {
        fond = image;
        composer(image);
      } else {
        setState(() => fond = image);
      }
    });
  }

  @override
  void dispose() {
    attente?.cancel();
    final f = fondCompose;
    if (f != null) Future<void>.delayed(const Duration(seconds: 1), f.dispose);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.complet;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final largeur = MediaQuery.sizeOf(context).width;
    final hauteur = MediaQuery.sizeOf(context).height;
    final o = widget.optimise;
    final qualite = widget.compose ? FilterQuality.low : FilterQuality.medium;
    final fc = fondCompose;
    return ColoredBox(
      color: const Color(0xFF050507),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (widget.compose)
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: fc == null
                  ? const SizedBox.expand()
                  : RawImage(
                      key: ValueKey(fc),
                      image: fc,
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: double.infinity,
                      filterQuality: FilterQuality.low,
                    ),
            ),
          // Fond plein écran : l'image du titre choisi, en fondu.
          if (!widget.compose)
            AnimatedSwitcher(
              duration: Duration(milliseconds: c ? 450 : 250),
              child: Image.file(
                fond,
                key: ValueKey(fond.path),
                cacheWidth: o ? 1280 : (largeur * dpr).round(),
                fit: BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
                gaplessPlayback: true,
              ),
            ),
          // Voiles : en plein écran, ou seulement sur la partie où ils changent quelque chose (niveau optimisé).
          if (!widget.compose)
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              width: o ? largeur * 0.7 : largeur,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: const [Color(0xE6050507), Color(0x00050507)],
                    stops: o ? const [0.0, 1.0] : const [0.0, 0.7],
                  ),
                ),
              ),
            ),
          if (!widget.compose)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: o ? hauteur * 0.6 : hauteur,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: const [Color(0xF2050507), Color(0x00050507)],
                    stops: o ? const [0.0, 1.0] : const [0.0, 0.6],
                  ),
                ),
              ),
            ),
          Positioned(
            left: 60,
            top: 44,
            width: 440,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titre.isEmpty ? 'Titre du film' : titre,
                  style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w700, color: blanc),
                ),
                const SizedBox(height: 8),
                const Text(
                  '2024  ·  Action, Aventure  ·  2 h 18  ·  4K HDR',
                  style: TextStyle(fontSize: 13, color: Color(0xB3F5F5F7)),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Une équipe improbable doit traverser un continent en ruines pour rapporter le dernier fragment '
                  'd’une machine capable de tout recommencer, sans savoir qui les attend au bout du chemin.',
                  maxLines: 3,
                  style: TextStyle(fontSize: 14, height: 1.4, color: Color(0xD9F5F5F7)),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
                      decoration: BoxDecoration(color: champagne, borderRadius: BorderRadius.circular(20)),
                      child: const Text('▶  Lecture', style: TextStyle(fontSize: 14, color: Color(0xFF0B0B0E))),
                    ),
                    const SizedBox(width: 12),
                    Verre(
                      complet: c,
                      child: const Text('Détails', style: TextStyle(fontSize: 14, color: blanc)),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Rangées : la rangée choisie monte en haut de la zone, comme sur l'accueil.
          Positioned(
            left: 0,
            right: 0,
            top: 300,
            bottom: 0,
            child: ClipRect(
              child: AnimatedSlide(
                offset: Offset(0, -ligne * 0.42),
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var l = 0; l < 3; l++)
                      Rangee(
                        ligne: l,
                        hauteur: hauteursLignes[l],
                        paysage: l == 0,
                        complet: c,
                        qualite: qualite,
                        images: l == 0 ? widget.fonds : widget.affiches,
                        decalage: l * 17,
                        premier: l == 0 ? widget.premier : null,
                        surChoix: choisir,
                        fonds: widget.fonds,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Bouton secondaire en verre : flouté au niveau complet, translucide au niveau allégé.
class Verre extends StatelessWidget {
  const Verre({super.key, required this.complet, required this.child});
  final bool complet;
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final contenu = Container(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
      color: complet ? const Color(0x24FFFFFF) : const Color(0x33FFFFFF),
      child: child,
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: complet ? BackdropFilter(filter: ui.ImageFilter.blur(sigmaX: 18, sigmaY: 18), child: contenu) : contenu,
    );
  }
}

class Rangee extends StatelessWidget {
  const Rangee({
    super.key,
    required this.ligne,
    required this.hauteur,
    required this.paysage,
    required this.complet,
    required this.qualite,
    required this.images,
    required this.decalage,
    required this.surChoix,
    required this.fonds,
    this.premier,
  });
  final int ligne, decalage;
  final double hauteur;
  final bool paysage, complet;
  final FilterQuality qualite;
  final List<File> images, fonds;
  final FocusNode? premier;
  final void Function(int ligne, File fond, String titre) surChoix;

  @override
  Widget build(BuildContext context) {
    final l = paysage ? 210.0 : 110.0;
    final h = paysage ? 118.0 : 165.0;
    return SizedBox(
      height: hauteur,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 60, bottom: 10),
            child: Text(
              ['Reprendre', 'Films populaires', 'Séries du moment'][ligne],
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: blanc),
            ),
          ),
          SizedBox(
            height: h + 24,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 60, vertical: 12),
              clipBehavior: Clip.none,
              itemExtent: l + 14,
              itemCount: 60,
              itemBuilder: (_, i) {
                final image = images[(i + decalage) % images.length];
                final fond = paysage ? image : fonds[(i * 7 + decalage) % fonds.length];
                return Padding(
                  padding: const EdgeInsets.only(right: 14),
                  child: Carte(
                    largeur: l,
                    hauteur: h,
                    image: image,
                    complet: complet,
                    qualite: qualite,
                    focusNode: i == 0 ? premier : null,
                    surFocus: () => surChoix(ligne, fond, 'Titre ${ligne + 1}.${i + 1}'),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class Carte extends StatefulWidget {
  const Carte({
    super.key,
    required this.largeur,
    required this.hauteur,
    required this.image,
    required this.complet,
    required this.qualite,
    required this.surFocus,
    this.focusNode,
  });
  final double largeur, hauteur;
  final File image;
  final bool complet;
  final FilterQuality qualite;
  final FocusNode? focusNode;
  final VoidCallback surFocus;
  @override
  State<Carte> createState() => _CarteState();
}

class _CarteState extends State<Carte> {
  bool choisie = false;

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    return Focus(
      focusNode: widget.focusNode,
      onFocusChange: (f) {
        setState(() => choisie = f);
        if (f) {
          widget.surFocus();
          Scrollable.ensureVisible(
            context,
            alignment: 0.02,
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOutCubic,
          );
        }
      },
      child: AnimatedScale(
        scale: choisie ? 1.1 : 1.0,
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOutCubic,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: choisie ? blanc : const Color(0x00FFFFFF), width: 2),
            boxShadow: widget.complet && choisie
                ? const [BoxShadow(color: Color(0x99000000), blurRadius: 24, offset: Offset(0, 10))]
                : null,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.file(
              widget.image,
              width: widget.largeur,
              height: widget.hauteur,
              fit: BoxFit.cover,
              cacheWidth: (widget.largeur * dpr).round(),
              filterQuality: widget.qualite,
              gaplessPlayback: true,
            ),
          ),
        ),
      ),
    );
  }
}

/// Parcours automatique, comme à la télécommande : (direction, nombre d'appuis, intervalle en ms).
/// 160 ms : appuis successifs ; 90 ms : touche maintenue (répétition).
const parcours = [
  (TraversalDirection.right, 18, 160),
  (TraversalDirection.down, 1, 300),
  (TraversalDirection.right, 18, 160),
  (TraversalDirection.left, 18, 90),
  (TraversalDirection.down, 1, 300),
  (TraversalDirection.right, 25, 90),
  (TraversalDirection.up, 1, 300),
  (TraversalDirection.up, 1, 300),
  (TraversalDirection.right, 10, 160),
  (TraversalDirection.left, 28, 90),
];

Future<int> parcourir(bool Function() actif) async {
  var appuis = 0;
  for (final (direction, n, ms) in parcours) {
    for (var i = 0; i < n; i++) {
      if (!actif()) return appuis;
      FocusManager.instance.primaryFocus?.focusInDirection(direction);
      appuis++;
      await Future<void>.delayed(Duration(milliseconds: ms));
    }
  }
  return appuis;
}

/// Fond pré-composé : l'image (cadrée comme « cover ») et ses deux voiles, dessinés une seule fois en 1280 × 720.
Future<ui.Image> composerFond(File f) async {
  const w = 1280.0, h = 720.0;
  final codec = await ui.instantiateImageCodec(await f.readAsBytes(), targetWidth: w.toInt());
  final image = (await codec.getNextFrame()).image;
  codec.dispose();
  final iw = image.width.toDouble(), ih = image.height.toDouble();
  final echelle = (w / iw) > (h / ih) ? w / iw : h / ih;
  final sw = w / echelle, sh = h / echelle;
  final source = Rect.fromLTWH((iw - sw) / 2, (ih - sh) / 2, sw, sh);
  final enregistreur = ui.PictureRecorder();
  Canvas(enregistreur, const Rect.fromLTWH(0, 0, w, h))
    ..drawImageRect(image, source, const Rect.fromLTWH(0, 0, w, h), Paint()..filterQuality = FilterQuality.medium)
    ..drawRect(
      const Rect.fromLTWH(0, 0, w * 0.7, h),
      Paint()
        ..shader = ui.Gradient.linear(Offset.zero, const Offset(w * 0.7, 0), const [
          Color(0xE6050507),
          Color(0x00050507),
        ]),
    )
    ..drawRect(
      const Rect.fromLTWH(0, h * 0.4, w, h * 0.6),
      Paint()
        ..shader = ui.Gradient.linear(const Offset(0, h), const Offset(0, h * 0.4), const [
          Color(0xF2050507),
          Color(0x00050507),
        ]),
    );
  final dessin = enregistreur.endRecording();
  final resultat = dessin.toImageSync(w.toInt(), h.toInt());
  dessin.dispose();
  image.dispose();
  return resultat;
}
