import 'dart:async';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:logging/logging.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/navigation/go_back.dart';
import 'package:screen_one/navigation/menu_page.dart';
import 'package:screen_one/navigation/paths.dart';
import 'package:screen_one/pictures/data/network_picture.dart';
import 'package:screen_one/player/state/playback_plan.dart';
import 'package:screen_one/subscriptions/ui/source_text.dart';
import 'package:screen_one/titles/state/title_logic.dart';
import 'package:screen_one/titles/state/title_page_state.dart' hide titleWork;
import 'package:screen_one/titles/state/title_playback.dart';
import 'package:screen_one/titles/state/title_services.dart';
import 'package:screen_one/titles/state/title_source.dart';
import 'package:screen_one/titles/ui/title_backdrop.dart';
import 'package:screen_one/titles/ui/title_menu.dart';
import 'package:screen_one/titles/ui/title_text.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';
import 'package:screen_one_metadata/screen_one_metadata.dart';

final _log = Logger('TitlePage');

/// The page that [uri] names (see [titleLocation]): a movie or a series.
/// When it names none, an empty page that goes back.
Widget titlePageOf(Uri uri) {
  final parameters = uri.queryParameters;
  final kind = switch (parameters[titleKind]) {
    'movie' => CatalogKind.movie,
    'series' => CatalogKind.series,
    _ => null,
  };
  final work = parameters[titleWork];
  if (kind == null || work == null || work.isEmpty) {
    _log.warning('A page of a title was asked without its title.');
    return const GoesBack(child: SizedBox.expand());
  }
  return TitlePage(kind: kind, work: WorkKey(work));
}

/// The keys that press what is selected.
final Set<LogicalKeyboardKey> _okKeys = {
  LogicalKeyboardKey.enter,
  LogicalKeyboardKey.numpadEnter,
  LogicalKeyboardKey.select,
  LogicalKeyboardKey.gameButtonA,
};

/// The keys that go back.
final Set<LogicalKeyboardKey> _backKeys = {
  LogicalKeyboardKey.escape,
  LogicalKeyboardKey.backspace,
};

/// The page of a movie or of a series (`FicheFilm.dc.html`,
/// `FicheSerie.dc.html`): what it is, how to play it, its versions, its
/// cast, its seasons and episodes, and the titles like it.
///
/// It shows at once what is known (the work, what was kept of its
/// metadata), then what the provider and the metadata source add: while
/// they are on their way, skeletons stand in for what they will bring.
class TitlePage extends ConsumerStatefulWidget {
  /// The page of the work [work] of [kind].
  const new({required this.kind, required this.work, super.key});

  /// [CatalogKind.movie] or [CatalogKind.series].
  final CatalogKind kind;

  /// The work.
  final WorkKey work;

  @override
  ConsumerState<TitlePage> createState() => _TitlePageState();
}

/// The panels of the page.
enum _Panel { versions, options, correction, tech }

/// An option of the panel « Options »: what it says, and what it does.
typedef _Option = ({String label, String? sub, VoidCallback onPressed});

/// The buttons of the header, from the left.
enum _Button { play, version, list, more }

class _TitlePageState extends ConsumerState<TitlePage> {
  TitlePageZone _zone = TitlePageZone.buttons;
  _Button _button = _Button.play;
  var _cast = 0;
  var _similar = 0;

  /// The season shown, by its number; null for the one that resumes.
  int? _season;

  /// The episode selected in each season, by its index in the season.
  final _episodeIn = <int, int>{};

  _Panel? _panel;
  var _panelRow = 0;

  var _message = '';
  var _messageShown = false;
  Timer? _hideMessage;

  /// What the page shows, read at its last build: the keys act on it.
  late _TitleView _view;

  CatalogKind get _kind => widget.kind;
  WorkKey get _work => widget.work;
  bool get _series => _kind == CatalogKind.series;

  @override
  void dispose() {
    _hideMessage?.cancel();
    super.dispose();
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

  // The keys.

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    final ok = _okKeys.contains(key);
    final back = _backKeys.contains(key);
    final VoidCallback? action;
    if (_panel != null) {
      action = switch (key) {
        LogicalKeyboardKey.arrowUp => () => _movePanel(-1),
        LogicalKeyboardKey.arrowDown => () => _movePanel(1),
        LogicalKeyboardKey.arrowLeft => _closePanel,
        _ when ok => _pressPanel,
        _ when back => _goBack,
        _ => null,
      };
    } else {
      action = switch (key) {
        LogicalKeyboardKey.arrowUp => () => _moveZone(-1),
        LogicalKeyboardKey.arrowDown => () => _moveZone(1),
        LogicalKeyboardKey.arrowLeft => () => _move(-1),
        LogicalKeyboardKey.arrowRight => () => _move(1),
        _ when ok => _press,
        _ when back => _goBack,
        _ => null,
      };
    }
    if (action == null) return KeyEventResult.ignored;
    // OK and Back wait for each press; the arrows go on when held down.
    if (event is KeyDownEvent || !(ok || back)) action();
    return KeyEventResult.handled;
  }

  void _moveZone(int step) {
    final zones = _view.zones;
    final index = zones.indexOf(_zone) + step;
    if (index < 0 || index >= zones.length) return;
    setState(() => _zone = zones[index]);
  }

  void _move(int step) {
    final view = _view;
    switch (_zone) {
      case TitlePageZone.buttons:
        final index = (_button.index + step).clamp(
          0,
          _Button.values.length - 1,
        );
        setState(() => _button = _Button.values[index]);
      case TitlePageZone.seasons:
        final seasons = view.seasons;
        final index = seasons.indexOf(view.season ?? -1) + step;
        if (index < 0 || index >= seasons.length) return;
        setState(() => _season = seasons[index]);
      case TitlePageZone.episodes:
        final season = view.season;
        if (season == null) return;
        final last = max(0, view.seasonEpisodes.length - 1);
        final index = (view.episodeInSeason + step).clamp(0, last);
        setState(() => _episodeIn[season] = index);
      case TitlePageZone.cast:
        final last = max(0, view.cast.length - 1);
        setState(() => _cast = (_cast + step).clamp(0, last));
      case TitlePageZone.similar:
        final last = max(0, view.similar.length - 1);
        setState(() => _similar = (_similar + step).clamp(0, last));
    }
  }

  void _press() {
    final view = _view;
    switch (_zone) {
      case TitlePageZone.buttons:
        _pressButton(_button);
      case TitlePageZone.seasons:
        if (view.seasonEpisodes.isNotEmpty) {
          setState(() => _zone = TitlePageZone.episodes);
        }
      case TitlePageZone.episodes:
        final episode = view.selectedEpisode;
        if (episode != null) {
          unawaited(_playSeries(view.episodes.indexOf(episode)));
        }
      case TitlePageZone.cast:
        // Finding the titles of an actor comes with the search.
        break;
      case TitlePageZone.similar:
        if (_similar < view.similar.length) _open(view.similar[_similar]);
    }
  }

  void _pressButton(_Button button) {
    switch (button) {
      case _Button.play:
        unawaited(_playMain());
      case _Button.version:
        _openPanel(_Panel.versions, row: _view.versionIndex);
      case _Button.list:
        unawaited(_toggleList());
      case _Button.more:
        _openPanel(_Panel.options);
    }
  }

  /// Back: closes the panel; else goes up to the header; else leaves the
  /// page.
  void _goBack() {
    if (_panel != null) {
      _closePanel();
      return;
    }
    if (_zone != TitlePageZone.buttons) {
      setState(() => _zone = TitlePageZone.buttons);
      return;
    }
    _leave();
  }

  void _leave() {
    final router = GoRouter.of(context);
    if (router.canPop()) {
      router.pop();
    } else {
      router.go(MenuPage.home.path);
    }
  }

  /// The mouse is on something of [zone]: it is selected, and [select] says
  /// which one. The page does not move under the mouse.
  void _point(TitlePageZone zone, [VoidCallback? select]) {
    if (_panel != null) return;
    setState(() {
      _zone = zone;
      select?.call();
    });
  }

  void _pointPanel(int row) {
    if (row != _panelRow) setState(() => _panelRow = row);
  }

  // The panels.

  void _openPanel(_Panel panel, {int row = 0}) => setState(() {
    _panel = panel;
    _panelRow = row;
  });

  void _closePanel() => setState(() => _panel = null);

  int get _panelRows => switch (_panel) {
    _Panel.versions => _view.versions.length,
    _Panel.options => _options(AppLocalizations.of(context)).length,
    _Panel.correction => _candidates.length + 1,
    _Panel.tech || null => 0,
  };

  void _movePanel(int step) {
    final rows = _panelRows;
    if (rows == 0) return;
    setState(() => _panelRow = (_panelRow + step).clamp(0, rows - 1));
  }

  void _pressPanel() {
    final row = _panelRow;
    switch (_panel) {
      case _Panel.versions:
        unawaited(_chooseVersion(row));
      case _Panel.options:
        final options = _options(AppLocalizations.of(context));
        if (row < options.length) options[row].onPressed();
      case _Panel.correction:
        final candidates = _candidates;
        unawaited(_correct(row < candidates.length ? candidates[row] : null));
      case _Panel.tech || null:
        _closePanel();
    }
  }

  List<TitleSummary> get _candidates =>
      ref.read(titleCandidatesProvider(_kind, _work)).value ?? const [];

  /// The options of the panel « Options ».
  List<_Option> _options(AppLocalizations text) {
    final view = _view;
    final resume = view.resuming;
    final season = view.season;
    return [
      if (!_series)
        (label: text.titleMarkWatched, sub: null, onPressed: _markMovie),
      if (_series && resume != null)
        (
          label: text.titleRestartEpisode,
          sub: [
            text.titleEpisodeShort(resume.season, resume.number),
            ?view.episodeTitle(resume),
          ].join(' · '),
          onPressed: () {
            _closePanel();
            unawaited(
              _playSeries(view.episodes.indexOf(resume), fromStart: true),
            );
          },
        ),
      if (_series && season != null)
        (
          label: text.titleMarkSeasonWatched(season),
          sub: null,
          onPressed: () => unawaited(_markSeason(season)),
        ),
      (
        label: text.titleCorrect,
        sub: null,
        onPressed: () => _openPanel(_Panel.correction),
      ),
      (
        label: text.liveTechTitle,
        sub: null,
        onPressed: () => _openPanel(_Panel.tech),
      ),
    ];
  }

  // What the buttons and the panels do.

  Future<void> _chooseVersion(int index) async {
    final view = _view;
    if (index >= view.versions.length) return;
    final version = view.versions[index];
    final text = AppLocalizations.of(context);
    setState(() {
      _panel = null;
      _season = null;
      _episodeIn.clear();
    });
    _say(
      text.titleVersionChosen(
        text.versionName(version.tags, number: index + 1),
      ),
    );
    await ref
        .read(titleVersionProvider(_kind, _work).notifier)
        .choose(version.id);
  }

  Future<void> _toggleList() async {
    final text = AppLocalizations.of(context);
    final added = await ref
        .read(titleInMyListProvider(_kind, _work).notifier)
        .toggle();
    if (!mounted) return;
    _say(added ? text.titleAddedToList : text.titleRemovedFromList);
  }

  void _markMovie() {
    final text = AppLocalizations.of(context);
    _closePanel();
    _say(text.titleMarkedWatched);
    unawaited(
      ref.read(titleProgressProvider(_kind, _work).notifier).markWatched({
        WatchKey(kind: CatalogKind.movie, work: _work): _view.runtime,
      }),
    );
  }

  Future<void> _markSeason(int season) async {
    final view = _view;
    final text = AppLocalizations.of(context);
    _closePanel();
    _say(text.titleSeasonMarkedWatched(season));
    await ref.read(titleProgressProvider(_kind, _work).notifier).markWatched({
      for (final episode in view.seasonEpisodes)
        episodeKey(_work, episode):
            episode.duration ?? view.described[episode.number]?.runtime,
    });
  }

  Future<void> _correct(TitleSummary? chosen) async {
    final text = AppLocalizations.of(context);
    _closePanel();
    final corrected = await ref
        .read(titleMetadataIdProvider(_kind, _work).notifier)
        .correct(chosen);
    if (!mounted) return;
    if (corrected == _work) {
      _say(text.titleCorrected);
    } else {
      // It left this page for its own.
      context.pushReplacement(titleLocation(_kind, corrected));
    }
  }

  void _open(CatalogTitle title) =>
      unawaited(context.push(titleLocation(title.work.kind, title.work.key)));

  /// Plays the movie, from where it was left.
  Future<void> _playMain() async {
    if (_series) {
      final resume = _view.resuming;
      if (resume == null) return;
      final progress = _view.progressOf(resume);
      await _playSeries(
        _view.episodes.indexOf(resume),
        fromStart: progress?.finished ?? false,
      );
      return;
    }
    final view = _view;
    final title = view.title;
    final version = view.version;
    if (title == null || version == null) return;
    final client = await ref.read(titleClientProvider.future);
    final source = await ref.read(titleSourceProvider.future);
    if (client == null || source == null) return;
    final request = await client.movie(
      version.id,
      extension: version.extension ?? view.movie?.extension,
    );
    if (!mounted) return;
    if (request == null) return _say(AppLocalizations.of(context).titleGone);
    final plan = moviePlan(
      request: request,
      source: source.id,
      work: title.work,
      title: view.name,
      language: ref.read(viewerLanguageProvider),
      info: view.movie,
      overview: view.overview,
      picture: view.backdrop,
      metadataId: ref.read(titleMetadataIdProvider(_kind, _work)).value,
      logo: view.details?.logo,
      duration: view.runtime,
      fromStart: view.movieProgress?.finished ?? false,
    );
    await _play(plan);
  }

  /// Plays the series from its episode at [index], and the next ones.
  Future<void> _playSeries(int index, {bool fromStart = false}) async {
    final view = _view;
    final title = view.title;
    if (title == null || index < 0 || index >= view.episodes.length) return;
    final client = await ref.read(titleClientProvider.future);
    final source = await ref.read(titleSourceProvider.future);
    if (client == null || source == null) return;
    final requests = await client.episodes(view.episodes);
    if (!mounted) return;
    final plan = seriesPlan(
      requests: requests,
      source: source.id,
      work: title.work,
      episodes: view.episodes,
      start: index,
      title: view.name,
      language: ref.read(viewerLanguageProvider),
      details: {
        for (final MapEntry(key: number, value: episode)
            in view.described.entries)
          if (view.season case final season?) (season, number): episode,
      },
      metadataId: ref.read(titleMetadataIdProvider(_kind, _work)).value,
      logo: view.details?.logo,
      fromStart: fromStart,
    );
    if (plan == null) return _say(AppLocalizations.of(context).titleGone);
    await _play(plan);
  }

  Future<void> _play(PlaybackPlan plan) async {
    ref.read(playerQueueProvider.notifier).play(plan);
    await context.push(playerPath);
    if (!mounted) return;
    // Back from the player: what was watched shows.
    ref.invalidate(titleProgressProvider(_kind, _work));
    setState(() {
      _season = null;
      _episodeIn.clear();
    });
  }

  // The page.

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    final view = _view = _TitleView.read(
      ref,
      kind: _kind,
      work: _work,
      season: _season,
      episodeIn: _episodeIn,
    );
    final cache = ref.watch(pictureCacheProvider.future);
    ImageProvider? picture(Uri? url) =>
        url == null ? null : NetworkPicture(url, cache: cache);
    if (!view.zones.contains(_zone)) _zone = TitlePageZone.buttons;
    final panel = _panel;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _goBack();
      },
      child: Focus(
        autofocus: true,
        onKeyEvent: _onKey,
        child: WithBackButton(
          onBack: panel == null ? _leave : _closePanel,
          child: TitlePageLayout(
            zone: _zone,
            series: _series,
            backdrop: TitleBackdrop(
              image: backdropOf(
                view.backdrop,
                poster: view.backdropWaiting ? null : view.screenPoster,
                picture: picture,
              ),
              ground: view.backdropWaiting ? null : TitleGround.of(view.name),
            ),
            compactLogo: TitleLogo.compact(
              title: view.name,
              logo: picture(view.details?.logo),
            ),
            header: _header(text, view, picture),
            seasons:
                _series && (view.seasons.isNotEmpty || view.episodesWaiting)
                ? SkeletonSwitch(
                    skeleton: const SeasonTabsSkeleton(),
                    child: view.seasons.isEmpty
                        ? null
                        : _seasonTabs(text, view),
                  )
                : null,
            episodes:
                _series &&
                    (view.seasonEpisodes.isNotEmpty || view.episodesWaiting)
                ? SkeletonSwitch(
                    skeleton: const EpisodeRowSkeleton(),
                    child: view.seasonEpisodes.isEmpty
                        ? null
                        : _episodes(text, view, picture),
                  )
                : null,
            cast: view.cast.isNotEmpty || view.castWaiting
                ? TitleSection(
                    title: text.titleCast,
                    child: SkeletonSwitch(
                      skeleton: const CastRowSkeleton(),
                      child: view.cast.isEmpty ? null : _castRow(view, picture),
                    ),
                  )
                : null,
            similar: view.similar.isNotEmpty || view.similarWaiting
                ? TitleSection(
                    title: text.titleSimilar,
                    child: SkeletonSwitch(
                      skeleton: const SimilarRowSkeleton(),
                      child: view.similar.isEmpty
                          ? null
                          : _similarRow(view, picture),
                    ),
                  )
                : null,
            info: TitleSection(
              title: text.titleInformation,
              child: TitleInfoGrid(_information(text, view)),
            ),
            notification: NotificationToast(_message, visible: _messageShown),
            panel: SlidingPanel(
              onDismiss: _closePanel,
              child: panel == null
                  ? null
                  : _panelOf(text, panel, view, picture),
            ),
          ),
        ),
      ),
    );
  }

  bool _buttonSelected(_Button button) =>
      _panel == null && _zone == TitlePageZone.buttons && _button == button;

  Widget _header(
    AppLocalizations text,
    _TitleView view,
    ImageProvider? Function(Uri?) picture,
  ) {
    final version = view.version;
    final versionName = version == null
        ? ''
        : text.versionName(version.tags, number: view.versionIndex + 1);
    Widget pointed(_Button button, Widget child) => Pointed(
      onPoint: () => _point(TitlePageZone.buttons, () => _button = button),
      child: child,
    );
    return TitleHeader(
      title: view.name,
      logo: picture(view.details?.logo),
      tagline: _series ? null : view.details?.tagline,
      info: TitleInfoLine(
        info: text.infoLine(
          year: view.year,
          genres: view.genresIn(text),
          runtime: _series ? null : view.runtime,
          seasons: _series ? view.seasonCount : null,
        ),
        certification: text.certificationChip(view.certification),
        badges: version == null ? const [] : text.badgesOf(version.tags),
      ),
      ratings: text.ratingsOf(view.summary, imdb: view.imdb, press: view.press),
      ratingsWaiting: view.detailsWaiting,
      overview: view.overview ?? '',
      overviewWaiting: view.overviewWaiting,
      buttons: [
        pointed(_Button.play, _playButton(text, view)),
        pointed(
          _Button.version,
          RoundButton(
            icon: ScreenOneIcons.layers,
            label: text.titleVersionButton(versionName),
            selected: _buttonSelected(_Button.version),
            onPressed: () => _pressButton(_Button.version),
          ),
        ),
        pointed(
          _Button.list,
          RoundButton(
            icon: view.inList ? ScreenOneIcons.check : ScreenOneIcons.add,
            label: view.inList ? text.titleInList : text.titleAddToList,
            selected: _buttonSelected(_Button.list),
            onPressed: () => _pressButton(_Button.list),
          ),
        ),
        pointed(
          _Button.more,
          RoundButton(
            icon: ScreenOneIcons.more,
            label: text.titleMoreOptions,
            selected: _buttonSelected(_Button.more),
            onPressed: () => _pressButton(_Button.more),
          ),
        ),
      ],
    );
  }

  Widget _playButton(AppLocalizations text, _TitleView view) {
    final selected = _buttonSelected(_Button.play);
    void press() => _pressButton(_Button.play);
    if (_series) {
      final episode = view.resuming;
      final progress = episode == null ? null : view.progressOf(episode);
      if (episode != null && resumable(progress)) {
        return PrimaryButton.resume(
          label: text.titleResume,
          progress: shareWatched(progress!) ?? 0,
          detail: text.resumeDetail(episode, progress),
          selected: selected,
          onPressed: press,
        );
      }
      if (episode != null && view.anyWatched) {
        // The next episode, after the ones watched.
        return PrimaryButton.resume(
          label: text.titlePlay,
          progress: 0,
          detail: text.resumeDetail(episode, null),
          selected: selected,
          onPressed: press,
        );
      }
    } else {
      final progress = view.movieProgress;
      if (resumable(progress)) {
        return PrimaryButton.resume(
          label: text.titleResume,
          progress: shareWatched(progress!) ?? 0,
          detail: text.remainingText(progress),
          selected: selected,
          onPressed: press,
        );
      }
    }
    return PrimaryButton(
      label: text.titlePlay,
      selected: selected,
      onPressed: press,
    );
  }

  Widget _seasonTabs(AppLocalizations text, _TitleView view) {
    final season = view.season;
    final episodes = view.seasonEpisodes;
    final watched = episodes
        .where((episode) => view.progressOf(episode)?.finished ?? false)
        .length;
    final started = episodes
        .where((episode) => resumable(view.progressOf(episode)))
        .length;
    return SeasonTabs(
      labels: [for (final number in view.seasons) text.seasonName(number)],
      current: max(0, view.seasons.indexOf(season ?? -1)),
      selected: _panel == null && _zone == TitlePageZone.seasons,
      info: text.seasonInfo(
        episodes: episodes.length,
        watched: watched,
        started: started,
      ),
      onPressed: (index) => setState(() {
        _season = view.seasons[index];
        _zone = TitlePageZone.seasons;
      }),
    );
  }

  Widget _episodes(
    AppLocalizations text,
    _TitleView view,
    ImageProvider? Function(Uri?) picture,
  ) {
    final episodes = view.seasonEpisodes;
    final selected = view.episodeInSeason;
    final inZone = _panel == null && _zone == TitlePageZone.episodes;
    final near =
        _zone == TitlePageZone.seasons || _zone == TitlePageZone.episodes;
    return TitleRow(
      key: ValueKey(view.season),
      count: episodes.length,
      first: max(0, selected - 1),
      step: TitlePageMetrics.episodeStep,
      itemSize: const Size(EpisodeCard.width, EpisodeCard.height),
      after: 5,
      item: (context, index) {
        final episode = episodes[index];
        final described = view.described[episode.number];
        final progress = view.progressOf(episode);
        final finished = progress?.finished ?? false;
        return Pointed(
          onPoint: () => _point(
            TitlePageZone.episodes,
            () => _episodeIn[view.season!] = index,
          ),
          child: EpisodeCard(
            label: text.episodeLabel(
              episode.number,
              episode.duration ?? described?.runtime,
              progress,
            ),
            title:
                view.episodeTitle(episode) ?? text.titleEpisode(episode.number),
            overview: described?.overview ?? episode.plot ?? '',
            image: picture(described?.still ?? episode.picture),
            progress: progress == null || !watchedAtAll(progress)
                ? null
                : shareWatched(progress),
            watched: finished ? text.titleWatched : null,
            selected: inZone && index == selected,
            near: near,
            onPressed: () =>
                unawaited(_playSeries(view.episodes.indexOf(episode))),
          ),
        );
      },
    );
  }

  Widget _castRow(_TitleView view, ImageProvider? Function(Uri?) picture) {
    final inZone = _panel == null && _zone == TitlePageZone.cast;
    final cast = view.cast;
    return TitleRow(
      count: cast.length,
      first: max(0, _cast - (TitlePageMetrics.castInView - 1)),
      step: TitlePageMetrics.castStep,
      itemSize: const Size(CastCard.width, CastCard.height),
      after: TitlePageMetrics.castInView + 2,
      item: (context, index) {
        final member = cast[index];
        return Pointed(
          onPoint: () => _point(TitlePageZone.cast, () => _cast = index),
          child: CastCard(
            name: member.name,
            role: member.character,
            photo: picture(member.photo),
            selected: inZone && index == _cast,
            near: _zone == TitlePageZone.cast,
            onPressed: () => setState(() {
              _zone = TitlePageZone.cast;
              _cast = index;
            }),
          ),
        );
      },
    );
  }

  Widget _similarRow(_TitleView view, ImageProvider? Function(Uri?) picture) {
    final inZone = _panel == null && _zone == TitlePageZone.similar;
    final similar = view.similar;
    return TitleRow(
      count: similar.length,
      first: max(0, _similar - 1),
      step: TitlePageMetrics.similarStep,
      itemSize: TitlePageMetrics.similarCard,
      after: 5,
      item: (context, index) {
        final title = similar[index];
        return Pointed(
          onPoint: () => _point(TitlePageZone.similar, () => _similar = index),
          onPressed: () => _open(title),
          onMenu: (at) => unawaited(
            showTitleMenu(
              context,
              ref,
              at: at,
              kind: title.work.kind,
              work: title.work.key,
              open: () => _open(title),
            ),
          ),
          child: ShowcaseCard(
            title: title.metadata?.title ?? title.work.title,
            image: picture(title.metadata?.backdrop ?? title.work.backdrop),
            poster: picture(title.metadata?.poster ?? title.work.poster),
            state: inZone && index == _similar
                ? ShowcaseCardState.selected
                : ShowcaseCardState.inRow,
          ),
        );
      },
    );
  }

  List<TitleInfoItem> _information(AppLocalizations text, _TitleView view) {
    final version = view.version;
    final certification = text.certificationText(view.certification);
    final directors = view.directors;
    final genres = view.genresIn(text);
    return [
      if (genres.isNotEmpty)
        (label: text.titleInfoGenres, value: genres.join(', ')),
      if (directors.isNotEmpty)
        (
          label: _series ? text.titleInfoCreators : text.titleInfoDirectors,
          value: directors.join(', '),
        ),
      if (certification != null)
        (label: text.titleInfoCertification, value: certification),
      (
        label: text.titleInfoSource,
        value: text.sourceKindOf(ref.watch(titleSourceProvider).value),
      ),
      if (version != null) ...[
        (
          label: text.titleInfoVersion,
          value: text.versionName(version.tags, number: view.versionIndex + 1),
        ),
        if (text.soundWithChannels(version.tags, view.media) case final sound?)
          (label: text.titleInfoAudio, value: sound),
        if (text.subtitlesOf(version.tags) case final subtitles?)
          (label: text.titleInfoSubtitles, value: subtitles),
      ],
    ];
  }

  Widget _panelOf(
    AppLocalizations text,
    _Panel panel,
    _TitleView view,
    ImageProvider? Function(Uri?) picture,
  ) => switch (panel) {
    _Panel.versions => TitlePanel(
      title: text.titleVersions,
      selected: _panelRow,
      rows: [
        for (final (index, version) in view.versions.indexed)
          Pointed(
            onPoint: () => _pointPanel(index),
            child: TitlePanelRow(
              label: text.versionName(version.tags, number: index + 1),
              sub: text.versionDetail(version.tags),
              chip: index == view.recommended ? text.titleRecommended : null,
              checked: index == view.versionIndex,
              selected: index == _panelRow,
              onPressed: () => unawaited(_chooseVersion(index)),
            ),
          ),
      ],
    ),
    _Panel.options => TitlePanel(
      title: text.titleOptions,
      selected: _panelRow,
      rows: [
        for (final (index, option) in _options(text).indexed)
          Pointed(
            onPoint: () => _pointPanel(index),
            child: TitlePanelRow(
              label: option.label,
              sub: option.sub,
              selected: index == _panelRow,
              onPressed: option.onPressed,
            ),
          ),
      ],
    ),
    _Panel.correction => _correction(text, view, picture),
    _Panel.tech => TitlePanel(
      title: text.liveTechTitle,
      rows: [
        if (text.techOf(
              view.media ?? const MediaDetails(),
              extension: view.extension,
            )
            case final lines when lines.isNotEmpty)
          for (final line in lines)
            TitlePanelLine(label: line.label, value: line.value)
        else
          TitlePanelLine(value: text.titleTechNothing),
        TitlePanelLine(
          label: text.liveTechSource,
          value: text.sourceKindOf(ref.watch(titleSourceProvider).value),
        ),
      ],
    ),
  };

  Widget _correction(
    AppLocalizations text,
    _TitleView view,
    ImageProvider? Function(Uri?) picture,
  ) {
    final found = ref.watch(titleCandidatesProvider(_kind, _work));
    final candidates = found.value ?? const <TitleSummary>[];
    final shown = view.metadataId;
    return TitlePanel(
      title: text.titleCorrect,
      selected: found.isLoading ? _panelRow + 1 : _panelRow,
      rows: [
        if (found.isLoading) TitlePanelLine(value: text.titleSearching),
        for (final (index, candidate) in candidates.indexed)
          Pointed(
            onPoint: () => _pointPanel(index),
            child: TitlePanelRow(
              label: candidate.title,
              sub: [
                if (candidate.releaseDate?.year case final year?) '$year',
                if (candidate.originalTitle case final original?
                    when original != candidate.title)
                  original,
              ].join(' · '),
              leading: PanelPoster(picture(candidate.poster)),
              checked: candidate.id == shown,
              selected: index == _panelRow,
              onPressed: () => unawaited(_correct(candidate)),
            ),
          ),
        Pointed(
          onPoint: () => _pointPanel(candidates.length),
          child: TitlePanelRow(
            label: text.titleKeepProvider,
            checked: shown == null,
            selected: _panelRow == candidates.length,
            onPressed: () => unawaited(_correct(null)),
          ),
        ),
      ],
    );
  }
}

/// What the page of a title shows, read from what is known: the work and
/// what was kept of it, the provider's page, the metadata source.
final class _TitleView {
  new({
    required this.kind,
    required this.title,
    required this.version,
    required this.versionIndex,
    required this.recommended,
    required this.metadataId,
    required this.details,
    required this.imdb,
    required this.press,
    required this.movie,
    required this.series,
    required this.episodes,
    required this.seasons,
    required this.season,
    required this.seasonEpisodes,
    required this.episodeInSeason,
    required this.described,
    required this.progress,
    required this.resumeIndex,
    required this.inList,
    required this.similar,
    required this.pageWaiting,
    required this.detailsWaiting,
    required this.similarWaiting,
  });

  /// Reads what the page of the work [work] of [kind] shows, with the
  /// season [season] shown (the one that resumes when null), and the
  /// episode selected in each season, [episodeIn].
  factory read(
    WidgetRef ref, {
    required CatalogKind kind,
    required WorkKey work,
    required int? season,
    required Map<int, int> episodeIn,
  }) {
    final series = kind == CatalogKind.series;
    final titleRead = ref.watch(titleWorkProvider(kind, work));
    final title = titleRead.value;
    final version = ref.watch(titleShownVersionProvider(kind, work));
    final versions = title?.work.versions ?? const <WorkVersion>[];
    final detailsRead = ref.watch(titleDetailsProvider(kind, work));
    final details = detailsRead.value;
    final metadataId = ref.watch(titleMetadataIdProvider(kind, work)).value;
    final movieRead = series || version == null
        ? null
        : ref.watch(titleMovieInfoProvider(version.id));
    final movie = movieRead?.value;
    final seriesRead = series && version != null
        ? ref.watch(titleSeriesInfoProvider(version.id))
        : null;
    final seriesInfo = seriesRead?.value;
    final similarRead = series ? null : ref.watch(titleSimilarProvider(work));
    final episodes = series
        ? ref.watch(titleEpisodesProvider(work))
        : const <ProviderEpisode>[];
    final kept = ref.watch(titleProgressProvider(kind, work)).value ?? const [];
    final progress = progressByEpisode(kept);
    final resumeIndex = resumeEpisode(episodes, kept);
    final seasons = seasonsOf(episodes);
    final resumeSeason = episodes.isEmpty ? null : episodes[resumeIndex].season;
    final shown = season != null && seasons.contains(season)
        ? season
        : resumeSeason;
    final seasonEpisodes = [
      for (final episode in episodes)
        if (episode.season == shown) episode,
    ];
    final resumeInSeason = shown != null && shown == resumeSeason
        ? seasonEpisodes.indexOf(episodes[resumeIndex])
        : 0;
    final lastInSeason = max(0, seasonEpisodes.length - 1);
    final episodeInSeason = (episodeIn[shown] ?? max(0, resumeInSeason)).clamp(
      0,
      lastInSeason,
    );
    final seasonDetails = shown == null
        ? null
        : ref.watch(titleSeasonProvider(work, shown)).value;
    return _TitleView(
      kind: kind,
      title: title,
      version: version,
      versionIndex: version == null ? 0 : max(0, versions.indexOf(version)),
      recommended: versions.isEmpty
          ? 0
          : recommendedAs(versions, ref.watch(versionChoiceProvider)),
      metadataId: metadataId,
      details: details,
      imdb: ref.watch(titleImdbRatingProvider(kind, work)).value ?? title?.imdb,
      press:
          ref.watch(titlePressRatingsProvider(kind, work)).value ??
          const PressRatings(),
      movie: movie,
      series: seriesInfo,
      episodes: episodes,
      seasons: seasons,
      season: shown,
      seasonEpisodes: seasonEpisodes,
      episodeInSeason: episodeInSeason,
      described: {
        for (final episode in seasonDetails?.episodes ?? <EpisodeDetails>[])
          episode.number: episode,
      },
      progress: progress,
      resumeIndex: resumeIndex,
      inList: ref.watch(titleInMyListProvider(kind, work)).value ?? false,
      similar: similarRead?.value ?? const [],
      // The provider's page is on its way while the version to read is not
      // known yet (the work, or the choice kept, is being read), then while
      // it is read.
      pageWaiting: version == null
          ? _waiting(titleRead) || versions.isNotEmpty
          : [?movieRead, ?seriesRead].any(_waiting),
      detailsWaiting: _waiting(detailsRead),
      similarWaiting: similarRead != null && _waiting(similarRead),
    );
  }

  /// [read] has neither a value nor an error yet.
  static bool _waiting(AsyncValue<Object?> read) =>
      !read.hasValue && !read.hasError;

  final CatalogKind kind;
  final CatalogTitle? title;
  final WorkVersion? version;
  final int versionIndex;
  final int recommended;
  final int? metadataId;
  final TitleDetails? details;
  final ImdbRating? imdb;
  final PressRatings press;
  final MovieInfo? movie;
  final SeriesInfo? series;
  final List<ProviderEpisode> episodes;
  final List<int> seasons;
  final int? season;
  final List<ProviderEpisode> seasonEpisodes;
  final int episodeInSeason;
  final Map<int, EpisodeDetails> described;
  final Map<(int, int), WatchProgress> progress;
  final int resumeIndex;
  final bool inList;
  final List<CatalogTitle> similar;

  /// The provider's page of the version shown is on its way.
  final bool pageWaiting;

  /// The metadata source's details are on their way.
  final bool detailsWaiting;

  /// The similar titles are on their way.
  final bool similarWaiting;

  /// The summary is on its way: none is known yet.
  bool get overviewWaiting =>
      overview == null && (pageWaiting || detailsWaiting);

  /// The seasons and episodes of the series are on their way.
  bool get episodesWaiting =>
      kind == CatalogKind.series && episodes.isEmpty && pageWaiting;

  /// The cast is on its way: none is known yet.
  bool get castWaiting => cast.isEmpty && (pageWaiting || detailsWaiting);

  List<WorkVersion> get versions => title?.work.versions ?? const [];

  /// What the metadata source says of the title, or what was kept of it.
  TitleSummary? get summary => details?.summary ?? title?.metadata;

  String get name => summary?.title ?? title?.work.title ?? '';

  int? get year => summary?.releaseDate?.year ?? title?.work.year;

  /// The names of its genres: those of the metadata source, named in the
  /// language of the app (some of its own names are never translated),
  /// else the provider's.
  List<String> genresIn(AppLocalizations text) {
    final known = summary?.genres ?? const <Genre>{};
    if (known.isEmpty) return movie?.genres ?? series?.genres ?? const [];
    return [for (final genre in known) text.genreOf(genre)];
  }

  String? get overview =>
      _text(summary?.overview) ??
      _text(movie?.plot) ??
      _text(series?.plot) ??
      _text(title?.work.plot);

  Uri? get backdrop =>
      summary?.backdrop ??
      title?.work.backdrop ??
      movie?.backdrop ??
      series?.backdrop;

  /// The backdrop may still come: until then, nothing stands in for it.
  bool get backdropWaiting =>
      backdrop == null && (pageWaiting || detailsWaiting || name.isEmpty);

  /// The poster, large enough to stand in for a backdrop.
  Uri? get screenPoster => switch (summary?.poster ??
      title?.work.poster ??
      movie?.poster ??
      series?.poster) {
    final poster? => largePoster(poster),
    null => null,
  };

  Duration? get runtime => details?.runtime ?? movie?.duration;

  String? get certification => details?.certification ?? movie?.certification;

  /// How many seasons the series has, specials aside.
  int get seasonCount => seasons.where((season) => season != 0).length;

  List<String> get directors {
    final named = details?.directors ?? const <String>[];
    if (named.isNotEmpty) return named;
    return _names(movie?.director ?? series?.director);
  }

  /// The cast of the metadata source, else the names the provider gives.
  List<CastMember> get cast {
    final members = details?.cast ?? const <CastMember>[];
    if (members.isNotEmpty) return members;
    return [
      for (final name in _names(movie?.cast ?? series?.cast))
        CastMember(name: name),
    ];
  }

  /// The picture and the sound of the version shown: of the movie, or of
  /// the episode that resumes.
  MediaDetails? get media => movie?.media ?? resuming?.media;

  /// The kind of file of the version shown.
  String? get extension =>
      version?.extension ?? movie?.extension ?? resuming?.extension;

  WatchProgress? get movieProgress => progress[(0, 0)];

  ProviderEpisode? get resuming =>
      episodes.isEmpty ? null : episodes[resumeIndex];

  ProviderEpisode? get selectedEpisode =>
      seasonEpisodes.isEmpty ? null : seasonEpisodes[episodeInSeason];

  /// Whether an episode was watched at all.
  bool get anyWatched => progress.values.any(watchedAtAll);

  WatchProgress? progressOf(ProviderEpisode episode) =>
      progress[(episode.season, episode.number)];

  /// The title of [episode]: the metadata source's for the season shown,
  /// else the provider's.
  String? episodeTitle(ProviderEpisode episode) =>
      (episode.season == season
          ? _text(described[episode.number]?.title)
          : null) ??
      episodeTitleOf(episode.title);

  /// The parts of the page the selection goes through, from the top.
  List<TitlePageZone> get zones => [
    TitlePageZone.buttons,
    if (kind == CatalogKind.series && seasonEpisodes.isNotEmpty) ...[
      TitlePageZone.seasons,
      TitlePageZone.episodes,
    ],
    if (kind == CatalogKind.series)
      TitlePageZone.cast
    else ...[
      if (cast.isNotEmpty) TitlePageZone.cast,
      TitlePageZone.similar,
    ],
  ];

  static String? _text(String? text) {
    final trimmed = text?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }

  static List<String> _names(String? names) => [
    for (final name in (names ?? '').split(','))
      if (name.trim() case final trimmed when trimmed.isNotEmpty) trimmed,
  ];
}
