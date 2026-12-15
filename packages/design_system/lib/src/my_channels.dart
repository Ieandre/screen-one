import 'package:flutter/widgets.dart';
import 'package:screen_one_design_system/src/colors.dart';
import 'package:screen_one_design_system/src/countries.dart';
import 'package:screen_one_design_system/src/effects.dart';
import 'package:screen_one_design_system/src/pictures.dart';
import 'package:screen_one_design_system/src/selectable.dart';
import 'package:screen_one_design_system/src/shapes.dart';
import 'package:screen_one_design_system/src/sorting.dart';
import 'package:screen_one_design_system/src/text.dart';

/// What a place of « Mes chaînes » holds.
enum ChannelTileState {
  /// A channel in « Mes chaînes », with its number.
  numbered,

  /// A channel taken out of « Mes chaînes »: its number is free.
  removed,

  /// A channel of the TNT that the provider lacks: its number stays free.
  missing,

  /// A channel suggested, not added yet.
  suggested,
}

/// A channel of « Mes chaînes », as the first sorting shows it
/// (`Organisation.dc.html`, step 3): its [number] in a corner, its [logo]
/// or its [name], dimmed when out of the list.
class ChannelTile extends StatelessWidget {
  /// The place of the channel [name].
  const new(
    this.name, {
    required this.number,
    required this.state,
    required this.onPressed,
    this.logo,
    this.missingLabel = '',
    this.focusNode,
    super.key,
  });

  /// « TF1 »: shown without a logo, said by screen readers.
  final String name;

  /// « 1 », or « + » for a channel to add.
  final String number;

  /// What the place holds.
  final ChannelTileState state;

  /// Its logo, as the provider gives it.
  final ImageProvider? logo;

  /// « absente », for a channel of the TNT that the provider lacks.
  final String missingLabel;

  /// Adds the channel, or takes it out.
  final VoidCallback onPressed;

  /// Its focus, to select it from elsewhere.
  final FocusNode? focusNode;

  /// Its size.
  static const size = Size(170, 92);
  static const _radius = 14.0;
  static const _corner = Offset(12, 8);
  static const _missingCorner = Offset(12, 10);
  static const _contentTop = 10.0;
  static const _logo = Size(140, 52);

  /// The area of every logo, so that none looks bigger than another.
  static const _logoArea = 3780.0;
  static const _namePadding = 10.0;
  static const _longName = 14;
  static const _ring = 3.0;
  static const _dash = 4.0;

  static const _numbered = Color(0xFF111115);
  static const _selected = Color(0xFF1C1C22);
  static const _suggested = Color(0x06F5F5F7);
  static const _free = Color(0x80F5F5F7);
  static const _toAdd = Color(0x8CF5F5F7);
  static const _missingEdge = Color(0x33F5F5F7);

  @override
  Widget build(BuildContext context) => Semantics(
    checked: state == ChannelTileState.numbered,
    label: '$number $name',
    child: ExcludeSemantics(
      child: Selectable(
        focusNode: focusNode,
        onPressed: onPressed,
        builder: (context, selected) => Grows(
          selected: selected,
          scale: ScreenOneScale.channelTile,
          child: AnimatedOpacity(
            opacity: switch (state) {
              ChannelTileState.missing => selected ? 0.85 : 0.5,
              ChannelTileState.removed => selected ? 1 : 0.3,
              _ => 1,
            },
            duration: ScreenOneMotion.channelTileFade,
            child: _tile(context, selected: selected),
          ),
        ),
      ),
    ),
  );

  Widget _tile(BuildContext context, {required bool selected}) {
    final full = Effects.of(context) == EffectsLevel.full;
    final out =
        state == ChannelTileState.removed || state == ChannelTileState.missing;
    final tile = Container(
      width: size.width,
      height: size.height,
      decoration: BoxDecoration(
        color: selected
            ? _selected
            : switch (state) {
                ChannelTileState.numbered ||
                ChannelTileState.removed => _numbered,
                ChannelTileState.suggested => _suggested,
                ChannelTileState.missing => null,
              },
        borderRadius: BorderRadius.circular(_radius),
        boxShadow: selected
            ? [
                const BoxShadow(
                  color: ScreenOneColors.selection,
                  spreadRadius: _ring,
                ),
                if (full) ...ScreenOneShadows.channelTileSelected,
              ]
            : null,
      ),
      child: Stack(
        children: [
          Positioned.fill(
            top: _contentTop,
            child: Center(
              child: AnimatedOpacity(
                opacity: state == ChannelTileState.suggested && !selected
                    ? 0.45
                    : 1,
                duration: ScreenOneMotion.color,
                child: _content(context),
              ),
            ),
          ),
          Positioned(
            left: _corner.dx,
            top: _corner.dy,
            child: Text(
              number,
              style: ScreenOneChannelTileText.number.copyWith(
                color: switch (state) {
                  ChannelTileState.numbered => ScreenOneColors.champagne,
                  ChannelTileState.removed || ChannelTileState.missing => _free,
                  ChannelTileState.suggested => _toAdd,
                },
                decoration: out ? TextDecoration.lineThrough : null,
                decorationColor: _free,
              ),
            ),
          ),
          if (state == ChannelTileState.missing)
            Positioned(
              right: _missingCorner.dx,
              top: _missingCorner.dy,
              child: Text(
                missingLabel,
                style: ScreenOneChannelTileText.missing,
              ),
            ),
        ],
      ),
    );
    if (state != ChannelTileState.missing || selected) return tile;
    return CustomPaint(
      foregroundPainter: const _DashedEdge(
        color: _missingEdge,
        radius: _radius,
        dash: _dash,
      ),
      child: tile,
    );
  }

  Widget _content(BuildContext context) {
    final ratio = MediaQuery.devicePixelRatioOf(context);
    final logo = this.logo;
    final nameText = Padding(
      padding: const EdgeInsets.symmetric(horizontal: _namePadding),
      child: Text(
        name,
        textAlign: TextAlign.center,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: name.length > _longName
            ? ScreenOneChannelTileText.longName
            : ScreenOneChannelTileText.name,
      ),
    );
    if (logo == null) return nameText;
    return LoadedPicture(
      image: ResizeImage(
        logo,
        width: (_logo.width * ratio).ceil(),
        height: (_logo.height * ratio).ceil(),
        policy: ResizeImagePolicy.fit,
      ),
      builder: (context, picture, {required failed}) {
        if (failed) return nameText;
        if (picture == null) return const SizedBox.shrink();
        final shown = logoSize(picture.image.width / picture.image.height);
        return RawImage(
          image: picture.image,
          scale: picture.scale,
          width: shown.width,
          height: shown.height,
          fit: BoxFit.contain,
        );
      },
    );
  }

  /// The size of a logo [ratio] times as wide as it is high: the same area
  /// for every logo, within 140 × 52.
  static Size logoSize(double ratio) =>
      EvenLogo.sizeOf(ratio, bounds: _logo, area: _logoArea);
}

/// A rounded edge of dashes: the place of a channel that the provider
/// lacks.
final class _DashedEdge extends CustomPainter {
  const new({required this.color, required this.radius, required this.dash});

  final Color color;
  final double radius;
  final double dash;

  @override
  void paint(Canvas canvas, Size size) {
    final edge = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(0.5),
          Radius.circular(radius),
        ),
      );
    final dashes = Path();
    for (final metric in edge.computeMetrics()) {
      for (var at = 0.0; at < metric.length; at += dash * 2) {
        dashes.addPath(metric.extractPath(at, at + dash), Offset.zero);
      }
    }
    canvas.drawPath(
      dashes,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(_DashedEdge oldDelegate) =>
      color != oldDelegate.color ||
      radius != oldDelegate.radius ||
      dash != oldDelegate.dash;
}

/// The third step of the first sorting, « Mes chaînes, numérotées comme à
/// la télé »: the [numbered] channels of a country (the TNT in France) by
/// rows of [columns], the [suggestions] in a row under them, or in their
/// place without any, then the [actions] and what « Mes chaînes » holds,
/// in [summary].
class MyChannelsLayout extends StatelessWidget {
  /// The screen of « Mes chaînes ».
  const new({
    required this.title,
    required this.lead,
    required this.numberedLabel,
    required this.numbered,
    required this.suggestionsLabel,
    required this.suggestions,
    required this.actions,
    this.summary = '',
    this.notification,
    super.key,
  });

  /// « Mes chaînes, numérotées comme à la télé ».
  final String title;

  /// « La TNT garde ses numéros. Vos ajouts suivent, à partir du 26. »
  final String lead;

  /// « TNT · 24 sur 25 ».
  final String numberedLabel;

  /// The [ChannelTile]s of the numbered channels, by number: those of the
  /// TNT in France.
  final List<Widget> numbered;

  /// « Les plus regardées de votre liste ».
  final String suggestionsLabel;

  /// The [ChannelTile]s suggested.
  final List<Widget> suggestions;

  /// The buttons: a `ButtonRow`.
  final Widget actions;

  /// After the buttons: « Mes chaînes : 26 chaînes, dont 2 ajoutées ».
  final String summary;

  /// A `NotificationToast`, centered at the top.
  final Widget? notification;

  /// The channels in a row of the numbered ones.
  static const columns = 9;

  static const _titleTop = 168.0;
  static const _leadTop = 268.0;
  static const _leadWidth = 1640.0;
  static const _numberedLabelTop = 346.0;
  static const _numberedTop = 384.0;
  static const _columnStep = 189.0;
  static const _rowStep = 106.0;
  static const _suggestionsLabelTop = 720.0;
  static const _suggestionsTop = 758.0;
  static const _actionsTop = 940.0;
  static const _summaryGap = 40.0;
  static const _notificationTop = 56.0;

  @override
  Widget build(BuildContext context) {
    const left = ScreenOneSpace.screenMargin;
    final notification = this.notification;
    // Without numbered channels, the suggestions take their place.
    final (suggestionsLabelTop, suggestionsTop) = numbered.isEmpty
        ? (_numberedLabelTop, _numberedTop)
        : (_suggestionsLabelTop, _suggestionsTop);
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
        if (numbered.isNotEmpty) ...[
          Positioned(
            left: left,
            top: _numberedLabelTop,
            child: Text(numberedLabel, style: ScreenOneCountryText.section),
          ),
          for (final (index, channel) in numbered.indexed)
            Positioned(
              left: left + index % columns * _columnStep,
              top: _numberedTop + index ~/ columns * _rowStep,
              child: channel,
            ),
        ],
        if (suggestions.isNotEmpty)
          Positioned(
            left: left,
            top: suggestionsLabelTop,
            child: Text(suggestionsLabel, style: ScreenOneCountryText.section),
          ),
        for (final (index, channel) in suggestions.indexed)
          Positioned(
            left: left + index * _columnStep,
            top: suggestionsTop,
            child: channel,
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

/// The type of the places of « Mes chaînes ».
abstract final class ScreenOneChannelTileText {
  static const _package = 'screen_one_design_system';

  /// The number of a channel: « 1 ».
  static const number = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.titles,
    fontWeight: FontWeight.w500,
    fontSize: 17,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  /// « absente ».
  static const missing = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w400,
    fontSize: 14,
    color: Color(0x8CF5F5F7),
  );

  /// The name of a channel without a logo: « LCI ».
  static const name = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.titles,
    fontWeight: FontWeight.w600,
    fontSize: 20,
    height: 1.12,
    color: ScreenOneColors.text,
  );

  /// A long name: « TF1 Séries Films ».
  static const longName = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.titles,
    fontWeight: FontWeight.w600,
    fontSize: 16,
    height: 1.12,
    color: ScreenOneColors.text,
  );
}
