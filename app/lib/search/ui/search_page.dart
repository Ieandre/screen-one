import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/device/computer.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/live/state/live_channels.dart';
import 'package:screen_one/live/state/live_programs.dart';
import 'package:screen_one/live/ui/live_text.dart';
import 'package:screen_one/navigation/go_back.dart';
import 'package:screen_one/navigation/menu_page.dart';
import 'package:screen_one/navigation/paths.dart';
import 'package:screen_one/pictures/data/network_picture.dart';
import 'package:screen_one/search/data/people_search.dart';
import 'package:screen_one/search/data/voice_input.dart';
import 'package:screen_one/search/state/search_session.dart';
import 'package:screen_one/search/state/voice_search.dart';
import 'package:screen_one/search/ui/search_wording.dart';
import 'package:screen_one/titles/state/title_rows.dart';
import 'package:screen_one/titles/ui/title_menu.dart';
import 'package:screen_one/titles/ui/title_text.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

/// The keys of the remote, and of a keyboard, that act on what is selected.
final Set<LogicalKeyboardKey> _okKeys = {
  LogicalKeyboardKey.enter,
  LogicalKeyboardKey.numpadEnter,
  LogicalKeyboardKey.select,
  LogicalKeyboardKey.gameButtonA,
};

/// The arrows, as directions.
final Map<LogicalKeyboardKey, TraversalDirection> _directions = {
  LogicalKeyboardKey.arrowUp: TraversalDirection.up,
  LogicalKeyboardKey.arrowDown: TraversalDirection.down,
  LogicalKeyboardKey.arrowLeft: TraversalDirection.left,
  LogicalKeyboardKey.arrowRight: TraversalDirection.right,
};

/// What a keyboard of a computer types into the search: letters, digits,
/// spaces, apostrophes and hyphens.
final RegExp _typable = RegExp(r"^[\p{L}\p{N} '\-]$", unicode: true);

/// Where the remote is in the search.
enum _Area {
  /// On the microphone, in the field: only where the device can listen.
  voice,

  /// On the keyboard.
  keyboard,

  /// In the rows of results.
  results,

  /// In the titles of a person, the keyboard hidden.
  person;

  /// On a card, not on what the search is asked with.
  bool get onCards => this == results || this == person;
}

/// The rows of the search, to tell them apart while they come and go.
enum _RowId {
  recent,
  trends,
  films,
  series,
  people,
  channels,
  programs,
  countries,
  personFilms,
  personSeries,
}

/// A row of the search, as the page shows it.
final class _Line {
  const new({
    required this.id,
    required this.title,
    required this.kind,
    required this.count,
    required this.item,
    required this.press,
    this.posterOf,
    this.menu,
  });

  final _RowId id;
  final String title;
  final SearchRowKind kind;
  final int count;

  /// Builds its card at an index: selected or not, and what a tap does.
  final Widget Function(int index, bool selected, VoidCallback onTap) item;

  /// What OK does on its card at an index.
  final void Function(int index) press;

  /// The poster of its card at an index, which colors the background.
  final Uri? Function(int index)? posterOf;

  /// A right click on the item at an index, at a place on the screen.
  final void Function(int index, Offset at)? menu;
}

/// The search (`Recherche.dc.html`): a field, an on-screen keyboard on the
/// left, and rows of results on the right, the one that answers best
/// first. A keyboard of a computer types too.
///
/// With the remote:
/// - on the keyboard, OK types the key; right from its last column goes to
///   the results, up from its first row to the microphone, or to the menu
///   where the device cannot listen;
/// - on the microphone, OK has the device listen, until the viewer stops
///   speaking or presses OK again, then searches what it heard; an arrow or
///   Back stops it; up goes to the menu;
/// - in the results, OK opens the title, plays the channel or the
///   programme on air, sets the guide on a programme to come or on a
///   country, opens the titles of a person, or searches a recent search
///   again; left from the first card goes back to the keyboard;
/// - Back goes from the titles of a person to the results, from the
///   results to the keyboard, then to the menu, or to the TV guide when it
///   opened the search.
class SearchPage extends ConsumerStatefulWidget {
  /// The search.
  const new({super.key});

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  final _page = FocusNode(debugLabel: 'Search');

  /// The field that a computer types in, with its focus.
  final _field = FocusNode(debugLabel: 'Search field');
  final _typed = TextEditingController();

  _Area _area = _Area.keyboard;

  /// The key of the keyboard selected.
  var _key = 0;

  /// The row selected, by its identifier.
  _RowId? _rowId;

  /// The card selected in each row.
  final _columns = <_RowId, int>{};

  /// The person whose titles show, and where the results were left.
  PersonFound? _person;
  ({_RowId? row, Map<_RowId, int> columns})? _leftAt;

  /// The device can listen: the microphone shows.
  var _voiceOffered = false;

  /// The device is listening: what it hears, the words so far, and how
  /// loud the voice is.
  StreamSubscription<VoiceEvent>? _listening;
  String _heard = '';
  final _level = ValueNotifier<double>(0);

  /// What is searched was said, not typed.
  var _said = false;

  /// What is said at the bottom of the screen.
  String _message = '';
  var _messageShown = false;
  Timer? _hideMessage;

  /// The page has the selection, not the menu.
  var _inPage = true;

  /// The rows last shown: the remote moves through them.
  List<_Line> _lines = const [];

  /// The poster that colors the background, once the remote stopped.
  Uri? _ambient;
  Uri? _ambientNext;
  Timer? _ambientWait;

  SearchSession get _session => ref.read(searchSessionProvider.notifier);

  String _countryName(String code) =>
      AppLocalizations.of(context).countryName(code);

  @override
  void initState() {
    super.initState();
    ref.listenManual(searchOpeningProvider, (_, opened) {
      if (opened.fromGuide) _startOver();
    });
    // What the search keeps in memory is read before the first letter.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_session.prepare(countryName: _countryName));
    });
  }

  @override
  void dispose() {
    _page.dispose();
    _field.dispose();
    _typed.dispose();
    _ambientWait?.cancel();
    _hideMessage?.cancel();
    unawaited(_listening?.cancel());
    _level.dispose();
    super.dispose();
  }

  /// Where the remote is: while there are no results, on what the search was
  /// asked with, the keyboard or the microphone.
  _Area get _where {
    final area = _area.onCards && _lines.isEmpty
        ? (_said ? _Area.voice : _Area.keyboard)
        : _area;
    return area == _Area.voice && !_voiceOffered ? _Area.keyboard : area;
  }

  int get _row {
    final index = _lines.indexWhere((line) => line.id == _rowId);
    return index < 0 ? 0 : index;
  }

  int _columnOf(_Line line) =>
      (_columns[line.id] ?? 0).clamp(0, line.count - 1);

  /// Opened again from the TV guide: on the first key of the keyboard.
  /// On a computer, the focus goes between the field and the cards.
  void _toField() {
    if (onComputer && _inPage) _field.requestFocus();
  }

  void _startOver() {
    _stopListening();
    _toField();
    setState(() {
      _area = _Area.keyboard;
      _key = 0;
      _said = false;
      _rowId = null;
      _columns.clear();
      _person = null;
      _leftAt = null;
    });
  }

  // ---------- Typing

  void _search(String typed) {
    if (_typed.text != typed) {
      _typed.value = TextEditingValue(
        text: typed,
        selection: TextSelection.collapsed(offset: typed.length),
      );
    }
    setState(() {
      _said = false;
      _rowId = null;
      _columns.clear();
      if (_where == _Area.person) {
        _person = null;
        _leftAt = null;
        _area = _Area.keyboard;
      } else if (_field.hasFocus) {
        _area = _Area.keyboard;
      }
    });
    unawaited(_session.search(typed, countryName: _countryName));
  }

  void _type(String character) {
    final typed = ref.read(searchSessionProvider).typed;
    if (character == ' ' && (typed.isEmpty || typed.endsWith(' '))) return;
    if (typed.length >= searchQueryLength) return;
    _search(typed + character);
  }

  void _erase() {
    final typed = ref.read(searchSessionProvider).typed;
    if (typed.isEmpty) return;
    if (_where != _Area.keyboard) setState(() => _area = _Area.keyboard);
    _search(typed.substring(0, typed.length - 1));
  }

  void _pressKey(int key) {
    _stopListening();
    setState(() {
      _area = _Area.keyboard;
      _key = key;
    });
    switch (key) {
      case SearchKeyboard.space:
        _type(' ');
      case SearchKeyboard.erase:
        _erase();
      default:
        _type(SearchKeyboard.characters[key]);
    }
  }

  // ---------- The voice

  /// Has the device listen: the words show in the field as they come, then
  /// are searched.
  void _listen() {
    final voice = ref.read(voiceInputProvider);
    if (voice == null || _listening != null) return;
    final text = AppLocalizations.of(context);
    setState(() {
      _area = _Area.voice;
      _listening = voice
          .listen(language: Localizations.localeOf(context).toLanguageTag())
          .listen(
            (event) {
              switch (event) {
                case VoiceLevel(:final level):
                  _level.value = level;
                case VoiceWords(:final words):
                  setState(() => _heard = words);
              }
            },
            onError: (Object failure) {
              _stopListening();
              _say(
                text.voiceFailureOf(
                  failure is VoiceFailure
                      ? failure
                      : const VoiceFailure.unavailable(),
                ),
              );
            },
            onDone: _searchHeard,
            cancelOnError: true,
          );
    });
  }

  /// The microphone is pressed: the device listens, or has heard enough.
  void _pressVoice() => _listening == null ? _listen() : _searchHeard();

  /// Stops listening, and forgets what was heard.
  void _stopListening() {
    final listening = _listening;
    if (listening == null) return;
    unawaited(listening.cancel());
    _level.value = 0;
    setState(() {
      _listening = null;
      _heard = '';
    });
  }

  /// Stops listening, and searches what was heard, if anything.
  void _searchHeard() {
    final typed = typedFrom(_heard);
    _stopListening();
    if (typed.isEmpty) return;
    _search(typed);
    setState(() {
      _said = true;
      _area = _Area.results;
    });
  }

  void _say(String message) {
    setState(() {
      _message = message;
      _messageShown = true;
    });
    _hideMessage?.cancel();
    _hideMessage = Timer(ScreenOneMotion.notification, () {
      if (mounted) setState(() => _messageShown = false);
    });
  }

  // ---------- The remote

  /// A key in the field of a computer, before its text answers it.
  KeyEventResult _onFieldKey(KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    switch (event.logicalKey) {
      case LogicalKeyboardKey.arrowDown:
        _toCards();
        return KeyEventResult.handled;
      case LogicalKeyboardKey.arrowUp:
        // The menu answers.
        Actions.maybeInvoke(
          context,
          const DirectionalFocusIntent(
            TraversalDirection.up,
            ignoreTextFields: false,
          ),
        );
        return KeyEventResult.handled;
      default:
        return KeyEventResult.ignored;
    }
  }

  /// From the field to the first card, or the one selected.
  void _toCards() {
    if (_lines.isEmpty) return;
    _page.requestFocus();
    setState(() {
      if (!_area.onCards) _area = _Area.results;
    });
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    // The field of a computer answers its own keys.
    if (event is KeyUpEvent || _field.hasFocus) return KeyEventResult.ignored;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.backspace) {
      if (_listening != null) {
        _stopListening();
        return KeyEventResult.handled;
      }
      // Nothing to erase: Back.
      if (ref.read(searchSessionProvider).typed.isEmpty) {
        return KeyEventResult.ignored;
      }
      _erase();
      _toField();
      return KeyEventResult.handled;
    }
    if (_okKeys.contains(key)) {
      if (event is KeyDownEvent) _ok();
      return KeyEventResult.handled;
    }
    final character = event.character;
    if (character != null && _typable.hasMatch(character)) {
      _stopListening();
      _type(onComputer ? character : character.toLowerCase());
      _toField();
      return KeyEventResult.handled;
    }
    final direction = _directions[key];
    if (direction == null) return KeyEventResult.ignored;
    _stopListening();
    return switch (_where) {
      _Area.voice => _moveOnVoice(direction),
      _Area.keyboard => _moveOnKeyboard(direction),
      _Area.results || _Area.person => _moveInResults(direction),
    };
  }

  KeyEventResult _moveOnVoice(TraversalDirection direction) {
    switch (direction) {
      case TraversalDirection.up:
        // The menu answers.
        return KeyEventResult.ignored;
      case TraversalDirection.down:
        setState(() => _area = _Area.keyboard);
      case TraversalDirection.right:
        if (_lines.isNotEmpty) setState(() => _area = _Area.results);
      case TraversalDirection.left:
        break;
    }
    return KeyEventResult.handled;
  }

  KeyEventResult _moveOnKeyboard(TraversalDirection direction) {
    final next = SearchKeyboard.next(_key, direction);
    if (next != null) {
      setState(() {
        _area = _Area.keyboard;
        _key = next;
      });
      return KeyEventResult.handled;
    }
    if (direction == TraversalDirection.up) {
      // Up from the first row: the microphone, else the menu answers.
      if (!_voiceOffered) return KeyEventResult.ignored;
      setState(() => _area = _Area.voice);
      return KeyEventResult.handled;
    }
    if (_lines.isNotEmpty) setState(() => _area = _Area.results);
    return KeyEventResult.handled;
  }

  KeyEventResult _moveInResults(TraversalDirection direction) {
    final row = _row;
    final line = _lines[row];
    final column = _columnOf(line);
    switch (direction) {
      case TraversalDirection.up:
        if (row == 0) {
          // Up from the first row: the menu answers, or the field of a
          // computer.
          if (!onComputer || _where == _Area.person) {
            return KeyEventResult.ignored;
          }
          setState(() => _area = _Area.keyboard);
          _toField();
          return KeyEventResult.handled;
        }
        _select(_lines[row - 1]);
      case TraversalDirection.down:
        if (row + 1 < _lines.length) _select(_lines[row + 1]);
      case TraversalDirection.left:
        if (column > 0) {
          _select(line, column - 1);
        } else if (_where == _Area.results) {
          setState(() => _area = _Area.keyboard);
          _toField();
        }
      case TraversalDirection.right:
        if (column + 1 < line.count) _select(line, column + 1);
    }
    return KeyEventResult.handled;
  }

  void _select(_Line line, [int? column]) => setState(() {
    if (!_where.onCards) _area = _Area.results;
    _rowId = line.id;
    _columns[line.id] = column ?? _columnOf(line);
  });

  void _ok() {
    switch (_where) {
      case _Area.voice:
        _pressVoice();
      case _Area.keyboard:
        _pressKey(_key);
      case _Area.results || _Area.person:
        final line = _lines[_row];
        line.press(_columnOf(line));
    }
  }

  void _tap(_Line line, int index) {
    _stopListening();
    final selected =
        _where.onCards &&
        _lines[_row].id == line.id &&
        _columnOf(line) == index;
    if (!selected) _select(line, index);
    // Under a mouse, a card is selected before the click: one opens it.
    if (selected || PointerWatch.inUse(context)) line.press(index);
  }

  /// The mouse is on a card: it is selected, and nothing moves under it.
  void _point(_Line line, int index) {
    if (_listening != null) return;
    setState(() {
      if (_person == null) _area = _Area.results;
      _rowId = line.id;
      _columns[line.id] = index;
    });
  }

  /// Escape in the field: it is cleared, then Back.
  void _cancel() {
    if (_typed.text.isEmpty || _person != null) return _back();
    _search('');
  }

  /// Back: stops listening; else, from the titles of a person to the results,
  /// from the results to the keyboard; from there, or from the microphone,
  /// to the TV guide if it opened the search, else the menu answers.
  void _back() {
    if (_listening != null) {
      _stopListening();
      return;
    }
    switch (_where) {
      case _Area.person:
        final left = _leftAt;
        setState(() {
          _area = _Area.results;
          _person = null;
          _leftAt = null;
          _rowId = left?.row;
          _columns
            ..clear()
            ..addAll(left?.columns ?? const {});
        });
      case _Area.results:
        setState(() => _area = _Area.keyboard);
        _toField();
      case _Area.keyboard || _Area.voice
          when ref.read(searchOpeningProvider).fromGuide:
        context.go(MenuPage.live.path);
      case _Area.keyboard || _Area.voice:
        Actions.maybeInvoke(context, const GoBackIntent());
    }
  }

  // ---------- What OK does

  /// Keeps what was typed among « Recherches récentes »: one of its results
  /// was opened.
  void _keep() {
    final typed = ref.read(searchSessionProvider).typed.trim();
    if (typed.isNotEmpty) unawaited(_session.keep(typed));
  }

  void _openTitle(CatalogTitle title) {
    _keep();
    unawaited(context.push(titleLocation(title.work.kind, title.work.key)));
  }

  void _openPerson(PersonFound person) {
    _keep();
    setState(() {
      _leftAt = (row: _rowId, columns: {..._columns});
      _person = person;
      _area = _Area.person;
      _rowId = null;
      _columns.clear();
    });
  }

  Future<void> _watch(SortedChannel channel) async {
    _keep();
    final list = await _session.listOf(channel);
    if (mounted) context.go(watchLocation(list: list.id, channel: channel.key));
  }

  Future<void> _openProgram(TonightProgram program) async {
    if (program.isLiveAt(ref.read(clockProvider).now())) {
      return await _watch(program.channel);
    }
    _keep();
    await _session.showInGuide(program);
    if (mounted) context.go(MenuPage.live.path);
  }

  Future<void> _visit(String country) async {
    _keep();
    await _session.visit(country);
    if (mounted) context.go(MenuPage.live.path);
  }

  void _searchAgain(String query) {
    _search(query);
    setState(() => _area = _Area.results);
  }

  // ---------- The rows

  List<_Line> _linesOf(
    AppLocalizations text,
    SearchResults results,
    ImageProvider? Function(Uri?) picture,
  ) {
    final person = _person;
    if (person != null) {
      return [
        if (person.films.isNotEmpty)
          _posters(
            _RowId.personFilms,
            text.searchFilms,
            person.films,
            text,
            picture,
          ),
        if (person.series.isNotEmpty)
          _posters(
            _RowId.personSeries,
            text.searchSeries,
            person.series,
            text,
            picture,
          ),
      ];
    }
    if (!results.hasQuery) {
      final recent = ref.watch(recentSearchesProvider).value ?? const [];
      final trends = ref.watch(searchTrendsProvider).value ?? const [];
      return [
        if (recent.isNotEmpty)
          _Line(
            id: _RowId.recent,
            title: text.searchRecent,
            kind: SearchRowKind.text,
            count: recent.length,
            item: (index, selected, onTap) => SearchPill(
              recent[index].query,
              recent: true,
              selected: selected,
              onPressed: onTap,
            ),
            press: (index) => _searchAgain(recent[index].query),
          ),
        if (trends.isNotEmpty)
          _posters(
            _RowId.trends,
            text.searchTrends,
            [for (final title in trends) title.title],
            text,
            picture,
            withKind: true,
          ),
      ];
    }
    final findings = results.findings;
    if (findings == null) return const [];
    final people = results.people;
    final groups = orderSearchGroups({
      ...findings.best,
      if (people.isNotEmpty) SearchGroup.people: people.first.score,
    }, liveFirst: ref.watch(searchOpeningProvider).fromGuide);
    return [
      for (final group in groups)
        switch (group) {
          SearchGroup.films => _posters(
            _RowId.films,
            text.searchFilms,
            [for (final found in findings.films) found.title],
            text,
            picture,
          ),
          SearchGroup.series => _posters(
            _RowId.series,
            text.searchSeries,
            [for (final found in findings.series) found.title],
            text,
            picture,
          ),
          SearchGroup.people => _people(text, people, picture),
          SearchGroup.channels => _channels(text, findings.channels, picture),
          SearchGroup.programs => _programs(text, findings.programs, picture),
          SearchGroup.countries => _Line(
            id: _RowId.countries,
            title: text.searchCountries,
            kind: SearchRowKind.text,
            count: findings.countries.length,
            item: (index, selected, onTap) => SearchPill(
              text.countryName(findings.countries[index].country),
              selected: selected,
              onPressed: onTap,
            ),
            press: (index) =>
                unawaited(_visit(findings.countries[index].country)),
          ),
        },
    ];
  }

  _Line _posters(
    _RowId id,
    String title,
    List<CatalogTitle> titles,
    AppLocalizations text,
    ImageProvider? Function(Uri?) picture, {
    bool withKind = false,
  }) {
    final rows = [for (final title in titles) RowTitle(title)];
    return _Line(
      id: id,
      title: title,
      kind: SearchRowKind.poster,
      count: rows.length,
      item: (index, selected, onTap) {
        final row = rows[index];
        final year = row.work.year ?? row.title.metadata?.releaseDate?.year;
        final detail = [
          if (year != null) '$year',
          if (withKind && row.work.kind == CatalogKind.series)
            text.searchOneSeries
          else if (withKind)
            text.searchFilm,
        ].join(' · ');
        return Poster(
          title: row.name,
          image: picture(row.poster),
          rating: text.ratingOf(row.title.metadata, row.title.imdb),
          detail: detail.isEmpty ? null : detail,
          selected: selected,
          onPressed: onTap,
        );
      },
      press: (index) => _openTitle(titles[index]),
      posterOf: (index) => rows[index].poster,
      menu: (index, at) {
        final title = titles[index];
        unawaited(
          showTitleMenu(
            context,
            ref,
            at: at,
            kind: title.work.kind,
            work: title.work.key,
            open: () => _openTitle(title),
          ),
        );
      },
    );
  }

  _Line _people(
    AppLocalizations text,
    List<PersonFound> people,
    ImageProvider? Function(Uri?) picture,
  ) => _Line(
    id: _RowId.people,
    title: text.searchPeople,
    kind: SearchRowKind.person,
    count: people.length,
    item: (index, selected, onTap) {
      final (:person, :roles, films: _, series: _, score: _) = people[index];
      return SearchPersonCard(
        name: person.name,
        role: text.rolesOf(person.gender, roles),
        photo: picture(person.photo),
        selected: selected,
        onPressed: onTap,
      );
    },
    press: (index) => _openPerson(people[index]),
  );

  _Line _channels(
    AppLocalizations text,
    List<FoundChannel> channels,
    ImageProvider? Function(Uri?) picture,
  ) {
    final numbers = ref.watch(myNumbersProvider).value ?? const {};
    final shown = ref.watch(liveCountriesProvider).value ?? const {};
    return _Line(
      id: _RowId.channels,
      title: text.searchChannels,
      kind: SearchRowKind.card,
      count: channels.length,
      item: (index, selected, onTap) {
        final channel = channels[index].channel;
        return _ChannelCard(
          channel: channel,
          number: numbers[channel.key],
          foreign: !shown.contains(channel.country),
          picture: picture,
          selected: selected,
          onTap: onTap,
        );
      },
      press: (index) => unawaited(_watch(channels[index].channel)),
    );
  }

  _Line _programs(
    AppLocalizations text,
    List<FoundProgram> programs,
    ImageProvider? Function(Uri?) picture,
  ) {
    final numbers = ref.watch(myNumbersProvider).value ?? const {};
    final now =
        ref.watch(minuteProvider).value ?? ref.read(clockProvider).now();
    return _Line(
      id: _RowId.programs,
      title: text.searchTonight,
      kind: SearchRowKind.card,
      count: programs.length,
      item: (index, selected, onTap) {
        final program = programs[index].program;
        final channel = program.channel;
        final live = program.isLiveAt(now);
        return SearchChannelCard(
          name: channel.name,
          line: program.title,
          detail: text.tonightDetailOf(program, now),
          logo: picture(channel.logo),
          image: picture(program.image),
          number: numbers[channel.key],
          progress: live ? text.shareOf(program.start, program.end, now) : null,
          selected: selected,
          onPressed: onTap,
        );
      },
      press: (index) => unawaited(_openProgram(programs[index].program)),
    );
  }

  /// The poster that colors the background: the one selected, or the
  /// first one shown.
  Uri? _posterIn(List<_Line> lines, _Area where) {
    if (where.onCards && lines.isNotEmpty) {
      final line = lines[_row];
      if (line.posterOf case final poster?) return poster(_columnOf(line));
    }
    for (final line in lines) {
      if (line.posterOf case final poster?) return poster(_columnOf(line));
    }
    return null;
  }

  /// Behind the search, [poster], once the remote stops on it a while.
  void _follow(Uri? poster) {
    if (poster == _ambientNext) return;
    _ambientNext = poster;
    _ambientWait?.cancel();
    if (_ambient == null) {
      _ambient = poster;
      return;
    }
    _ambientWait = Timer(ScreenOneMotion.backdropWait, () {
      if (mounted) setState(() => _ambient = _ambientNext);
    });
  }

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    final cache = ref.watch(pictureCacheProvider.future);
    ImageProvider? picture(Uri? url) =>
        url == null ? null : NetworkPicture(url, cache: cache);
    final results = ref.watch(searchSessionProvider);
    _voiceOffered = ref.watch(voiceSearchOfferedProvider).value ?? false;
    final lines = _lines = _linesOf(text, results, picture);
    final where = _where;
    final active = _inPage && where.onCards;
    _follow(_posterIn(lines, where));
    final findings = results.findings;
    final nothing =
        results.hasQuery &&
        findings != null &&
        findings.query == SearchText(results.typed) &&
        findings.isEmpty &&
        results.people.isEmpty;
    final person = _person;
    final listening = _listening != null;
    return Actions(
      actions: {
        GoBackIntent: CallbackAction<GoBackIntent>(
          onInvoke: (_) {
            _back();
            return null;
          },
        ),
      },
      child: Focus(
        focusNode: _page,
        autofocus: !onComputer,
        onKeyEvent: _onKey,
        onFocusChange: (inPage) {
          setState(() => _inPage = inPage);
          if (_page.hasPrimaryFocus && !_where.onCards) _toField();
        },
        child: WithBackButton(
          onBack: person == null && !ref.watch(searchOpeningProvider).fromGuide
              ? null
              : _back,
          child: SearchLayout(
            background: AmbientBackground(
              image: picture(_ambient),
              clearRight: true,
            ),
            logo: ScreenOneLogo.small(text.appTitle),
            field: SearchQueryBar(
              query: listening ? _heard : results.typed,
              placeholder: listening
                  ? text.searchVoicePrompt
                  : text.searchPlaceholder,
              input: !onComputer || listening
                  ? null
                  : (style, caret) => ScreenOneTextInput(
                      controller: _typed,
                      focusNode: _field,
                      style: style,
                      caretHeight: caret,
                      longest: searchQueryLength,
                      autofocus: true,
                      onChanged: _search,
                      onSubmitted: _toCards,
                      onCancel: _cancel,
                      onKey: _onFieldKey,
                    ),
              voice: _voiceOffered
                  ? SearchVoiceButton(
                      label: text.searchVoice,
                      selected: _inPage && where == _Area.voice,
                      onPressed: _pressVoice,
                      level: listening ? _level : null,
                    )
                  : null,
            ),
            keyboard: onComputer
                ? null
                : SearchKeyboard(
                    selected: _inPage && where == _Area.keyboard ? _key : null,
                    onPressed: _pressKey,
                    spaceLabel: text.searchSpace,
                    eraseLabel: text.searchErase,
                  ),
            person: person == null
                ? null
                : SearchPersonHeader(
                    name: person.person.name,
                    role: text.rolesOf(person.person.gender, person.roles),
                    photo: picture(person.person.photo),
                  ),
            results: SearchRows(
              selected: _row,
              active: active,
              rows: [
                for (final line in lines)
                  SearchRow(
                    title: line.title,
                    kind: line.kind,
                    count: line.count,
                    column: _columnOf(line),
                    item: (context, index, selected) => Pointed(
                      onPoint: () => _point(line, index),
                      onMenu: switch (line.menu) {
                        null => null,
                        final menu => (at) => menu(index, at),
                      },
                      child: line.item(
                        index,
                        selected,
                        () => _tap(line, index),
                      ),
                    ),
                  ),
              ],
            ),
            empty: nothing
                ? Text(
                    text.searchNoResult(results.typed.trim()),
                    style: ScreenOneSearchText.noResult,
                  )
                : null,
            notification: NotificationToast(_message, visible: _messageShown),
          ),
        ),
      ),
    );
  }
}

/// The card of a channel found: what it shows now, as the minutes go by.
class _ChannelCard extends ConsumerWidget {
  const new({
    required this.channel,
    required this.number,
    required this.foreign,
    required this.picture,
    required this.selected,
    required this.onTap,
  });

  final SortedChannel channel;
  final int? number;
  final bool foreign;
  final ImageProvider? Function(Uri?) picture;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = AppLocalizations.of(context);
    final programs = ref.watch(liveProgramsProvider(channel)).value;
    final now =
        ref.watch(minuteProvider).value ?? ref.read(clockProvider).now();
    final current = programs?.now;
    return SearchChannelCard(
      name: channel.name,
      line: channel.name,
      detail: text.channelDetailOf(
        channel,
        current?.program.title,
        foreign: foreign,
      ),
      logo: picture(channel.logo),
      number: number,
      progress: text.progressOf(current, now),
      selected: selected,
      onPressed: onTap,
    );
  }
}
