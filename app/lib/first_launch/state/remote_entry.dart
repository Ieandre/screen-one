import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:screen_one/first_launch/data/entry_reading.dart';
import 'package:screen_one/first_launch/data/subscription_entry.dart';

part 'remote_entry.g.dart';

/// The two ways to give a subscription.
enum EntryTab {
  /// A server, a user name and a password.
  credentials,

  /// The link of a playlist, and of its TV guide.
  link,
}

/// What is typed with the remote, in both tabs.
///
/// `toString` shows none of it: it holds credentials.
@immutable
final class Typing {
  /// What is typed, in [tab], in its [field].
  const new({
    this.tab = EntryTab.credentials,
    this.credentials = const ['', '', ''],
    this.link = const ['', ''],
    this.field = 0,
    this.capitals = false,
  });

  /// The tab shown.
  final EntryTab tab;

  /// The server, the user name and the password.
  final List<String> credentials;

  /// The link of the playlist, and of its TV guide.
  final List<String> link;

  /// The field the keyboard types in, in [tab].
  final int field;

  /// Whether the keyboard types capitals.
  final bool capitals;

  /// The fields of [tab].
  List<EntryField> get fields => switch (tab) {
    EntryTab.credentials => const [
      EntryField.server,
      EntryField.username,
      EntryField.password,
    ],
    EntryTab.link => const [EntryField.playlist, EntryField.guide],
  };

  /// What is typed in each field of [tab].
  List<String> get values => switch (tab) {
    EntryTab.credentials => credentials,
    EntryTab.link => link,
  };

  /// What is typed in [tab], to check.
  SubscriptionEntry get entry => switch (tab) {
    EntryTab.credentials => EnteredCredentials(
      server: credentials[0],
      username: credentials[1],
      password: credentials[2],
    ),
    EntryTab.link => EnteredLink(
      playlist: link[0],
      guide: link[1].isEmpty ? null : link[1],
    ),
  };

  /// A copy, with what changes.
  Typing copyWith({
    EntryTab? tab,
    List<String>? credentials,
    List<String>? link,
    int? field,
    bool? capitals,
  }) => Typing(
    tab: tab ?? this.tab,
    credentials: credentials ?? this.credentials,
    link: link ?? this.link,
    field: field ?? this.field,
    capitals: capitals ?? this.capitals,
  );
}

/// « Saisir à la télécommande »: what is typed with the keyboard on screen,
/// or a keyboard plugged in. It starts from [start], when the entry is
/// edited after « Vérification ».
@riverpod
class RemoteEntry extends _$RemoteEntry {
  /// Characters in a field at most.
  static const longest = 200;

  @override
  Typing build(SubscriptionEntry? start) {
    final typing = switch (start) {
      EnteredCredentials(:final server, :final username, :final password) =>
        Typing(credentials: [server, username, password]),
      EnteredLink(:final playlist, :final guide) => Typing(
        tab: EntryTab.link,
        link: [playlist, guide ?? ''],
      ),
      null => const Typing(),
    };
    // Edited because of a field: the keyboard types in it.
    if (start != null) {
      if (readEntry(start) case EntryProblem(:final field)) {
        return typing.copyWith(field: typing.fields.indexOf(field));
      }
    }
    return typing;
  }

  /// Shows [tab], the keyboard in its first field.
  void showTab(EntryTab tab) {
    if (tab != state.tab) state = state.copyWith(tab: tab, field: 0);
  }

  /// The keyboard types in [field] of the tab.
  void select(int field) {
    if (field != state.field) state = state.copyWith(field: field);
  }

  /// The keyboard types in [field], showing its tab.
  void selectField(EntryField field) {
    final tab = switch (field) {
      EntryField.server ||
      EntryField.username ||
      EntryField.password => EntryTab.credentials,
      EntryField.playlist || EntryField.guide => EntryTab.link,
    };
    state = state.copyWith(
      tab: tab,
      field: state.copyWith(tab: tab).fields.indexOf(field),
    );
  }

  /// Types [text] at the end of the field, up to [longest] characters.
  void type(String text) {
    final value = state.values[state.field];
    final room = longest - value.length;
    if (room <= 0) return;
    _set(value + (text.length > room ? text.substring(0, room) : text));
  }

  /// Erases the last character of the field.
  void erase() {
    final runes = state.values[state.field].runes.toList();
    if (runes.isEmpty) return;
    _set(String.fromCharCodes(runes..removeLast()));
  }

  /// Empties the field.
  void clear() => _set('');

  /// Types capitals, or no more.
  void toggleCapitals() => state = state.copyWith(capitals: !state.capitals);

  /// The keyboard of a computer typed [value] in the field at [index].
  void write(int index, String value) {
    select(index);
    _set(value);
  }

  void _set(String value) {
    final values = [...state.values]..[state.field] = value;
    state = switch (state.tab) {
      EntryTab.credentials => state.copyWith(credentials: values),
      EntryTab.link => state.copyWith(link: values),
    };
  }
}
