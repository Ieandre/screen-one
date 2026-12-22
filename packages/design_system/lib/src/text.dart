import 'package:flutter/widgets.dart';
import 'package:screen_one_design_system/src/colors.dart';

/// The type scale of the component board (`CompCouleurs.dc.html`), in board
/// units (see `DesignCanvas`).
///
/// Titles are in Inter Tight, running text in Inter, addresses in JetBrains
/// Mono: the three fonts come with the app (`fonts/`, OFL). Line heights are
/// spread evenly above and below the text, as on the web pages of the board.
abstract final class ScreenOneText {
  static const _package = 'screen_one_design_system';

  /// Title of a screen: « Films ».
  static const screenTitle = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.titles,
    fontWeight: FontWeight.w600,
    fontSize: 64,
    height: 72 / 64,
    letterSpacing: 64 * -0.025,
    color: ScreenOneColors.text,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// Title of a panel: « Audio et sous-titres ».
  static const panelTitle = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.titles,
    fontWeight: FontWeight.w600,
    fontSize: 40,
    height: 48 / 40,
    letterSpacing: 40 * -0.02,
    color: ScreenOneColors.text,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// Title of a row: « À la une ce soir ».
  static const rowTitle = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.titles,
    fontWeight: FontWeight.w600,
    fontSize: 30,
    height: 36 / 30,
    letterSpacing: 30 * -0.015,
    color: ScreenOneColors.text,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// Running text, summaries.
  static const body = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w400,
    fontSize: 26,
    height: 38 / 26,
    color: ScreenOneColors.textBody,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// Running text, where room is short.
  static const bodySmall = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w400,
    fontSize: 23,
    height: 36 / 23,
    color: ScreenOneColors.textBody,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// The main button: « Lecture ».
  static const buttonLarge = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w600,
    fontSize: 25,
    height: 28 / 25,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// Buttons in glass, discreet buttons, rows of a setting.
  static const button = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w600,
    fontSize: 23,
    height: 28 / 23,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// The top menu, tabs and sorts.
  static const choice = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w600,
    fontSize: 22,
    height: 28 / 22,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// Small buttons: the player's, the wide keys of the keyboard.
  static const buttonSmall = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w600,
    fontSize: 21,
    height: 26 / 21,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// Secondary information: « 2026 · Aventure, Action · 2 h 52 ».
  static const secondary = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w500,
    fontSize: 20,
    height: 26 / 20,
    color: ScreenOneColors.textSecondary,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// Small labels, always in lower case: « audio ».
  static const label = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w600,
    fontSize: 18,
    height: 24 / 18,
    color: ScreenOneColors.textHint,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// The smallest text, under the main button's label: « S3 · É2 ».
  static const caption = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w600,
    fontSize: 16,
    height: 20 / 16,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// Addresses: « fournisseur.example ».
  static const address = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.code,
    fontWeight: FontWeight.w400,
    fontSize: 20,
    height: 26 / 20,
    color: ScreenOneColors.textSecondary,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// A letter of the on-screen keyboard.
  static const key = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w600,
    fontSize: 28,
    height: 34 / 28,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// A key of the keyboard of addresses: a character, lower or upper case.
  static const typingKey = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w500,
    fontSize: 26,
    height: 32 / 26,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// A digit of the parental code.
  static const digit = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w500,
    fontSize: 32,
    height: 38 / 32,
    leadingDistribution: TextLeadingDistribution.even,
  );
}

/// Text of the pictures (`CompAffiches.dc.html`): posters, thumbnails,
/// channels, avatars, badges and ratings.
abstract final class ScreenOnePictureText {
  static const _package = 'screen_one_design_system';

  /// The title under the selected poster.
  static const posterTitle = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w600,
    fontSize: 21,
    height: 26 / 21,
    color: ScreenOneColors.text,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// The year under the selected poster, after its rating: « · 2008 ».
  static const posterDetail = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w400,
    fontSize: 19,
    height: 24 / 19,
    color: ScreenOneColors.textSecondary,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// Above the title of an episode: « Épisode 2 · En cours ».
  static const thumbnailLabel = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w600,
    fontSize: 18,
    height: 22 / 18,
    color: ScreenOneColors.textHint,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// The title of an episode: « Le Cadeau des Hommes ».
  static const thumbnailTitle = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w600,
    fontSize: 23,
    height: 30 / 23,
    color: ScreenOneColors.textBody,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// The name of a channel without a logo: « Paris Première ».
  static const channelName = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.titles,
    fontWeight: FontWeight.w600,
    fontSize: 30,
    height: 36 / 30,
    letterSpacing: 30 * -0.01,
    color: ScreenOneColors.text,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// The name of a channel without a logo, when it is long.
  static const channelNameLong = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.titles,
    fontWeight: FontWeight.w600,
    fontSize: 22,
    height: 28 / 22,
    letterSpacing: 22 * -0.01,
    color: ScreenOneColors.text,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// The initial on an avatar 124 units wide: it grows with the avatar.
  static const initial = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.titles,
    fontWeight: FontWeight.w500,
    fontSize: 56,
    height: 1,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// The name under an avatar: « Camille ».
  static const profileName = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w500,
    fontSize: 23,
    height: 28 / 23,
    color: ScreenOneColors.textSecondary,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// The name under the selected avatar.
  static const profileNameSelected = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w600,
    fontSize: 23,
    height: 28 / 23,
    color: ScreenOneColors.text,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// Under the name of a child's profile: « Enfant, jusqu'à 10 ans ».
  static const profileDetail = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w400,
    fontSize: 17,
    height: 22 / 17,
    color: ScreenOneColors.textHint,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// A version badge: « 4K », « VOSTFR ».
  static const badge = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w600,
    fontSize: 17,
    height: 21 / 17,
    letterSpacing: 17 * 0.04,
    color: ScreenOneColors.text,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// The rating of a title: « 8,0 ».
  static const rating = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.titles,
    fontWeight: FontWeight.w600,
    fontSize: 28,
    height: 32 / 28,
    letterSpacing: 28 * -0.01,
    color: ScreenOneColors.text,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// After the rating: « sur 10 · 5 903 votes ».
  static const ratingDetail = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w400,
    fontSize: 20,
    height: 26 / 20,
    color: ScreenOneColors.textSecondary,
    leadingDistribution: TextLeadingDistribution.even,
  );
}

/// Text of the lists, panels and messages (`CompListes.dc.html`).
abstract final class ScreenOneListText {
  static const _package = 'screen_one_design_system';

  /// The name of a setting: « Qualité ».
  static const settingLabel = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w500,
    fontSize: 26,
    height: 32 / 26,
    color: ScreenOneColors.text,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// The value of a setting: « La meilleure possible ».
  static const settingValue = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w400,
    fontSize: 23,
    height: 30 / 23,
    color: ScreenOneColors.settingValue,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// A choice in a panel: « Chaque nuit ».
  static const choice = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w500,
    fontSize: 25,
    height: 30 / 25,
    color: ScreenOneColors.text,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// A choice in a panel, made or selected.
  static const choiceMade = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w600,
    fontSize: 25,
    height: 30 / 25,
    color: ScreenOneColors.text,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// What a panel explains, under its title.
  static const panelText = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w400,
    fontSize: 22,
    height: 32 / 22,
    color: ScreenOneColors.textSecondary,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// The time aimed at, in the bubble of the playback bar: « 28:12 ».
  static const bubbleTime = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w600,
    fontSize: 26,
    height: 32 / 26,
    color: ScreenOneColors.text,
    fontFeatures: [FontFeature.tabularFigures()],
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// The jump, in the bubble of the playback bar: « +1 min ».
  static const bubbleJump = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w600,
    fontSize: 19,
    height: 24 / 19,
    color: ScreenOneColors.champagne,
    fontFeatures: [FontFeature.tabularFigures()],
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// The times under the playback bar: « 28:12 », « −40:48 ».
  static const playbackTime = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w500,
    fontSize: 22,
    height: 28 / 22,
    color: ScreenOneColors.playbackTime,
    fontFeatures: [FontFeature.tabularFigures()],
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// A notification: « Liste mise à jour ».
  static const notification = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w500,
    fontSize: 24,
    height: 30 / 24,
    color: ScreenOneColors.text,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// What lies above: « Menu ».
  static const hint = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w500,
    fontSize: 18,
    height: 24 / 18,
    color: ScreenOneColors.textSecondary,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// What is searched for, as it is typed: « dune ».
  static const searchQuery = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.titles,
    fontWeight: FontWeight.w600,
    fontSize: 44,
    height: 52 / 44,
    letterSpacing: 44 * -0.02,
    color: ScreenOneColors.text,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// A section of the settings, at rest: « Lecture ».
  static const section = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w500,
    fontSize: 27,
    height: 34 / 27,
    color: ScreenOneColors.sectionRest,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// A section of the settings, current or selected.
  static const sectionMade = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w600,
    fontSize: 27,
    height: 34 / 27,
    color: ScreenOneColors.text,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// The title of the subscription in use: « Votre abonnement ».
  static const subscriptionTitle = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.titles,
    fontWeight: FontWeight.w600,
    fontSize: 34,
    height: 42 / 34,
    letterSpacing: 34 * -0.015,
    color: ScreenOneColors.text,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// The name of its server.
  static const subscriptionAddress = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.code,
    fontWeight: FontWeight.w400,
    fontSize: 20,
    height: 28 / 20,
    color: ScreenOneColors.textHint,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// What is known of it: « Actif jusqu'au 14 mars 2027 ».
  static const subscriptionFacts = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w400,
    fontSize: 22,
    height: 30 / 22,
    color: ScreenOneColors.textMenu,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// « Version 1.0.0 », in « À propos ».
  static const TextStyle aboutVersion = subscriptionFacts;

  /// What the app is, in « À propos ».
  static const aboutLegal = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w400,
    fontSize: 20,
    height: 28 / 20,
    color: ScreenOneColors.textHint,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// A note under the settings: the mention of TMDB.
  static const settingsNote = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w400,
    fontSize: 20,
    height: 30 / 20,
    color: ScreenOneColors.textHint,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// The text of a license, in « Logiciels utilisés ».
  static const licenseText = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.code,
    fontWeight: FontWeight.w400,
    fontSize: 18,
    height: 28 / 18,
    color: ScreenOneColors.textBody,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// The label of a line of information: « Lecteur ».
  static const TextStyle infoLabel = aboutLegal;

  /// Its value: « ExoPlayer ».
  static const infoValue = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w500,
    fontSize: 23,
    height: 30 / 23,
    color: ScreenOneColors.text,
    leadingDistribution: TextLeadingDistribution.even,
  );
}

/// Text of the showcase screens: the home, Films and Séries
/// (`DirectionB.dc.html`, `Catalogue.dc.html`).
abstract final class ScreenOneShowcaseText {
  static const _package = 'screen_one_design_system';

  /// The name of a title without a logo, in the banner.
  static const heroTitle = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.titles,
    fontWeight: FontWeight.w600,
    fontSize: 76,
    height: 84 / 76,
    letterSpacing: 76 * -0.025,
    color: ScreenOneColors.text,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// The line of the banner after the rating: « 2026 · Drame · 2 h 30 ».
  static const heroInfo = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w500,
    fontSize: 23,
    height: 28 / 23,
    color: ScreenOneColors.heroInfo,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// The summary in the banner, on three lines.
  static const heroOverview = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w400,
    fontSize: 24,
    height: 1.5,
    color: ScreenOneColors.heroOverview,
    shadows: [
      Shadow(color: Color(0x8C000000), offset: Offset(0, 2), blurRadius: 14),
    ],
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// After the progress bar of the banner: « S2 · É4 · Il reste 23 min ».
  static const heroProgress = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w500,
    fontSize: 21,
    height: 26 / 21,
    color: ScreenOneColors.heroProgress,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// The name of a title without a logo, on its card.
  static const cardTitle = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.titles,
    fontWeight: FontWeight.w600,
    fontSize: 30,
    height: 34 / 30,
    letterSpacing: 30 * -0.015,
    color: ScreenOneColors.text,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// The name of a title composed in place of its logo, [size] large.
  static TextStyle titleName(double size, {required double height}) =>
      TextStyle(
        package: _package,
        fontFamily: ScreenOneFonts.titles,
        fontWeight: FontWeight.w600,
        fontSize: size,
        height: height,
        letterSpacing: size * -0.025,
        color: ScreenOneColors.text,
        leadingDistribution: TextLeadingDistribution.even,
      );

  /// Under the name of a title, in the banner: « Chute libre ».
  static const heroSubtitle = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.titles,
    fontWeight: FontWeight.w500,
    fontSize: 38,
    height: 44 / 38,
    letterSpacing: 38 * -0.015,
    color: ScreenOneColors.heroSubtitle,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// Under the name of a title, on its card.
  static const cardSubtitle = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.titles,
    fontWeight: FontWeight.w500,
    fontSize: 19,
    height: 24 / 19,
    letterSpacing: 19 * -0.01,
    color: ScreenOneColors.cardSubtitle,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// Under the name of a title, on its poster.
  static const posterSubtitle = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w500,
    fontSize: 15,
    height: 19 / 15,
    color: ScreenOneColors.posterSubtitle,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// In place of the banner, without a title to show: « Votre catalogue
  /// arrive ».
  static const messageTitle = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.titles,
    fontWeight: FontWeight.w600,
    fontSize: 48,
    height: 56 / 48,
    letterSpacing: 48 * -0.02,
    color: ScreenOneColors.text,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// Under [messageTitle]: what comes, or what to do.
  static const messageText = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w400,
    fontSize: 24,
    height: 34 / 24,
    color: ScreenOneColors.textSecondary,
    leadingDistribution: TextLeadingDistribution.even,
  );
}

/// Text of « Ma liste » (`MaListe.dc.html`).
abstract final class ScreenOneMyListText {
  static const _package = 'screen_one_design_system';

  /// The name of the title selected, beside its poster.
  static const fileTitle = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.titles,
    fontWeight: FontWeight.w600,
    fontSize: 48,
    height: 54 / 48,
    letterSpacing: 48 * -0.025,
    color: ScreenOneColors.text,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// What follows « : » in it, under it.
  static const fileSubtitle = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.titles,
    fontWeight: FontWeight.w500,
    fontSize: 30,
    height: 38 / 30,
    letterSpacing: 30 * -0.02,
    color: ScreenOneColors.textBody,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// The name of the title selected, at the left of the wall.
  static const wallTitle = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.titles,
    fontWeight: FontWeight.w600,
    fontSize: 46,
    height: 52 / 46,
    letterSpacing: 46 * -0.025,
    color: ScreenOneColors.text,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// What follows « : » in it, under it.
  static const wallSubtitle = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.titles,
    fontWeight: FontWeight.w500,
    fontSize: 28,
    height: 36 / 28,
    letterSpacing: 28 * -0.02,
    color: ScreenOneColors.textBody,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// The genres of the title selected.
  static const genres = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w400,
    fontSize: 23,
    height: 32 / 23,
    color: ScreenOneColors.textBody,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// The summary of the title selected.
  static const overview = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w400,
    fontSize: 23,
    height: 34 / 23,
    color: ScreenOneColors.heroOverview,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// After its progress bar: « Il reste 1 h 12 ».
  static const progress = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w500,
    fontSize: 20,
    height: 28 / 20,
    color: ScreenOneColors.heroInfo,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// Above the posters of the single file: « À continuer ».
  static const part = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w500,
    fontSize: 22,
    height: 30 / 22,
    color: ScreenOneColors.textSecondary,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// Under a poster of the single file, or on one without its picture.
  static const caption = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w600,
    fontSize: 23,
    height: 30 / 23,
    color: ScreenOneColors.text,
    leadingDistribution: TextLeadingDistribution.even,
  );
}

/// The families of the three fonts, as `pubspec.yaml` declares them.
abstract final class ScreenOneFonts {
  /// Inter Tight, for titles.
  static const titles = 'InterTight';

  /// Inter, for running text, buttons and labels.
  static const text = 'Inter';

  /// JetBrains Mono, for addresses.
  static const code = 'JetBrainsMono';
}
