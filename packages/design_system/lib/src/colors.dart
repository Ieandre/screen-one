import 'package:flutter/widgets.dart';

/// Colors of the component board (`CompCouleurs.dc.html`).
abstract final class ScreenOneColors {
  /// Background of every screen.
  ///
  /// Repeated in the Android launch theme (`app/android/.../colors.xml`),
  /// which is shown before Flutter starts.
  static const background = Color(0xFF050507);

  /// Under a live channel: nothing, for the video lies under the screens
  /// on Android, and shows through.
  static const clear = Color(0x00000000);

  /// In place of a picture that is missing or not loaded yet.
  static const missingImage = Color(0xFF141418);

  /// Behind a title without any picture: each a light, at the top right,
  /// and the dark around it (`ImagesCas.dc.html`).
  static const List<(Color, Color)> titleGrounds = [
    (Color(0xFF34415A), Color(0xFF0E1219)),
    (Color(0xFF4A3238), Color(0xFF150F11)),
    (Color(0xFF33463C), Color(0xFF0D1310)),
    (Color(0xFF4A3E30), Color(0xFF15110D)),
    (Color(0xFF3C3654), Color(0xFF100E18)),
  ];

  /// What follows the name of a title, under it, in the banner: 78 %.
  static const heroSubtitle = Color(0xC7F5F5F7);

  /// The same on a card: 82 %.
  static const cardSubtitle = Color(0xD1F5F5F7);

  /// The same on a poster: 72 %.
  static const posterSubtitle = Color(0xB8F5F5F7);

  /// The shapes of a skeleton, in place of what is on its way: white, 8 %.
  /// Over the background, as dark as a missing picture; over a backdrop,
  /// it lets it show through.
  static const skeleton = Color(0x14F5F5F7);

  /// Tint of the glass of panels, menus and notifications, over its blur.
  static const glass = Color(0x9E16161A);

  /// Tint of the glass where it is not blurred (light effects): the same
  /// color, 92 % opaque.
  static const glassOpaque = Color(0xEB16161A);

  /// A button at rest, on glass or over a picture: white, 12 %.
  static const buttonRest = Color(0x1FFFFFFF);

  /// A round button at rest: white, 10 %.
  static const roundButtonRest = Color(0x1AFFFFFF);

  /// A key of the on-screen keyboard or of the parental code, at rest.
  static const keyRest = Color(0x12FFFFFF);

  /// What is selected: it turns white.
  static const selection = Color(0xFFF5F5F7);

  /// Text and icons on the selection.
  static const onSelection = Color(0xFF0B0B0E);

  /// Over the screen, under a panel: black, 45 %.
  static const scrim = Color(0x73000000);

  /// A choice made (the current page, the sort in use, a switch that is on).
  static const champagne = Color(0xFFE3C07E);

  /// Top of the champagne material of the main button.
  static const champagneTop = Color(0xFFE8C98C);

  /// Bottom of the champagne material of the main button.
  static const champagneBottom = Color(0xFFDBB572);

  /// Top of the champagne material, selected.
  static const champagneSelectedTop = Color(0xFFF5DDAB);

  /// Bottom of the champagne material, selected.
  static const champagneSelectedBottom = Color(0xFFE7C687);

  /// Something wrong, on the dark background.
  static const alert = Color(0xFFFF6B63);

  /// Something wrong, on the white selection.
  static const alertOnSelection = Color(0xFFC4302B);

  /// Titles, selected text.
  static const text = Color(0xFFF5F5F7);

  /// Running text, summaries: 74 %.
  static const textBody = Color(0xBDF5F5F7);

  /// What a discreet button says: 72 %.
  static const textDiscreet = Color(0xB8F5F5F7);

  /// The items of the top menu, at rest: 78 %.
  static const textMenu = Color(0xC7F5F5F7);

  /// Secondary information: 62 %.
  static const textSecondary = Color(0x9EF5F5F7);

  /// Small labels and hints: 50 %.
  static const textHint = Color(0x80F5F5F7);

  /// The thin edge inside a poster or a thumbnail, at rest: white, 6 %.
  static const edge = Color(0x0FFFFFFF);

  /// The edge of a poster or a thumbnail, selected: white, 22 %.
  static const edgeSelected = Color(0x38FFFFFF);

  /// The glint that crosses a picture, once, as it is selected: white, 24 %.
  static const glint = Color(0x3DFFFFFF);

  /// The dark card under a channel's logo: 82 %.
  static const logoCard = Color(0xD1141418);

  /// What is left to watch, on a progress bar: white, 28 %.
  static const progressTrack = Color(0x47FFFFFF);

  /// The edge of a version badge: « 4K », « VF ».
  static const badgeEdge = Color(0x73F5F5F7);

  /// The light on top of an avatar: white, 28 %.
  static const avatarLight = Color(0x47FFFFFF);

  /// The avatar that adds a profile, at rest: its fill.
  static const addProfile = Color(0x0AF5F5F7);

  /// The avatar that adds a profile, selected: its fill.
  static const addProfileSelected = Color(0x24F5F5F7);

  /// The edge of the avatar that adds a profile, at rest.
  static const addProfileEdge = Color(0x38F5F5F7);

  /// The edge of the avatar that adds a profile, selected.
  static const addProfileEdgeSelected = Color(0xE6F5F5F7);

  /// The sign of the avatar that adds a profile: « + ».
  static const addProfileSign = Color(0xCCF5F5F7);

  /// The value of a setting, at rest: « La meilleure possible », 60 %.
  static const settingValue = Color(0x99F5F5F7);

  /// The value of a setting, on the white selection.
  static const settingValueOnSelection = Color(0xFF52525B);

  /// A section of the settings, current but not selected: white, 8 %.
  static const sectionCurrent = Color(0x14FFFFFF);

  /// A section of the settings, at rest: 58 %.
  static const sectionRest = Color(0x94F5F5F7);

  /// The track of a switch that is off, on the white selection: black, 16 %.
  static const switchOffOnSelection = Color(0x29000000);

  /// The tint of a side panel: 94 %.
  static const panel = Color(0xF016161A);

  /// The track of the playback bar: white, 22 %.
  static const playbackTrack = Color(0x38FFFFFF);

  /// What is already loaded, on the playback bar: white, 32 %.
  static const playbackBuffered = Color(0x52FFFFFF);

  /// The time played, under the playback bar.
  static const playbackTime = Color(0xFFE4E4E7);

  /// The time left, under the playback bar: 70 %.
  static const playbackTimeLeft = Color(0xB3F5F5F7);

  /// The tint of the bubble above the playback bar, over the video.
  static const playbackBubble = Color(0xC7141418);

  /// The track of a thin progress line, for a new attempt: white, 14 %.
  static const thinTrack = Color(0x24FFFFFF);

  /// The tint of a notification: « Liste mise à jour ».
  static const notification = Color(0xCC1C1C20);

  /// The track of the loading ring: white, 18 %.
  static const ringTrack = Color(0x2EFFFFFF);

  /// The line of the banner after the rating.
  static const heroInfo = Color(0xFFE4E4E7);

  /// The summary in the banner.
  static const heroOverview = Color(0xFFD9D9DE);

  /// The text after the progress bar of the banner.
  static const heroProgress = Color(0xFFD4D4D8);

  /// The track of the progress bar of the banner.
  static const heroProgressTrack = Color(0x40FFFFFF);

  /// The veils over the backdrop of a title, that keep its text readable:
  /// the dark of the background, more or less clear.
  static const Color veil = background;

  /// The shade at the bottom of a card, under the logo of its title.
  static const cardShade = Color(0xBF000000);

  /// The card « Tout voir » at the end of a row, at rest.
  static const seeAllRest = Color(0x12FFFFFF);

  /// Behind a grid of posters, before a poster gives its color.
  static const ambientRest = Color(0xFF141419);

  /// The veil over the color behind a grid of posters, from its clear
  /// corner (top left) to its dark edge: the dark of the background.
  static const ambientVeilClear = Color(0x00050507);

  /// See [ambientVeilClear].
  static const ambientVeilMiddle = Color(0xCC050507);

  /// See [ambientVeilClear].
  static const Color ambientVeilDark = background;

  /// The round mark of a grid with nothing in it.
  static const emptyMark = Color(0x14FFFFFF);
}

/// When a title's logo can be read over the dark backdrops (`EvenLogo`).
abstract final class ScreenOneLegibility {
  /// The relative luminance of a light pixel of a logo: 0.08, a contrast
  /// of 2.6 over a near black backdrop. The red of a poster still is.
  static const lightLogo = 0.08;

  /// The share of light pixels a logo needs; below, its name shows
  /// instead.
  static const lightShare = 0.2;
}
