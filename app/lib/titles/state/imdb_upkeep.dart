import 'dart:async';

import 'package:logging/logging.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/titles/state/title_logic.dart';
import 'package:screen_one/titles/state/title_source.dart';
import 'package:screen_one/titles/state/title_upkeep.dart';
import 'package:screen_one_core/screen_one_core.dart';

part 'imdb_upkeep.g.dart';

final _log = Logger('ImdbUpkeep');

/// Keeps the ratings of IMDb while the app runs: downloads them every few
/// days, then finds on IMDb the titles matched with the metadata source,
/// the most popular first, a few each second (DECISIONS.md, point 5).
@Riverpod(keepAlive: true)
class ImdbUpkeep extends _$ImdbUpkeep {
  var _running = false;
  Timer? _next;

  /// The first round began: until then, the app is opening.
  var _begun = false;

  /// After the opening of the app, which has better to do.
  static const startAfter = Duration(seconds: 20);

  /// How old the ratings get before they are downloaded again.
  static const downloadEvery = Duration(days: 3);

  /// How many titles are found, then kept at once.
  static const roundLength = 20;

  /// After how many titles the rows are first read again: those of the home
  /// are among the most popular.
  static const shownFirst = 100;

  /// Then after how many titles: reading the rows costs the database, and
  /// moves what they show under the remote.
  static const shownEvery = 500;

  /// Between two requests: the metadata source is asked gently.
  static const pause = Duration(milliseconds: 250);

  /// How long to wait after a source did not answer.
  static const retryAfter = Duration(minutes: 10);

  /// How long to wait, once every title was found, before looking for
  /// titles matched since.
  static const checkEvery = Duration(hours: 1);

  /// How long a title IMDb does not have waits before it is asked again.
  static const unknownFor = Duration(days: 30);

  @override
  bool build() {
    ref
      ..onDispose(() => _next?.cancel())
      // Titles newly matched: some to find.
      ..listen(titleRevisionProvider, (_, _) {
        if (_begun) _soon(pause);
      });
    return false;
  }

  /// Starts keeping the ratings, in a moment.
  void start() => _soon(startAfter);

  /// Keeps the ratings now; does nothing if it runs already.
  Future<void> run() => _run();

  /// How the upkeep waits: tests make it wait for nothing.
  Future<void> wait(Duration duration) => Future<void>.delayed(duration);

  void _soon(Duration after) {
    if (_running) return;
    _next?.cancel();
    _next = Timer(after, () => unawaited(_run()));
  }

  Future<void> _run() async {
    if (_running) return;
    _running = true;
    _begun = true;
    _next?.cancel();
    state = true;
    try {
      final wait = await _round();
      if (ref.mounted && wait != null) {
        _next = Timer(wait, () => unawaited(_run()));
      }
    } on Object catch (error, stack) {
      // The database, or the device: tried again later.
      _log.severe('Keeping the ratings of IMDb failed: $error', null, stack);
      if (ref.mounted) _next = Timer(retryAfter, () => unawaited(_run()));
    } finally {
      _running = false;
      if (ref.mounted) state = false;
    }
  }

  /// One round: how long to wait before the next one, or null for none.
  Future<Duration?> _round() async {
    final metadata = ref.read(metadataServiceProvider);
    if (!metadata.isAvailable) return null;
    final source = await ref.read(titleSourceProvider.future);
    if (source == null || !ref.mounted) return null;
    final service = await ref.read(imdbRatingServiceProvider.future);
    final kept = await ref.read(imdbRatingRepositoryProvider.future);
    final clock = ref.read(clockProvider);

    final last = await service.downloadedAt();
    if (last == null || clock.now().difference(last) >= downloadEvery) {
      try {
        await service.download();
      } on MetadataFailure catch (failure) {
        _log.warning('The ratings of IMDb did not come: $failure');
        // Those kept still serve; without any, nothing can be rated.
        if (last == null) return retryAfter;
      }
      if (!ref.mounted) return null;
      if (await _rateAgain(source.id, service, kept, clock)) _show();
    }
    return await _findAll(source.id, metadata, service, kept, clock);
  }

  /// Gives their new rating to the titles found before: whether one changed.
  Future<bool> _rateAgain(
    SourceId source,
    ImdbRatingService service,
    ImdbRatingRepository kept,
    Clock clock,
  ) async {
    var changed = false;
    ImdbTitle? after;
    while (ref.mounted) {
      final titles = await kept.linked(source, after: after);
      if (titles.isEmpty) break;
      after = titles.last;
      final ratings = await service.ratings({
        for (final it in titles) ?it.imdb,
      });
      final moved = [
        for (final title in titles)
          if (ratings[title.imdb] case final rating
              when _differs(title.rating, rating))
            title.copyWith(rating: rating),
      ];
      if (moved.isEmpty) continue;
      await kept.save(moved, at: clock.now());
      changed = true;
    }
    return changed;
  }

  /// Whether what is shown changes: the votes alone move every day.
  static bool _differs(ImdbRating? before, ImdbRating? after) =>
      before?.average != after?.average ||
      (before?.votes ?? 0) >= minimumVotes !=
          (after?.votes ?? 0) >= minimumVotes;

  Future<Duration?> _findAll(
    SourceId source,
    MetadataService metadata,
    ImdbRatingService service,
    ImdbRatingRepository kept,
    Clock clock,
  ) async {
    var found = 0;
    var next = shownFirst;
    try {
      // Until nothing is left: titles are matched meanwhile.
      for (var any = true; any;) {
        any = false;
        final left = [CatalogKind.movie, CatalogKind.series];
        final reached = <CatalogKind, WorkKey>{};
        // Movies and series in turn: the rows of both are rated early.
        while (left.isNotEmpty) {
          for (final kind in [...left]) {
            if (!ref.mounted) return null;
            final page = await kept.unlinked(
              source,
              kind,
              languages: await ref.read(shownLanguagesProvider(kind).future),
              retryBefore: clock.now().subtract(unknownFor),
              after: reached[kind],
            );
            if (page.reached case final last?) {
              reached[kind] = last;
            } else {
              left.remove(kind);
            }
            if (page.titles.isEmpty) await wait(pause);
            for (
              var start = 0;
              start < page.titles.length;
              start += roundLength
            ) {
              if (!ref.mounted) return null;
              any = true;
              final some = page.titles.skip(start).take(roundLength).toList();
              final (:rated, :stop) = await _rate(some, metadata, service);
              if (rated.isNotEmpty) await kept.save(rated, at: clock.now());
              found += rated.length;
              if (found >= next) {
                _show();
                found = 0;
                next = shownEvery;
              }
              if (stop != null) return stop;
            }
          }
        }
      }
      return checkEvery;
    } finally {
      if (found > 0) _show();
    }
  }

  /// Finds [titles] on IMDb, with their ratings: those asked before the
  /// metadata source failed, then how long to wait is `stop`.
  Future<({List<ImdbTitle> rated, Duration? stop})> _rate(
    List<ImdbTitle> titles,
    MetadataService metadata,
    ImdbRatingService service,
  ) async {
    final (:numbers, :stop) = await _numbersOf(titles, metadata);
    final ratings = await service.ratings({...numbers.values.nonNulls});
    return (
      rated: [
        for (final title in titles)
          if (numbers.containsKey((title.kind, title.id)))
            title.copyWith(
              imdb: numbers[(title.kind, title.id)],
              rating: ratings[numbers[(title.kind, title.id)]],
            ),
      ],
      stop: stop,
    );
  }

  /// The numbers on IMDb of [titles], those asked before the metadata source
  /// failed: how long to wait then is `stop`.
  Future<({Map<(CatalogKind, int), int?> numbers, Duration? stop})> _numbersOf(
    List<ImdbTitle> titles,
    MetadataService metadata,
  ) async {
    final numbers = <(CatalogKind, int), int?>{};
    for (final title in titles) {
      // Two works may be matched with the same title.
      final key = (title.kind, title.id);
      if (numbers.containsKey(key)) continue;
      try {
        numbers[key] = await metadata.imdbId(title.kind, title.id);
      } on MetadataNotFound {
        numbers[key] = null;
      } on MetadataTooManyRequests catch (failure) {
        _log.info('The metadata source asks to wait: $failure');
        return (
          numbers: numbers,
          stop: failure.retryAfter ?? const Duration(seconds: 10),
        );
      } on MetadataFailure catch (failure) {
        _log.warning('Finding the titles on IMDb stopped: $failure');
        return (numbers: numbers, stop: retryAfter);
      }
      await wait(pause);
    }
    return (numbers: numbers, stop: null);
  }

  void _show() {
    if (ref.mounted) ref.read(titleRevisionProvider.notifier).changed();
  }
}
