import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/live/state/guide_focus.dart';
import 'package:screen_one/live/state/guide_lists.dart';
import 'package:screen_one/live/state/live_channels.dart';
import 'package:screen_one/live/state/live_list.dart';
import 'package:screen_one/subscriptions/state/subscription_vault.dart';
import 'package:screen_one_core/screen_one_core.dart';

import '../support/kept.dart';
import '../support/live.dart';
import '../support/profiles.dart';
import '../support/settings.dart';
import '../support/sorting.dart';

SortedChannel _channel(
  String name,
  String country,
  ChannelGenre genre, {
  List<String> categoryIds = const [],
  String? brand,
}) => SortedChannel(
  name: name,
  country: country,
  genre: genre,
  versions: const [ChannelVersion(streamId: 1, quality: ChannelQuality.hd)],
  categoryIds: categoryIds,
  subgroup: brand == null ? null : ChannelSubgroup.brand(brand),
);

final SortedChannel _france2 = _channel(
  'France 2',
  'FR',
  ChannelGenre.general,
  categoryIds: ['10'],
);
final SortedChannel _bein = _channel(
  'beIN SPORTS 1',
  'FR',
  ChannelGenre.sports,
  brand: 'beIN SPORTS',
);
final SortedChannel _laUne = _channel(
  'La Une',
  'BE',
  ChannelGenre.general,
  categoryIds: ['20'],
);
final SortedChannel _globo = _channel(
  'Globo',
  'BR',
  ChannelGenre.general,
  categoryIds: ['30'],
);
final SortedChannel _sportv = _channel(
  'SporTV',
  'BR',
  ChannelGenre.sports,
  categoryIds: ['30'],
  brand: 'SporTV',
);

const _brazil = ProviderList('30', 'AM | BRAZIL');
const _belgium = ProviderList('20', 'EU | BELGIQUE');

void main() {
  late MemoryCountryChoices choices;
  late ProviderContainer container;

  GuideFocus focus() => container.read(guideNavigatorProvider);
  GuideNavigator navigator() => container.read(guideNavigatorProvider.notifier);
  Future<List<String>> names(LiveList list) async => [
    for (final (:channel, number: _) in await container.read(
      liveChannelsProvider(list).future,
    ))
      channel.name,
  ];

  setUp(() {
    choices = MemoryCountryChoices();
    container = ProviderContainer(
      overrides: [
        ...settingsOverrides(),
        ...profiled(),
        subscriptionVaultProvider.overrideWithValue(
          MemoryVault([aSubscription]),
        ),
        ...sorted(
          SortedSource(
            sortedChannels: [tf1, _france2, _bein, _laUne, _globo, _sportv],
            countryCounts: {'FR': 3, 'BE': 1, 'BR': 2},
            categoryNames: {
              '10': 'EU | FRANCE',
              '20': 'EU | BELGIQUE',
              '30': 'AM | BRAZIL',
            },
          ),
          countries: choices,
        ),
        myChannelsRepositoryProvider.overrideWith((ref) => MemoryMyChannels()),
        recentChannelsRepositoryProvider.overrideWith(
          (ref) => MemoryRecentChannels(),
        ),
        clockProvider.overrideWithValue(
          ManualClock(DateTime(2026, 12, 10, 21, 47)),
        ),
      ],
    );
  });
  tearDown(() => container.dispose());

  test('the countries shown come in the order of the first sorting', () async {
    choices.kept[aSubscription.id] = {'BR', 'FR', 'XX'};

    expect(await container.read(shownCountriesProvider.future), ['FR', 'BR']);
    expect(await container.read(liveCountryCountsProvider.future), {
      'FR': 3,
      'BE': 1,
      'BR': 2,
    });
  });

  test('a visit browses one country, and keeps the countries shown', () async {
    await navigator().visit('BR');

    expect(container.read(countryVisitProvider), 'BR');
    expect(await container.read(browsedCountriesProvider.future), {'BR'});
    expect(await container.read(liveCountriesProvider.future), {'FR', 'INT'});
    expect(focus().list, const GenreList(ChannelGenre.general));
    expect(focus().zone, GuideZone.pills);
    // The search, the visit, « Mes chaînes », « Récentes », then the first
    // genre.
    expect(focus().pill, 4);
    expect(await names(const GenreList(ChannelGenre.general)), ['Globo']);
    expect(await container.read(providerCategoriesProvider.future), [
      (id: '30', name: 'AM | BRAZIL', channels: 2, entries: 4),
    ]);
    expect(await names(_brazil), ['Globo', 'SporTV']);
  });

  test('a visit of a country with no genre shows « Mes chaînes »', () async {
    await navigator().visit('XX');

    expect(focus().list, const MineList());
    expect(focus().pill, 2);
  });

  test('ending a visit keeps the whole genre of a part of one', () async {
    await navigator().visit('BR');
    navigator().show(
      const GenreList.subgroup(
        ChannelGenre.sports,
        ChannelSubgroup.brand('SporTV'),
      ),
    );

    await navigator().endVisit();

    expect(container.read(countryVisitProvider), isNull);
    expect(focus().list, const GenreList(ChannelGenre.sports));
    expect(focus().zone, GuideZone.pills);
    // The search, « Mes chaînes », « Récentes », Généralistes, then Sport.
    expect(focus().pill, 4);
    expect(await names(const GenreList(ChannelGenre.sports)), [
      'beIN SPORTS 1',
    ]);
  });

  test('ending a visit keeps a list with channels in the countries shown, '
      'else goes to « Mes chaînes »', () async {
    await navigator().visit('BR');
    navigator().show(const GenreList(ChannelGenre.general));
    await navigator().endVisit();
    expect(focus().list, const GenreList(ChannelGenre.general));

    await navigator().visit('BR');
    navigator().show(_brazil);
    await navigator().endVisit();
    expect(focus().list, const MineList());
    expect(focus().pill, 1);
  });

  test(
    'showing the country visited ends the visit, on « Pays et régions »',
    () async {
      await navigator().visit('BR');

      expect(await navigator().showCountry('BR'), isTrue);

      expect(container.read(countryVisitProvider), isNull);
      expect(choices.kept[aSubscription.id], {'FR', 'INT', 'BR'});
      expect(await container.read(shownCountriesProvider.future), ['FR', 'BR']);
      expect(focus().list, const GenreList(ChannelGenre.general));
      final shelf = await _shelfOf(container);
      expect(guidePillsOf(shelf)[focus().pill], isA<CountriesPill>());
      expect(await names(const GenreList(ChannelGenre.general)), [
        'TF1',
        'France 2',
        'Globo',
      ]);
    },
  );

  test('a list left without channels goes to « Mes chaînes »; the last '
      'country stays', () async {
    choices.kept[aSubscription.id] = {'FR', 'BE'};
    navigator().show(_belgium);
    expect(await names(_belgium), ['La Une']);

    expect(await navigator().hideCountry('BE'), isTrue);
    expect(choices.kept[aSubscription.id], {'FR'});
    expect(focus().list, const MineList());

    expect(await navigator().hideCountry('FR'), isFalse);
    expect(choices.kept[aSubscription.id], {'FR'});
  });

  test(
    'a list of the provider shows from its first channel, in the grid',
    () async {
      final shelf = await _shelfOf(container);

      navigator().showCategory((
        id: '10',
        name: 'EU | FRANCE',
        channels: 1,
        entries: 2,
      ), shelf);

      expect(focus().list, const ProviderList('10', 'EU | FRANCE'));
      expect(focus().zone, GuideZone.grid);
      expect(guidePillsOf(shelf)[focus().pill], isA<CategoriesPill>());
      expect(await names(focus().list), ['France 2']);

      navigator().showCategory((
        id: '20',
        name: 'EU | BELGIQUE',
        channels: 0,
        entries: 0,
      ), shelf);
      expect(focus().zone, GuideZone.pills);
    },
  );

  test('without a subscription, the countries cannot change', () async {
    final empty = ProviderContainer(
      overrides: [
        ...settingsOverrides(),
        ...profiled(),
        subscriptionVaultProvider.overrideWithValue(MemoryVault()),
        ...sorted(SortedSource(), countries: choices),
      ],
    );
    addTearDown(empty.dispose);

    expect(
      await empty.read(guideNavigatorProvider.notifier).showCountry('BR'),
      isFalse,
    );
    expect(await empty.read(liveCountryCountsProvider.future), isEmpty);
    expect(await empty.read(providerCategoriesProvider.future), isEmpty);
    expect(choices.kept, isEmpty);
  });
}

/// What the pills of [container] are made of, once read.
Future<GuideShelf> _shelfOf(ProviderContainer container) async => (
  mine: (await container.read(liveChannelsProvider(const MineList()).future))
      .length,
  recent: 0,
  genres: await container.read(guideGenresProvider.future),
  visit: container.read(countryVisitProvider),
  countries: await container.read(shownCountriesProvider.future),
  categories: (await container.read(providerCategoriesProvider.future)).length,
);
