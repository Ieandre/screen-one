import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/profiles/data/secure_parental_vault.dart';
import 'package:screen_one/profiles/state/age_rating_upkeep.dart';
import 'package:screen_one/profiles/state/profile_list.dart';
import 'package:screen_one/settings/state/app_language.dart';
import 'package:screen_one/titles/state/title_source.dart';
import 'package:screen_one/titles/state/title_upkeep.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_database/screen_one_database.dart';

import '../support/profiles.dart';
import '../support/titles.dart';

void main() {
  final now = DateTime.utc(2026, 12, 13, 20);

  ProviderContainer containerWith({
    MemoryProfiles? profiles,
    MemoryParentalVault? vault,
    MemoryAgeRatings? ratings,
    List<Override> overrides = const [],
  }) => ProviderContainer.test(
    overrides: [
      clockProvider.overrideWithValue(ManualClock(now)),
      appLanguageProvider.overrideWith(_French.new),
      metadataLanguageProvider.overrideWithValue(french),
      ...profiled(profiles: profiles, vault: vault, ratings: ratings),
      ...overrides,
    ],
  );

  group('the profiles', () {
    test('watch as the one chosen last, else the first', () {
      expect(watchingOf(const []), isNull);
      expect(watchingOf([camille, sam]), camille);
      final chosen = sam.copyWith(chosenAt: now);
      expect(watchingOf([camille, chosen]), chosen);
      expect(
        watchingOf([
          camille.copyWith(chosenAt: now.add(const Duration(days: 1))),
          chosen,
        ])!.id,
        camille.id,
      );
    });

    test('change as they are made, edited, chosen and deleted', () async {
      final profiles = MemoryProfiles([camille]);
      final container = containerWith(profiles: profiles);
      final list = container.read(profileListProvider.notifier);

      await list.add(name: 'Léo', color: 4, kid: KidLimit.upTo10);
      var kept = await container.read(profileListProvider.future);
      expect(kept.map((it) => it.name), ['Camille', 'Léo']);
      final leo = kept.last;
      expect(leo.kid, KidLimit.upTo10);
      expect(leo.createdAt, now);
      expect(leo.id.value, hasLength(32));

      await list.edit(camille, name: 'Cami', color: 2, kid: KidLimit.none);
      expect(profiles.kept.first.name, 'Cami');
      expect(profiles.kept.first.color, 2);
      expect(profiles.kept.first.modifiedAt, now);

      await list.choose(leo.id);
      expect((await container.read(currentProfileProvider.future))!.id, leo.id);
      expect(await container.read(currentProfileIdProvider.future), leo.id);
      expect(await container.read(currentKidLimitProvider.future), isNotNull);

      await list.delete(leo.id);
      kept = await container.read(profileListProvider.future);
      expect(kept.map((it) => it.name), ['Cami']);
      expect(await container.read(currentProfileIdProvider.future), camille.id);
    });

    test('make the first one once, named in the language of the app', () async {
      final profiles = MemoryProfiles();
      final container = containerWith(profiles: profiles);
      final list = container.read(profileListProvider.notifier);

      final made = await Future.wait([list.makeFirst(), list.makeFirst()]);

      expect(profiles.kept.single.name, 'Principal');
      // The same profile, made once.
      expect(made, [profiles.kept.single, profiles.kept.single]);
      expect(profiles.kept.single.chosenAt, now);
      expect(await list.makeFirst(), isNull);
    });

    test('keep nothing for a profile before the first one', () async {
      final container = containerWith(profiles: MemoryProfiles());

      await expectLater(
        container.read(currentProfileIdProvider.future),
        throwsStateError,
      );
    });
  });

  group('a child’s profile', () {
    test(
      'sees the titles rated for its age in the country of the ratings',
      () async {
        final grownUp = containerWith(profiles: MemoryProfiles([camille]));
        expect(await grownUp.read(ageLimitProvider.future), isNull);

        final child = containerWith(profiles: MemoryProfiles([leo]));
        expect(
          await child.read(ageLimitProvider.future),
          const AgeLimit(maxAge: 10, country: 'FR'),
        );
      },
    );

    test('up to 10 sees only Jeunesse, up to 12 all but adults', () async {
      Future<ChannelAccess> accessOf(Profile profile, {bool adults = true}) =>
          containerWith(
            profiles: MemoryProfiles([profile]),
            vault: MemoryParentalVault(code: '1234', adults: adults),
          ).read(channelAccessProvider.future);

      expect(await accessOf(leo), ChannelAccess.kidsOnly);
      expect(
        await accessOf(leo.copyWith(kid: KidLimit.upTo12)),
        ChannelAccess.all,
      );
      expect(await accessOf(camille), ChannelAccess.withAdults);
      expect(await accessOf(camille, adults: false), ChannelAccess.all);
    });

    test('shows the channels of the genres it may see', () {
      expect(ChannelAccess.all.shows(ChannelGenre.adult), isFalse);
      expect(ChannelAccess.all.shows(ChannelGenre.news), isTrue);
      expect(ChannelAccess.withAdults.shows(ChannelGenre.adult), isTrue);
      expect(ChannelAccess.kidsOnly.shows(ChannelGenre.kids), isTrue);
      expect(ChannelAccess.kidsOnly.shows(ChannelGenre.movies), isFalse);
    });
  });

  group('the parental code', () {
    test('is made, checked and changed', () async {
      final vault = MemoryParentalVault();
      final container = containerWith(vault: vault);
      final code = container.read(parentalCodeProvider.notifier);

      expect(await container.read(parentalCodeProvider.future), isFalse);
      expect(await code.keep('1234'), isTrue);
      expect(container.read(parentalCodeProvider).value, isTrue);
      expect(await code.isCode('1234'), isTrue);
      expect(await code.isCode('4321'), isFalse);
      expect(vault.code, '1234');
    });

    test('is asked anew when it can no longer be read', () async {
      final vault = MemoryParentalVault(code: '1234')
        ..readFailure = const VaultFailure.unreadable();
      final container = containerWith(vault: vault);

      expect(await container.read(parentalCodeProvider.future), isFalse);
      expect(
        await container.read(parentalCodeProvider.notifier).isCode('1234'),
        isFalse,
      );
      expect(await container.read(adultContentProvider.future), isFalse);
    });

    test('says when it cannot be kept', () async {
      final vault = MemoryParentalVault()
        ..writeFailure = const VaultFailure.unwritable();
      final container = containerWith(vault: vault);

      expect(
        await container.read(parentalCodeProvider.notifier).keep('1234'),
        isFalse,
      );
      expect(
        await container.read(adultContentProvider.notifier).show(shown: true),
        isFalse,
      );
    });

    test('shows the contents for adults, or hides them', () async {
      final vault = MemoryParentalVault(code: '1234');
      final container = containerWith(vault: vault);
      final adults = container.read(adultContentProvider.notifier);

      expect(await container.read(adultContentProvider.future), isFalse);
      expect(await adults.show(shown: true), isTrue);
      expect(vault.adults, isTrue);
      expect(container.read(adultContentProvider).value, isTrue);
    });
  });

  group('the parental code kept by the system', () {
    setUp(() => FlutterSecureStorage.setMockInitialValues({}));

    test('keeps the code and the choice of the adult content', () async {
      const vault = SecureParentalVault();

      expect(await vault.hasCode(), isFalse);
      expect(await vault.showsAdults(), isFalse);
      await vault.keepCode('2580');
      await vault.showAdults(shown: true);

      expect(await vault.hasCode(), isTrue);
      expect(await vault.isCode('2580'), isTrue);
      expect(await vault.isCode('0000'), isFalse);
      expect(await vault.showsAdults(), isTrue);
      await vault.showAdults(shown: false);
      expect(await vault.showsAdults(), isFalse);
    });

    test('says so when the system key fails', () async {
      final vault = SecureParentalVault(_FailingStorage());

      await expectLater(vault.hasCode(), throwsA(isA<VaultUnreadable>()));
      await expectLater(vault.keepCode('1'), throwsA(isA<VaultUnwritable>()));
      await expectLater(
        vault.showAdults(shown: false),
        throwsA(isA<VaultUnwritable>()),
      );
    });
  });

  test('what each profile keeps follows the profile watching', () async {
    final database = ScreenOneDatabase.inMemory();
    addTearDown(database.close);
    final clock = ManualClock(now);
    final container = ProviderContainer.test(
      overrides: [
        localDatabaseProvider.overrideWithValue(AsyncData(database)),
        clockProvider.overrideWithValue(clock),
        appLanguageProvider.overrideWith(_French.new),
      ],
    );
    const source = SourceId('source-1');
    const key = WatchKey(kind: CatalogKind.movie, work: WorkKey('dune|2021'));
    final list = container.read(profileListProvider.notifier);

    await list.makeFirst();
    await (await container.read(watchRepositoryProvider.future)).save(
      source,
      WatchProgress(
        key: key,
        position: const Duration(minutes: 20),
        duration: const Duration(hours: 2),
        finished: false,
        modifiedAt: now,
      ),
    );
    final first = (await container.read(profileListProvider.future)).single;
    expect(first.name, 'Principal');

    await list.add(name: 'Sam', color: 3, kid: KidLimit.none);
    final second = (await container.read(profileListProvider.future))
        .singleWhere((profile) => profile.name == 'Sam');
    clock.advance(const Duration(minutes: 1));
    await list.choose(second.id);
    expect(
      await (await container.read(watchRepositoryProvider.future))
          .latest(source),
      isEmpty,
    );

    clock.advance(const Duration(minutes: 1));
    await list.choose(first.id);
    expect(
      await (await container.read(watchRepositoryProvider.future))
          .latest(source),
      hasLength(1),
    );
  });

  group('the age ratings', () {
    late TitleWorld world;
    late MemoryAgeRatings ratings;

    setUp(() {
      world = TitleWorld();
      ratings = MemoryAgeRatings()
        ..toRate['FR'] = [
          (kind: CatalogKind.movie, id: 11),
          (kind: CatalogKind.series, id: 12),
          (kind: CatalogKind.movie, id: 13),
        ];
    });

    ProviderContainer upkeepWith(MemoryProfiles profiles) =>
        ProviderContainer.test(
          overrides: [
            ...world.overrides,
            ...profiled(profiles: profiles, ratings: ratings),
            ageRatingUpkeepProvider.overrideWith(_QuickUpkeep.new),
          ],
        );

    test('are kept while the device has a child’s profile', () async {
      world.metadata.certifications.addAll({
        (CatalogKind.movie, 11, 'FR'): 'U',
        (CatalogKind.series, 12, 'FR'): '16',
      });
      final container = upkeepWith(MemoryProfiles([camille, leo]));
      final revision = container.read(titleRevisionProvider);

      await container.read(ageRatingUpkeepProvider.notifier).start();

      expect(ratings.ages, {
        (CatalogKind.movie, 11, 'FR'): 0,
        (CatalogKind.series, 12, 'FR'): 16,
        (CatalogKind.movie, 13, 'FR'): null,
      });
      expect(container.read(titleRevisionProvider), greaterThan(revision));
    });

    test('are not asked without a child’s profile', () async {
      final container = upkeepWith(MemoryProfiles([camille]));

      await container.read(ageRatingUpkeepProvider.notifier).start();

      expect(world.metadata.certificationsAsked, isEmpty);
      expect(ratings.ages, isEmpty);
    });

    test('keep a title gone from the metadata source as unknown', () async {
      world.metadata.certificationFailure = const MetadataFailure.notFound();
      final container = upkeepWith(MemoryProfiles([leo]));

      await container.read(ageRatingUpkeepProvider.notifier).start();

      expect(ratings.ages.values, [null, null, null]);
    });

    for (final failure in [
      const MetadataFailure.tooManyRequests(),
      const MetadataFailure.unreachable(),
    ]) {
      test('wait when the metadata source fails: $failure', () async {
        world.metadata.certificationFailure = failure;
        final container = upkeepWith(MemoryProfiles([leo]));

        await container.read(ageRatingUpkeepProvider.notifier).start();

        expect(world.metadata.certificationsAsked, hasLength(1));
        expect(ratings.ages, isEmpty);
        expect(container.read(ageRatingUpkeepProvider), isFalse);
      });
    }
  });
}

/// The upkeep of the ratings, without its pauses.
final class _QuickUpkeep extends AgeRatingUpkeep {
  @override
  Future<void> wait(Duration duration) async {}
}

/// The app in French.
final class _French extends AppLanguage {
  @override
  Locale? build() => const Locale('fr');
}

/// A secure storage whose system key fails.
final class _FailingStorage extends Fake implements FlutterSecureStorage {
  static final _failure = PlatformException(code: 'Exception');

  @override
  Future<String?> read({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) => Future.error(_failure);

  @override
  Future<void> write({
    required String key,
    required String? value,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) => Future.error(_failure);

  @override
  Future<void> delete({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) => Future.error(_failure);
}
