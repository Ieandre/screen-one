/// Removes server names, stream URLs and credentials from a text before it
/// reaches a log, an error message, an exception or a crash report.
///
/// Every text that leaves the app's memory goes through [redact]. The
/// redaction errs on the safe side: it may hide harmless text, never a secret.
///
/// It hides:
/// - every value registered with [addSecret] (user name, password, server
///   address of each source), wherever it appears;
/// - the server part of every URL, including any `user:password@` in it;
/// - the credentials in Xtream Codes paths (`/live/<user>/<password>/…`,
///   and the short form `/<user>/<password>/<id>`);
/// - the values of query parameters that carry credentials.
final class Redactor {
  /// Placeholder for a hidden secret or credential.
  static const hidden = '***';

  /// Placeholder for a hidden server address.
  static const hiddenServer = '<server>';

  static final _urlAuthority = RegExp(
    r'\b([a-zA-Z][a-zA-Z0-9+.\-]*)://[^/\s?#"<>]+',
  );

  static final _credentialQuery = RegExp(
    '([?&;](?:username|user|password|pass|pwd|token|key|api_key|auth)=)'
    r'[^&;\s#"<>]*',
    caseSensitive: false,
  );

  static final _xtreamPath = RegExp(
    r'/(live|movie|series|timeshift)/[^/\s?#"<>]+/[^/\s?#"<>]+/',
  );

  static final _xtreamShortPath = RegExp(
    '://${RegExp.escape(hiddenServer)}'
    r'/[^/\s?#"<>]+/[^/\s?#"<>]+/(\d+)',
  );

  final Set<String> _secrets = {};

  /// Hides [value] wherever it appears in a redacted text.
  ///
  /// Empty values are ignored. A short value is still hidden everywhere,
  /// even inside unrelated words: hiding too much is safe, too little is not.
  void addSecret(String value) {
    if (value.isNotEmpty) _secrets.add(value);
  }

  /// Stops hiding [value], for example when a source is deleted.
  void removeSecret(String value) => _secrets.remove(value);

  /// Returns [text] with every secret, credential and server name hidden.
  String redact(String text) {
    var result = text;
    // Longest first, so that a secret containing another one is fully hidden.
    final secrets = _secrets.toList()
      ..sort((a, b) => b.length.compareTo(a.length));
    for (final secret in secrets) {
      result = result.replaceAll(secret, hidden);
    }
    return result
        .replaceAllMapped(_credentialQuery, (m) => '${m[1]}$hidden')
        .replaceAllMapped(_xtreamPath, (m) => '/${m[1]}/$hidden/$hidden/')
        .replaceAllMapped(_urlAuthority, (m) => '${m[1]}://$hiddenServer')
        .replaceAllMapped(
          _xtreamShortPath,
          (m) => '://$hiddenServer/$hidden/$hidden/${m[1]}',
        );
  }
}
