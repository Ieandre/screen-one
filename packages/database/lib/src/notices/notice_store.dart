import 'package:drift/drift.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_database/src/catalog/rows.dart';
import 'package:screen_one_database/src/database.dart';

/// The notices given for each source, kept in the local database.
final class NoticeStore implements NoticeRepository {
  /// The notices kept in [_database].
  const new(this._database);

  final ScreenOneDatabase _database;

  $GivenNoticesTable get _notices => _database.givenNotices;

  @override
  Future<DateTime?> givenAt(SourceId source, String notice) async {
    final row =
        await (_database.select(_notices)..where(
              (n) => n.sourceId.equals(source.value) & n.notice.equals(notice),
            ))
            .getSingleOrNull();
    return fromSeconds(row?.givenAt);
  }

  @override
  Future<void> given(SourceId source, String notice, {required DateTime at}) =>
      _database
          .into(_notices)
          .insertOnConflictUpdate(
            GivenNoticesCompanion.insert(
              sourceId: source.value,
              notice: notice,
              givenAt: toSeconds(at)!,
            ),
          );
}
