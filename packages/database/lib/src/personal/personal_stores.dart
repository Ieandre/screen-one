import 'package:drift/drift.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_database/src/catalog/rows.dart';
import 'package:screen_one_database/src/database.dart';
import 'package:screen_one_database/src/works/work_pages.dart';

// What is kept about a work is read through every work that shares its page
// (`WorkPages`), the last kept first, and written under the one that has the
// page: works that come together, or part, lose nothing.

/// How far each movie and episode was watched by a profile, kept in the
/// local database.
final class WatchStore implements WatchRepository {
  /// The progress of [profile] kept in [_database].
  const new(this._database, {required this.profile});

  final ScreenOneDatabase _database;

  /// The profile whose progress it is.
  final ProfileId profile;

  $WatchProgressesTable get _table => _database.watchProgresses;

  @override
  Future<void> save(SourceId source, WatchProgress progress) async {
    final key = progress.key;
    final work = await WorkPages(_database).pageOf(source, key.kind, key.work);
    await _database
        .into(_table)
        .insertOnConflictUpdate(
          WatchProgressesCompanion.insert(
            profileId: profile.value,
            sourceId: source.value,
            kind: key.kind,
            work: work.value,
            season: key.season,
            episode: key.episode,
            position: progress.position.inMilliseconds,
            duration: progress.duration.inMilliseconds,
            finished: progress.finished,
            modifiedAt: toSeconds(progress.modifiedAt)!,
          ),
        );
  }

  @override
  Future<WatchProgress?> progress(SourceId source, WatchKey key) async =>
      (await _kept(
        source,
        key.kind,
        key.work,
        (p) => p.season.equals(key.season) & p.episode.equals(key.episode),
      )).firstOrNull;

  @override
  Future<List<WatchProgress>> ofWork(
    SourceId source,
    CatalogKind kind,
    WorkKey work,
  ) => _kept(source, kind, work, (_) => const Constant(true));

  /// The progress of [work] and of the works that share its page, by season
  /// and episode, among the rows [chosen]: the last kept of each episode,
  /// under the key of [work].
  Future<List<WatchProgress>> _kept(
    SourceId source,
    CatalogKind kind,
    WorkKey work,
    Expression<bool> Function($WatchProgressesTable) chosen,
  ) async {
    final works = await WorkPages(_database).entriesOf(source, kind, work);
    final rows =
        await (_database.select(_table)
              ..where(
                (p) =>
                    p.profileId.equals(profile.value) &
                    p.sourceId.equals(source.value) &
                    p.kind.equalsValue(kind) &
                    p.work.isIn([for (final work in works) work.value]) &
                    chosen(p),
              )
              ..orderBy([
                (p) => OrderingTerm(expression: p.season),
                (p) => OrderingTerm(expression: p.episode),
                (p) => OrderingTerm.desc(p.modifiedAt),
                (p) => OrderingTerm.desc(p.work.equals(works.first.value)),
              ]))
            .get();
    final seen = <(int, int)>{};
    return [
      for (final row in rows)
        if (seen.add((row.season, row.episode))) _progress(row, work),
    ];
  }

  @override
  Future<List<WatchProgress>> latest(SourceId source, {int limit = 20}) async {
    // The most recent row of each work: SQLite takes the other columns of
    // the row that holds the MAX.
    final rows = await _database
        .customSelect(
          'SELECT kind, page, season, episode, position, duration, finished, '
          'MAX(modified_at) AS modified_at '
          'FROM (SELECT p.*, $pageOfRow AS page FROM watch_progresses p '
          'WHERE p.profile_id = ? AND p.source_id = ?) GROUP BY kind, page '
          'ORDER BY modified_at DESC LIMIT ?',
          variables: [
            Variable(profile.value),
            Variable(source.value),
            Variable(limit),
          ],
          readsFrom: {_table, _database.works},
        )
        .get();
    return [
      for (final row in rows)
        WatchProgress(
          key: WatchKey(
            kind: CatalogKind.values[row.read<int>('kind')],
            work: WorkKey(row.read<String>('page')),
            season: row.read<int>('season'),
            episode: row.read<int>('episode'),
          ),
          position: Duration(milliseconds: row.read<int>('position')),
          duration: Duration(milliseconds: row.read<int>('duration')),
          finished: row.read<bool>('finished'),
          modifiedAt: fromSeconds(row.read<int>('modified_at'))!,
        ),
    ];
  }

  static WatchProgress _progress(WatchProgressRow row, WorkKey work) =>
      WatchProgress(
        key: WatchKey(
          kind: row.kind,
          work: work,
          season: row.season,
          episode: row.episode,
        ),
        position: Duration(milliseconds: row.position),
        duration: Duration(milliseconds: row.duration),
        finished: row.finished,
        modifiedAt: fromSeconds(row.modifiedAt)!,
      );
}

/// « Ma liste » of a profile, for each source, kept in the local database.
final class MyListStore implements MyListRepository {
  /// The lists of [profile] kept in [_database].
  const new(this._database, {required this.profile});

  final ScreenOneDatabase _database;

  /// The profile whose lists they are.
  final ProfileId profile;

  $MyListEntriesTable get _table => _database.myListEntries;

  @override
  Future<void> add(
    SourceId source,
    CatalogKind kind,
    WorkKey work, {
    required DateTime at,
  }) => _keep(source, kind, work, removed: false, at: at);

  @override
  Future<void> remove(
    SourceId source,
    CatalogKind kind,
    WorkKey work, {
    required DateTime at,
  }) => _keep(source, kind, work, removed: true, at: at);

  @override
  Future<bool> contains(SourceId source, CatalogKind kind, WorkKey work) async {
    final works = await WorkPages(_database).entriesOf(source, kind, work);
    final row =
        await (_database.select(_table)
              ..where(
                (e) =>
                    e.profileId.equals(profile.value) &
                    e.sourceId.equals(source.value) &
                    e.kind.equalsValue(kind) &
                    e.work.isIn([for (final work in works) work.value]),
              )
              ..orderBy([
                (e) => OrderingTerm.desc(e.modifiedAt),
                (e) => OrderingTerm.desc(e.work.equals(works.first.value)),
              ])
              ..limit(1))
            .getSingleOrNull();
    return row != null && !row.removed;
  }

  @override
  Future<List<MyListEntry>> entries(
    SourceId source, {
    CatalogKind? kind,
  }) async {
    // The last row of each page, its own when two are as recent: SQLite
    // takes the other columns of the row that holds the MAX.
    final rows = await _database
        .customSelect(
          'SELECT kind, page, modified_at FROM '
          '(SELECT kind, page, removed, modified_at, '
          'MAX(modified_at * 2 + (work = page)) '
          'FROM (SELECT p.*, $pageOfRow AS page FROM my_list_entries p '
          'WHERE p.profile_id = ? AND p.source_id = ?'
          '${kind == null ? '' : ' AND p.kind = ?'}) GROUP BY kind, page) '
          'WHERE removed = 0 ORDER BY modified_at DESC',
          variables: [
            Variable(profile.value),
            Variable(source.value),
            if (kind != null) Variable(kind.index),
          ],
          readsFrom: {_table, _database.works},
        )
        .get();
    return [
      for (final row in rows)
        (
          kind: CatalogKind.values[row.read<int>('kind')],
          work: WorkKey(row.read<String>('page')),
          addedAt: fromSeconds(row.read<int>('modified_at'))!,
        ),
    ];
  }

  Future<void> _keep(
    SourceId source,
    CatalogKind kind,
    WorkKey work, {
    required bool removed,
    required DateTime at,
  }) async {
    final page = await WorkPages(_database).pageOf(source, kind, work);
    await _database
        .into(_table)
        .insertOnConflictUpdate(
          MyListEntriesCompanion.insert(
            profileId: profile.value,
            sourceId: source.value,
            kind: kind,
            work: page.value,
            removed: removed,
            modifiedAt: toSeconds(at)!,
          ),
        );
  }
}

/// What a profile chose for each work, kept in the local database.
final class TitleChoiceStore implements TitleChoiceRepository {
  /// The choices of [profile] kept in [_database].
  const new(this._database, {required this.profile});

  final ScreenOneDatabase _database;

  /// The profile whose choices they are.
  final ProfileId profile;

  $TitleChoicesTable get _table => _database.titleChoices;

  @override
  Future<TitleChoice?> choice(
    SourceId source,
    CatalogKind kind,
    WorkKey work,
  ) async {
    final works = await WorkPages(_database).entriesOf(source, kind, work);
    final row = await _row(source, kind, works);
    if (row == null) return null;
    return TitleChoice(
      version: row.version,
      subtitleDelay: Duration(milliseconds: row.subtitleDelay),
      onlineSubtitles: switch ((row.onlineLanguage, row.onlineSubtitle)) {
        (final language?, final id?) => (language: language, id: id),
        _ => null,
      },
      modifiedAt: fromSeconds(row.modifiedAt)!,
    );
  }

  @override
  Future<void> chooseVersion(
    SourceId source,
    CatalogKind kind,
    WorkKey work,
    int version, {
    required DateTime at,
  }) => _keep(
    source,
    kind,
    work,
    TitleChoicesCompanion(version: Value(version)),
    at: at,
  );

  @override
  Future<void> delaySubtitles(
    SourceId source,
    CatalogKind kind,
    WorkKey work,
    Duration delay, {
    required DateTime at,
  }) => _keep(
    source,
    kind,
    work,
    TitleChoicesCompanion(subtitleDelay: Value(delay.inMilliseconds)),
    at: at,
  );

  @override
  Future<void> chooseOnlineSubtitles(
    SourceId source,
    CatalogKind kind,
    WorkKey work,
    OnlineSubtitleChoice? subtitles, {
    required DateTime at,
  }) => _keep(
    source,
    kind,
    work,
    TitleChoicesCompanion(
      onlineLanguage: Value(subtitles?.language),
      onlineSubtitle: Value(subtitles?.id),
    ),
    at: at,
  );

  /// The choices last kept for one of [works], which share a page.
  Future<TitleChoiceRow?> _row(
    SourceId source,
    CatalogKind kind,
    List<WorkKey> works,
  ) =>
      (_database.select(_table)
            ..where(
              (c) =>
                  c.profileId.equals(profile.value) &
                  c.sourceId.equals(source.value) &
                  c.kind.equalsValue(kind) &
                  c.work.isIn([for (final work in works) work.value]),
            )
            ..orderBy([
              (c) => OrderingTerm.desc(c.modifiedAt),
              (c) => OrderingTerm.desc(c.work.equals(works.first.value)),
            ])
            ..limit(1))
          .getSingleOrNull();

  /// Keeps what [change] says of the work, and leaves the rest as it was.
  Future<void> _keep(
    SourceId source,
    CatalogKind kind,
    WorkKey work,
    TitleChoicesCompanion change, {
    required DateTime at,
  }) => _database.transaction(() async {
    final works = await WorkPages(_database).entriesOf(source, kind, work);
    final kept = await _row(source, kind, works);
    await _database
        .into(_table)
        .insertOnConflictUpdate(
          TitleChoicesCompanion(
            profileId: Value(profile.value),
            sourceId: Value(source.value),
            kind: Value(kind),
            work: Value(works.first.value),
            version: Value(kept?.version),
            subtitleDelay: Value(kept?.subtitleDelay ?? 0),
            onlineLanguage: Value(kept?.onlineLanguage),
            onlineSubtitle: Value(kept?.onlineSubtitle),
            modifiedAt: Value(toSeconds(at)!),
          ).copyWith(
            version: change.version.present ? change.version : null,
            subtitleDelay: change.subtitleDelay.present
                ? change.subtitleDelay
                : null,
            onlineLanguage: change.onlineLanguage.present
                ? change.onlineLanguage
                : null,
            onlineSubtitle: change.onlineSubtitle.present
                ? change.onlineSubtitle
                : null,
          ),
        );
  });
}
