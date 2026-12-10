import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one/first_launch/data/entry_reading.dart';
import 'package:screen_one/first_launch/data/subscription_entry.dart';
import 'package:screen_one/first_launch/state/remote_entry.dart';

void main() {
  (ProviderContainer, RemoteEntry) typing([SubscriptionEntry? start]) {
    final container = ProviderContainer.test();
    final provider = remoteEntryProvider(start);
    container.listen(provider, (_, _) {});
    return (container, container.read(provider.notifier));
  }

  Typing state(ProviderContainer container, [SubscriptionEntry? start]) =>
      container.read(remoteEntryProvider(start));

  test('starts empty, on the credentials, in the server', () {
    final (container, _) = typing();

    final typed = state(container);
    expect(typed.tab, EntryTab.credentials);
    expect(typed.values, ['', '', '']);
    expect(typed.field, 0);
    expect(typed.fields, [
      EntryField.server,
      EntryField.username,
      EntryField.password,
    ]);
  });

  test('types in the field selected, then erases', () {
    final (container, entry) = typing();

    entry
      ..type('http://')
      ..type('tv.example.net')
      ..select(1)
      ..type('alicé')
      ..erase();

    expect(state(container).values, ['http://tv.example.net', 'alic', '']);

    entry
      ..select(0)
      ..clear();
    expect(state(container).values, ['', 'alic', '']);
  });

  test('erases nothing in an empty field', () {
    final (container, entry) = typing();

    entry.erase();

    expect(state(container).values.first, '');
  });

  test('stops at 200 characters', () {
    final (container, entry) = typing();

    entry
      ..type('a' * 199)
      ..type('bcd')
      ..type('e');

    expect(state(container).values.first, '${'a' * 199}b');
  });

  test('keeps what is typed in each tab', () {
    final (container, entry) = typing();

    entry
      ..type('tv.example.net')
      ..showTab(EntryTab.link)
      ..type('lists.example.org/fr.m3u')
      ..select(1);
    expect(state(container).field, 1);

    entry.showTab(EntryTab.credentials);
    expect(state(container).field, 0);
    expect(state(container).values.first, 'tv.example.net');

    entry.showTab(EntryTab.link);
    expect(
      state(container).entry,
      const EnteredLink(playlist: 'lists.example.org/fr.m3u'),
    );
  });

  test('types capitals, then no more', () {
    final (container, entry) = typing();

    entry.toggleCapitals();
    expect(state(container).capitals, isTrue);
    entry.toggleCapitals();
    expect(state(container).capitals, isFalse);
  });

  test('gives what is typed, to check', () {
    final (container, entry) = typing();

    entry
      ..type('tv.example.net')
      ..select(1)
      ..type('alice')
      ..select(2)
      ..type('s3cret');

    expect(
      state(container).entry,
      const EnteredCredentials(
        server: 'tv.example.net',
        username: 'alice',
        password: 's3cret',
      ),
    );
  });

  test('goes to a field, in its tab', () {
    final (container, entry) = typing();

    entry.selectField(EntryField.guide);
    expect(state(container).tab, EntryTab.link);
    expect(state(container).field, 1);

    entry.selectField(EntryField.password);
    expect(state(container).tab, EntryTab.credentials);
    expect(state(container).field, 2);
  });

  test('starts from what was received, to edit', () {
    const link = EnteredLink(
      playlist: 'lists.example.org/fr.m3u',
      guide: 'lists.example.org/fr.xml',
    );
    final (container, _) = typing(link);

    final typed = state(container, link);
    expect(typed.tab, EntryTab.link);
    expect(typed.values, [
      'lists.example.org/fr.m3u',
      'lists.example.org/fr.xml',
    ]);
    expect(typed.entry, link);
  });

  test('starts in the field in cause, when one is', () {
    const credentials = EnteredCredentials(
      server: 'tv.example.net',
      username: 'alice',
      password: '',
    );
    final (container, _) = typing(credentials);

    expect(state(container, credentials).field, 2);
  });
}
