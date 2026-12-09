import 'package:flutter/widgets.dart';

/// Colors of the component board (`CompCouleurs.dc.html`).
abstract final class ScreenOneColors {
  /// Background of every screen.
  ///
  /// Repeated in the Android launch theme (`app/android/.../colors.xml`),
  /// which is shown before Flutter starts.
  static const background = Color(0xFF050507);

  /// In place of a picture that is missing or not loaded yet.
  static const missingImage = Color(0xFF141418);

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
}
