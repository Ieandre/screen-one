import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_database/src/database.dart';
import 'package:screen_one_database/src/works/work_columns.dart';

/// Only the works that have a page of their own; the condition on the table
/// `works`, named `w`.
const hasOwnPage = ' AND w.page IS NULL';

/// The key of the page that shows the work of a row `p` of a personal
/// table, by its columns `source_id`, `kind` and `work`.
const pageOfRow =
    'IFNULL((SELECT l."key" FROM sources s '
    'CROSS JOIN works k ON k.source = s."key" AND k.kind = p.kind '
    'AND k."key" = p.work '
    'CROSS JOIN works l ON l.id = k.page '
    'WHERE s.source_id = p.source_id), p.work)';

/// One page for each title (DECISIONS.md, point 8, « Une fiche par
/// titre »): the provider names a series « Les Soprano » in a list and
/// « The Sopranos » in another, which makes two works. Once both are matched
/// with the same title of the metadata source, one of them, the page, takes
/// the versions and the languages of all, and the others no longer show.
///
/// - Every work keeps its row, its match and what it was alone
///   (`Works.alone`): a match corrected by the user takes it off the page.
/// - Works of the same title key were kept apart on purpose, by their years
///   or their posters: a search, which only knows the title, does not bring
///   them together. One joins, the surest; the others need the identifier
///   the provider gives, or the user.
/// - The page is the work named as the metadata source names the title, so
///   that it is sorted and searched under the name shown.
final class WorkPages {
  /// The pages of the works kept in [_database].
  const new(this._database);

  final ScreenOneDatabase _database;

  /// The work whose page shows [work]: itself, unless it joined another.
  Future<WorkKey> pageOf(
    SourceId source,
    CatalogKind kind,
    WorkKey work,
  ) async => (await entriesOf(source, kind, work)).first;

  /// The works the page of [work] shows, the one that has the page first:
  /// [work] alone, unless it joined others, or left the catalog.
  Future<List<WorkKey>> entriesOf(
    SourceId source,
    CatalogKind kind,
    WorkKey work,
  ) async {
    final rows = await _rowsOf(source, kind, work);
    return rows.isEmpty
        ? [work]
        : [for (final row in rows) WorkKey(row.read<String>('key'))];
  }

  /// The work that holds the version [version], among those the page of
  /// [work] shows; [work] when none does.
  Future<WorkKey> holding(
    SourceId source,
    CatalogKind kind,
    WorkKey work,
    int version,
  ) async {
    for (final row in await _rowsOf(source, kind, work)) {
      final versions = _Entry.of(row).own.versions;
      if (decodeVersions(versions).any((one) => one.id == version)) {
        return WorkKey(row.read<String>('key'));
      }
    }
    return work;
  }

  Future<List<QueryRow>> _rowsOf(
    SourceId source,
    CatalogKind kind,
    WorkKey work,
  ) => _database
      .customSelect(
        'WITH page (id) AS (SELECT IFNULL(k.page, k.id) FROM works k '
        'WHERE k.source = (SELECT "key" FROM sources WHERE source_id = ?) '
        'AND k.kind = ? AND k."key" = ?) '
        'SELECT $_entryColumns FROM works w WHERE w.id = (SELECT id FROM page) '
        'UNION ALL '
        'SELECT $_entryColumns FROM works w '
        'WHERE w.page IS NOT NULL AND w.page = (SELECT id FROM page)',
        variables: [
          Variable(source.value),
          Variable(kind.index),
          Variable(work.value),
        ],
        readsFrom: {_database.works},
      )
      .get();

  /// The match of [work] changed: it leaves the page it was on, and the
  /// works matched with one of [titles], of the metadata source, are
  /// gathered again.
  Future<void> matched(
    SourceId source,
    CatalogKind kind,
    WorkKey work,
    Set<int> titles,
  ) async {
    final rows = await _database
        .customSelect(
          'SELECT $_entryColumns FROM works w '
          'WHERE w.source = (SELECT "key" FROM sources WHERE source_id = ?) '
          'AND w.kind = ? AND w."key" = ?',
          variables: [
            Variable(source.value),
            Variable(kind.index),
            Variable(work.value),
          ],
        )
        .get();
    if (rows.isEmpty) return;
    final entry = _Entry.of(rows.single);
    await _write({entry: _Shown.alone(entry)});
    await _gather(source.value, kind, titles);
  }

  /// Gathers the works of [source] and [kind], or all of them, written
  /// without their pages: after an import, or an update of the app.
  Future<void> gatherAll({SourceId? source, CatalogKind? kind}) async {
    final shared = await _database
        .customSelect(
          'SELECT source_id, kind, metadata_id FROM work_matches '
          'WHERE metadata_id IS NOT NULL'
          '${source == null ? '' : ' AND source_id = ?'}'
          '${kind == null ? '' : ' AND kind = ?'} '
          'GROUP BY source_id, kind, metadata_id HAVING COUNT(*) > 1',
          variables: [
            if (source != null) Variable(source.value),
            if (kind != null) Variable(kind.index),
          ],
        )
        .get();
    final titles = <(String, CatalogKind), Set<int>>{};
    for (final row in shared) {
      (titles[(
                row.read<String>('source_id'),
                CatalogKind.values[row.read<int>('kind')],
              )] ??=
              {})
          .add(row.read<int>('metadata_id'));
    }
    for (final MapEntry(key: (source, kind), value: ids) in titles.entries) {
      await _gather(source, kind, ids);
    }
  }

  Future<void> _gather(String source, CatalogKind kind, Set<int> titles) async {
    final all = titles.toList();
    // SQLite takes up to 999 values in a query.
    for (var start = 0; start < all.length; start += 500) {
      final ids = all.skip(start).take(500).toList();
      // From the matches to their works, along the index of their keys.
      final rows = await _database
          .customSelect(
            'SELECT $_entryColumns, m.metadata_id AS metadata_id, '
            'm.method AS method, m.confidence AS confidence, '
            '(SELECT t.title FROM title_summaries t WHERE t.kind = m.kind '
            'AND t.id = m.metadata_id ORDER BY t.saved_at DESC LIMIT 1) '
            'AS named '
            'FROM work_matches m CROSS JOIN works w ON w.source = '
            '(SELECT "key" FROM sources WHERE source_id = m.source_id) '
            'AND w.kind = m.kind AND w."key" = m.work '
            'WHERE m.source_id = ? AND m.kind = ? '
            'AND m.metadata_id IN (${List.filled(ids.length, '?').join(', ')})',
            variables: [
              Variable(source),
              Variable(kind.index),
              for (final id in ids) Variable(id),
            ],
          )
          .get();
      final byTitle = <int, List<_Match>>{};
      for (final row in rows) {
        (byTitle[row.read<int>('metadata_id')] ??= []).add(_Match.of(row));
      }
      await _write({for (final matches in byTitle.values) ..._pageOf(matches)});
    }
  }

  /// How each work of [matches], all matched with one title, shows.
  static Map<_Entry, _Shown> _pageOf(List<_Match> matches) {
    final joined = _joined(matches)..sort(_Match.compare);
    final shown = {
      for (final match in matches) match.entry: _Shown.alone(match.entry),
    };
    if (joined.length < 2) return shown;
    final page = joined.first.entry;
    for (final match in joined.skip(1)) {
      shown[match.entry] = _Shown.on(page, match.entry);
    }
    shown[page] = _Shown.page(page, [
      for (final match in joined) match.entry.own,
    ]);
    return shown;
  }

  static List<_Match> _joined(List<_Match> matches) {
    final joined = <_Match>[
      for (final match in matches)
        if (match.exact) match,
    ];
    final names = {for (final match in joined) match.entry.titleKey};
    final searched =
        [
          for (final match in matches)
            if (!match.exact) match,
        ]..sort((a, b) {
          final surer = b.confidence.compareTo(a.confidence);
          return surer != 0 ? surer : a.entry.key.compareTo(b.entry.key);
        });
    return joined
      ..addAll(searched.where((match) => names.add(match.entry.titleKey)));
  }

  Future<void> _write(Map<_Entry, _Shown> shown) async {
    final changed = {
      for (final MapEntry(key: entry, value: next) in shown.entries)
        if (next != entry.shown) entry.id: next,
    };
    if (changed.isEmpty) return;
    await _database.batch((batch) {
      for (final MapEntry(key: id, value: next) in changed.entries) {
        batch.update(
          _database.works,
          WorksCompanion(
            page: Value(next.page),
            alone: Value(next.alone),
            languages: Value(next.values.languages),
            versions: Value(next.values.versions),
            addedAt: Value(next.values.addedAt),
          ),
          where: (w) => w.id.equals(id),
        );
      }
    });
  }
}

const _entryColumns =
    'w.id AS id, w."key" AS "key", w.title AS title, '
    'w.title_key AS title_key, w.languages AS languages, '
    'w.versions AS versions, w.added_at AS added_at, w.page AS page, '
    'w.alone AS alone';

/// What a page gathers from its works, as the table keeps it.
typedef _Values = ({String languages, String versions, int? addedAt});

/// How the row of a work shows it.
typedef _Row = ({int? page, String? alone, _Values values});

/// How a work is to show.
extension type const _Shown(_Row _row) {
  /// On its own page, with its own versions.
  new alone(_Entry entry) : this((page: null, alone: null, values: entry.own));

  /// On the page of [page].
  new on(_Entry page, _Entry entry)
    : this((page: page.id, alone: null, values: entry.own));

  /// With the page of all of [works], its own first.
  new page(_Entry page, List<_Values> works)
    : this((
        page: null,
        alone: jsonEncode([
          page.own.languages,
          page.own.versions,
          page.own.addedAt,
        ]),
        values: _together(works),
      ));

  int? get page => _row.page;
  String? get alone => _row.alone;
  _Values get values => _row.values;

  static _Values _together(List<_Values> works) {
    final versions = [
      for (final work in works) ...decodeVersions(work.versions),
    ];
    // The best first, as the works have theirs; those as good keep their
    // order, which a sort alone does not promise.
    final ranked = versions.indexed.toList()
      ..sort((a, b) {
        final better = compareVersionTags(a.$2.tags, b.$2.tags);
        return better != 0 ? better : a.$1.compareTo(b.$1);
      });
    int? addedAt;
    for (final work in works) {
      final added = work.addedAt;
      if (added != null && (addedAt == null || added > addedAt)) {
        addedAt = added;
      }
    }
    return (
      languages: joinNames({
        for (final work in works) ...splitNames(work.languages),
      }),
      versions: encodeVersions([for (final (_, version) in ranked) version]),
      addedAt: addedAt,
    );
  }
}

/// A work, as its row keeps it.
final class _Entry {
  new of(QueryRow row)
    : id = row.read<int>('id'),
      key = row.read<String>('key'),
      title = row.read<String>('title'),
      titleKey = row.read<String>('title_key'),
      shown = _Shown((
        page: row.read<int?>('page'),
        alone: row.read<String?>('alone'),
        values: (
          languages: row.read<String>('languages'),
          versions: row.read<String>('versions'),
          addedAt: row.read<int?>('added_at'),
        ),
      ));

  final int id;
  final String key;
  final String title;
  final String titleKey;
  final _Shown shown;

  /// What it has without the works its page shows.
  late final _Values own = switch (shown.alone) {
    null => shown.values,
    final alone => switch (jsonDecode(alone)) {
      [final String languages, final String versions, final int? addedAt] => (
        languages: languages,
        versions: versions,
        addedAt: addedAt,
      ),
      _ => throw const FormatException('A work cannot be read'),
    },
  };
}

/// A work, and how it is matched with a title.
final class _Match {
  new of(QueryRow row)
    : entry = _Entry.of(row),
      exact = row.read<int>('method') != MatchMethod.search.index,
      confidence = row.read<double>('confidence'),
      _named = row.read<String?>('named');

  final _Entry entry;

  /// By the provider or the user, not by a search.
  final bool exact;
  final double confidence;
  final String? _named;

  bool get _sameName => entry.title.toLowerCase() == _named?.toLowerCase();

  /// The one that has the page first.
  static int compare(_Match a, _Match b) => a._sameName == b._sameName
      ? a.entry.key.compareTo(b.entry.key)
      : a._sameName
      ? -1
      : 1;
}
