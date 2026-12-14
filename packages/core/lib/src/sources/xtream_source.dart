import 'package:freezed_annotation/freezed_annotation.dart';

part 'xtream_source.freezed.dart';

/// Identifier of a source, stable for its whole life.
///
/// It does not depend on the provider's address: when the provider changes
/// domain, the address is edited and favorites, history and progress stay
/// attached to the same source (DECISIONS.md, point 3).
extension type const SourceId(String value);

/// A subscription reached through the Xtream Codes API.
///
/// `toString` never shows the credentials.
@Freezed(toStringOverride: false)
abstract class XtreamSource with _$XtreamSource {
  /// Creates an Xtream Codes source.
  ///
  /// [servers] holds the main server first, then the backup servers, tried
  /// in this order when the previous one does not answer. Each one is an
  /// `http` or `https` address, with its port and without the API path.
  const factory({
    required SourceId id,
    required List<Uri> servers,
    required String username,
    required String password,

    /// The User-Agent sent to the provider, when it requires a given one.
    String? userAgent,

    /// TV guide links (XMLTV) given by the user, read instead of the
    /// provider's guide; none to read the provider's.
    @Default(<Uri>[]) List<Uri> guides,
  }) = _XtreamSource;
}
