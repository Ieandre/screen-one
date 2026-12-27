import 'dart:convert';

/// The values of a Firestore document, as its REST service writes them.
abstract final class FirestoreValues {
  /// Bytes.
  static Map<String, Object?> bytes(List<int> value) => {
    'bytesValue': base64.encode(value),
  };

  /// A list of texts.
  static Map<String, Object?> texts(List<String> values) => {
    'arrayValue': {
      'values': [
        for (final value in values) {'stringValue': value},
      ],
    },
  };

  /// Whole numbers, by name.
  static Map<String, Object?> numbers(Map<String, int> values) => {
    'mapValue': {
      'fields': {
        for (final MapEntry(:key, :value) in values.entries)
          key: {'integerValue': '$value'},
      },
    },
  };

  /// Reads [bytes]; null when it is something else.
  static List<int>? readBytes(Object? value) {
    if (value case {'bytesValue': final String text}) {
      try {
        return base64.decode(base64.normalize(text));
      } on FormatException {
        return null;
      }
    }
    return null;
  }

  /// Reads [texts], leaving out what is not a text.
  static List<String> readTexts(Object? value) => switch (value) {
    {'arrayValue': {'values': final List<Object?> values}} => [
      for (final it in values)
        if (it case {'stringValue': final String text}) text,
    ],
    _ => const [],
  };

  /// Reads [numbers], leaving out what is not a whole number.
  static Map<String, int> readNumbers(Object? value) => switch (value) {
    {'mapValue': {'fields': final Map<String, Object?> fields}} => {
      for (final MapEntry(:key, value: it) in fields.entries)
        if (it case {'integerValue': final String text})
          key: ?int.tryParse(text),
    },
    _ => const {},
  };
}
