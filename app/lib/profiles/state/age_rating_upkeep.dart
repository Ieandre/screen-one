import 'dart:async';

import 'package:logging/logging.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/profiles/state/profile_list.dart';
import 'package:screen_one/titles/state/title_source.dart';
import 'package:screen_one/titles/state/title_upkeep.dart';
import 'package:screen_one_core/screen_one_core.dart';

part 'age_rating_upkeep.g.dart';

final _log = Logger('AgeRatingUpkeep');

/// Keeps the age ratings of the titles while the app runs, as long as the
/// device has a child's profile: the titles matched with the metadata
/// source, the most popular first, a few each second. A child's profile
/// sees only the titles rated for its age (DECISIONS.md, point 8).
@Riverpod(keepAlive: true)
class AgeRatingUpkeep extends _$AgeRatingUpkeep {
  var _running = false;
  Timer? _next;

  /// How many titles are rated in a round.
  static const roundLength = 50;

  /// After how many titles the rows are read again.
  static const shownEvery = 50;

  /// Between two requests: the metadata source is asked gently.
  static const pause = Duration(milliseconds: 250);

  /// How long to wait after the metadata source did not answer.
  static const retryAfter = Duration(minutes: 10);

  /// How long to wait, once every title was rated, before looking for
  /// titles matched since.
  static const checkEvery = Duration(hours: 1);

  /// How long a title without a rating waits before it is asked again:
  /// the metadata source may have one by then.
  static const unknownFor = Duration(days: 30);

  @override
  bool build() {
    ref
      ..onDispose(() => _next?.cancel())
      // A child's profile made, or titles newly matched: some to rate.
      ..listen(profileListProvider, (_, _) => _soon())
      ..listen(titleRevisionProvider, (_, _) => _soon(pause));
    return false;
  }

  /// Starts keeping the ratings; does nothing if it runs already, or
  /// while the device has no child's profile.
  Future<void> start() => _run();

  /// How the upkeep waits: tests make it wait for nothing.
  Future<void> wait(Duration duration) => Future<void>.delayed(duration);

  void _soon([Duration after = Duration.zero]) {
    if (_running) return;
    _next?.cancel();
    _next = Timer(after, () => unawaited(_run()));
  }

  Future<void> _run() async {
    if (_running) return;
    _running = true;
    _next?.cancel();
    state = true;
    try {
      final wait = await _round();
      if (ref.mounted && wait != null) {
        _next = Timer(wait, () => unawaited(_run()));
      }
    } on Object catch (error, stack) {
      // The database, or the device: tried again later.
      _log.severe('Keeping the age ratings failed: $error', null, stack);
      if (ref.mounted) _next = Timer(retryAfter, () => unawaited(_run()));
    } finally {
      _running = false;
      if (ref.mounted) state = false;
    }
  }

  /// One round: how long to wait before the next one, or null for none.
  Future<Duration?> _round() async {
    final profiles = await ref.read(profileListProvider.future);
    if (!profiles.any((profile) => profile.kid.isKid)) return null;
    final metadata = ref.read(metadataServiceProvider);
    if (!metadata.isAvailable) return null;
    final source = await ref.read(titleSourceProvider.future);
    if (source == null || !ref.mounted) return null;
    final ratings = await ref.read(ageRatingRepositoryProvider.future);
    final clock = ref.read(clockProvider);
    final country = ref.read(metadataLanguageProvider).country;
    final shown = [
      for (final kind in [CatalogKind.movie, CatalogKind.series])
        await ref.read(shownLanguagesProvider(kind).future),
    ];
    // A kind with no list in the language of the app shows them all: so
    // are they rated.
    final languages = shown.any((languages) => languages.isEmpty)
        ? const <String>{}
        : {for (final languages in shown) ...languages};
    var rated = 0;
    void show() {
      if (rated > 0 && ref.mounted) {
        ref.read(titleRevisionProvider.notifier).changed();
      }
      rated = 0;
    }

    try {
      while (ref.mounted) {
        final titles = await ratings.unrated(
          source.id,
          country,
          languages: languages,
          retryBefore: clock.now().subtract(unknownFor),
        );
        if (titles.isEmpty) return checkEvery;
        for (final (:kind, :id) in titles) {
          if (!ref.mounted) return null;
          final String? certification;
          try {
            certification = await metadata.certification(
              kind,
              id,
              country: country,
            );
          } on MetadataNotFound {
            // Gone from the metadata source: rated as unknown.
            await ratings.save(kind, id, country, age: null, at: clock.now());
            continue;
          } on MetadataTooManyRequests catch (failure) {
            _log.info('The metadata source asks to wait: $failure');
            return failure.retryAfter ?? const Duration(seconds: 10);
          } on MetadataFailure catch (failure) {
            _log.warning('Rating the titles stopped: $failure');
            return retryAfter;
          }
          await ratings.save(
            kind,
            id,
            country,
            age: certification == null
                ? null
                : minimumAge(certification, country),
            at: clock.now(),
          );
          if (++rated >= shownEvery) show();
          await wait(pause);
        }
      }
      return null;
    } finally {
      show();
    }
  }
}
