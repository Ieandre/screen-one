import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_database/src/catalog/rows.dart';
import 'package:screen_one_database/src/database.dart';

/// Rows written at once, in one batch.
const _chunkSize = 2000;

/// The sorted channels stored in a [ScreenOneDatabase].
final class ChannelStore implements ChannelRepository {
  /// Creates the store of the sorted channels held in a database.
  const new(this._database);

  final ScreenOneDatabase _database;

  $SortedChannelsTable get _channels => _database.sortedChannels;

  /// Replaces the sorted channels of [source] with [channels], sorted at
  /// [at], and keeps what the sorting did: [figures], and [examples] whose
  /// channels are among [channels].
  ///
  /// In one transaction: until it ends, the app reads the channels sorted
  /// before. Heavy for a large list: run it away from the interface.
  Future<void> replace(
    SourceId source,
    List<SortedChannel> channels, {
    required SortingFigures figures,
    required DateTime at,
    List<SortingExample> examples = const [],
  }) async {
    await _database.customStatement(
      'INSERT OR IGNORE INTO sources (source_id) VALUES (?)',
      [source.value],
    );
    final key = (await _database.sourceKey(source))!;
    await _database.transaction(() async {
      await (_database.delete(
        _channels,
      )..where((c) => c.source.equals(key))).go();
      for (var start = 0; start < channels.length; start += _chunkSize) {
        final chunk = channels.skip(start).take(_chunkSize).toList();
        await _database.batch((batch) {
          batch.insertAll(_channels, [
            for (final (index, channel) in chunk.indexed)
              _row(key, start + index, channel),
          ]);
        });
      }
      await _database
          .into(_database.channelSortings)
          .insertOnConflictUpdate(
            ChannelSortingsCompanion.insert(
              source: Value(key),
              sortedAt: toSeconds(at)!,
              entries: figures.entries,
              categories: figures.categories,
              separators: figures.separators,
              junk: figures.junk,
              typos: figures.typos,
              examples: Value(_examplesJson(channels, examples)),
            ),
          );
    });
  }

  @override
  Future<List<SortingExample>> examples(SourceId source) async {
    final key = await _database.sourceKey(source);
    if (key == null) return const [];
    final row = await (_database.select(
      _database.channelSortings,
    )..where((s) => s.source.equals(key))).getSingleOrNull();
    final json = row?.examples;
    if (json == null) return const [];
    final examples = [
      for (final example in jsonDecode(json) as List<Object?>)
        if (example case {
          'kind': final String kind,
          'entries': final List<Object?> entries,
          'channels': final List<Object?> positions,
        })
          if (SortingExampleKind.values.asNameMap()[kind] case final kind?)
            (
              kind: kind,
              entries: <ExampleEntry>[
                for (final entry in entries)
                  if (entry case [
                    final String category,
                    final String name,
                    final bool dropped,
                  ])
                    (category: category, name: name, dropped: dropped),
              ],
              positions: positions.whereType<int>().toList(),
            ),
    ];
    final wanted = {for (final example in examples) ...example.positions};
    final rows = wanted.isEmpty
        ? const <SortedChannelRow>[]
        : await (_database.select(_channels)
                ..where((c) => c.source.equals(key) & c.position.isIn(wanted)))
              .get();
    final channels = {for (final row in rows) row.position: _channel(row)};
    return [
      for (final example in examples)
        SortingExample(
          kind: example.kind,
          entries: example.entries,
          channels: [
            for (final position in example.positions) ?channels[position],
          ],
        ),
    ];
  }

  @override
  Future<int> countMatches(
    SourceId source, {
    required DateTime from,
    required DateTime to,
  }) async {
    final key = await _database.sourceKey(source);
    if (key == null) return 0;
    final count = _channels.position.count();
    final row =
        await (_database.selectOnly(_channels)
              ..addColumns([count])
              ..where(
                _channels.source.equals(key) &
                    _channels.eventStart.isBiggerOrEqualValue(
                      toSeconds(from)!,
                    ) &
                    _channels.eventStart.isSmallerThanValue(toSeconds(to)!),
              ))
            .getSingle();
    // Typed: else `read` would take the type of the future returned.
    return row.read<int>(count)!;
  }

  /// [examples] in JSON, their channels by their position in [channels].
  static String _examplesJson(
    List<SortedChannel> channels,
    List<SortingExample> examples,
  ) {
    final positions = Map<SortedChannel, int>.identity();
    for (final (position, channel) in channels.indexed) {
      positions[channel] = position;
    }
    return jsonEncode([
      for (final example in examples)
        {
          'kind': example.kind.name,
          'entries': [
            for (final entry in example.entries)
              [entry.category, entry.name, entry.dropped],
          ],
          'channels': [
            for (final channel in example.channels) ?positions[channel],
          ],
        },
    ]);
  }

  @override
  Future<List<SortedChannel>> channels(
    SourceId source, {
    int offset = 0,
    int limit = 100,
  }) async {
    final key = await _database.sourceKey(source);
    if (key == null) return const [];
    final rows =
        await (_database.select(_channels)
              ..where((c) => c.source.equals(key))
              ..orderBy([(c) => OrderingTerm.asc(c.position)])
              ..limit(limit, offset: offset))
            .get();
    return [for (final row in rows) _channel(row)];
  }

  @override
  Future<List<SortedChannel>> numberedChannels(
    SourceId source,
    String country,
  ) async {
    final key = await _database.sourceKey(source);
    if (key == null) return const [];
    final rows =
        await (_database.select(_channels)
              ..where(
                (c) =>
                    c.source.equals(key) &
                    c.country.equals(country) &
                    c.countryNumber.isNotNull() &
                    c.caribbeanFeed.equals(false),
              )
              ..orderBy([
                (c) => OrderingTerm.asc(c.countryNumber),
                (c) => OrderingTerm.asc(c.position),
              ]))
            .get();
    final numbered = <int, SortedChannel>{};
    for (final row in rows) {
      numbered.putIfAbsent(row.countryNumber!, () => _channel(row));
    }
    return [...numbered.values];
  }

  @override
  Future<List<SortedChannel>> channelsNamed(
    SourceId source, {
    required String country,
    required List<String> names,
  }) async {
    final key = await _database.sourceKey(source);
    if (key == null || names.isEmpty) return const [];
    final rows =
        await (_database.select(_channels)
              ..where(
                (c) =>
                    c.source.equals(key) &
                    c.country.equals(country) &
                    c.name.isIn(names) &
                    c.caribbeanFeed.equals(false),
              )
              ..orderBy([(c) => OrderingTerm.asc(c.position)]))
            .get();
    final named = <String, SortedChannel>{};
    for (final row in rows) {
      named.putIfAbsent(row.name, () => _channel(row));
    }
    return [for (final name in names) ?named[name]];
  }

  @override
  Future<Map<String, SortedChannel>> channelsWithKeys(
    SourceId source,
    Iterable<String> keys,
  ) async {
    final wanted = keys.toSet();
    final key = await _database.sourceKey(source);
    if (key == null || wanted.isEmpty) return const {};
    // A key is the country, then the name, then `caribbean` for a feed of
    // the West Indies: the rows are found by country and name, then kept
    // by their whole key.
    final countries = <String>{};
    final names = <String>{};
    for (final channel in wanted) {
      final slash = channel.indexOf('/');
      if (slash < 0) continue;
      countries.add(channel.substring(0, slash));
      final name = channel.substring(slash + 1);
      names.add(name);
      if (name.endsWith(_caribbeanSuffix)) {
        names.add(name.substring(0, name.length - _caribbeanSuffix.length));
      }
    }
    final found = <String, SortedChannel>{};
    final nameList = names.toList();
    for (var start = 0; start < nameList.length; start += _namesAtOnce) {
      final rows =
          await (_database.select(_channels)
                ..where(
                  (c) =>
                      c.source.equals(key) &
                      c.country.isIn(countries) &
                      c.name.isIn(nameList.skip(start).take(_namesAtOnce)),
                )
                ..orderBy([(c) => OrderingTerm.asc(c.position)]))
              .get();
      for (final row in rows) {
        final channel = _channel(row);
        if (wanted.contains(channel.key)) {
          found.putIfAbsent(channel.key, () => channel);
        }
      }
    }
    return found;
  }

  @override
  Future<List<SortedChannel>> channelsOfGenre(
    SourceId source,
    ChannelGenre genre, {
    required Set<String> countries,
  }) async {
    final key = await _database.sourceKey(source);
    if (key == null || countries.isEmpty) return const [];
    final rows =
        await (_database.select(_channels)
              ..where(
                (c) =>
                    c.source.equals(key) &
                    c.genre.equals(genre.name) &
                    c.country.isIn(countries),
              )
              ..orderBy([(c) => OrderingTerm.asc(c.position)]))
            .get();
    return [for (final row in rows) _channel(row)];
  }

  @override
  Future<List<ProviderCategory>> providerCategories(
    SourceId source, {
    required Set<String> countries,
    bool adults = false,
  }) async {
    final key = await _database.sourceKey(source);
    if (key == null || countries.isEmpty) return const [];
    final held =
        await (_database.selectOnly(_channels)
              ..addColumns([_channels.categoryIds])
              ..where(_shownIn(key, countries, adults: adults)))
            .get();
    final channels = <String, int>{};
    for (final row in held) {
      for (final id in _lines(row.read(_channels.categoryIds)!)) {
        channels.update(id, (count) => count + 1, ifAbsent: () => 1);
      }
    }
    if (channels.isEmpty) return const [];
    final table = _database.categories;
    final categories =
        await (_database.select(table)
              ..where((c) => c.source.equals(key))
              ..where((c) => c.kind.equalsValue(CatalogKind.live))
              ..orderBy([(c) => OrderingTerm.asc(c.position)]))
            .get();
    return [
      for (final category in categories)
        if (channels[category.categoryId] case final count?)
          (
            id: category.categoryId,
            name: category.name,
            channels: count,
            entries: category.itemCount,
          ),
    ];
  }

  @override
  Future<List<SortedChannel>> channelsOfCategory(
    SourceId source,
    String categoryId, {
    required Set<String> countries,
    bool adults = false,
  }) async {
    final key = await _database.sourceKey(source);
    if (key == null || countries.isEmpty) return const [];
    // The categories of a channel are held one per line: the category is
    // a whole line of them.
    final lines =
        const Constant(_newLine) +
        _channels.categoryIds +
        const Constant(_newLine);
    final escaped = categoryId.replaceAllMapped(
      _likeSpecial,
      (match) => '$_likeEscape${match[0]}',
    );
    final rows =
        await (_database.select(_channels)
              ..where((c) => _shownIn(key, countries, adults: adults))
              ..where(
                (c) => lines.like(
                  '%$_newLine$escaped$_newLine%',
                  escapeChar: _likeEscape,
                ),
              )
              ..orderBy([(c) => OrderingTerm.asc(c.position)]))
            .get();
    return [for (final row in rows) _channel(row)];
  }

  /// The channels of [countries] of the source whose key is [key], adult
  /// channels left out, unless [adults].
  Expression<bool> _shownIn(
    int key,
    Set<String> countries, {
    required bool adults,
  }) {
    final shown =
        _channels.source.equals(key) & _channels.country.isIn(countries);
    return adults
        ? shown
        : shown & _channels.genre.equals(ChannelGenre.adult.name).not();
  }

  static const _newLine = '\n';
  static const _likeEscape = '!';
  static final _likeSpecial = RegExp('[%_!]');

  static const _caribbeanSuffix = '/caribbean';

  /// Names asked for in one query, well under the limit of SQLite.
  static const _namesAtOnce = 500;

  @override
  Future<Map<String, int>> countries(SourceId source) async {
    final key = await _database.sourceKey(source);
    if (key == null) return const {};
    final count = _channels.position.count();
    final rows =
        await (_database.selectOnly(_channels)
              ..addColumns([_channels.country, count])
              ..where(_channels.source.equals(key))
              ..where(_channels.genre.equals(ChannelGenre.adult.name).not())
              ..groupBy([_channels.country]))
            .get();
    return {
      for (final row in rows) row.read(_channels.country)!: row.read(count)!,
    };
  }

  @override
  Future<Map<ChannelGenre, int>> genres(
    SourceId source, {
    Set<String>? countries,
  }) async {
    final key = await _database.sourceKey(source);
    if (key == null) return const {};
    final count = _channels.position.count();
    final query = _database.selectOnly(_channels)
      ..addColumns([_channels.genre, count])
      ..where(_channels.source.equals(key))
      ..groupBy([_channels.genre]);
    if (countries != null) query.where(_channels.country.isIn(countries));
    final rows = await query.get();
    return {
      for (final row in rows)
        ?ChannelGenre.values.asNameMap()[row.read(_channels.genre)]: row.read(
          count,
        )!,
    };
  }

  @override
  Future<({DateTime sortedAt, SortingFigures figures})?> lastSorting(
    SourceId source,
  ) async {
    final key = await _database.sourceKey(source);
    if (key == null) return null;
    final row = await (_database.select(
      _database.channelSortings,
    )..where((s) => s.source.equals(key))).getSingleOrNull();
    if (row == null) return null;
    return (
      sortedAt: fromSeconds(row.sortedAt)!,
      figures: (
        entries: row.entries,
        categories: row.categories,
        separators: row.separators,
        junk: row.junk,
        typos: row.typos,
      ),
    );
  }

  static SortedChannelsCompanion _row(
    int source,
    int position,
    SortedChannel channel,
  ) => SortedChannelsCompanion.insert(
    source: source,
    position: position,
    name: channel.name,
    country: channel.country,
    genre: channel.genre.name,
    brand: Value(switch (channel.subgroup) {
      BrandSubgroup(:final name) => name,
      _ => null,
    }),
    subgroup: Value(switch (channel.subgroup) {
      NamedSubgroup(:final name) => name.name,
      _ => null,
    }),
    versions: [
      for (final version in channel.versions)
        [
          version.streamId,
          version.quality.name,
          if (version.backup) _backup,
        ].join(' '),
    ].join('\n'),
    categoryIds: channel.categoryIds.join('\n'),
    guideIds: channel.guideIds.join('\n'),
    countryNumber: Value(channel.countryNumber),
    providerNumber: Value(channel.providerNumber),
    logo: Value(channel.logo?.toString()),
    eventTitle: Value(channel.event?.title),
    eventCompetition: Value(channel.event?.competition),
    eventStart: Value(toSeconds(channel.event?.start)),
    eventEnd: Value(toSeconds(channel.event?.end)),
    caribbeanFeed: channel.caribbeanFeed,
  );

  static SortedChannel _channel(SortedChannelRow row) {
    final brand = row.brand;
    final subgroup = SubgroupName.values.asNameMap()[row.subgroup];
    final eventTitle = row.eventTitle;
    return SortedChannel(
      name: row.name,
      country: row.country,
      genre: ChannelGenre.values.asNameMap()[row.genre] ?? ChannelGenre.other,
      versions: [
        for (final line in _lines(row.versions))
          if (line.split(' ') case [final id, final quality, ...final rest]
              when int.tryParse(id) != null)
            ChannelVersion(
              streamId: int.parse(id),
              quality:
                  ChannelQuality.values.asNameMap()[quality] ??
                  ChannelQuality.unknown,
              backup: rest.contains(_backup),
            ),
      ],
      subgroup: brand != null
          ? ChannelSubgroup.brand(brand)
          : subgroup != null
          ? ChannelSubgroup.named(subgroup)
          : null,
      categoryIds: _lines(row.categoryIds),
      guideIds: _lines(row.guideIds),
      countryNumber: row.countryNumber,
      providerNumber: row.providerNumber,
      logo: row.logo == null ? null : Uri.tryParse(row.logo!),
      event: eventTitle == null
          ? null
          : ChannelEvent(
              title: eventTitle,
              competition: row.eventCompetition,
              start: fromSeconds(row.eventStart),
              end: fromSeconds(row.eventEnd),
            ),
      caribbeanFeed: row.caribbeanFeed,
    );
  }

  static List<String> _lines(String text) =>
      text.isEmpty ? const [] : text.split('\n');

  static const _backup = 'backup';
}
