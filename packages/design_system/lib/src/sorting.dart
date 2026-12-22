import 'package:flutter/widgets.dart';
import 'package:screen_one_design_system/src/colors.dart';
import 'package:screen_one_design_system/src/pictures.dart';
import 'package:screen_one_design_system/src/selectable.dart';
import 'package:screen_one_design_system/src/shapes.dart';
import 'package:screen_one_design_system/src/text.dart';

/// The rules between the lines: white, 10 %.
const _rule = Color(0x1AF5F5F7);

/// The rules between the figures, and under « Dans Screen One »: white,
/// 12 %.
const _ruleStrong = Color(0x1FF5F5F7);

/// The dot of a match announced.
const _live = Color(0xFFFF453A);

/// A figure of the sorting, large, and what it counts: « 23 823 »,
/// « chaînes, au lieu de 28 942 entrées ».
typedef BigFigure = ({String value, String label});

/// The figures of the sorting, side by side, set as type rather than tiles
/// (`Organisation.dc.html`): a thin rule between two.
class FigureRow extends StatelessWidget {
  /// The [figures], from the left.
  const new(this.figures, {super.key});

  /// The figures.
  final List<BigFigure> figures;

  static const _firstWidth = 300.0;
  static const _width = 230.0;
  static const _ruleGap = 28.0;
  static const _gap = 8.0;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (final (index, figure) in figures.indexed)
        Container(
          width: index == 0 ? _firstWidth : _width,
          padding: EdgeInsets.only(left: index == 0 ? 0 : _ruleGap),
          decoration: index == 0
              ? null
              : const BoxDecoration(
                  border: Border(left: BorderSide(color: _ruleStrong)),
                ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: _gap,
            children: [
              Text(figure.value, style: ScreenOneSortingText.figure),
              Text(figure.label, style: ScreenOneSortingText.figureLabel),
            ],
          ),
        ),
    ],
  );
}

/// A line of what the sorting cleaned: a [value] and what it is, « 806 »
/// « séparateurs et titres décoratifs retirés ». Fades in once [shown].
class LedgerLine extends StatelessWidget {
  /// The line of [value] and [text].
  const new(this.value, this.text, {this.shown = true, super.key});

  /// The number.
  final String value;

  /// What it counts.
  final String text;

  /// Shown: the lines appear one after the other.
  final bool shown;

  static const _height = 56.0;
  static const _valueWidth = 92.0;
  static const _gap = 24.0;

  @override
  Widget build(BuildContext context) => AnimatedOpacity(
    opacity: shown ? 1 : 0,
    duration: ScreenOneMotion.ledgerLine,
    curve: ScreenOneMotion.ease,
    child: Container(
      height: _height,
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: _rule)),
      ),
      child: Row(
        spacing: _gap,
        children: [
          SizedBox(
            width: _valueWidth,
            child: Text(
              value,
              textAlign: TextAlign.right,
              maxLines: 1,
              style: ScreenOneSortingText.ledgerValue,
            ),
          ),
          Expanded(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: ScreenOneSortingText.ledgerText,
            ),
          ),
        ],
      ),
    ),
  );
}

/// [LedgerLine]s under a rule.
class Ledger extends StatelessWidget {
  /// The [lines], from the top.
  const new(this.lines, {super.key});

  /// The lines.
  final List<Widget> lines;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      border: Border(top: BorderSide(color: _rule)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: lines,
    ),
  );
}

/// A tab of the examples, « Versions »: white when selected by the remote,
/// underlined in champagne when it is the example shown.
class ExampleTab extends StatelessWidget {
  /// The tab [label], [shown] or not.
  const new(
    this.label, {
    required this.shown,
    required this.onPressed,
    this.focusNode,
    super.key,
  });

  /// What it says.
  final String label;

  /// Its example is the one shown.
  final bool shown;

  /// Shows its example.
  final VoidCallback onPressed;

  /// Its focus, to select it from elsewhere.
  final FocusNode? focusNode;

  static const _height = 52.0;
  static const _padding = 16.0;
  static const _underline = 2.0;
  static const _underlineBottom = 5.0;
  static const _faded = Color(0x8CF5F5F7);

  @override
  Widget build(BuildContext context) => Semantics(
    selected: shown,
    child: Selectable(
      focusNode: focusNode,
      onPressed: onPressed,
      builder: (context, selected) => Grows(
        selected: selected,
        scale: ScreenOneScale.mainButton,
        child: SelectionColors(
          selected: selected,
          builder: (context, t) => Container(
            height: _height,
            decoration: BoxDecoration(
              color: Color.lerp(
                ScreenOneColors.selection.withValues(alpha: 0),
                ScreenOneColors.selection,
                t,
              ),
              borderRadius: BorderRadius.circular(_height / 2),
            ),
            child: Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: _padding),
                  child: Center(
                    widthFactor: 1,
                    child: Text(
                      label,
                      maxLines: 1,
                      style: ScreenOneSortingText.tab.copyWith(
                        color: Color.lerp(
                          shown ? ScreenOneColors.text : _faded,
                          ScreenOneColors.onSelection,
                          t,
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: _padding,
                  right: _padding,
                  bottom: _underlineBottom,
                  height: _underline,
                  child: Opacity(
                    opacity: shown ? 1 - t : 0,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: ScreenOneColors.champagne,
                        borderRadius: BorderRadius.circular(_underline / 2),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

/// An entry of the provider's list, as it is: its [category], its [name],
/// struck out with [droppedLabel] when the sorting [dropped] it.
class RawEntryLine extends StatelessWidget {
  /// The entry [name] of [category].
  const new(
    this.category,
    this.name, {
    this.dropped = false,
    this.droppedLabel = '',
    super.key,
  });

  /// Its category, in the provider's list.
  final String category;

  /// Its name, in the provider's list.
  final String name;

  /// Left out by the sorting.
  final bool dropped;

  /// Said after it when [dropped]: « retiré ».
  final String droppedLabel;

  static const _height = 33.0;
  static const _categoryWidth = 200.0;
  static const _gap = 18.0;
  static const _droppedOpacity = 0.5;

  @override
  Widget build(BuildContext context) => Opacity(
    opacity: dropped ? _droppedOpacity : 1,
    child: SizedBox(
      height: _height,
      child: Row(
        spacing: _gap,
        children: [
          SizedBox(
            width: _categoryWidth,
            child: Text(
              category,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: ScreenOneSortingText.rawCategory,
            ),
          ),
          Expanded(
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: dropped
                  ? ScreenOneSortingText.rawName.copyWith(
                      decoration: TextDecoration.lineThrough,
                    )
                  : ScreenOneSortingText.rawName,
            ),
          ),
          if (dropped) Text(droppedLabel, style: ScreenOneSortingText.dropped),
        ],
      ),
    ),
  );
}

/// What a channel became: its logo, or its name, in a small card, then its
/// [name], its [path] in the genres, and its number in Mes chaînes, the
/// match it announces, or its versions.
class CleanChannelLine extends StatelessWidget {
  /// The channel [name], at [path].
  const new(
    this.name, {
    required this.path,
    this.logo,
    this.number,
    this.event,
    this.versions,
    super.key,
  });

  /// Its clean name: « TF1 ».
  final String name;

  /// Where it is: « Sport › Canal+ Sport ».
  final String path;

  /// Its logo, shown in its card: its name otherwise.
  final ImageProvider? logo;

  /// Its number: « n° 1 ».
  final String? number;

  /// The match it announces: « Ligue 1 · Lens – Lille · 21:00 ».
  final String? event;

  /// Its versions: « 4K · FHD · HD ».
  final String? versions;

  static const _height = 96.0;
  static const _gap = 24.0;
  static const _card = Size(150, 88);
  static const _logo = Size(140, 52);
  static const _cardRadius = 14.0;
  static const _cardColor = Color(0x0FF5F5F7);
  static const _cardPadding = 10.0;
  static const _lineGap = 6.0;
  static const _nameGap = 14.0;
  static const _detailHeight = 26.0;
  static const _detailGap = 16.0;
  static const _dot = 8.0;
  static const _dotGap = 10.0;

  @override
  Widget build(BuildContext context) {
    final ratio = MediaQuery.devicePixelRatioOf(context);
    final logo = this.logo;
    final number = this.number;
    final event = this.event;
    final versions = this.versions;
    final nameCard = Padding(
      padding: const EdgeInsets.symmetric(horizontal: _cardPadding),
      child: Text(
        name,
        textAlign: TextAlign.center,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: ScreenOneSortingText.cardName,
      ),
    );
    return SizedBox(
      height: _height,
      child: Row(
        spacing: _gap,
        children: [
          Container(
            width: _card.width,
            height: _card.height,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: _cardColor,
              borderRadius: BorderRadius.circular(_cardRadius),
            ),
            child: logo == null
                ? nameCard
                : LoadedPicture(
                    image: ResizeImage(
                      logo,
                      width: (_logo.width * ratio).ceil(),
                      height: (_logo.height * ratio).ceil(),
                      policy: ResizeImagePolicy.fit,
                    ),
                    builder: (context, picture, {required failed}) {
                      if (failed) return nameCard;
                      if (picture == null) return const SizedBox.shrink();
                      return RawImage(
                        image: picture.image,
                        scale: picture.scale,
                        width: _logo.width,
                        height: _logo.height,
                      );
                    },
                  ),
          ),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: _lineGap,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  spacing: _nameGap,
                  children: [
                    Flexible(
                      child: Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: ScreenOneSortingText.cleanName,
                      ),
                    ),
                    Flexible(
                      child: Text(
                        path,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: ScreenOneSortingText.cleanPath,
                      ),
                    ),
                  ],
                ),
                SizedBox(
                  height: _detailHeight,
                  child: Row(
                    spacing: _detailGap,
                    children: [
                      if (number != null)
                        Text(number, style: ScreenOneSortingText.cleanNumber),
                      if (event != null)
                        Flexible(
                          child: Row(
                            spacing: _dotGap,
                            children: [
                              Container(
                                width: _dot,
                                height: _dot,
                                decoration: const BoxDecoration(
                                  color: _live,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              Flexible(
                                child: Text(
                                  event,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: ScreenOneSortingText.cleanEvent,
                                ),
                              ),
                            ],
                          ),
                        ),
                      if (versions != null)
                        Flexible(
                          child: Text(
                            versions,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: ScreenOneSortingText.cleanVersions,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// « Avant, après »: the [tabs] of the examples, then the example shown,
/// its [before] entries and the channels they became, [after].
class BeforeAfter extends StatelessWidget {
  /// The panel of the examples.
  const new({
    required this.heading,
    required this.tabs,
    required this.title,
    required this.beforeLabel,
    required this.before,
    required this.afterLabel,
    required this.after,
    super.key,
  });

  /// « Avant, après ».
  final String heading;

  /// An [ExampleTab] for each example.
  final List<Widget> tabs;

  /// The title of the example shown: « Une chaîne, six entrées ».
  final String title;

  /// « Dans la liste du fournisseur ».
  final String beforeLabel;

  /// A [RawEntryLine] for each entry.
  final List<Widget> before;

  /// « Dans Screen One ».
  final String afterLabel;

  /// A [CleanChannelLine] for each channel.
  final List<Widget> after;

  /// Its width on the board.
  static const width = 816.0;

  static const _inset = 16.0;
  static const _tabsTop = 52.0;
  static const _tabGap = 4.0;
  static const _titleTop = 132.0;
  static const _beforeLabelTop = 198.0;
  static const _beforeTop = 230.0;
  static const _afterLabelTop = 482.0;
  static const _afterLabelGap = 16.0;
  static const _afterTop = 524.0;
  static const _afterGap = 14.0;
  static const _height = 790.0;

  @override
  Widget build(BuildContext context) {
    const contentWidth = width - _inset;
    return SizedBox(
      width: width,
      height: _height,
      child: Stack(
        children: [
          Positioned(
            left: _inset,
            top: 0,
            child: Semantics(
              header: true,
              child: Text(heading, style: ScreenOneSortingText.panelHeading),
            ),
          ),
          Positioned(
            left: 0,
            top: _tabsTop,
            child: FocusTraversalGroup(
              child: Row(spacing: _tabGap, children: tabs),
            ),
          ),
          Positioned(
            left: _inset,
            top: _titleTop,
            width: contentWidth,
            child: Semantics(
              liveRegion: true,
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: ScreenOneSortingText.exampleTitle,
              ),
            ),
          ),
          Positioned(
            left: _inset,
            top: _beforeLabelTop,
            child: Text(beforeLabel, style: ScreenOneSortingText.panelLabel),
          ),
          Positioned(
            left: _inset,
            top: _beforeTop,
            width: contentWidth,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: before,
            ),
          ),
          Positioned(
            left: _inset,
            top: _afterLabelTop,
            width: contentWidth,
            child: ExcludeSemantics(
              child: Row(
                spacing: _afterLabelGap,
                children: [
                  Text(afterLabel, style: ScreenOneSortingText.panelLabel),
                  const Expanded(
                    child: SizedBox(
                      height: 1,
                      child: ColoredBox(color: _ruleStrong),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            left: _inset,
            top: _afterTop,
            width: contentWidth,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: _afterGap,
              children: after,
            ),
          ),
        ],
      ),
    );
  }
}

/// The first screen of the first sorting, « Votre liste est rangée »: the
/// [figures] and the [ledger] on the left, [beforeAfter] on the right, the
/// [actions] under them.
class SortedLayout extends StatelessWidget {
  /// The screen of what the sorting did.
  const new({
    required this.title,
    required this.lead,
    required this.figures,
    required this.ledger,
    required this.beforeAfter,
    required this.actions,
    this.notification,
    super.key,
  });

  /// « Votre liste est rangée ».
  final String title;

  /// « Rien n'est supprimé : la liste d'origine reste accessible. »
  final String lead;

  /// A [FigureRow].
  final Widget figures;

  /// A [Ledger].
  final Widget ledger;

  /// A [BeforeAfter].
  final Widget beforeAfter;

  /// The buttons: a `ButtonRow`.
  final Widget actions;

  /// A `NotificationToast`, centered at the top.
  final Widget? notification;

  static const _titleTop = 176.0;
  static const _leadTop = 278.0;
  static const _leadWidth = 760.0;
  static const _figuresTop = 400.0;
  static const _ledgerTop = 590.0;
  static const _ledgerWidth = 800.0;
  static const _panelLeft = 984.0;
  static const _panelTop = 184.0;
  static const _actionsTop = 940.0;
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
        Positioned(left: left, top: _figuresTop, child: figures),
        Positioned(
          left: left,
          top: _ledgerTop,
          width: _ledgerWidth,
          child: ledger,
        ),
        Positioned(left: _panelLeft, top: _panelTop, child: beforeAfter),
        Positioned(left: left, top: _actionsTop, child: actions),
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

/// « Dernière étape »: the [title] low on the screen, the [lead] under it,
/// then the [actions], before the first sorting.
class LastStepLayout extends StatelessWidget {
  /// The screen that leads to the first sorting.
  const new({
    required this.title,
    required this.lead,
    required this.actions,
    this.notification,
    super.key,
  });

  /// « Dernière étape ».
  final String title;

  /// « Vos pays et vos chaînes. »
  final String lead;

  /// The buttons: a `ButtonRow`.
  final Widget actions;

  /// A `NotificationToast`, centered at the top.
  final Widget? notification;

  static const _notificationTop = 56.0;
  static const _titleTop = 560.0;
  static const _leadTop = 674.0;
  static const _leadWidth = 860.0;
  static const _actionsTop = 820.0;

  @override
  Widget build(BuildContext context) {
    const left = ScreenOneSpace.screenMargin;
    return Stack(
      children: [
        Positioned(
          left: left,
          top: _titleTop,
          child: Semantics(
            header: true,
            child: Text(title, style: ScreenOneSortingText.lastStepTitle),
          ),
        ),
        Positioned(
          left: left,
          top: _leadTop,
          width: _leadWidth,
          child: Semantics(
            liveRegion: true,
            child: Text(lead, style: ScreenOneSortingText.lastStepLead),
          ),
        ),
        Positioned(left: left, top: _actionsTop, child: actions),
        if (notification case final notification?)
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

/// Text of the first sorting (`Organisation.dc.html`).
abstract final class ScreenOneSortingText {
  static const _package = 'screen_one_design_system';
  static const _tabular = [FontFeature.tabularFigures()];

  /// Title of a step: « Votre liste est rangée ».
  static const title = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.titles,
    fontWeight: FontWeight.w600,
    fontSize: 72,
    height: 80 / 72,
    letterSpacing: 72 * -0.03,
    color: ScreenOneColors.text,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// Under the title: « Rien n'est supprimé … ».
  static const lead = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w400,
    fontSize: 24,
    height: 36 / 24,
    color: Color(0xB8F5F5F7),
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// A large figure: « 23 823 ».
  static const figure = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.titles,
    fontWeight: FontWeight.w500,
    fontSize: 64,
    height: 66 / 64,
    letterSpacing: 64 * -0.03,
    color: ScreenOneColors.text,
    fontFeatures: _tabular,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// What a large figure counts.
  static const figureLabel = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w400,
    fontSize: 19,
    height: 27 / 19,
    color: Color(0x94F5F5F7),
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// The number of a line of the ledger: « 806 ».
  static const ledgerValue = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.titles,
    fontWeight: FontWeight.w500,
    fontSize: 26,
    letterSpacing: 26 * -0.01,
    color: ScreenOneColors.text,
    fontFeatures: _tabular,
  );

  /// What a line of the ledger counts.
  static const ledgerText = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w400,
    fontSize: 20,
    color: Color(0xADF5F5F7),
  );

  /// « Avant, après ».
  static const panelHeading = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.titles,
    fontWeight: FontWeight.w600,
    fontSize: 30,
    height: 36 / 30,
    letterSpacing: 30 * -0.02,
    color: Color(0xE6F5F5F7),
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// A tab of the examples.
  static const tab = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w600,
    fontSize: 20,
    height: 24 / 20,
    color: ScreenOneColors.text,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// The title of the example shown.
  static const exampleTitle = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.titles,
    fontWeight: FontWeight.w600,
    fontSize: 38,
    height: 44 / 38,
    letterSpacing: 38 * -0.025,
    color: ScreenOneColors.text,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// « Dans la liste du fournisseur », « Dans Screen One ».
  static const panelLabel = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w400,
    fontSize: 18,
    color: ScreenOneColors.textHint,
  );

  /// The category of an entry of the provider.
  static const rawCategory = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.code,
    fontWeight: FontWeight.w400,
    fontSize: 16,
    color: Color(0x66F5F5F7),
  );

  /// The name of an entry of the provider.
  static const rawName = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.code,
    fontWeight: FontWeight.w400,
    fontSize: 16,
    color: Color(0xDBF5F5F7),
    decorationColor: Color(0xDBF5F5F7),
  );

  /// « retiré ».
  static const dropped = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w500,
    fontSize: 15,
    color: Color(0xFFFF8A84),
  );

  /// The name of a channel, in its card, without a logo.
  static const cardName = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.titles,
    fontWeight: FontWeight.w600,
    fontSize: 18,
    height: 1.15,
    color: ScreenOneColors.text,
  );

  /// The clean name of a channel: « TF1 ».
  static const cleanName = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w600,
    fontSize: 26,
    height: 32 / 26,
    color: ScreenOneColors.text,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// Where a channel is: « Généralistes ».
  static const cleanPath = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w400,
    fontSize: 18,
    color: ScreenOneColors.textHint,
  );

  /// The number of a channel in Mes chaînes: « n° 1 ».
  static const cleanNumber = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.titles,
    fontWeight: FontWeight.w500,
    fontSize: 18,
    color: ScreenOneColors.champagne,
    fontFeatures: _tabular,
  );

  /// The match a channel announces.
  static const cleanEvent = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w400,
    fontSize: 18,
    color: ScreenOneColors.text,
    fontFeatures: _tabular,
  );

  /// The versions of a channel: « 4K · FHD · HD ».
  static const cleanVersions = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w400,
    fontSize: 18,
    letterSpacing: 18 * 0.01,
    color: Color(0x99F5F5F7),
  );

  /// Next to the buttons: « Affichés : France, International · 1 764 ».
  static const summary = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w400,
    fontSize: 20,
    color: Color(0x94F5F5F7),
    fontFeatures: _tabular,
  );

  /// « Dernière étape ».
  static const lastStepTitle = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.titles,
    fontWeight: FontWeight.w600,
    fontSize: 84,
    height: 92 / 84,
    letterSpacing: 84 * -0.035,
    color: ScreenOneColors.text,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// « Vos pays et vos chaînes. »
  static const lastStepLead = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w400,
    fontSize: 30,
    height: 42 / 30,
    color: Color(0xC7F5F5F7),
    leadingDistribution: TextLeadingDistribution.even,
  );
}
