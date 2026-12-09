import 'package:screen_one_sorting/src/text.dart';

/// A channel of the iptv-org database (public domain): its identity and
/// country, used when the house dictionary does not know a channel.
final class ReferenceChannel {
  /// Creates a reference channel.
  const new({
    required this.id,
    required this.name,
    this.otherNames = const [],
    this.country,
    this.categories = const [],
  });

  /// Reads a channel of iptv-org's `channels.json`; null when it lacks an
  /// identifier or a name.
  static ReferenceChannel? fromJson(Object? json) {
    if (json is! Map<String, Object?>) return null;
    final id = json['id'];
    final name = json['name'];
    if (id is! String || name is! String) return null;
    return ReferenceChannel(
      id: id,
      name: name,
      otherNames: _strings(json['alt_names']),
      country: json['country'] is String ? json['country']! as String : null,
      categories: _strings(json['categories']),
    );
  }

  /// The identifier, such as `TF1.fr`: TV guides often use it.
  final String id;

  /// The usual name.
  final String name;

  /// Other names of the channel.
  final List<String> otherNames;

  /// The country, as iptv-org writes it (`UK` for the United Kingdom).
  final String? country;

  /// Its categories, such as `news` or `kids`.
  final List<String> categories;
}

List<String> _strings(Object? json) => [
  if (json is List<Object?>)
    for (final item in json)
      if (item is String) item,
];

/// The iptv-org country of each country of the sorting.
const _referenceCountries = {
  'FR': 'FR',
  'BE': 'BE',
  'CH': 'CH',
  'QC': 'CA',
  'BR': 'BR',
  'ES': 'ES',
  'DE': 'DE',
  'IT': 'IT',
  'PT': 'PT',
  'GB': 'UK',
  'US': 'US',
  'NL': 'NL',
  'CA': 'CA',
  'MX': 'MX',
  'AR': 'AR',
};

/// The iptv-org database, indexed for the sorting.
final class ReferenceChannels {
  /// Indexes [channels].
  new(Iterable<ReferenceChannel> channels) {
    for (final channel in channels) {
      _byId[lower(channel.id)] = channel;
      for (final name in [channel.name, ...channel.otherNames]) {
        (_byName[nameKey(name)] ??= []).add(channel);
      }
    }
  }

  /// No reference: the sorting relies on the dictionary and the
  /// provider's categories alone.
  static final none = ReferenceChannels(const []);

  final _byId = <String, ReferenceChannel>{};
  final _byName = <String, List<ReferenceChannel>>{};

  /// The reference of a channel named [base] in [country], with the
  /// lower-cased guide identifiers [guideIds]: first by guide identifier,
  /// if the names start alike, then by name in the same country.
  ReferenceChannel? find(
    String base,
    String country,
    Iterable<String> guideIds,
  ) {
    final key = nameKey(base);
    for (final guideId in guideIds) {
      final channel = _byId[guideId];
      if (channel != null && _start(nameKey(channel.name)) == _start(key)) {
        return channel;
      }
    }
    final wanted = _referenceCountries[country];
    for (final channel in _byName[key] ?? const <ReferenceChannel>[]) {
      if (wanted != null && channel.country == wanted) return channel;
    }
    return null;
  }

  static String _start(String key) =>
      key.length > 4 ? key.substring(0, 4) : key;
}
