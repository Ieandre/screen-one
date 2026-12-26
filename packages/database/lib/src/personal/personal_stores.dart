import 'package:drift/drift.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_database/src/catalog/rows.dart';
import 'package:screen_one_database/src/database.dart';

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
  Future<void> save(SourceId source, WatchProgress progress) {
    final key = progress.key;
    return _database
        .into(_table)
        .insertOnConflictUpdate(
          WatchProgressesCompanion.insert(
            profileId: profile.value,
            sourceId: source.value,
            kind: key.kind,
            work: key.work.value,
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
  Future<WatchProgress?> progress(SourceId source, WatchKey key) async {
    final row =
        await (_database.select(_table)..where(
              (p) =>
                  p.profileId.equals(profile.value) &
                  p.sourceId.equals(source.value) &
                  p.kind.equalsValue(key.kind) &
                  p.work.equals(key.work.value) &
                  p.season.equals(key.season) &
                  p.episode.equals(key.episode),
            ))
            .getSingleOrNull();
    return row == null ? null : _progress(row);
  }

  @override
  Future<List<WatchProgress>> ofWork(
    SourceId source,
    CatalogKind kind,
    WorkKey work,
  ) async {
    final rows =
        await (_database.select(_table)
              ..where(
                (p) =>
                    p.profileId.equals(profile.value) &
                    p.sourceId.equals(source.value) &
                    p.kind.equalsValue(kind) &
                    p.work.equals(work.value),
              )
              ..orderBy([
                (p) => OrderingTerm(expression: p.season),
                (p) => OrderingTerm(expression: p.episode),
              ]))
            .get();
    return [for (final row in rows) _progress(row)];
  }

  @override
  Future<List<WatchProgress>> latest(SourceId source, {int limit = 20}) async {
    // The most recent row of each work: SQLite takes the other columns of
    // the row that holds the MAX.
    final rows = await _database
        .customSelect(
          'SELECT kind, work, season, episode, position, duration, finished, '
          'MAX(modified_at) AS modified_at FROM watch_progresses '
          'WHERE profile_id = ? AND source_id = ? GROUP BY kind, work '
          'ORDER BY modified_at DESC LIMIT ?',
          variables: [
            Variable(profile.value),
            Variable(source.value),
            Variable(limit),
          ],
          readsFrom: {_table},
        )
        .get();
    return [
      for (final row in rows)
        WatchProgress(
          key: WatchKey(
            kind: CatalogKind.values[row.read<int>('kind')],
            work: WorkKey(row.read<String>('work')),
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

  static WatchProgress _progress(WatchProgressRow row) => WatchProgress(
    key: WatchKey(
      kind: row.kind,
      work: WorkKey(row.work),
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
    final row =
        await (_database.select(_table)..where(
              (e) =>
                  e.profileId.equals(profile.value) &
                  e.sourceId.equals(source.value) &
                  e.kind.equalsValue(kind) &
                  e.work.equals(work.value),
            ))
            .getSingleOrNull();
    return row != null && !row.removed;
  }

  @override
  Future<List<MyListEntry>> entries(
    SourceId source, {
    CatalogKind? kind,
  }) async {
    final rows =
        await (_database.select(_table)
              ..where(
                (e) =>
                    e.profileId.equals(profile.value) &
                    e.sourceId.equals(source.value) &
                    e.removed.equals(false) &
                    (kind == null
                        ? const Constant(true)
                        : e.kind.equalsValue(kind)),
              )
              ..orderBy([
                (e) => OrderingTerm(
                  expression: e.modifiedAt,
                  mode: OrderingMode.desc,
                ),
              ]))
            .get();
    return [
      for (final row in rows)
        (
          kind: row.kind,
          work: WorkKey(row.work),
          addedAt: fromSeconds(row.modifiedAt)!,
        ),
    ];
  }

  Future<void> _keep(
    SourceId source,
    CatalogKind kind,
    WorkKey work, {
    required bool removed,
    required DateTime at,
  }) => _database
      .into(_table)
      .insertOnConflictUpdate(
        MyListEntriesCompanion.insert(
          profileId: profile.value,
          sourceId: source.value,
          kind: kind,
          work: work.value,
          removed: removed,
          modifiedAt: toSeconds(at)!,
        ),
      );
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
    final row = await _row(source, kind, work);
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

  Future<TitleChoiceRow?> _row(
    SourceId source,
    CatalogKind kind,
    WorkKey work,
  ) =>
      (_database.select(_table)..where(
            (c) =>
                c.profileId.equals(profile.value) &
                c.sourceId.equals(source.value) &
                c.kind.equalsValue(kind) &
                c.work.equals(work.value),
          ))
          .getSingleOrNull();

  /// Keeps what [change] says of the work, and leaves the rest as it was.
  Future<void> _keep(
    SourceId source,
    CatalogKind kind,
    WorkKey work,
    TitleChoicesCompanion change, {
    required DateTime at,
  }) {
    final row = change.copyWith(
      profileId: Value(profile.value),
      sourceId: Value(source.value),
      kind: Value(kind),
      work: Value(work.value),
      modifiedAt: Value(toSeconds(at)!),
    );
    return _database
        .into(_table)
        .insert(
          change.subtitleDelay.present
              ? row
              : row.copyWith(subtitleDelay: const Value(0)),
          onConflict: DoUpdate((_) => row),
        );
  }
}
