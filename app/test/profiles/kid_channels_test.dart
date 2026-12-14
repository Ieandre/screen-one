import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/live/state/guide_lists.dart';
import 'package:screen_one/live/state/live_channels.dart';
import 'package:screen_one/live/state/live_list.dart';
import 'package:screen_one/subscriptions/state/subscription_vault.dart';
import 'package:screen_one_core/screen_one_core.dart';

import '../support/kept.dart';
import '../support/profiles.dart';
import '../support/settings.dart';
import '../support/sorting.dart';

SortedChannel _channel(String name, ChannelGenre genre) => SortedChannel(
  name: name,
  country: 'FR',
  genre: genre,
  versions: const [ChannelVersion(streamId: 1, quality: ChannelQuality.hd)],
  categoryIds: const ['1'],
);

void main() {
  final now = DateTime.utc(2026, 12, 10, 20);

  ProviderContainer containerFor(Profile profile, {bool adults = false}) {
    final container = ProviderContainer.test(
      overrides: [
        ...settingsOverrides(),
        ...profiled(
          profiles: MemoryProfiles([profile]),
          vault: MemoryParentalVault(code: '1234', adults: adults),
        ),
        subscriptionVaultProvider.overrideWithValue(
          MemoryVault([aSubscription]),
        ),
        ...sorted(
          SortedSource(
            sortedChannels: [
              _channel('TF1', ChannelGenre.general),
              _channel('Gulli', ChannelGenre.kids),
              _channel('Adult', ChannelGenre.adult),
            ],
            categoryNames: {'1': 'FR | GENERAL'},
          ),
        ),
        myChannelsRepositoryProvider.overrideWith((ref) => MemoryMyChannels()),
        clockProvider.overrideWithValue(ManualClock(now)),
      ],
    );
    return container;
  }

  Future<List<ChannelGenre>> genresOf(ProviderContainer container) async => [
    for (final (:genre, lists: _) in await container.read(
      guideGenresProvider.future,
    ))
      genre,
  ];

  Future<List<String>> channelsOf(
    ProviderContainer container,
    LiveList list,
  ) async => [
    for (final channel in await container.read(
      liveChannelsProvider(list).future,
    ))
      channel.channel.name,
  ];

  const providerList = ProviderList('1', 'FR | GENERAL');

  test('a child’s profile up to 10 sees only the channels for children, '
      'without the provider’s lists', () async {
    final child = containerFor(leo, adults: true);

    expect(await genresOf(child), [ChannelGenre.kids]);
    expect(await child.read(providerCategoriesProvider.future), isEmpty);
    expect(
      await channelsOf(child, const GenreList(ChannelGenre.general)),
      isEmpty,
    );
    expect(await channelsOf(child, const GenreList(ChannelGenre.kids)), [
      'Gulli',
    ]);
  });

  test('a child’s profile up to 12 sees all but the adult channels, even '
      'shown', () async {
    final child = containerFor(
      leo.copyWith(kid: KidLimit.upTo12),
      adults: true,
    );

    expect(await genresOf(child), isNot(contains(ChannelGenre.adult)));
    expect(await channelsOf(child, providerList), ['TF1', 'Gulli']);
  });

  test('the adult channels show once the parental code shows them', () async {
    final hidden = containerFor(camille);
    final shown = containerFor(camille, adults: true);

    expect(await genresOf(hidden), isNot(contains(ChannelGenre.adult)));
    expect(await channelsOf(hidden, providerList), ['TF1', 'Gulli']);
    expect(await genresOf(shown), contains(ChannelGenre.adult));
    expect(await channelsOf(shown, providerList), ['TF1', 'Gulli', 'Adult']);
    expect(await channelsOf(shown, const GenreList(ChannelGenre.adult)), [
      'Adult',
    ]);
  });
}
