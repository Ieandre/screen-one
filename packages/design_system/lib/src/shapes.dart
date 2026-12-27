import 'dart:math';

import 'package:flutter/animation.dart';
import 'package:flutter/painting.dart';
import 'package:screen_one_design_system/src/colors.dart';

/// Margins and spaces of the component board (`CompFormes.dc.html`), in
/// board units.
abstract final class ScreenOneSpace {
  /// Left and right margin of the home screen, the catalog, the search and
  /// the settings.
  static const screenMargin = 120.0;

  /// Left and right margin of the player and of live TV.
  static const playerMargin = 96.0;

  /// Nothing important closer to the top or the bottom of the screen.
  static const safeEdge = 54.0;

  /// Between the title of a row and its pictures: once the selected picture
  /// has grown, 12 units at least stay free under the title.
  static const rowTitleGap = 38.0;

  /// The same, in the search.
  static const searchRowTitleGap = 34.0;

  /// From the bottom of the screen to a notification.
  static const notificationBottom = 72.0;

  /// From the top of the screen to the menu.
  static const menuTop = 40.0;

  /// From the top of the screen to the hint « ⌃ Menu ».
  static const menuHintTop = 30.0;

  /// From the top of the screen to the small logo of the main screens, at
  /// [screenMargin] from the left.
  static const logoTop = 52.0;
}

/// Radii of the component board. Buttons, the menu and notifications are
/// round at their ends: their radius is half their height.
abstract final class ScreenOneRadius {
  /// The main button, the rows of a list.
  static const button = 18.0;

  /// Channel logos, choices in a panel, keys of the parental code.
  static const choice = 16.0;

  /// Keys of the on-screen keyboard.
  static const key = 14.0;

  /// A card of the showcase rows: a title in 16:9.
  static const card = 14.0;

  /// Thumbnails.
  static const thumbnail = 12.0;

  /// Posters.
  static const poster = 10.0;

  /// The small posters fanned out on the card « Tout voir ».
  static const fanPoster = 8.0;

  /// Posters of the wall of « Ma liste ».
  static const wallPoster = 12.0;

  /// Posters of the single file of « Ma liste », at rest: they grow.
  static const filePoster = 13.0;

  /// The posters beside « Ma liste est vide ».
  static const emptyPoster = 16.0;

  /// The card under a channel's logo.
  static const logoCard = 18.0;

  /// Version badges.
  static const badge = 6.0;
}

/// Movement of the component board.
abstract final class ScreenOneMotion {
  /// The curve of everything that moves or grows: `cubic-bezier(.2, .8, .2,
  /// 1)`, fast at first, then gentle.
  static const curve = Cubic(0.2, 0.8, 0.2, 1);

  /// The curve of colors and fades: CSS `ease`.
  static const Curve ease = Curves.ease;

  /// The CSS `ease-in-out`: slow at both ends.
  static const Curve easeInOut = Curves.easeInOut;

  /// The menu at the top fading in or out, with [ease].
  static const menuFade = Duration(milliseconds: 320);

  /// The menu at the top dropping into place, or rising out of sight, with
  /// [curve].
  static const menuSlide = Duration(milliseconds: 420);

  /// The selection stepping forward (320 to 620 ms on the board: the
  /// shortest, for buttons and keys).
  static const grow = Duration(milliseconds: 320);

  /// A color changing with the selection (160 to 240 ms).
  static const color = Duration(milliseconds: 200);

  /// A poster or a thumbnail that steps forward, and lights up.
  static const lift = Duration(milliseconds: 380);

  /// What appears or fades away: the title under a poster.
  static const fade = Duration(milliseconds: 300);

  /// The glint that crosses a selected picture, once, after [glintDelay].
  static const glint = Duration(milliseconds: 1500);

  /// The wait before the glint, while the picture steps forward.
  static const glintDelay = Duration(milliseconds: 160);

  /// The pace of the glint: fast, then slowing down.
  static const glintCurve = Cubic(0.2, 0.7, 0.2, 1);

  /// A side panel that slides in or out.
  static const panel = Duration(milliseconds: 460);

  /// The settings of a section move to keep the one selected in sight.
  static const settingsScroll = Duration(milliseconds: 420);

  /// The playback bar that thickens, and its knob that appears.
  static const bar = Duration(milliseconds: 260);

  /// How long a notification stays.
  static const notification = Duration(milliseconds: 2400);

  /// A step of a countdown: « Lire maintenant » fills once a second.
  static const countdownStep = Duration(seconds: 1);

  /// A turn of the loading ring.
  static const spin = Duration(milliseconds: 900);

  /// A breath of the dot that waits for the phone: out, then in.
  static const breathe = Duration(milliseconds: 1600);

  /// How long what is on its way may take before its skeleton shows: what
  /// comes sooner never shows one, which would only flash.
  static const skeletonWait = Duration(milliseconds: 300);

  /// A breath of a skeleton, out then in: slow, for it only to look alive.
  static const skeletonBreathe = Duration(milliseconds: 2400);

  /// What the phone sent, coming into its line.
  static const received = Duration(milliseconds: 450);

  /// Between « Reçu » and « Vérification », for « Reçu » to be read.
  static const receivedPause = Duration(milliseconds: 900);

  /// Between two lines of « Vérification » that tick, one after the other;
  /// also before the first one.
  static const checkStep = Duration(milliseconds: 650);

  /// A line of « Vérification » coming out of the dark.
  static const checkLine = Duration(milliseconds: 500);

  /// A blink of the caret, seen then gone.
  static const caret = Duration(seconds: 1);

  /// A breath of the dot of the line being checked.
  static const checkBreathe = Duration(milliseconds: 1100);

  /// A sweep of the light under the part of the catalog being imported.
  static const importSweep = Duration(milliseconds: 1600);

  /// A line of what the sorting cleaned, as it fades in.
  static const ledgerLine = Duration(milliseconds: 600);

  /// Between two lines of what the sorting cleaned, as they appear.
  static const ledgerStep = Duration(milliseconds: 380);

  /// « Bonne séance », as it fades in: the show starts.
  static const showStart = Duration(milliseconds: 1400);

  /// The banner of a live channel, as it fades in or out.
  static const liveBanner = Duration(milliseconds: 420);

  /// The banner of a live channel, as it rises or sinks.
  static const liveBannerSlide = Duration(milliseconds: 520);

  /// How long the banner of a live channel stays after the last press.
  static const liveBannerShown = Duration(seconds: 5);

  /// The card of a number being typed, as it fades in or out.
  static const numberEntry = Duration(milliseconds: 220);

  /// The card of a number being typed, as it drops in.
  static const numberEntrySlide = Duration(milliseconds: 320);

  /// The dot of « En direct », from bright to faint and back.
  static const liveDot = Duration(seconds: 2);

  /// How long a number being typed waits for its next figure.
  static const numberWait = Duration(milliseconds: 1500);

  /// How long a number of three figures waits before it is gone to.
  static const numberLastWait = Duration(milliseconds: 500);

  /// The row of pills of the guide, its ruler and its programmes, as they
  /// slide.
  static const pillRow = Duration(milliseconds: 450);

  /// The name coming out from behind the 1, at the opening of the app
  /// (`Ouverture.dc.html`), with [curve].
  static const curtainName = Duration(milliseconds: 650);

  /// The name of the app fading in as it comes out, with [ease].
  static const curtainNameFade = Duration(milliseconds: 400);

  /// The curtain of the opening going up, from the logo leaving the middle
  /// to the first screen settled in place.
  static const curtainLift = Duration(milliseconds: 1600);

  /// The logo of the opening gliding to its place on the first screen,
  /// with [curtainGlideCurve].
  static const curtainGlide = Duration(milliseconds: 950);

  /// The pace of the logo gliding to its place: away at once, slow into
  /// place. It answers the hit of the opening sound, which a slow start
  /// would leave alone (DECISIONS.md, point 6).
  static const Cubic curtainGlideCurve = curve;

  /// The first screen lighting up under the curtain, with [ease].
  static const curtainVeil = Duration(milliseconds: 1000);

  /// How long the opening waits for the pictures of the first screen,
  /// once the rest of it is ready.
  static const curtainPictureWait = Duration(milliseconds: 1200);

  /// How long the opening lasts before it says why it takes long, if it
  /// knows: the app was updated, and prepares what it keeps.
  static const curtainLate = Duration(seconds: 2);

  /// What the opening says when it takes long, fading in with [ease].
  static const curtainLateFade = Duration(milliseconds: 500);

  /// The line under the logo, as it fills with what is done.
  static const curtainProgress = Duration(milliseconds: 400);

  /// The backdrop of a title, from one title to the next.
  static const titleBackdrop = Duration(milliseconds: 950);

  /// The slow zoom of the backdrop of a title, one way.
  static const titleBackdropZoom = Duration(seconds: 36);

  /// The banner of a title coming in: it waits [heroWait], then fades in
  /// over [heroFade] and moves into place over [heroMove], with [curve].
  static const heroWait = Duration(milliseconds: 140);

  /// See [heroWait].
  static const heroFade = Duration(milliseconds: 560);

  /// See [heroWait].
  static const heroMove = Duration(milliseconds: 720);

  /// The banner of a title going away.
  static const heroLeave = Duration(milliseconds: 240);

  /// The showcase rows moving up or down, with [curve].
  static const showcaseRows = Duration(milliseconds: 640);

  /// A showcase row sliding left or right, with [curve].
  static const showcaseRow = Duration(milliseconds: 560);

  /// A showcase row fading in or out, with [ease].
  static const showcaseRowFade = Duration(milliseconds: 420);

  /// What lies behind the guide, from one channel to the next.
  static const backdrop = Duration(milliseconds: 700);

  /// How long the mouse stays on a poster before it is selected, where
  /// passing over it must not.
  static const pointed = Duration(milliseconds: 140);

  /// How long the guide waits, while the remote moves fast, before what
  /// lies behind it follows (CLAUDE.md, « Fond préparé »).
  static const backdropWait = Duration(milliseconds: 300);

  /// A panel over a live channel sliding in or out, with [curve]: the
  /// mini-guide and its left column, its rows pushed aside, and the options.
  static const livePanelSlide = Duration(milliseconds: 560);

  /// A panel over a live channel, or the screen under it, fading in or out,
  /// with [ease].
  static const livePanelFade = Duration(milliseconds: 420);

  /// The subtitles moving up over the controls, or back down, with [curve].
  static const subtitlesMove = Duration(milliseconds: 420);

  /// The technical information fading in or out, with [ease].
  static const techFade = Duration(milliseconds: 320);

  /// A trouble (`ErreurChaine.dc.html`) fading in, or out.
  static const troubleFade = Duration(milliseconds: 500);

  /// A trouble rising into place as it fades in.
  static const troubleRise = Duration(milliseconds: 600);

  /// A place of « Mes chaînes » dims, or lights up again.
  static const channelTileFade = Duration(milliseconds: 260);

  /// The rows of a panel of the guide (`GuideTV.dc.html`) scrolling.
  static const pickScroll = Duration(milliseconds: 420);

  /// An action of a row of a panel of the guide stepping forward.
  static const pickAction = Duration(milliseconds: 200);

  /// An action of a row of a panel of the guide lighting up.
  static const pickActionColor = Duration(milliseconds: 160);

  /// A grid of posters scrolling, and its posters sliding to their new
  /// places when the order changes, with [curve].
  static const gridMove = Duration(milliseconds: 620);

  /// The posters of « Ma liste » making room for the one selected, with
  /// [curve].
  static const myListMove = Duration(milliseconds: 520);

  /// What « Ma liste » says of a title waits for the remote to stop this
  /// long: the titles passed by are never built.
  static const myListWait = Duration(milliseconds: 140);

  /// The color behind a grid of posters, from one poster to the next.
  static const ambient = Duration(milliseconds: 900);

  /// The dots of the parental code shaking, at a wrong code.
  static const pinShake = Duration(milliseconds: 420);

  /// The four digits of the parental code shown filled, before they are
  /// checked.
  static const pinCheck = Duration(milliseconds: 260);
}

/// How much the selection steps forward: ×1.05 to ×1.10 on the board.
abstract final class ScreenOneScale {
  /// Buttons in glass and discreet buttons.
  static const button = 1.05;

  /// An option of a live channel, selected.
  static const option = 1.02;

  /// The main button, keys and digits.
  static const mainButton = 1.06;

  /// A pill of the guide, or the card of a channel in its grid.
  static const pill = 1.05;

  /// An action of a row of a panel of the guide, lit.
  static const pickAction = 1.04;

  /// A round button of the player, which widens: at once, with no growth.
  static const playerButton = 1.08;

  /// A round button of a title's page.
  static const roundButton = 1.10;

  /// A poster, selected.
  static const poster = 1.09;

  /// A poster of the wall of « Ma liste », selected.
  static const wallPoster = 1.08;

  /// A poster of the single file of « Ma liste », selected.
  static const filePoster = 1.4;

  /// A selected card of the showcase rows.
  static const card = 1.09;

  /// An episode's thumbnail, selected.
  static const thumbnail = 1.06;

  /// An avatar, selected.
  static const avatar = 1.06;

  /// A place of « Mes chaînes », selected.
  static const channelTile = 1.08;

  /// The avatar at the top right of the main screens, selected.
  static const menuAvatar = 1.08;

  /// A color of the editor of a profile, selected.
  static const swatch = 1.16;
}

/// Shadows of the component board, converted from their CSS values.
abstract final class ScreenOneShadows {
  /// Under what is selected.
  static final List<BoxShadow> selection = [
    css(const Color(0x80000000), y: 16, blur: 36),
  ];

  /// Under a round button that is selected.
  static final List<BoxShadow> roundSelection = [
    css(const Color(0x80000000), y: 18, blur: 40),
  ];

  /// Under the white plate of the QR code.
  static final List<BoxShadow> qrPlate = [
    css(const Color(0x80000000), y: 30, blur: 80),
  ];

  /// Under the main button, at rest.
  static final List<BoxShadow> mainButton = [
    css(const Color(0x66000000), y: 10, blur: 28),
  ];

  /// Under the main button, selected: a golden glow, and a shadow.
  static final List<BoxShadow> mainButtonSelected = [
    css(ScreenOneColors.champagne.withValues(alpha: 0.3), y: 26, blur: 56),
    css(const Color(0x73000000), y: 12, blur: 24),
  ];

  /// Under a poster or a thumbnail, at rest.
  static final List<BoxShadow> picture = [
    css(const Color(0x59000000), y: 10, blur: 26),
  ];

  /// Under a selected poster.
  static final List<BoxShadow> posterSelected = [
    css(const Color(0x9E000000), y: 40, blur: 70),
    css(const Color(0x66000000), y: 12, blur: 24),
  ];

  /// Under the posters at the sides of the card « Tout voir ».
  static final List<BoxShadow> fanPoster = [
    css(const Color(0x80000000), y: 14, blur: 30),
  ];

  /// Under the poster in front, on the card « Tout voir ».
  static final List<BoxShadow> fanPosterFront = [
    css(const Color(0x8C000000), y: 18, blur: 36),
  ];

  /// Under a selected thumbnail.
  static final List<BoxShadow> thumbnailSelected = [
    css(const Color(0x9E000000), y: 30, blur: 60),
  ];

  /// Under the card of a channel's logo.
  static final List<BoxShadow> logoCard = [
    css(const Color(0x73000000), y: 18, blur: 40),
  ];

  /// Under an avatar, at rest.
  static final List<BoxShadow> avatar = [
    css(const Color(0x66000000), y: 14, blur: 34),
  ];

  /// Under a selected avatar.
  static final List<BoxShadow> avatarSelected = [
    css(const Color(0x8C000000), y: 24, blur: 50),
  ];

  /// Under a suggested country, selected: as under an avatar.
  static final List<BoxShadow> countryCardSelected = avatarSelected;

  /// Under another country, selected.
  static final List<BoxShadow> countryChipSelected = [
    css(const Color(0x8C000000), y: 18, blur: 40),
  ];

  /// Under a place of « Mes chaînes », selected, beyond its white ring.
  static final List<BoxShadow> channelTileSelected = [
    css(const Color(0x8C000000), y: 20, blur: 44),
  ];

  /// On the left of a side panel.
  static final List<BoxShadow> panel = [
    css(const Color(0x80000000), x: -30, blur: 80),
  ];

  /// Under the knob of the playback bar.
  static final List<BoxShadow> playbackKnob = [
    css(const Color(0x80000000), y: 4, blur: 16),
  ];

  /// Under the knob of a switch.
  static final List<BoxShadow> knob = [
    css(const Color(0x59000000), y: 2, blur: 6),
  ];

  /// [shadows] as they appear, [t] from 0 to 1. Nothing at 0, which would
  /// still cost its blur.
  static List<BoxShadow>? fadeIn(List<BoxShadow> shadows, double t) =>
      t <= 0 ? null : lerp(const [], shadows, t);

  /// From the shadows [a] to the shadows [b], [t] from 0 to 1, as CSS goes
  /// from one to the other: a shadow that one of them lacks comes from
  /// nothing, or goes to nothing.
  static List<BoxShadow> lerp(List<BoxShadow> a, List<BoxShadow> b, double t) {
    if (t <= 0) return a;
    if (t >= 1) return b;
    BoxShadow at(List<BoxShadow> list, List<BoxShadow> other, int index) =>
        index < list.length
        ? list[index]
        : BoxShadow(color: other[index].color.withAlpha(0));
    return [
      for (var index = 0; index < max(a.length, b.length); index++)
        BoxShadow.lerp(at(a, b, index), at(b, a, index), t)!,
    ];
  }

  /// A CSS shadow: its blur is twice the standard deviation of the gaussian,
  /// where Flutter's [BoxShadow.blurRadius] has its own scale.
  static BoxShadow css(
    Color color, {
    required double blur,
    double x = 0,
    double y = 0,
  }) {
    final sigma = blur / 2;
    return BoxShadow(
      color: color,
      offset: Offset(x, y),
      blurRadius: sigma <= 0.5 ? 0 : (sigma - 0.5) / 0.57735,
    );
  }
}
