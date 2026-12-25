import 'dart:math';

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/rendering.dart' show RenderAbstractViewport;
import 'package:flutter/widgets.dart';
import 'package:screen_one_design_system/src/buttons.dart';
import 'package:screen_one_design_system/src/colors.dart';
import 'package:screen_one_design_system/src/design_canvas.dart';
import 'package:screen_one_design_system/src/effects.dart';
import 'package:screen_one_design_system/src/icons/icons.dart';
import 'package:screen_one_design_system/src/keys.dart';
import 'package:screen_one_design_system/src/pictures.dart';
import 'package:screen_one_design_system/src/pointer.dart';
import 'package:screen_one_design_system/src/selectable.dart';
import 'package:screen_one_design_system/src/shapes.dart';
import 'package:screen_one_design_system/src/text.dart';
import 'package:screen_one_design_system/src/text_input.dart';

/// Where the parts of the search lie (`Recherche.dc.html`), in board units.
abstract final class SearchMetrics {
  /// From the top of the screen to the field.
  static const fieldTop = 128.0;

  /// The height of the field, its line included.
  static const fieldHeight = 96.0;

  /// From the top of the screen to the keyboard, the person shown and the
  /// first row of results.
  static const contentTop = 290.0;

  /// From the left of the screen to the rows of results; their titles and
  /// cards start [resultsInset] further, for the first card to grow
  /// without being cut.
  static const resultsLeft = 760.0;

  /// See [resultsLeft].
  static const resultsInset = 20.0;

  /// The width of the person shown in place of the keyboard.
  static const personWidth = 560.0;
}

/// Text of the search (`Recherche.dc.html`).
abstract final class ScreenOneSearchText {
  static const _package = 'screen_one_design_system';

  /// What the field says before anything is typed: « Film, série, chaîne
  /// ou programme ».
  static final TextStyle placeholder = ScreenOneListText.searchQuery.copyWith(
    color: _placeholder,
  );

  /// The title of a row of results: « Acteurs et réalisateurs ».
  static const rowTitle = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.titles,
    fontWeight: FontWeight.w600,
    fontSize: 24,
    height: 26 / 24,
    letterSpacing: 24 * -0.01,
    color: _rowTitle,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// A recent search, or a country: « Brésil ».
  static const pill = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w600,
    fontSize: 22,
    height: 26 / 22,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// The name under the photo of a person.
  static const personName = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w600,
    fontSize: 19,
    height: 23 / 19,
    color: _rowTitle,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// What a person did, under their name: « Réalisateur et acteur ».
  static const personRole = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w400,
    fontSize: 16,
    height: 20 / 16,
    color: _personRole,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// The initials of a person without a photo, on a card.
  static const initials = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.titles,
    fontWeight: FontWeight.w600,
    fontSize: 40,
    height: 1,
    color: _initials,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// The initials of the person shown in place of the keyboard.
  static final TextStyle headerInitials = initials.copyWith(fontSize: 56);

  /// The name of the person shown in place of the keyboard.
  static const headerName = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.titles,
    fontWeight: FontWeight.w600,
    fontSize: 52,
    height: 58 / 52,
    letterSpacing: 52 * -0.02,
    color: ScreenOneColors.text,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// What the person shown in place of the keyboard did.
  static const headerRole = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w400,
    fontSize: 23,
    height: 30 / 23,
    color: ScreenOneColors.textSecondary,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// The first line under a channel or a programme: its name.
  static const TextStyle cardLine = ScreenOnePictureText.posterTitle;

  /// The second line under a channel or a programme: « En direct ».
  static const cardDetail = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w400,
    fontSize: 18,
    height: 23 / 18,
    color: ScreenOneColors.settingValue,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// The number of a channel of « Mes chaînes », on its card.
  static const cardNumber = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.text,
    fontWeight: FontWeight.w600,
    fontSize: 20,
    height: 24 / 20,
    color: ScreenOneColors.champagne,
    shadows: [Shadow(color: _numberShade, offset: Offset(0, 1), blurRadius: 6)],
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// The name of a channel without a logo, on its card.
  static const cardName = TextStyle(
    package: _package,
    fontFamily: ScreenOneFonts.titles,
    fontWeight: FontWeight.w600,
    fontSize: 28,
    height: 1.15,
    color: ScreenOneColors.text,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// The same, for a long name.
  static final TextStyle cardNameLong = cardName.copyWith(fontSize: 22);

  /// « Aucun résultat pour « … ». »
  static final TextStyle noResult = ScreenOneText.body.copyWith(
    color: ScreenOneColors.textSecondary,
  );

  static const _placeholder = Color(0x5CF5F5F7);
  static const _rowTitle = Color(0xDBF5F5F7);
  static const _personRole = Color(0x8CF5F5F7);
  static const _initials = Color(0xCCF5F5F7);
  static const _numberShade = Color(0x99000000);
}

/// What is searched for, on the whole width: the magnifier, what is typed
/// with its caret, or what to type, over a champagne line.
///
/// Where the device can listen, [voice] takes the place of the magnifier.
class SearchQueryBar extends StatelessWidget {
  /// The field, showing [query], or [placeholder] while it is empty.
  const new({
    required this.query,
    required this.placeholder,
    this.voice,
    this.input,
    super.key,
  });

  /// What was typed.
  final String query;

  /// What it says while nothing is typed.
  final String placeholder;

  /// The button that has the device listen: a [SearchVoiceButton].
  final Widget? voice;

  /// Where a computer types, in place of [query], from the look of the text
  /// and the height of its caret.
  final ScreenOneTextInput Function(TextStyle style, double caret)? input;

  static const _icon = 40.0;
  static const _iconGap = 22.0;
  static const _line = 2.0;

  @override
  Widget build(BuildContext context) => Container(
    height: SearchMetrics.fieldHeight,
    decoration: const BoxDecoration(
      border: Border(
        bottom: BorderSide(color: ScreenOneColors.champagne, width: _line),
      ),
    ),
    child: Row(
      children: [
        voice ??
            const ExcludeSemantics(
              child: ScreenOneIcon(
                ScreenOneIcons.search,
                size: _icon,
                color: ScreenOneColors.champagne,
              ),
            ),
        const SizedBox(width: _iconGap),
        Expanded(
          child: input != null
              ? _typed(input!)
              : Semantics(
                  container: true,
                  textField: true,
                  label: placeholder,
                  value: query,
                  child: ExcludeSemantics(
                    child: Row(
                      children: [
                        Flexible(
                          child: Text(
                            query,
                            maxLines: 1,
                            softWrap: false,
                            overflow: TextOverflow.fade,
                            style: ScreenOneListText.searchQuery,
                          ),
                        ),
                        const _Caret(),
                        if (query.isEmpty)
                          Flexible(
                            child: Text(
                              placeholder,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: ScreenOneSearchText.placeholder,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
        ),
      ],
    ),
  );

  Widget _typed(ScreenOneTextInput Function(TextStyle, double) input) {
    final field = input(ScreenOneListText.searchQuery, _CaretState._height);
    return Semantics(
      container: true,
      label: placeholder,
      child: ListenableBuilder(
        listenable: field.controller,
        builder: (context, field) => Stack(
          alignment: AlignmentDirectional.centerStart,
          children: [
            if (query.isEmpty)
              IgnorePointer(
                child: Text(
                  placeholder,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: ScreenOneSearchText.placeholder,
                ),
              ),
            field!,
          ],
        ),
        child: field,
      ),
    );
  }
}

/// The button of the field that has the device listen, in place of the
/// magnifier: a microphone, in glass, white once selected.
///
/// While the device listens, a champagne halo stands behind it, and grows
/// with the voice; still with light effects.
class SearchVoiceButton extends StatelessWidget {
  /// The microphone, [selected] or not by the screen, which [label] names
  /// for screen readers; [level] is the voice, while the device listens.
  const new({
    required this.label,
    required this.selected,
    required this.onPressed,
    this.level,
    super.key,
  });

  /// « Rechercher par la voix ».
  final String label;

  /// The remote is on it.
  final bool selected;

  /// What a tap does.
  final VoidCallback onPressed;

  /// How loud the voice is, from 0 to 1, while the device listens; null
  /// when it does not.
  final ValueListenable<double>? level;

  /// How large the halo is in a silence, and what a loud voice adds.
  static const _haloRest = 1.3;
  static const _haloVoice = 0.35;

  @override
  Widget build(BuildContext context) => Semantics(
    // Apart from the field, for screen readers.
    container: true,
    child: Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        if (level case final level?)
          Positioned.fill(
            child: RepaintBoundary(
              child: Effects.of(context) == EffectsLevel.full
                  ? ValueListenableBuilder(
                      valueListenable: level,
                      builder: (context, level, halo) => AnimatedScale(
                        scale: _haloRest + _haloVoice * level,
                        duration: ScreenOneMotion.color,
                        curve: ScreenOneMotion.ease,
                        child: halo,
                      ),
                      child: const _Halo(),
                    )
                  : Transform.scale(scale: _haloRest, child: const _Halo()),
            ),
          ),
        RoundButton(
          icon: ScreenOneIcons.microphone,
          label: label,
          labelShown: false,
          size: RoundButtonSize.field,
          selected: selected,
          onPressed: onPressed,
        ),
      ],
    ),
  );
}

class _Halo extends StatelessWidget {
  const new();

  static const _color = Color(0x59E3C07E);

  @override
  Widget build(BuildContext context) => const DecoratedBox(
    decoration: BoxDecoration(color: _color, shape: BoxShape.circle),
  );
}

/// The caret of the field, blinking; still with light effects.
class _Caret extends StatefulWidget {
  const new();

  @override
  State<_Caret> createState() => _CaretState();
}

class _CaretState extends State<_Caret> with SingleTickerProviderStateMixin {
  late final _blink = AnimationController(
    vsync: this,
    duration: ScreenOneMotion.caret,
  );

  static const _width = 3.0;
  static const _height = 44.0;
  static const _margin = 4.0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (Effects.of(context) == EffectsLevel.full) {
      if (!_blink.isAnimating) _blink.repeat();
    } else {
      _blink
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _blink.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: _margin),
    child: FadeTransition(
      // Seen the first half of each blink, gone the second.
      opacity: _blink
          .drive(CurveTween(curve: const Threshold(0.5)))
          .drive(Tween(begin: 1, end: 0)),
      child: const SizedBox(
        width: _width,
        height: _height,
        child: ColoredBox(color: ScreenOneColors.champagne),
      ),
    ),
  );
}

/// The keyboard of the search, as the one of the TV guide: the letters
/// and the digits on 6 columns, then Espace and Effacer. No accented
/// letters: accents are ignored.
///
/// The screen moves the selection ([selected]) with the keys it reads,
/// along [next]; a tap gives the key to [onPressed].
class SearchKeyboard extends StatelessWidget {
  /// The keyboard, with the key [selected] lit, if any.
  const new({
    required this.selected,
    required this.onPressed,
    required this.spaceLabel,
    required this.eraseLabel,
    super.key,
  });

  /// The keys of letters and digits, in order.
  static const characters = 'abcdefghijklmnopqrstuvwxyz0123456789';

  /// The key « Espace ».
  static const space = 36;

  /// The key « Effacer ».
  static const erase = 37;

  /// Keys on a row of letters and digits.
  static const columns = 6;

  /// Its size.
  static const size = Size(5 * _across + _key, 6 * _down + _keyHeight);

  static const _key = 88.0;
  static const _keyHeight = 74.0;
  static const _across = 97.0;
  static const _down = 86.0;
  static const _wide = 285.0;
  static const _eraseLeft = 291.0;

  /// The key lit, from 0 to [erase]; none when null.
  final int? selected;

  /// What a tap on a key does.
  final ValueChanged<int> onPressed;

  /// « Espace ».
  final String spaceLabel;

  /// « Effacer ».
  final String eraseLabel;

  /// The key reached from [key] going [direction]: null when the move
  /// leaves the keyboard, up from its first row or right from its last
  /// column; [key] itself when it goes nowhere.
  static int? next(int key, TraversalDirection direction) {
    final row = key ~/ columns;
    final column = key % columns;
    final letters = key < space;
    return switch (direction) {
      TraversalDirection.left when letters => column > 0 ? key - 1 : key,
      TraversalDirection.left => key == erase ? space : key,
      TraversalDirection.right when letters =>
        column < columns - 1 ? key + 1 : null,
      TraversalDirection.right => key == space ? erase : null,
      TraversalDirection.up when letters => row > 0 ? key - columns : null,
      TraversalDirection.up => key == space ? space - columns : space - 3,
      TraversalDirection.down when letters =>
        key < space - columns
            ? key + columns
            : (column < columns ~/ 2 ? space : erase),
      TraversalDirection.down => key,
    };
  }

  @override
  Widget build(BuildContext context) => SizedBox.fromSize(
    size: size,
    child: Stack(
      children: [
        for (var key = 0; key < space; key++)
          Positioned(
            left: (key % columns) * _across,
            top: (key ~/ columns) * _down,
            child: OnScreenKey.character(
              characters[key],
              selected: key == selected,
              onPressed: () => onPressed(key),
            ),
          ),
        Positioned(
          left: 0,
          top: (space ~/ columns) * _down,
          child: OnScreenKey.wide(
            spaceLabel,
            width: _wide,
            selected: selected == space,
            onPressed: () => onPressed(space),
          ),
        ),
        Positioned(
          left: _eraseLeft,
          top: (space ~/ columns) * _down,
          child: OnScreenKey.wide(
            eraseLabel,
            width: _wide,
            icon: ScreenOneIcons.backspace,
            selected: selected == erase,
            onPressed: () => onPressed(erase),
          ),
        ),
      ],
    ),
  );
}

/// How the cards of a row of results look.
enum SearchRowKind {
  /// Pills of text: the recent searches, the countries.
  text(height: 150, step: 0, before: 0, shown: 0, itemHeight: 58),

  /// Posters: the films and series.
  poster(height: 444, step: 213, before: 3, shown: 6, itemHeight: 284),

  /// Cards of 16:9: the channels and the programmes of tonight.
  card(height: 334, step: 324, before: 2, shown: 4, itemHeight: 169),

  /// Round photos: the actors and directors.
  person(height: 316, step: 174, before: 4, shown: 7, itemHeight: 120);

  new({
    required this.height,
    required this.step,
    required this.before,
    required this.shown,
    required this.itemHeight,
  });

  /// From the top of the row to the top of the next one.
  final double height;

  /// From a card to the next one.
  final double step;

  /// The cards left in sight before the one selected, as the row slides.
  final int before;

  /// The cards in sight at once.
  final int shown;

  /// The height of the picture of an item: the arrows of a mouse are half
  /// way down it.
  final double itemHeight;
}

/// A row of results: its title, and its cards, built as they come into
/// view.
@immutable
final class SearchRow {
  /// The row [title] of [count] cards of [kind], [item] building each one.
  const new({
    required this.title,
    required this.kind,
    required this.count,
    required this.item,
    this.column = 0,
  });

  /// Its title: « Films ».
  final String title;

  /// How its cards look.
  final SearchRowKind kind;

  /// How many cards it holds.
  final int count;

  /// The card selected, or last selected, in it.
  final int column;

  /// Builds the card at an index, selected or not.
  final Widget Function(BuildContext context, int index, bool selected) item;
}

/// The rows of results, on the right of the keyboard, the one that answers
/// best first.
///
/// While the remote is in them ([active]), the row selected moves to the
/// top, the ones above fade away, and its card [SearchRow.column] is
/// selected; each row slides left and right to keep it in view.
class SearchRows extends StatelessWidget {
  /// [rows], with the one at [selected] at the top while [active].
  const new({
    required this.rows,
    required this.selected,
    required this.active,
    super.key,
  });

  /// The rows.
  final List<SearchRow> rows;

  /// The row selected.
  final int selected;

  /// The remote is in the rows.
  final bool active;

  /// Rows built below the top of the one selected: those in sight.
  static const _below = 800.0;

  /// How much of a row may stay under the screen at the end of the list.
  static const _peek = 40.0;

  @override
  Widget build(BuildContext context) {
    final tops = <double>[];
    var top = 0.0;
    for (final row in rows) {
      tops.add(top);
      top += row.kind.height;
    }
    final row = rows.isEmpty ? 0 : selected.clamp(0, rows.length - 1);
    final below =
        _below +
        max(0, MediaQuery.sizeOf(context).height - DesignCanvas.height);
    final view = below - _peek;
    final last = tops.indexWhere((from) => top - from <= view);
    return ItemScroll(
      wanted: active ? row : 0,
      most: last < 0 ? max(0, rows.length - 1) : last,
      builder: (context, first) => _from(tops, first, row: row, below: below),
    );
  }

  Widget _from(
    List<double> tops,
    int first, {
    required int row,
    required double below,
  }) {
    final shift = rows.isNotEmpty ? -tops[first] : 0.0;
    return TweenAnimationBuilder<double>(
      tween: Tween(end: shift),
      duration: ScreenOneMotion.showcaseRows,
      curve: ScreenOneMotion.curve,
      builder: (context, shifted, _) => Stack(
        clipBehavior: Clip.none,
        children: [
          for (final (index, searchRow) in rows.indexed)
            if (index >= first - 1 && tops[index] + shift < below)
              Positioned(
                key: ValueKey(index),
                left: 0,
                right: 0,
                top: tops[index] + shifted,
                child: AnimatedOpacity(
                  opacity: index < first ? 0 : 1,
                  duration: ScreenOneMotion.showcaseRowFade,
                  curve: ScreenOneMotion.ease,
                  child: _Row(row: searchRow, selected: active && index == row),
                ),
              ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const new({required this.row, required this.selected});

  final SearchRow row;
  final bool selected;

  static const _titleHeight = 26.0;

  @override
  Widget build(BuildContext context) {
    final kind = row.kind;
    final column = min(max(row.column, 0), max(0, row.count - 1));
    return SizedBox(
      height: kind.height,
      child: ClipRect(
        clipper: const _AcrossClip(),
        child: Padding(
          padding: const EdgeInsets.only(left: SearchMetrics.resultsInset),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: _titleHeight,
                child: Text(
                  row.title,
                  maxLines: 1,
                  style: ScreenOneSearchText.rowTitle,
                ),
              ),
              const SizedBox(height: ScreenOneSpace.searchRowTitleGap),
              Expanded(
                child: kind == SearchRowKind.text
                    ? _PillStrip(row: row, column: column, selected: selected)
                    : _Cards(row: row, column: column, selected: selected),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Cuts what goes past the left and right of the rows, not what goes past
/// their top and bottom: a card that grows, its title under it.
class _AcrossClip extends CustomClipper<Rect> {
  const new();

  static const _far = 1000.0;

  @override
  Rect getClip(Size size) =>
      Rect.fromLTRB(0, -_far, size.width, size.height + _far);

  @override
  bool shouldReclip(_AcrossClip oldClipper) => false;
}

/// The cards of a row of posters, cards or photos, sliding to keep the one
/// selected in view.
class _Cards extends StatelessWidget {
  const new({required this.row, required this.column, required this.selected});

  final SearchRow row;
  final int column;
  final bool selected;

  /// The width of the results on a TV.
  static const double _tvWidth = DesignCanvas.width - SearchMetrics.resultsLeft;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final kind = row.kind;
      final wider = max(0, constraints.maxWidth - _tvWidth) / kind.step;
      final inView = max(1, constraints.maxWidth ~/ kind.step);
      return ItemScroll.row(
        wanted: max(0, column - kind.before - wider.floor()),
        most: max(0, row.count - inView),
        page: max(1, inView - 1),
        arrowsHeight: kind.itemHeight,
        builder: (context, first) =>
            _from(context, first, shown: kind.shown + wider.ceil()),
      );
    },
  );

  Widget _from(BuildContext context, int first, {required int shown}) {
    final kind = row.kind;
    final from = max(0, first - 1);
    final to = min(row.count, first + shown + 1);
    final cards = [
      for (var index = from; index < to; index++)
        if (index != column) index,
      // The card selected comes last, to grow over its neighbours.
      if (column >= from && column < to) column,
    ];
    return TweenAnimationBuilder<double>(
      tween: Tween(end: -first * kind.step),
      duration: ScreenOneMotion.showcaseRow,
      curve: ScreenOneMotion.curve,
      builder: (context, slide, _) => Stack(
        clipBehavior: Clip.none,
        children: [
          for (final index in cards)
            Positioned(
              key: ValueKey(index),
              left: index * kind.step + slide,
              top: 0,
              child: row.item(context, index, selected && index == column),
            ),
        ],
      ),
    );
  }
}

/// The pills of a row of text, side by side, sliding to keep the one
/// selected in view.
class _PillStrip extends StatefulWidget {
  const new({required this.row, required this.column, required this.selected});

  final SearchRow row;
  final int column;
  final bool selected;

  @override
  State<_PillStrip> createState() => _PillStripState();
}

class _PillStripState extends State<_PillStrip> {
  final _scroll = ScrollController();
  final _keys = <int, GlobalKey>{};

  static const _gap = 24.0;

  @override
  void didUpdateWidget(_PillStrip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.column != oldWidget.column ||
        widget.selected != oldWidget.selected) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _reveal());
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _reveal() {
    // A mouse scrolls it itself: the pills do not slide under it.
    if (mounted && PointerWatch.inUse(context)) return;
    final pill = _keys[widget.column]?.currentContext;
    if (!mounted || pill == null || !_scroll.hasClients) return;
    final box = pill.findRenderObject();
    if (box == null) return;
    final viewport = RenderAbstractViewport.of(box);
    final start = viewport.getOffsetToReveal(box, 0).offset;
    final end = viewport.getOffsetToReveal(box, 1).offset;
    final offset = _scroll.offset.clamp(end, start);
    if (offset == _scroll.offset) return;
    _scroll
        .animateTo(
          offset,
          duration: ScreenOneMotion.showcaseRow,
          curve: ScreenOneMotion.curve,
        )
        .ignore();
  }

  @override
  Widget build(BuildContext context) => StripScroll(
    controller: _scroll,
    child: SingleChildScrollView(
      controller: _scroll,
      scrollDirection: Axis.horizontal,
      physics: const NeverScrollableScrollPhysics(),
      clipBehavior: Clip.none,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: _gap,
        children: [
          for (var index = 0; index < widget.row.count; index++)
            KeyedSubtree(
              key: _keys.putIfAbsent(index, GlobalKey.new),
              child: widget.row.item(
                context,
                index,
                widget.selected && index == widget.column,
              ),
            ),
        ],
      ),
    ),
  );
}

/// A pill of text: a recent search, after its icon, or a country.
class SearchPill extends StatelessWidget {
  /// The pill [label].
  const new(
    this.label, {
    required this.selected,
    required this.onPressed,
    this.recent = false,
    super.key,
  });

  /// What it says.
  final String label;

  /// A search made before: the icon of history comes before it.
  final bool recent;

  /// Whether the remote is on it.
  final bool selected;

  /// What a tap does.
  final VoidCallback? onPressed;

  static const _height = 52.0;
  static const _padding = 24.0;
  static const _gap = 10.0;
  static const _icon = 20.0;
  static const _iconOpacity = 0.7;

  /// The icon of history: a clock going back.
  static const _history = IconShape.stroked(
    'M12 21a9 9 0 1 0-9-9M3 12V7M3 12h5M12 7v5l3 2',
    stroke: 2,
    roundJoins: true,
  );

  @override
  Widget build(BuildContext context) => Selectable(
    onPressed: onPressed,
    selected: selected,
    label: label,
    builder: (context, selected) => SelectionColors(
      selected: selected,
      builder: (context, t) {
        final color = Color.lerp(
          ScreenOneColors.text,
          ScreenOneColors.onSelection,
          t,
        );
        return Container(
          height: _height,
          padding: const EdgeInsets.symmetric(horizontal: _padding),
          decoration: BoxDecoration(
            color: Color.lerp(
              ScreenOneColors.keyRest,
              ScreenOneColors.selection,
              t,
            ),
            borderRadius: BorderRadius.circular(_height / 2),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: _gap,
            children: [
              if (recent)
                ScreenOneIcon(
                  _history,
                  size: _icon,
                  color: color?.withValues(alpha: _iconOpacity),
                ),
              ExcludeSemantics(
                child: Text(
                  label,
                  maxLines: 1,
                  style: ScreenOneSearchText.pill.copyWith(color: color),
                ),
              ),
            ],
          ),
        );
      },
    ),
  );
}

/// The round photo of a person, or their initials without one.
class _Face extends StatelessWidget {
  const new({
    required this.size,
    required this.photo,
    required this.initials,
    required this.style,
    required this.look,
  });

  final double size;
  final ImageProvider? photo;
  final String initials;
  final TextStyle style;
  final PictureLook look;

  static const _missing = Color(0xFF26262C);

  @override
  Widget build(BuildContext context) {
    final photo = this.photo;
    final ratio = MediaQuery.devicePixelRatioOf(context);
    final fallback = Center(child: Text(initials, style: style));
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(color: _missing, shape: BoxShape.circle),
      foregroundDecoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: look.edge),
      ),
      child: photo == null
          ? fallback
          : ClipOval(
              child: LoadedPicture(
                image: ResizeImage(
                  photo,
                  width: (size * SearchPersonCard._scale * ratio).ceil(),
                  policy: ResizeImagePolicy.fit,
                ),
                builder: (context, picture, {required failed}) {
                  if (failed) return fallback;
                  if (picture == null) return const SizedBox.shrink();
                  return RawImage(
                    image: picture.image,
                    scale: picture.scale,
                    width: size,
                    height: size,
                    fit: BoxFit.cover,
                    // The faces sit a little above the middle.
                    alignment: const Alignment(0, -0.56),
                  );
                },
              ),
            ),
    );
  }
}

/// A person found: their round photo, their name and what they did.
/// Selected, the photo steps forward and lights up.
class SearchPersonCard extends StatelessWidget {
  /// The card of [name].
  const new({
    required this.name,
    required this.role,
    required this.photo,
    required this.selected,
    required this.onPressed,
    super.key,
  });

  /// Their name.
  final String name;

  /// What they did: « Réalisatrice et actrice ».
  final String role;

  /// Their photo; without it, their initials.
  final ImageProvider? photo;

  /// Whether the remote is on it.
  final bool selected;

  /// What a tap does.
  final VoidCallback? onPressed;

  /// Its width.
  static const width = 150.0;

  static const _photo = 120.0;
  static const _scale = 1.12;
  static const _lift = 6.0;
  static const _textTop = 138.0;
  static const _gap = 4.0;

  /// The initials of [name]: the first letter of its first word and of its
  /// last one, in capitals.
  static String initialsOf(String name) {
    final words = name.split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
    if (words.isEmpty) return '';
    final first = words.first.characters.first;
    final last = words.length > 1 ? words.last.characters.first : '';
    return '$first$last'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final full = Effects.of(context) == EffectsLevel.full;
    return Selectable(
      onPressed: onPressed,
      selected: selected,
      label: name,
      builder: (context, selected) => SizedBox(
        width: width,
        height: _textTop + 23 * 2 + _gap + 20,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: (width - _photo) / 2,
              top: 0,
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: selected ? 1 : 0),
                duration: ScreenOneMotion.lift,
                curve: ScreenOneMotion.curve,
                builder: (context, t, face) => Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.translationValues(0, -_lift * t, 0)
                    ..multiply(
                      Matrix4.diagonal3Values(
                        1 + (_scale - 1) * t,
                        1 + (_scale - 1) * t,
                        1,
                      ),
                    ),
                  filterQuality: whileGrowing(t),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: full
                          ? ScreenOneShadows.lerp(
                              ScreenOneShadows.picture,
                              ScreenOneShadows.posterSelected,
                              t,
                            )
                          : null,
                    ),
                    child: face,
                  ),
                ),
                child: _Face(
                  size: _photo,
                  photo: photo,
                  initials: initialsOf(name),
                  style: ScreenOneSearchText.initials,
                  look: selected
                      ? PictureLook.selectedThumbnail
                      : PictureLook.thumbnail,
                ),
              ),
            ),
            Positioned(
              left: 0,
              top: _textTop,
              width: width,
              child: ExcludeSemantics(
                child: Column(
                  spacing: _gap,
                  children: [
                    AnimatedDefaultTextStyle(
                      style: ScreenOneSearchText.personName.copyWith(
                        color: selected ? ScreenOneColors.text : null,
                      ),
                      duration: ScreenOneMotion.fade,
                      curve: ScreenOneMotion.ease,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      child: Text(name),
                    ),
                    Text(
                      role,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: ScreenOneSearchText.personRole,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The person whose titles show, in place of the keyboard: their photo,
/// their name and what they did.
class SearchPersonHeader extends StatelessWidget {
  /// The header of [name].
  const new({
    required this.name,
    required this.role,
    required this.photo,
    super.key,
  });

  /// Their name.
  final String name;

  /// What they did.
  final String role;

  /// Their photo; without it, their initials.
  final ImageProvider? photo;

  static const _photo = 168.0;
  static const _gap = 18.0;
  static const _nameTop = 10.0;
  static final List<BoxShadow> _shadow = [
    ScreenOneShadows.css(const Color(0x80000000), y: 24, blur: 50),
  ];

  @override
  Widget build(BuildContext context) => SizedBox(
    width: SearchMetrics.personWidth,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: _gap,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: Effects.of(context) == EffectsLevel.full
                ? _shadow
                : null,
          ),
          child: _Face(
            size: _photo,
            photo: photo,
            initials: SearchPersonCard.initialsOf(name),
            style: ScreenOneSearchText.headerInitials,
            look: PictureLook.thumbnail,
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: _nameTop),
          child: Text(name, style: ScreenOneSearchText.headerName),
        ),
        Text(role, style: ScreenOneSearchText.headerRole),
      ],
    ),
  );
}

/// A channel or a programme of tonight found: the picture of the
/// programme, or the logo of the channel, or its name; the number of the
/// channel in « Mes chaînes », and how far the programme on is; under it,
/// two lines.
class SearchChannelCard extends StatelessWidget {
  /// The card of the channel [name].
  const new({
    required this.name,
    required this.line,
    required this.detail,
    required this.selected,
    required this.onPressed,
    this.logo,
    this.image,
    this.number,
    this.progress,
    super.key,
  });

  /// The name of the channel, shown without a logo nor a picture.
  final String name;

  /// The first line under the card: the channel, or the programme.
  final String line;

  /// The second line: « Brésil · Journal », « TF1 · 21:10 ».
  final String detail;

  /// The logo of the channel.
  final ImageProvider? logo;

  /// The picture of the programme, in place of the logo.
  final ImageProvider? image;

  /// Its number in « Mes chaînes ».
  final int? number;

  /// How far the programme on is, from 0 to 1.
  final double? progress;

  /// Whether the remote is on it.
  final bool selected;

  /// What a tap does.
  final VoidCallback? onPressed;

  /// Its size, the lines under it left out.
  static const size = Size(300, 169);

  static const _lift = 6.0;
  static const _logoBounds = Size(200, 96);
  static const _logoArea = 9600.0;
  static const _longName = 18;
  static const _namePadding = 24.0;
  static const _numberAt = Offset(16, 12);
  static const _linesTop = 184.0;
  static const _linesGap = 4.0;

  @override
  Widget build(BuildContext context) {
    final number = this.number;
    final name = Padding(
      padding: const EdgeInsets.symmetric(horizontal: _namePadding),
      child: Text(
        this.name,
        textAlign: TextAlign.center,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: this.name.length > _longName
            ? ScreenOneSearchText.cardNameLong
            : ScreenOneSearchText.cardName,
      ),
    );
    return Selectable(
      onPressed: onPressed,
      selected: selected,
      label: '$line, $detail',
      builder: (context, selected) => SizedBox(
        width: size.width,
        height: _linesTop + 26 + _linesGap + 23,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            PictureCard(
              image: image,
              size: size,
              radius: ScreenOneRadius.thumbnail,
              selected: selected,
              look: selected
                  ? PictureLook.selectedThumbnail
                  : PictureLook.thumbnail,
              lift: _lift,
              scale: ScreenOneScale.thumbnail,
              shadows: ScreenOneShadows.picture,
              selectedShadows: ScreenOneShadows.thumbnailSelected,
              progress: progress,
              foreground: ExcludeSemantics(
                child: Stack(
                  children: [
                    if (image == null)
                      Center(
                        child: EvenLogo(
                          logo: logo,
                          bounds: _logoBounds,
                          area: _logoArea,
                          fallback: name,
                        ),
                      ),
                    if (number != null)
                      Positioned(
                        left: _numberAt.dx,
                        top: _numberAt.dy,
                        child: Text(
                          '$number',
                          style: ScreenOneSearchText.cardNumber,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 0,
              top: _linesTop,
              width: size.width,
              child: ExcludeSemantics(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: _linesGap,
                  children: [
                    Text(
                      line,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: ScreenOneSearchText.cardLine,
                    ),
                    Text(
                      detail,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: ScreenOneSearchText.cardDetail,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The search, on the whole screen (`Recherche.dc.html`): the small logo
/// of the app, the field on the whole width, the keyboard on the left, or
/// the person whose titles show, and the rows of results on the right, or
/// what says there are none.
class SearchLayout extends StatelessWidget {
  /// The search, over [background].
  const new({
    required this.background,
    required this.logo,
    required this.field,
    required this.results,
    this.keyboard,
    this.person,
    this.empty,
    this.notification,
    super.key,
  });

  /// Behind everything: the color of the poster selected.
  final Widget background;

  /// The small logo of the app.
  final Widget logo;

  /// The field: a [SearchQueryBar].
  final Widget field;

  /// The keyboard: a [SearchKeyboard].
  final Widget? keyboard;

  /// The person whose titles show, in place of the keyboard: a
  /// [SearchPersonHeader].
  final Widget? person;

  /// The rows of results: [SearchRows].
  final Widget results;

  /// In place of the results, when there are none: « Aucun résultat ».
  final Widget? empty;

  /// At the bottom, over the rest: a `NotificationToast`.
  final Widget? notification;

  static const _personRise = 16.0;

  @override
  Widget build(BuildContext context) {
    final person = this.person;
    final empty = this.empty;
    final keyboard = this.keyboard;
    // Without a keyboard nor a person, the results have the whole width.
    final left = keyboard == null && person == null
        ? ScreenOneSpace.screenMargin - SearchMetrics.resultsInset
        : SearchMetrics.resultsLeft;
    return Stack(
      children: [
        Positioned.fill(child: background),
        Positioned(
          left: ScreenOneSpace.screenMargin,
          top: ScreenOneSpace.logoTop,
          child: logo,
        ),
        Positioned(
          left: ScreenOneSpace.screenMargin,
          right: ScreenOneSpace.screenMargin,
          top: SearchMetrics.fieldTop,
          child: field,
        ),
        Positioned(
          left: left,
          right: 0,
          top: SearchMetrics.contentTop,
          bottom: 0,
          child: results,
        ),
        if (empty != null)
          Positioned(
            left: left + SearchMetrics.resultsInset,
            right: ScreenOneSpace.screenMargin,
            top: SearchMetrics.contentTop,
            child: empty,
          ),
        if (keyboard != null)
          Positioned(
            left: ScreenOneSpace.screenMargin,
            top: SearchMetrics.contentTop,
            child: AnimatedOpacity(
              opacity: person == null ? 1 : 0,
              duration: ScreenOneMotion.showcaseRowFade,
              curve: ScreenOneMotion.ease,
              child: ExcludeFocus(
                excluding: person != null,
                child: IgnorePointer(ignoring: person != null, child: keyboard),
              ),
            ),
          ),
        if (person != null)
          Positioned(
            left: ScreenOneSpace.screenMargin,
            top: SearchMetrics.contentTop,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: ScreenOneMotion.heroMove,
              curve: ScreenOneMotion.curve,
              builder: (context, t, child) => Opacity(
                opacity: t,
                child: Transform.translate(
                  offset: Offset(0, _personRise * (1 - t)),
                  child: child,
                ),
              ),
              child: person,
            ),
          ),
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
}
