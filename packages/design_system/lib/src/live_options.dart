import 'package:flutter/widgets.dart';
import 'package:screen_one_design_system/src/colors.dart';
import 'package:screen_one_design_system/src/effects.dart';
import 'package:screen_one_design_system/src/shapes.dart';
import 'package:screen_one_design_system/src/text.dart';

/// The options of a live channel (`Direct.dc.html`): a panel that slides in
/// from the right over a darker screen while [child] is given, and out when
/// it is not, then is no longer built.
class LiveOptionsPanel extends StatefulWidget {
  /// The panel, open while [child] is given.
  const new({this.child, this.onDismiss, super.key});

  /// A [LiveOptions]; none to close the panel.
  final Widget? child;

  /// What a tap on the darker screen does: it closes the panel.
  final VoidCallback? onDismiss;

  @override
  State<LiveOptionsPanel> createState() => _LiveOptionsPanelState();
}

class _LiveOptionsPanelState extends State<LiveOptionsPanel>
    with SingleTickerProviderStateMixin {
  late final _shown = AnimationController(
    vsync: this,
    duration: ScreenOneMotion.livePanelSlide,
    value: widget.child == null ? 0 : 1,
  );
  late Widget? _last = widget.child;

  /// It slides from a little further than its width, to hide its shadow.
  static const _hidden = 800.0;

  /// The darker screen fades in [ScreenOneMotion.livePanelFade] of the
  /// slide.
  static final _fade = Interval(
    0,
    ScreenOneMotion.livePanelFade.inMilliseconds /
        ScreenOneMotion.livePanelSlide.inMilliseconds,
    curve: ScreenOneMotion.ease,
  );

  @override
  void didUpdateWidget(LiveOptionsPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    final child = widget.child;
    if (child != null) {
      _last = child;
      _shown.forward();
    } else {
      _shown.reverse();
    }
  }

  @override
  void dispose() {
    _shown.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _shown,
    builder: (context, _) {
      final last = _last;
      if (_shown.isDismissed || last == null) return const SizedBox.shrink();
      final slide = ScreenOneMotion.curve.transform(_shown.value);
      return IgnorePointer(
        ignoring: widget.child == null,
        child: Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: widget.onDismiss,
                child: Opacity(
                  opacity: _fade.transform(_shown.value),
                  child: const ColoredBox(color: ScreenOneColors.scrim),
                ),
              ),
            ),
            Positioned(
              top: 0,
              bottom: 0,
              right: 0,
              width: LiveOptions.width,
              child: Transform.translate(
                offset: Offset(_hidden * (1 - slide), 0),
                child: last,
              ),
            ),
          ],
        ),
      );
    },
  );
}

/// The panel of the options of a live channel: its [title], and its
/// [rows], one under the other.
class LiveOptions extends StatelessWidget {
  /// The options [title]d, in [rows].
  const new({required this.title, required this.rows, super.key});

  /// « Options de la chaîne ».
  final String title;

  /// [LiveOptionRow]s.
  final List<Widget> rows;

  /// Its width.
  static const width = 760.0;

  static const _padding = EdgeInsets.fromLTRB(72, 110, 72, 64);
  static const _titleGap = 36.0;
  static const _rowGap = 10.0;
  static const _tint = Color(0xD6101014);

  /// Over the picture: a tint, never a blur (`Glass`).
  static final List<BoxShadow> _shadow = [
    ScreenOneShadows.css(const Color(0x73000000), x: -40, blur: 80),
  ];

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: _tint,
      boxShadow: Effects.of(context) == EffectsLevel.full ? _shadow : null,
    ),
    child: Padding(
      padding: _padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: ScreenOneLiveOptionsText.title,
          ),
          const SizedBox(height: _titleGap),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: _rowGap,
            children: rows,
          ),
        ],
      ),
    ),
  );
}

/// An option of a live channel: its [label], what it holds ([sub]), and its
/// [value], in gold when it is not the usual one ([on]). Selected, it turns
/// white and grows a little.
class LiveOptionRow extends StatelessWidget {
  /// The option [label].
  const new({
    required this.label,
    this.sub,
    this.value,
    this.on = false,
    this.selected = false,
    this.onPressed,
    super.key,
  });

  /// « Version ».
  final String label;

  /// What it holds, under the [label]: « FHD · HD · SD ».
  final String? sub;

  /// How it is set: « Auto · FHD ».
  final String? value;

  /// Set otherwise than usual: the [value] is in gold.
  final bool on;

  /// Selected with the remote.
  final bool selected;

  /// What a tap does.
  final VoidCallback? onPressed;

  static const _padding = EdgeInsets.symmetric(horizontal: 26, vertical: 18);
  static const _gap = 20.0;
  static const _subGap = 4.0;
  static const _rest = Color(0x0FFFFFFF);
  static const _valueRest = Color(0xB3F5F5F7);
  static const _goldOnSelection = Color(0xFF9A7130);

  @override
  Widget build(BuildContext context) {
    final sub = this.sub;
    final value = this.value;
    return GestureDetector(
      onTap: onPressed,
      child: AnimatedScale(
        scale: selected ? ScreenOneScale.option : 1,
        duration: ScreenOneMotion.grow,
        curve: ScreenOneMotion.curve,
        child: AnimatedContainer(
          duration: ScreenOneMotion.color,
          curve: ScreenOneMotion.ease,
          padding: _padding,
          decoration: BoxDecoration(
            color: selected ? ScreenOneColors.selection : _rest,
            borderRadius: BorderRadius.circular(ScreenOneRadius.button),
          ),
          child: Row(
            spacing: _gap,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: _subGap,
                  children: [
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: ScreenOneLiveOptionsText.label.copyWith(
                        color: selected
                            ? ScreenOneColors.onSelection
                            : ScreenOneColors.text,
                      ),
                    ),
                    if (sub != null && sub.isNotEmpty)
                      Text(
                        sub,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: ScreenOneLiveOptionsText.sub.copyWith(
                          color: selected
                              ? ScreenOneColors.settingValueOnSelection
                              : ScreenOneColors.textHint,
                        ),
                      ),
                  ],
                ),
              ),
              if (value != null)
                Text(
                  value,
                  maxLines: 1,
                  style: ScreenOneLiveOptionsText.value.copyWith(
                    color: selected
                        ? _goldOnSelection
                        : on
                        ? ScreenOneColors.champagne
                        : _valueRest,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A line of the technical information: « Flux », « H.264 · 1920×1080 ».
typedef LiveTechLine = ({String label, String value});

/// The technical information of the stream being watched, over the picture,
/// under its [title]: one [LiveTechLine] a line.
class LiveTechCard extends StatelessWidget {
  /// The information [title]d, in [lines].
  const new({required this.title, required this.lines, super.key});

  /// « Informations techniques ».
  final String title;

  /// What is known of the stream.
  final List<LiveTechLine> lines;

  /// Its width.
  static const width = 680.0;

  static const _padding = EdgeInsets.symmetric(horizontal: 26, vertical: 22);
  static const _gap = 8.0;
  static const _labelWidth = 150.0;
  static const _labelGap = 18.0;
  static const _tint = Color(0xB80E0E12);

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    padding: _padding,
    decoration: BoxDecoration(
      color: _tint,
      borderRadius: BorderRadius.circular(ScreenOneRadius.button),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: _gap,
      children: [
        Text(title, style: ScreenOneLiveOptionsText.techTitle),
        for (final (:label, :value) in lines)
          Row(
            spacing: _labelGap,
            children: [
              SizedBox(
                width: _labelWidth,
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: ScreenOneLiveOptionsText.techLabel,
                ),
              ),
              Expanded(
                child: Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: ScreenOneLiveOptionsText.techValue,
                ),
              ),
            ],
          ),
      ],
    ),
  );
}

/// The subtitles of the stream, in white over the picture, centred: one
/// line of [lines] under the other.
class SubtitleLines extends StatelessWidget {
  /// The subtitles on screen.
  const new(this.lines, {super.key});

  /// Their lines; none when nothing is said.
  final List<String> lines;

  /// Their widest.
  static const maxWidth = 1400.0;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: maxWidth),
    child: Text(
      lines.join('\n'),
      textAlign: TextAlign.center,
      style: ScreenOneLiveOptionsText.subtitles,
    ),
  );
}

/// The text of the options of a live channel, of its technical information
/// and of the subtitles.
abstract final class ScreenOneLiveOptionsText {
  static const _package = 'screen_one_design_system';
  static const _figures = [FontFeature.tabularFigures()];

  /// « Options de la chaîne ».
  static const title = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.titles,
    fontWeight: FontWeight.w600,
    fontSize: 42,
    height: 1.2,
    letterSpacing: 42 * -0.02,
    color: ScreenOneColors.text,
  );

  /// « Version ».
  static const label = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w600,
    fontSize: 24,
    height: 30 / 24,
  );

  /// « FHD · HD · SD ».
  static const sub = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w400,
    fontSize: 17,
    height: 23 / 17,
  );

  /// « Auto · FHD ».
  static const value = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w600,
    fontSize: 21,
    fontFeatures: _figures,
  );

  /// « Informations techniques ».
  static const techTitle = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w600,
    fontSize: 17,
    color: ScreenOneColors.champagne,
  );

  /// « Flux ».
  static const techLabel = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w400,
    fontSize: 18,
    height: 26 / 18,
    color: Color(0x8CF5F5F7),
    fontFeatures: _figures,
  );

  /// « H.264 · 1920×1080 · 50 i/s ».
  static const techValue = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w400,
    fontSize: 18,
    height: 26 / 18,
    color: ScreenOneColors.text,
    fontFeatures: _figures,
  );

  /// The subtitles: white, outlined by a shadow, readable on any picture.
  static const subtitles = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w600,
    fontSize: 46,
    height: 60 / 46,
    color: Color(0xFFFFFFFF),
    shadows: [
      Shadow(color: Color(0xE6000000), blurRadius: 8),
      Shadow(color: Color(0xF2000000), offset: Offset(0, 2), blurRadius: 4),
    ],
  );
}
