import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/live/state/live_programs.dart';
import 'package:screen_one/subscriptions/state/subscription_vault.dart';
import 'package:screen_one_core/screen_one_core.dart';

import '../support/kept.dart';
import '../support/live.dart';
import '../support/settings.dart';

final _at = DateTime.utc(2026, 12, 10, 20, 30);

const _france2 = SortedChannel(
  name: 'France 2',
  country: 'FR',
  genre: ChannelGenre.general,
  versions: [ChannelVersion(streamId: 2, quality: ChannelQuality.hd)],
  guideIds: ['France2.fr', 'France2.backup'],
);

GuideProgram program(String title, int hour, {int? endHour}) => GuideProgram(
  channelId: 'France2.backup',
  start: DateTime.utc(2026, 12, 10, hour),
  end: endHour == null ? null : DateTime.utc(2026, 12, 10, endHour),
  title: title,
);

void main() {
  late MemoryGuide guide;
  late ProviderContainer container;

  setUp(() {
    guide = MemoryGuide();
    container = ProviderContainer(
      overrides: [
        ...settingsOverrides(),
        subscriptionVaultProvider.overrideWithValue(
          MemoryVault([aSubscription]),
        ),
        guideRepositoryProvider.overrideWith((ref) => guide),
        clockProvider.overrideWithValue(ManualClock(_at)),
      ],
    );
    addTearDown(container.dispose);
  });

  Future<LivePrograms> programsOf(SortedChannel channel) {
    container.listen(liveProgramsProvider(channel), (_, _) {});
    return container.read(liveProgramsProvider(channel).future);
  }

  test('gives the programme on air, then the next ones', () async {
    guide.kept['France2.backup'] = [
      program('Le journal', 20, endHour: 21),
      program('Rugby', 21, endHour: 23),
      program('Grand format', 23),
    ];

    final (:now, :next) = await programsOf(_france2);

    expect(now?.program.title, 'Le journal');
    expect(now?.end, DateTime.utc(2026, 12, 10, 21));
    expect([for (final p in next) p.program.title], ['Rugby', 'Grand format']);
    expect(next.last.end, isNull);
    expect(guide.asked, [_at]);
  });

  test('ends a programme when the next one starts', () async {
    guide.kept['France2.backup'] = [
      program('Le journal', 20),
      program('Rugby', 21, endHour: 23),
    ];

    final (:now, next: _) = await programsOf(_france2);

    expect(now?.end, DateTime.utc(2026, 12, 10, 21));
  });

  test('has nothing on air before the first programme', () async {
    guide.kept['France2.fr'] = [program('Rugby', 21, endHour: 23)];

    final (:now, :next) = await programsOf(_france2);

    expect(now, isNull);
    expect([for (final p in next) p.program.title], ['Rugby']);
  });

  test('has nothing without the channel in the guide', () async {
    final (:now, :next) = await programsOf(_france2);
    expect(now, isNull);
    expect(next, isEmpty);

    final (now: unknown, next: _) = await programsOf(
      _france2.copyWith(guideIds: const []),
    );
    expect(unknown, isNull);
  });

  test('has nothing without a subscription', () async {
    container.updateOverrides([
      ...settingsOverrides(),
      subscriptionVaultProvider.overrideWithValue(MemoryVault()),
      guideRepositoryProvider.overrideWith((ref) => guide),
      clockProvider.overrideWithValue(ManualClock(_at)),
    ]);
    guide.kept['France2.fr'] = [program('Rugby', 20, endHour: 23)];

    final (:now, next: _) = await programsOf(_france2);

    expect(now, isNull);
  });

  test('gives the time at once, then at each minute', () async {
    final times = container.listen(minuteProvider, (_, _) {});

    expect(await container.read(minuteProvider.future), _at);
    times.close();
  });
}
