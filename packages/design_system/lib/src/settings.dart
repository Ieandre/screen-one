import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:screen_one_design_system/src/colors.dart';
import 'package:screen_one_design_system/src/pairing.dart';
import 'package:screen_one_design_system/src/selectable.dart';
import 'package:screen_one_design_system/src/shapes.dart';
import 'package:screen_one_design_system/src/text.dart';

/// « Paramètres » (`Parametres.dc.html`): the small [logo] and the [title]
/// at the top; the [sections] on the left; on the right, the settings of
/// the section shown ([panel], a [SettingsList]); over them, the [sheet]
/// where a setting is chosen (a `SidePanel`), and a [notification] at the
/// bottom.
class SettingsLayout extends StatelessWidget {
  /// The settings.
  const new({
    required this.logo,
    required this.title,
    required this.sections,
    required this.panel,
    this.sheet,
    this.notification,
    super.key,
  });

  /// A small `ScreenOneLogo`.
  final Widget logo;

  /// « Paramètres ».
  final String title;

  /// The sections, one under the other: [SettingsSectionTab]s.
  final List<Widget> sections;

  /// The settings of the section shown: a [SettingsList].
  final Widget panel;

  /// A `SidePanel`, over everything else.
  final Widget? sheet;

  /// A `NotificationToast`.
  final Widget? notification;

  static const _titleTop = 108.0;
  static const _top = 272.0;
  static const _sectionsWidth = 460.0;
  static const _sectionGap = 8.0;
  static const _panelLeft = 680.0;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Positioned(
        left: ScreenOneSpace.screenMargin,
        top: ScreenOneSpace.logoTop,
        child: ExcludeSemantics(child: logo),
      ),
      Positioned(
        left: ScreenOneSpace.screenMargin,
        top: _titleTop,
        child: Text(title, style: ScreenOneText.screenTitle),
      ),
      Positioned(
        left: ScreenOneSpace.screenMargin,
        top: _top,
        width: _sectionsWidth,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: _sectionGap,
          children: sections,
        ),
      ),
      Positioned(
        left: _panelLeft,
        top: _top,
        width: SettingsList.panelWidth,
        height: SettingsList.height,
        child: panel,
      ),
      if (sheet case final sheet?) Positioned.fill(child: sheet),
      if (notification case final notification?)
        Positioned(
          left: 0,
          right: 0,
          bottom: ScreenOneSpace.notificationBottom,
          child: Center(child: notification),
        ),
    ],
  );
}

/// A section of the settings, on the left: « Lecture ». Selected, it turns
/// white; the [current] one, shown on the right, keeps a light background.
class SettingsSectionTab extends StatelessWidget {
  /// The section [label].
  const new(
    this.label, {
    required this.onPressed,
    this.current = false,
    this.selected,
    super.key,
  });

  /// Its name.
  final String label;

  /// Its settings are shown on the right.
  final bool current;

  /// Selected or not whatever the focus, on a screen that moves the
  /// selection itself (see [Selectable.selected]).
  final bool? selected;

  /// What pressing does.
  final VoidCallback? onPressed;

  static const _height = 64.0;
  static const _padding = 28.0;

  @override
  Widget build(BuildContext context) => Selectable(
    onPressed: onPressed,
    selected: selected,
    builder: (context, selected) => SelectionColors(
      selected: selected,
      builder: (context, t) => Container(
        height: _height,
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: _padding),
        decoration: BoxDecoration(
          color: Color.lerp(
            current ? ScreenOneColors.sectionCurrent : ScreenOneColors.clear,
            ScreenOneColors.selection,
            t,
          ),
          borderRadius: BorderRadius.circular(_height / 2),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style:
              (current || selected
                      ? ScreenOneListText.sectionMade
                      : ScreenOneListText.section)
                  .copyWith(
                    color: Color.lerp(
                      current
                          ? ScreenOneColors.text
                          : ScreenOneColors.sectionRest,
                      ScreenOneColors.onSelection,
                      t,
                    ),
                  ),
        ),
      ),
    ),
  );
}

/// An item of a [SettingsList]: what it shows, and the height it takes,
/// gap included.
typedef SettingsItem = ({Widget child, double extent});

/// The items a [SettingsList] holds, each with its height.
abstract final class SettingsItems {
  /// A `SettingRow`.
  static SettingsItem row(Widget row) => (child: row, extent: 88);

  /// A [SettingsSectionTab].
  static SettingsItem tab(SettingsSectionTab tab) => (child: tab, extent: 72);

  /// A [SubscriptionHeader].
  static SettingsItem subscription(SubscriptionHeader header) =>
      (child: header, extent: 168);

  /// An [AboutHeader].
  static SettingsItem about(AboutHeader header) => (child: header, extent: 196);

  /// A [SettingsNote].
  static SettingsItem note(SettingsNote note) => (child: note, extent: 110);

  /// The [SettingsProfiles].
  static SettingsItem profiles(SettingsProfiles profiles) =>
      (child: profiles, extent: 262);

  /// Room between two groups of rows.
  static const SettingsItem gap = (child: SizedBox.shrink(), extent: 24);
}

/// The settings of a section, one under the other: they move up, when
/// [selected] lies lower, to keep it in sight. Only the items near the
/// sight are built: a long list costs as little as a short one.
class SettingsList extends StatelessWidget {
  /// The [items], the one at [selected] kept in sight, [width] wide.
  const new({
    required this.items,
    this.selected,
    this.width = SettingsList.panelWidth,
    super.key,
  });

  /// What the section holds.
  final List<SettingsItem> items;

  /// The index of the item selected, if any.
  final int? selected;

  /// How wide it is: [panelWidth] on the right of the settings.
  final double width;

  /// The width of the settings of a section.
  static const panelWidth = 1120.0;

  /// The height in sight.
  static const height = 808.0;

  /// The lowest the item selected may end.
  static const _lowest = 760.0;

  @override
  Widget build(BuildContext context) {
    var offset = 0.0;
    var top = 0.0;
    for (final (index, item) in items.indexed) {
      if (index == selected) {
        offset = max(0, top + item.extent - _lowest);
        break;
      }
      top += item.extent;
    }
    // What lies a screen above or below the sight is left out.
    final from = offset - height;
    final to = offset + height * 2;
    top = 0;
    final placed = <Widget>[];
    for (final item in items) {
      if (top + item.extent > from && top < to) {
        placed.add(
          Positioned(
            left: 0,
            top: top,
            width: width,
            height: item.extent,
            child: Align(alignment: Alignment.topLeft, child: item.child),
          ),
        );
      }
      top += item.extent;
    }
    final total = max(top, height);
    return ClipRect(
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: offset),
        duration: ScreenOneMotion.settingsScroll,
        curve: ScreenOneMotion.curve,
        builder: (context, offset, list) =>
            Transform.translate(offset: Offset(0, -offset), child: list),
        child: OverflowBox(
          alignment: Alignment.topLeft,
          maxHeight: total,
          child: SizedBox(
            width: width,
            height: total,
            child: Stack(children: placed),
          ),
        ),
      ),
    );
  }
}

/// The subscription in use, at the top of « Abonnements »: its [title], its
/// [address], and what is known of it ([facts]): « Actif jusqu'au 14 mars
/// 2027 · Un écran à la fois · Mis à jour il y a 2 h ».
class SubscriptionHeader extends StatelessWidget {
  /// The subscription [title]d.
  const new({
    required this.title,
    required this.address,
    required this.facts,
    super.key,
  });

  /// « Votre abonnement ».
  final String title;

  /// The name of its server.
  final String address;

  /// What is known of it.
  final String facts;

  static const _padding = 28.0;
  static const _gap = 8.0;
  static const _factsGap = 6.0;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: _padding),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: _gap,
      children: [
        Text(title, style: ScreenOneListText.subscriptionTitle),
        Text(
          address,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: ScreenOneListText.subscriptionAddress,
        ),
        Padding(
          padding: const EdgeInsets.only(top: _factsGap),
          child: Text(facts, style: ScreenOneListText.subscriptionFacts),
        ),
      ],
    ),
  );
}

/// The profiles of the device, at the top of « Profils »: their [avatars],
/// side by side, the one that adds a profile last. As many as a device
/// holds fit: they shrink when they would not.
class SettingsProfiles extends StatelessWidget {
  /// The [avatars], each an `Avatar` 124 units wide.
  const new(this.avatars, {super.key});

  /// The `Avatar`s.
  final List<Widget> avatars;

  static const _top = 22.0;
  static const _side = 28.0;
  static const _gap = 40.0;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(_side, _top, _side, 0),
    child: FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.topLeft,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: _gap,
        children: avatars,
      ),
    ),
  );
}

/// The top of « À propos »: the [logo], the [version], and what the app is
/// ([legal]).
class AboutHeader extends StatelessWidget {
  /// The app, in its [version].
  const new({
    required this.logo,
    required this.version,
    required this.legal,
    super.key,
  });

  /// A `ScreenOneLogo.about`.
  final Widget logo;

  /// « Version 1.0.0 ».
  final String version;

  /// « Lecteur gratuit et open source. Screen One ne fournit aucune chaîne
  /// ni aucun contenu. »
  final String legal;

  static const _padding = 28.0;
  static const _gap = 12.0;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: _padding),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: _gap,
      children: [
        logo,
        Text(version, style: ScreenOneListText.aboutVersion),
        Text(legal, style: ScreenOneListText.aboutLegal),
      ],
    ),
  );
}

/// A note under the settings of a section: the mention of TMDB.
class SettingsNote extends StatelessWidget {
  /// The note [text].
  const new(this.text, {super.key});

  /// What it says.
  final String text;

  static const _padding = 28.0;
  static const _width = 980.0;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: _padding),
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: _width),
      child: Text(text, style: ScreenOneListText.settingsNote),
    ),
  );
}

/// A line of [InfoLines]: « Lecteur », « ExoPlayer ».
typedef InfoLine = ({String label, String value});

/// Information, in a `SidePanel`: one [InfoLine] under the other, its label
/// over its value.
class InfoLines extends StatelessWidget {
  /// The [lines].
  const new(this.lines, {super.key});

  /// What is told.
  final List<InfoLine> lines;

  static const _side = 24.0;
  static const _lineGap = 22.0;
  static const _labelGap = 4.0;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: _side),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: _lineGap,
      children: [
        for (final line in lines)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: _labelGap,
            children: [
              Text(line.label, style: ScreenOneListText.infoLabel),
              Text(line.value, style: ScreenOneListText.infoValue),
            ],
          ),
      ],
    ),
  );
}

/// A page to read on the phone, in a `SidePanel`: its QR code and, under
/// it, its address, to type when the phone cannot scan (« Confidentialité »:
/// the full privacy policy).
class PanelQrLink extends StatelessWidget {
  /// The QR code of [link], with [address] under it.
  const new({
    required this.link,
    required this.address,
    required this.semanticLabel,
    super.key,
  });

  /// What the QR code holds: the whole address of the page.
  final String link;

  /// The address shown: as short as it can be typed.
  final String address;

  /// What a screen reader says of the QR code.
  final String semanticLabel;

  static const _side = 24.0;
  static const _addressGap = 22.0;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: _side),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: _addressGap,
      children: [
        QrPlate(link, semanticLabel: semanticLabel),
        Text(address, style: ScreenOneListText.infoValue),
      ],
    ),
  );
}

/// « Logiciels utilisés »: the small [logo] and the [title] at the top; the
/// software on the left ([software], a [SettingsList] of
/// [SettingsSectionTab]s); on the right, the [license] of the one selected,
/// read as its [controller] moves.
class LicensesLayout extends StatelessWidget {
  /// The licenses.
  const new({
    required this.logo,
    required this.title,
    required this.software,
    required this.license,
    required this.controller,
    super.key,
  });

  /// A small `ScreenOneLogo`.
  final Widget logo;

  /// « Logiciels utilisés ».
  final String title;

  /// The software, one under the other.
  final Widget software;

  /// The text of the license of the software selected.
  final String license;

  /// Where the [license] is read.
  final ScrollController controller;

  /// The width of the list of [software].
  static const softwareWidth = 460.0;

  /// The height of the [license] in sight.
  static const double licenseHeight = SettingsList.height;

  static const _licenseSide = 28.0;

  @override
  Widget build(BuildContext context) => SettingsLayout(
    logo: logo,
    title: title,
    sections: [SizedBox(height: SettingsList.height, child: software)],
    panel: SingleChildScrollView(
      controller: controller,
      padding: const EdgeInsets.symmetric(horizontal: _licenseSide),
      child: Text(license, style: ScreenOneListText.licenseText),
    ),
  );
}
