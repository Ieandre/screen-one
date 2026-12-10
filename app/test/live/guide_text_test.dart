import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/live/state/guide_grid.dart';
import 'package:screen_one/live/state/guide_lists.dart';
import 'package:screen_one/live/state/live_list.dart';
import 'package:screen_one/live/ui/guide_text.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';
import 'package:screen_one_sorting/screen_one_sorting.dart';

const _france2 = SortedChannel(
  name: 'France 2',
  country: 'FR',
  genre: ChannelGenre.general,
  versions: [ChannelVersion(streamId: 21, quality: ChannelQuality.hd)],
  guideIds: ['France2.fr'],
);

DateTime _at(int hour, [int minute = 0, int day = 10]) =>
    DateTime(2026, 12, day, hour, minute);

GuideTimeSlot _slot(GuideProgram program, DateTime end) => (
  start: program.start,
  end: end,
  kind: GuideSlotKind.program,
  program: (program: program, end: end),
);

void main() {
  final en = lookupAppLocalizations(const Locale('en'));
  final fr = lookupAppLocalizations(const Locale('fr'));
  final now = _at(21, 47);
  final rugby = GuideProgram(
    channelId: 'France2.fr',
    start: _at(21, 10),
    end: _at(22, 45),
    title: 'Rugby',
    subtitle: 'Toulouse – La Rochelle',
    description: 'Top 14, 12e journée.',
    rating: '-10',
    isNew: true,
  );

  setUpAll(initializeDateFormatting);

  test('says the day', () {
    expect(fr.dayOf(_at(21)), 'Jeudi 10 décembre');
    expect(en.dayOf(_at(21)), 'Thursday, December 10');
  });

  test('says the programme on air, how long it lasts and what is left', () {
    final hero = fr.heroOf(
      (channel: _france2, number: 2),
      _slot(rugby, _at(22, 45)),
      now: now,
      home: 'FR',
    );

    expect(hero.state, 'En direct');
    expect(hero.live, isTrue);
    expect(hero.stateMuted, isFalse);
    expect(hero.time, '21:10 – 22:45 · 1 h 35');
    expect(hero.title, 'Rugby');
    expect(hero.meta, 'Toulouse – La Rochelle');
    expect(hero.badges, ['-10', 'Inédit']);
    expect(hero.overview, 'Top 14, 12e journée.');
    expect(hero.progress, closeTo(37 / 95, 0.001));
    expect(hero.remaining, 'Il reste 58 min');
  });

  test('says when a programme starts, or that it is over', () {
    String state(DateTime start, DateTime end) => fr
        .heroOf(
          (channel: _france2, number: null),
          _slot(
            GuideProgram(
              channelId: 'France2.fr',
              start: start,
              end: end,
              title: 'Film',
              categories: const ['Film'],
              year: 1998,
            ),
            end,
          ),
          now: now,
          home: 'FR',
        )
        .state;

    expect(state(_at(22, 45), _at(23)), 'À 22:45');
    expect(state(_at(0, 30, 11), _at(1, 30, 11)), 'Cette nuit');
    expect(state(_at(7, 0, 11), _at(8, 0, 11)), 'Demain');
    expect(state(_at(20), _at(21)), 'Terminé');
    final past = fr.heroOf(
      (channel: _france2, number: null),
      _slot(
        GuideProgram(
          channelId: 'France2.fr',
          start: _at(20),
          end: _at(21),
          title: 'Film',
          categories: const ['Film'],
          year: 1998,
        ),
        _at(21),
      ),
      now: now,
      home: 'FR',
    );
    expect(past.stateMuted, isTrue);
    expect(past.meta, 'Film · 1998');
    expect(past.progress, isNull);
    expect(past.remaining, '');
  });

  test('a programme around the clock has no progress', () {
    final hero = fr.heroOf(
      (channel: _france2, number: null),
      _slot(
        GuideProgram(channelId: 'France2.fr', start: _at(6), title: 'Clips'),
        _at(6, 0, 11),
      ),
      now: now,
      home: 'FR',
    );
    expect(hero.time, 'En continu, 24 h/24');
    expect(hero.progress, isNull);
  });

  test('without a guide, names the channel and where it is', () {
    const novo = SortedChannel(
      name: 'Novo19',
      country: 'BE',
      genre: ChannelGenre.general,
      versions: [ChannelVersion(streamId: 1, quality: ChannelQuality.hd)],
    );
    final hero = fr.heroOf(
      (channel: novo, number: null),
      (
        start: _at(20),
        end: _at(23),
        kind: GuideSlotKind.noGuide,
        program: null,
      ),
      now: now,
      home: 'FR',
    );
    expect(hero.state, 'Pas de guide');
    expect(hero.stateMuted, isTrue);
    expect(hero.title, 'Novo19');
    expect(hero.titleMuted, isTrue);
    expect(hero.meta, 'Généralistes · Belgique');
    expect(
      fr.channelInfoOf((channel: novo, number: 4), 'FR'),
      'n° 4 · Belgique',
    );
    expect(fr.channelInfoOf((channel: _france2, number: null), 'FR'), '');
  });

  test('an event channel says its match, or that it shows nothing', () {
    final match = SortedChannel(
      name: 'Ligue 1+ 2',
      country: 'FR',
      genre: ChannelGenre.events,
      versions: const [ChannelVersion(streamId: 2, quality: ChannelQuality.hd)],
      event: ChannelEvent(
        title: 'Lens – Lille',
        competition: 'Ligue 1',
        start: _at(22),
        end: _at(23, 55),
      ),
    );
    final live = (channel: match, number: null);
    final before = fr.heroOf(
      live,
      (
        start: _at(20),
        end: _at(22),
        kind: GuideSlotKind.notStarted,
        program: null,
      ),
      now: now,
      home: 'FR',
    );
    expect(before.state, 'Pas encore commencé');
    expect(before.overview, 'Le canal s’allumera à 22:00 pour Lens – Lille.');

    final during = fr.heroOf(
      live,
      (
        start: _at(22),
        end: _at(23, 55),
        kind: GuideSlotKind.event,
        program: null,
      ),
      now: now,
      home: 'FR',
    );
    expect(during.state, 'À 22:00');
    expect(during.title, 'Lens – Lille');
    expect(during.meta, 'Ligue 1');

    final after = fr.heroOf(
      live,
      (
        start: _at(23, 55),
        end: _at(9, 30, 11),
        kind: GuideSlotKind.noEvent,
        program: null,
      ),
      now: now,
      home: 'FR',
    );
    expect(after.state, 'Pas d’événement');
    expect(after.overview, 'Rien d’annoncé ce soir.');

    final cell = fr.cellOf(
      match,
      (
        start: _at(22),
        end: _at(23, 55),
        kind: GuideSlotKind.event,
        program: null,
      ),
      gridStart: _at(20),
      now: now,
    );
    expect(cell.title, 'Lens – Lille');
    expect(cell.time, '22:00 – 23:55');
    expect(cell.start, 120);
    expect(cell.end, 235);
    expect(cell.missing, isFalse);
  });

  test('lays the cells along the grid, live, past or to come', () {
    final live = fr.cellOf(
      _france2,
      _slot(rugby, _at(22, 45)),
      gridStart: _at(20),
      now: now,
    );
    expect(live.start, 70);
    expect(live.end, 165);
    expect(live.title, 'Rugby');
    expect(live.time, '21:10 – 22:45');
    expect(live.live, isTrue);
    expect(live.past, isFalse);
    expect(live.progress, closeTo(37 / 95, 0.001));

    final gap = fr.cellOf(
      _france2,
      (
        start: _at(20),
        end: _at(21, 10),
        kind: GuideSlotKind.noGuide,
        program: null,
      ),
      gridStart: _at(20),
      now: now,
    );
    expect(gap.title, 'Programme non communiqué');
    expect(gap.time, '');
    expect(gap.missing, isTrue);
    expect(gap.live, isFalse);
    expect(gap.past, isFalse);
  });

  test('names the pills, and what the lists hold when empty', () {
    const bein = ChannelSubgroup.brand('beIN SPORTS');
    final sports = (
      genre: ChannelGenre.sports,
      lists: [
        (list: const GenreList(ChannelGenre.sports), count: 3),
        (list: const GenreList.subgroup(ChannelGenre.sports, bein), count: 2),
        (list: const GenreList.others(ChannelGenre.sports), count: 1),
      ],
    );
    final top = ListPill(
      const GenreList(ChannelGenre.sports),
      3,
      genre: sports,
    );

    expect(fr.pillName(top, const MineList()), 'Sport');
    expect(
      fr.pillName(top, const GenreList.subgroup(ChannelGenre.sports, bein)),
      'Sport · beIN SPORTS',
    );
    expect(
      fr.pillName(top, const GenreList.others(ChannelGenre.sports)),
      'Sport · Autres',
    );
    expect(
      fr.pillName(const ListPill(RecentList(), 2), const MineList()),
      'Récentes',
    );
    expect(
      fr.pillName(
        const ListPill(GenreList(ChannelGenre.sports), 3),
        const MineList(),
      ),
      'Tout',
    );
    expect(
      fr.pillName(
        const ListPill(GenreList(ChannelGenre.events), 3),
        const MineList(),
      ),
      'Ce soir',
    );
    expect(
      fr.pillName(
        const ListPill(GenreList.subgroup(ChannelGenre.sports, bein), 2),
        const MineList(),
      ),
      'beIN SPORTS',
    );
    expect(
      fr.pillName(
        const ListPill(GenreList.others(ChannelGenre.sports), 1),
        const MineList(),
      ),
      'Autres',
    );

    expect(fr.emptyOf(const MineList()), startsWith('Mes chaînes est vide.'));
    expect(fr.emptyOf(const RecentList()), 'Aucune chaîne regardée récemment.');
    expect(
      fr.emptyOf(const GenreList(ChannelGenre.events)),
      'Aucun événement annoncé ce soir.',
    );
    expect(
      fr.emptyOf(const GenreList(ChannelGenre.news)),
      'Aucune chaîne ici pour les pays choisis.',
    );
    expect(en.guideChannels(0), 'No channels');
    expect(fr.guideChannels(31), '31 chaînes');
  });

  test('says the countries shown, and the rows of the panels', () {
    Map<String, Object> fields(PickRow row) => {
      'label': row.label,
      'sub': row.sub,
      'ticked': row.ticked,
      'actions': row.actions,
    };

    expect(fr.countriesValueOf([]), '');
    expect(fr.countriesValueOf(['FR']), 'France');
    expect(fr.countriesValueOf(['FR', 'INT']), 'France, International');
    expect(fr.countriesValueOf(['FR', 'INT', 'BE']), 'France +2');
    expect(fr.countryNamesOf(['FR', 'BR']), 'France, Brésil');

    const country = (
      code: 'US',
      continent: Continent.americas,
      channels: 6110,
      shown: false,
      visited: false,
    );
    expect(fields(fr.countryRowOf(country)), {
      'label': 'États-Unis',
      'sub': 'Amériques · ${fr.guideCountryChannels(6110)}',
      'ticked': false,
      'actions': ['Parcourir', 'Toujours afficher'],
    });
    expect(fr.guideCountryChannels(6110), matches(r'^6\D110 chaînes$'));
    expect(en.countryRowOf(country).sub, 'Americas · 6,110 channels');
    expect(
      fields(
        fr.countryRowOf((
          code: 'ZZ',
          continent: null,
          channels: 1,
          shown: false,
          visited: true,
        )),
      ),
      {
        'label': 'ZZ',
        'sub': 'En visite',
        'ticked': false,
        'actions': ['Terminer la visite', 'Toujours afficher'],
      },
    );
    expect(
      fields(
        fr.countryRowOf((
          code: 'FR',
          continent: Continent.europe,
          channels: 919,
          shown: true,
          visited: false,
        )),
      ),
      {
        'label': 'France',
        'sub': 'Affiché',
        'ticked': true,
        'actions': ['Ne plus afficher'],
      },
    );
    expect(
      fields(
        fr.categoryRowOf((
          id: '1',
          name: 'EU | FRANCE GENERALE',
          channels: 46,
          entries: 105,
        ), current: true),
      ),
      {
        'label': 'EU | FRANCE GENERALE',
        'sub': '46 chaînes · 105 entrées',
        'ticked': true,
        'actions': <String>[],
      },
    );
    expect(
      en.categoryRowOf((
        id: '1',
        name: 'VIP',
        channels: 1,
        entries: 1,
      ), current: false).sub,
      '1 channel · 1 entry',
    );
    expect(fr.continentName('international'), 'International');
    expect(fr.guideCountriesCount(112), '112 pays et régions');
    expect(
      fr.guideCategoriesCount(33, 'France, International'),
      '33 listes pour France, International',
    );
  });
}
