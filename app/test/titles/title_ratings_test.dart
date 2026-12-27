import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one/titles/data/title_ratings.dart';
import 'package:screen_one/titles/state/imdb_upkeep.dart';
import 'package:screen_one/titles/state/title_upkeep.dart';
import 'package:screen_one_core/screen_one_core.dart';

import '../support/profiles.dart';
import '../support/titles.dart';

const CatalogKind _movie = CatalogKind.movie;
const _good = ImdbRating(average: 8.3, votes: 642854);

ImdbTitle _title(int id, {int? imdb, ImdbRating? rating}) => ImdbTitle(
  kind: _movie,
  id: id,
  work: WorkKey('work $id'),
  imdb: imdb,
  rating: rating,
);

void main() {
  late TitleWorld world;

  setUp(() => world = TitleWorld());

  group('the ratings of a page', () {
    late TitleRatings ratings;

    setUp(
      () => ratings = TitleRatings(
        metadata: world.metadata,
        imdb: world.imdb,
        kept: world.imdbRatings,
        press: world.press,
        cache: world.cache,
        clock: world.clock,
      ),
    );

    Future<ImdbRating?> imdb() => ratings.imdb(_movie, 1, const WorkKey('w'));

    test('IMDb is looked up once', () async {
      world.metadata.imdbIds[(_movie, 1)] = 11;
      world.imdb.known[11] = _good;

      expect(await imdb(), _good);
      expect(await imdb(), _good);
      expect(world.metadata.imdbIdsAsked, hasLength(1));
    });

    test('a title IMDb does not have is not asked again', () async {
      expect(await imdb(), isNull);
      expect(await imdb(), isNull);
      expect(world.metadata.imdbIdsAsked, hasLength(1));
    });

    test('nothing is kept when the metadata source fails', () async {
      world.metadata.imdbFailure = const MetadataFailure.unreachable();
      expect(await imdb(), isNull);
      expect(world.imdbRatings.kept, isEmpty);
    });

    test('the press is asked again after a week', () async {
      const press = PressRatings(rottenTomatoes: 94);
      world.press.known[(_movie, 1)] = press;

      expect(await ratings.keptPress(_movie, 1), isNull);
      expect(await ratings.askPress(_movie, 1), press);
      expect(await ratings.keptPress(_movie, 1), press);
      world.clock.advance(TitleRatings.pressAge);
      expect(await ratings.keptPress(_movie, 1), isNull);
    });

    test('the press refusing is left alone, and the last ones show', () async {
      const press = PressRatings(metacritic: 88);
      world.press.known[(_movie, 1)] = press;
      await ratings.askPress(_movie, 1);
      world.press.failure = const MetadataFailure.tooManyRequests();

      expect(await ratings.askPress(_movie, 1), press);
      expect(await ratings.askPress(_movie, 2), const PressRatings());
      expect(world.press.asked, hasLength(2));

      world.press.failure = null;
      world.clock.advance(TitleRatings.pressRest);
      await ratings.askPress(_movie, 2);
      expect(world.press.asked, hasLength(3));
    });
  });

  group('the ratings of the catalog', () {
    late ProviderContainer container;

    setUp(() {
      container = ProviderContainer.test(
        overrides: [
          ...world.overrides,
          ...profiled(),
          imdbUpkeepProvider.overrideWith(_QuickUpkeep.new),
        ],
      );
    });

    Future<void> run() => container.read(imdbUpkeepProvider.notifier).run();
    int revision() => container.read(titleRevisionProvider);

    test('are downloaded, then given to every title', () async {
      world.imdb
        ..downloaded = null
        ..known[11] = _good;
      world.metadata.imdbIds.addAll({(_movie, 1): 11, (_movie, 2): 12});
      world.imdbRatings.toFind.addAll([_title(1), _title(2), _title(3)]);
      final before = revision();

      await run();

      expect(world.imdb.downloads, 1);
      expect(world.imdbRatings.kept.values, [
        _title(1, imdb: 11, rating: _good),
        _title(2, imdb: 12),
        _title(3),
      ]);
      expect(revision(), before + 1);
      expect(container.read(imdbUpkeepProvider), isFalse);
    });

    test('are saved a few at a time', () async {
      world.imdbRatings.toFind.addAll([
        for (var id = 0; id < ImdbUpkeep.roundLength + 1; id++) _title(id),
      ]);
      await run();
      expect(world.imdbRatings.saves, 2);
      expect(world.imdbRatings.toFind, isEmpty);
    });

    test('are not downloaded again before a few days', () async {
      await run();
      expect(world.imdb.downloads, 0);
      expect(revision(), 0);
    });

    test('follow a new download, when what shows changes', () async {
      world.imdb
        ..downloaded = titleNow.subtract(ImdbUpkeep.downloadEvery)
        ..known.addAll({
          11: const ImdbRating(average: 8.1, votes: 700000),
          12: const ImdbRating(average: 7, votes: 99999),
        });
      world.imdbRatings.kept.addAll({
        (_movie, 1): _title(1, imdb: 11, rating: _good),
        (_movie, 2): _title(
          2,
          imdb: 12,
          rating: const ImdbRating(average: 7, votes: 90000),
        ),
      });

      await run();

      expect(world.imdbRatings.kept[(_movie, 1)]?.rating?.average, 8.1);
      // Only its votes moved: nothing is written.
      expect(world.imdbRatings.kept[(_movie, 2)]?.rating?.votes, 90000);
      expect(revision(), 1);
    });

    test('kept from the last download still serve when it fails', () async {
      world.imdb
        ..downloaded = titleNow.subtract(const Duration(days: 9))
        ..failure = const MetadataFailure.unreachable()
        ..known[11] = _good;
      world.metadata.imdbIds[(_movie, 1)] = 11;
      world.imdbRatings.toFind.add(_title(1));

      await run();

      expect(world.imdbRatings.kept[(_movie, 1)]?.rating, _good);
    });

    test('wait when nothing could ever be downloaded', () async {
      world.imdb
        ..downloaded = null
        ..failure = const MetadataFailure.unreachable();
      world.imdbRatings.toFind.add(_title(1));

      await run();

      expect(world.metadata.imdbIdsAsked, isEmpty);
    });

    for (final failure in [
      const MetadataFailure.tooManyRequests(),
      const MetadataFailure.unreachable(),
    ]) {
      test('wait when the metadata source fails: $failure', () async {
        world.metadata.imdbFailure = failure;
        world.imdbRatings.toFind.addAll([_title(1), _title(2)]);

        await run();

        expect(world.metadata.imdbIdsAsked, hasLength(1));
        expect(world.imdbRatings.kept, isEmpty);
      });
    }

    test('leave alone a title gone from the metadata source', () async {
      world.metadata.imdbFailure = const MetadataFailure.notFound();
      world.imdbRatings.toFind.add(_title(1));

      await run();

      expect(world.imdbRatings.kept[(_movie, 1)], _title(1));
    });
  });
}

/// The upkeep, without its pauses.
final class _QuickUpkeep extends ImdbUpkeep {
  @override
  Future<void> wait(Duration duration) async {}
}
