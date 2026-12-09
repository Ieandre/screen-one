import 'dart:convert';
import 'dart:io';

import 'package:screen_one/first_launch/data/phone_form.dart';

// The phone, in tests: what its browser sends to the form of the TV.

/// What the TV answered: its status, its page and its headers.
typedef PhoneAnswer = ({int status, String body, HttpHeaders headers});

/// Opens [uri], as the phone does, sent to [host] if given.
Future<PhoneAnswer> getPage(Uri uri, {String? host}) async {
  final client = HttpClient();
  try {
    final request = await client.getUrl(uri);
    if (host != null) request.headers.host = host;
    final response = await request.close();
    return (
      status: response.statusCode,
      body: await utf8.decodeStream(response),
      headers: response.headers,
    );
  } finally {
    client.close(force: true);
  }
}

/// Sends [sent], as JSON, as the phone does; returns the status.
Future<int> sendToForm(PhoneForm form, Object? sent) =>
    sendBytesToForm(form, utf8.encode(jsonEncode(sent)));

/// Sends [body] as it is; returns the status.
Future<int> sendBytesToForm(PhoneForm form, List<int> body) async {
  final client = HttpClient();
  try {
    final request = await client.postUrl(form.address.replace(path: '/send'))
      ..headers.contentType = ContentType.json
      ..add(body);
    final response = await request.close();
    await response.drain<void>();
    return response.statusCode;
  } finally {
    client.close(force: true);
  }
}
