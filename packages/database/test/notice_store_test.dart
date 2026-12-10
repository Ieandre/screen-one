import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_database/screen_one_database.dart';
import 'package:test/test.dart';

const _source = SourceId('source-1');
const _other = SourceId('source-2');
final DateTime _monday = DateTime.utc(2026, 12, 7, 20);

void main() {
  late ScreenOneDatabase database;
  late NoticeStore store;

  setUp(() {
    database = ScreenOneDatabase.inMemory();
    store = NoticeStore(database);
  });

  tearDown(() => database.close());

  test('knows no notice given at first', () async {
    expect(await store.givenAt(_source, 'ends-soon'), isNull);
  });

  test('keeps when each notice was last given, for each source', () async {
    await store.given(_source, 'ends-soon', at: _monday);
    await store.given(
      _source,
      'ends-soon',
      at: _monday.add(const Duration(days: 1)),
    );
    await store.given(_other, 'ends-soon', at: _monday);
    await store.given(_source, 'other', at: _monday);

    expect(
      await store.givenAt(_source, 'ends-soon'),
      _monday.add(const Duration(days: 1)),
    );
    expect(await store.givenAt(_other, 'ends-soon'), _monday);
    expect(await store.givenAt(_source, 'other'), _monday);
  });
}
