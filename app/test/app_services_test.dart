import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one_database/screen_one_database.dart';

void main() {
  test('the catalogs, their channels and their guide are read again once '
      'they change', () async {
    final database = ScreenOneDatabase.inMemory();
    addTearDown(database.close);
    final container = ProviderContainer.test(
      overrides: [localDatabaseProvider.overrideWithValue(AsyncData(database))],
    );
    Future<List<Object>> repositories() async => [
      await container.read(catalogRepositoryProvider.future),
      await container.read(channelRepositoryProvider.future),
      await container.read(guideRepositoryProvider.future),
      await container.read(myChannelsRepositoryProvider.future),
    ];

    final before = await repositories();
    expect(await repositories(), before);

    container.read(catalogRevisionProvider.notifier).changed();
    final after = await repositories();
    for (var i = 0; i < 3; i++) {
      expect(after[i], isNot(same(before[i])));
    }
    // What the user chose stays as it is.
    expect(after[3], same(before[3]));
  });
}
