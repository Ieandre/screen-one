import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:screen_one/first_launch/data/phone_pages.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;

/// What the phone sent, as it was typed.
///
/// `toString` shows none of it: it holds credentials.
sealed class PhoneEntry {
  const new();
}

/// A server address, a user name and a password.
final class PhoneCredentials extends PhoneEntry {
  /// What was typed in each field.
  const new({
    required this.server,
    required this.username,
    required this.password,
  });

  /// The address of the provider's server.
  final String server;

  /// The user name of the subscription.
  final String username;

  /// Its password.
  final String password;
}

/// The link of a playlist, and of its TV guide when one was given.
final class PhoneLink extends PhoneEntry {
  /// What was typed in each field.
  const new({required this.playlist, this.guide});

  /// The link of the playlist.
  final String playlist;

  /// The link of the TV guide, if any.
  final String? guide;
}

/// What happens on the phone side.
sealed class PhoneFormEvent {
  const new();
}

/// A phone opened the form, with the code of the TV: the TV says it is
/// connected.
final class PhoneConnected extends PhoneFormEvent {
  /// A phone opened the form.
  const new();
}

/// The phone sent [entry].
final class PhoneEntryReceived extends PhoneFormEvent {
  /// The phone sent [entry].
  const new(this.entry);

  /// What was typed.
  final PhoneEntry entry;
}

/// Too many wrong codes were typed: the code is now [code]. The TV shows it,
/// and a new QR code.
final class PhoneCodeChanged extends PhoneFormEvent {
  /// The code is now [code].
  const new(this.code);

  /// The new code of the TV.
  final String code;
}

/// The form the phone opens to send a subscription to the TV, served by the
/// TV itself on the home network: what is typed never goes through the
/// Internet (DECISIONS.md, point 6).
///
/// It answers only while it is open, that is while the TV shows its QR code,
/// and only to a phone that knows the code of the TV: the QR code carries
/// it, a phone without a camera types it. After [wrongCodesAllowed] wrong
/// codes, a new one is drawn.
final class PhoneForm {
  new _(this._pages, this._host, this._random) {
    _code = _draw();
  }

  /// Opens the form at the address of the TV on the home network, on the
  /// first free port of [ports].
  ///
  /// Returns null when the TV has no address on the home network, or no
  /// port is free: the subscription is then typed with the remote.
  ///
  /// [host] and [bindAddress] stand in, in tests, for the address of the TV
  /// and for all its addresses. [random] draws the codes.
  static Future<PhoneForm?> open({
    required AppLocalizations text,
    String? tvName,
    List<int> ports = defaultPorts,
    InternetAddress? host,
    InternetAddress? bindAddress,
    Random? random,
  }) async {
    final address = host ?? pickLocalAddress(await _addresses());
    if (address == null) return null;
    final form = PhoneForm._(
      PhonePages(text, tvName: tvName),
      address,
      random ?? Random.secure(),
    );
    for (final port in ports) {
      try {
        form._server = await shelf_io.serve(
          form._handle,
          bindAddress ?? InternetAddress.anyIPv4,
          port,
        );
        return form;
      } on SocketException {
        // Taken by another app: the next port.
        continue;
      }
    }
    await form._events.close();
    return null;
  }

  /// The ports tried, the first one shown on the TV most of the time; the
  /// last one, 0, takes any free port.
  static const defaultPorts = [8642, 8643, 8644, 8645, 8646, 0];

  /// Wrong codes typed before a new code is drawn.
  static const wrongCodesAllowed = 5;

  /// The longest body the phone may send.
  static const int _longestBody = 16 * 1024;

  /// The address of the TV on the home network, among [addresses]: a private
  /// one first (192.168…, 10…, 172.16 to 172.31…), never the TV itself
  /// (127…) nor an address the TV gave itself without a network (169.254…).
  static InternetAddress? pickLocalAddress(
    Iterable<InternetAddress> addresses,
  ) {
    final usable = [
      for (final address in addresses)
        if (address.type == InternetAddressType.IPv4 &&
            !address.isLoopback &&
            !address.isLinkLocal)
          address,
    ];
    return usable.where(_isPrivate).firstOrNull ?? usable.firstOrNull;
  }

  final PhonePages _pages;
  final InternetAddress _host;
  final Random _random;
  final _events = StreamController<PhoneFormEvent>.broadcast();
  late final HttpServer _server;
  late String _code;
  var _wrongCodes = 0;

  /// What happens on the phone side.
  Stream<PhoneFormEvent> get events => _events.stream;

  /// The code of the TV, four digits.
  String get code => _code;

  /// The address a phone without a camera opens.
  Uri get address =>
      Uri(scheme: 'http', host: _host.address, port: _server.port);

  /// The address the QR code holds: the form, with the code of the TV.
  Uri get link => address.replace(path: '/', queryParameters: {'code': _code});

  /// Stops answering: the TV no longer shows the QR code.
  Future<void> close() async {
    await _server.close(force: true);
    await _events.close();
  }

  FutureOr<Response> _handle(Request request) {
    // Sent to another name than the address of the TV: a web page that
    // borrowed it, not the phone.
    if (request.requestedUri.host != _host.address) {
      return Response.forbidden(null, headers: _private);
    }
    return switch ((request.method, request.url.path)) {
      ('GET', '') => _page(request.url.queryParameters['code']),
      ('POST', 'send') => _receive(request),
      _ => Response.notFound(null, headers: _private),
    };
  }

  Response _page(String? typed) {
    final nonce = base64Url.encode([
      for (var i = 0; i < 16; i++) _random.nextInt(256),
    ]);
    final String page;
    if (typed == _code) {
      _tell(const PhoneConnected());
      page = _pages.form(code: _code, nonce: nonce);
    } else {
      if (typed != null) _wrongCode();
      page = _pages.codeStep(wrong: typed != null, nonce: nonce);
    }
    return Response.ok(
      page,
      headers: {
        ..._private,
        'content-type': 'text/html; charset=utf-8',
        'content-security-policy':
            "default-src 'none'; style-src 'nonce-$nonce'; "
            "script-src 'nonce-$nonce'; connect-src 'self'; "
            "form-action 'self'; base-uri 'none'; frame-ancestors 'none'",
      },
    );
  }

  Future<Response> _receive(Request request) async {
    final body = await _body(request);
    if (body == null) return Response(413, headers: _private);
    final Object? sent;
    try {
      sent = jsonDecode(utf8.decode(body));
    } on FormatException {
      return Response.badRequest(headers: _private);
    }
    if (sent case final Map<Object?, Object?> fields
        when fields['code'] == _code) {
      final entry = _entry(fields);
      if (entry == null) return Response.badRequest(headers: _private);
      _tell(PhoneEntryReceived(entry));
      return Response(204, headers: _private);
    }
    _wrongCode();
    return Response.forbidden(null, headers: _private);
  }

  void _wrongCode() {
    _wrongCodes++;
    if (_wrongCodes < wrongCodesAllowed) return;
    _wrongCodes = 0;
    _code = _draw();
    _tell(PhoneCodeChanged(_code));
  }

  void _tell(PhoneFormEvent event) {
    if (!_events.isClosed) _events.add(event);
  }

  String _draw() => _random.nextInt(10000).toString().padLeft(4, '0');

  /// The body of [request], or null when it is too long.
  static Future<Uint8List?> _body(Request request) async {
    final body = BytesBuilder(copy: false);
    await for (final chunk in request.read()) {
      body.add(chunk);
      if (body.length > _longestBody) return null;
    }
    return body.takeBytes();
  }

  /// What the phone typed, or null when a required field is missing.
  static PhoneEntry? _entry(Map<Object?, Object?> sent) {
    String? filled(Object? value) => switch (value) {
      final String text when text.trim().isNotEmpty => text.trim(),
      _ => null,
    };
    return switch (sent['kind']) {
      'credentials' => switch ((
        filled(sent['server']),
        filled(sent['username']),
        filled(sent['password']),
      )) {
        (final String server, final String username, final String password) =>
          PhoneCredentials(
            server: server,
            username: username,
            password: password,
          ),
        _ => null,
      },
      'link' => switch (filled(sent['playlist'])) {
        final String playlist => PhoneLink(
          playlist: playlist,
          guide: filled(sent['guide']),
        ),
        null => null,
      },
      _ => null,
    };
  }

  static Future<List<InternetAddress>> _addresses() async => [
    for (final interface in await NetworkInterface.list(
      type: InternetAddressType.IPv4,
    ))
      ...interface.addresses,
  ];

  static bool _isPrivate(InternetAddress address) =>
      switch (address.rawAddress) {
        [10, ...] => true,
        [172, final second, ...] => second >= 16 && second < 32,
        [192, 168, ...] => true,
        _ => false,
      };

  /// Nothing kept, nothing passed on.
  static const _private = {
    'cache-control': 'no-store',
    'referrer-policy': 'no-referrer',
    'x-content-type-options': 'nosniff',
  };
}
