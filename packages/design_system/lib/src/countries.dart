import 'package:flutter/widgets.dart';
import 'package:screen_one_design_system/src/colors.dart';
import 'package:screen_one_design_system/src/effects.dart';
import 'package:screen_one_design_system/src/icons/icons.dart';
import 'package:screen_one_design_system/src/selectable.dart';
import 'package:screen_one_design_system/src/shapes.dart';
import 'package:screen_one_design_system/src/sorting.dart';
import 'package:screen_one_design_system/src/text.dart';

/// The colors of a country to tick: white when selected, a champagne tint
/// when it is shown, faded otherwise (`Organisation.dc.html`, step 2).
abstract final class _CountryColors {
  static const checked = Color(0x24E3C07E);
  static const unchecked = Color(0x0BF5F5F7);
  static const cardText = Color(0x9EF5F5F7);
  static const chipText = Color(0xB8F5F5F7);
  static const moreText = Color(0x8CF5F5F7);
  static const checkedDetail = Color(0x9EF5F5F7);
  static const detail = Color(0x6BF5F5F7);
  static const tickOnSelection = Color(0xFF8A6A32);

  static Color background(
    double t, {
    required bool checked,
    bool more = false,
  }) => Color.lerp(
    more
        ? ScreenOneColors.selection.withValues(alpha: 0)
        : checked
        ? _CountryColors.checked
        : unchecked,
    ScreenOneColors.selection,
    t,
  )!;

  static Color detailColor(
    double t, {
    required bool checked,
    bool card = true,
  }) => Color.lerp(
    checked && card ? checkedDetail : detail,
    ScreenOneColors.settingValueOnSelection,
    t,
  )!;

  static Color tick(double t) =>
      Color.lerp(ScreenOneColors.champagne, tickOnSelection, t)!;
}

/// A suggested country, « France », with its [code] and how many
/// [channels] it has: ticked in champagne when [checked].
class CountryCard extends StatelessWidget {
  /// A suggested country.
  const new(
    this.name, {
    required this.code,
    required this.channels,
    required this.checked,
    required this.onPressed,
    this.focusNode,
    this.autofocus = false,
    super.key,
  });

  /// « France ».
  final String name;

  /// « FR ».
  final String code;

  /// « 919 chaînes ».
  final String channels;

  /// Whether the country is shown.
  final bool checked;

  /// Shows the country, or leaves it.
  final VoidCallback onPressed;

  /// Its focus, to select it from elsewhere.
  final FocusNode? focusNode;

  /// Selected as soon as it is shown.
  final bool autofocus;

  /// Its size.
  static const size = Size(316, 140);
  static const _radius = 20.0;
  static const _padding = EdgeInsets.symmetric(horizontal: 24, vertical: 20);
  static const _tick = 24.0;

  @override
  Widget build(BuildContext context) => Semantics(
    checked: checked,
    child: Selectable(
      focusNode: focusNode,
      autofocus: autofocus,
      onPressed: onPressed,
      builder: (context, selected) => Grows(
        selected: selected,
        scale: ScreenOneScale.button,
        child: SelectionColors(
          selected: selected,
          builder: (context, t) {
            final full = Effects.of(context) == EffectsLevel.full;
            final detail = _CountryColors.detailColor(t, checked: checked);
            return Container(
              width: size.width,
              height: size.height,
              padding: _padding,
              decoration: BoxDecoration(
                color: _CountryColors.background(t, checked: checked),
                borderRadius: BorderRadius.circular(_radius),
                boxShadow: full && selected
                    ? ScreenOneShadows.countryCardSelected
                    : null,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SizedBox(
                    height: _tick,
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            code,
                            style: ScreenOneCountryText.code.copyWith(
                              color: detail,
                            ),
                          ),
                        ),
                        if (checked)
                          ScreenOneIcon(
                            ScreenOneIcons.check,
                            size: _tick,
                            color: _CountryColors.tick(t),
                          ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 2,
                    children: [
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: ScreenOneCountryText.name.copyWith(
                          color: Color.lerp(
                            checked
                                ? ScreenOneColors.text
                                : _CountryColors.cardText,
                            ScreenOneColors.onSelection,
                            t,
                          ),
                        ),
                      ),
                      Text(
                        channels,
                        style: ScreenOneCountryText.channels.copyWith(
                          color: detail,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
    ),
  );
}

/// Another country or region, « Royaume-Uni », with how many [channels]
/// it has: ticked in champagne when [checked].
class CountryChip extends StatelessWidget {
  /// Another country.
  const new(
    this.name, {
    required String this.channels,
    required this.checked,
    required this.onPressed,
    this.focusNode,
    super.key,
  }) : more = false;

  /// The countries not listed: « 90 autres pays et régions ».
  const new more(
    this.name, {
    required this.onPressed,
    this.focusNode,
    super.key,
  }) : channels = null,
       checked = false,
       more = true;

  /// « Royaume-Uni ».
  final String name;

  /// « 890 »; none for the countries not listed.
  final String? channels;

  /// Whether the country is shown.
  final bool checked;

  /// It stands for the countries not listed.
  final bool more;

  /// Shows the country, or leaves it.
  final VoidCallback onPressed;

  /// Its focus, to select it from elsewhere.
  final FocusNode? focusNode;

  /// Its size.
  static const size = Size(262, 64);
  static const _radius = 14.0;
  static const _padding = 20.0;
  static const _gap = 10.0;
  static const _tick = 18.0;

  @override
  Widget build(BuildContext context) {
    final channels = this.channels;
    return Semantics(
      checked: more ? null : checked,
      child: Selectable(
        focusNode: focusNode,
        onPressed: onPressed,
        builder: (context, selected) => Grows(
          selected: selected,
          scale: ScreenOneScale.mainButton,
          child: SelectionColors(
            selected: selected,
            builder: (context, t) {
              final full = Effects.of(context) == EffectsLevel.full;
              return Container(
                width: size.width,
                height: size.height,
                padding: const EdgeInsets.symmetric(horizontal: _padding),
                decoration: BoxDecoration(
                  color: _CountryColors.background(
                    t,
                    checked: checked,
                    more: more,
                  ),
                  borderRadius: BorderRadius.circular(_radius),
                  boxShadow: full && selected
                      ? ScreenOneShadows.countryChipSelected
                      : null,
                ),
                child: Row(
                  spacing: _gap,
                  children: [
                    if (checked)
                      ScreenOneIcon(
                        ScreenOneIcons.check,
                        size: _tick,
                        color: _CountryColors.tick(t),
                      ),
                    Expanded(
                      child: Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: ScreenOneCountryText.chipName.copyWith(
                          fontWeight: checked || selected
                              ? FontWeight.w600
                              : FontWeight.w500,
                          color: Color.lerp(
                            checked
                                ? ScreenOneColors.text
                                : more
                                ? _CountryColors.moreText
                                : _CountryColors.chipText,
                            ScreenOneColors.onSelection,
                            t,
                          ),
                        ),
                      ),
                    ),
                    if (channels != null)
                      Text(
                        channels,
                        style: ScreenOneCountryText.chipChannels.copyWith(
                          color: _CountryColors.detailColor(
                            t,
                            checked: checked,
                            card: false,
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// The second step of the first sorting, « Quels pays regardez-vous ? »:
/// the [suggested] countries in a row, the [others] in a grid of six
/// columns, then the [actions] and what is shown, in [summary].
class CountriesLayout extends StatelessWidget {
  /// The screen of the countries to show.
  const new({
    required this.title,
    required this.lead,
    required this.suggestedLabel,
    required this.suggested,
    required this.othersLabel,
    required this.others,
    required this.actions,
    this.summary = '',
    this.notification,
    super.key,
  });

  /// « Quels pays regardez-vous ? ».
  final String title;

  /// « Les autres restent accessibles par la recherche et le guide. »
  final String lead;

  /// « Suggérés ».
  final String suggestedLabel;

  /// The [CountryCard]s.
  final List<Widget> suggested;

  /// « Autres pays et régions ».
  final String othersLabel;

  /// The [CountryChip]s, by rows of [columns].
  final List<Widget> others;

  /// The buttons: a `ButtonRow`.
  final Widget actions;

  /// After the buttons: « Affichés : France, International · 1 764
  /// chaînes ».
  final String summary;

  /// A `NotificationToast`, centered at the top.
  final Widget? notification;

  /// The countries in a row of the grid.
  static const columns = 6;

  static const _titleTop = 176.0;
  static const _leadTop = 278.0;
  static const _leadWidth = 1580.0;
  static const _suggestedLabelTop = 356.0;
  static const _suggestedTop = 396.0;
  static const _suggestedGap = 25.0;
  static const _othersLabelTop = 590.0;
  static const _othersTop = 630.0;
  static const _columnStep = 283.0;
  static const _rowStep = 76.0;
  static const _actionsTop = 940.0;
  static const _summaryGap = 40.0;
  static const _notificationTop = 56.0;

  @override
  Widget build(BuildContext context) {
    const left = ScreenOneSpace.screenMargin;
    final notification = this.notification;
    return Stack(
      children: [
        Positioned(
          left: left,
          top: _titleTop,
          child: Semantics(
            header: true,
            child: Text(title, style: ScreenOneSortingText.title),
          ),
        ),
        Positioned(
          left: left,
          top: _leadTop,
          width: _leadWidth,
          child: Text(lead, style: ScreenOneSortingText.lead),
        ),
        Positioned(
          left: left,
          top: _suggestedLabelTop,
          child: Text(suggestedLabel, style: ScreenOneCountryText.section),
        ),
        Positioned(
          left: left,
          top: _suggestedTop,
          child: Row(spacing: _suggestedGap, children: suggested),
        ),
        if (others.isNotEmpty)
          Positioned(
            left: left,
            top: _othersLabelTop,
            child: Text(othersLabel, style: ScreenOneCountryText.section),
          ),
        for (final (index, other) in others.indexed)
          Positioned(
            left: left + index % columns * _columnStep,
            top: _othersTop + index ~/ columns * _rowStep,
            child: other,
          ),
        Positioned(
          left: left,
          right: left,
          top: _actionsTop,
          child: Row(
            spacing: _summaryGap,
            children: [
              actions,
              Flexible(
                child: Text(
                  summary,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: ScreenOneSortingText.summary,
                ),
              ),
            ],
          ),
        ),
        if (notification != null)
          Positioned(
            left: 0,
            top: _notificationTop,
            right: 0,
            child: Center(child: notification),
          ),
      ],
    );
  }
}

/// The type of the countries to show.
abstract final class ScreenOneCountryText {
  static const _package = 'screen_one_design_system';
  static const _tabular = [FontFeature.tabularFigures()];

  /// Above a group of countries: « Suggérés ».
  static const section = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w400,
    fontSize: 20,
    color: Color(0x8CF5F5F7),
  );

  /// The code of a suggested country: « FR ».
  static const code = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w600,
    fontSize: 16,
    letterSpacing: 16 * 0.04,
  );

  /// The name of a suggested country: « France ».
  static const name = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.titles,
    fontWeight: FontWeight.w600,
    fontSize: 32,
    height: 38 / 32,
    letterSpacing: 32 * -0.02,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// The channels of a suggested country: « 919 chaînes ».
  static const channels = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w400,
    fontSize: 18,
    fontFeatures: _tabular,
  );

  /// The name of another country: « Royaume-Uni ».
  static const chipName = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w500,
    fontSize: 20,
  );

  /// The channels of another country: « 890 ».
  static const chipChannels = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w400,
    fontSize: 16,
    fontFeatures: _tabular,
  );
}
