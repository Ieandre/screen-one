import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:screen_one/search/data/voice_input.dart';
import 'package:screen_one/search/state/search_session.dart';

part 'voice_search.g.dart';

/// What listens to the viewer; null where the app has nothing for it, as on
/// a computer. Tests give their own.
@Riverpod(keepAlive: true)
VoiceInput? voiceInput(Ref ref) =>
    defaultTargetPlatform == TargetPlatform.android
    ? const AndroidVoiceInput()
    : null;

/// Whether the search offers the voice: only where the device can listen.
@riverpod
Future<bool> voiceSearchOffered(Ref ref) async =>
    await ref.watch(voiceInputProvider)?.isAvailable() ?? false;

/// What was [heard], as it would be typed: in lower case, and within
/// [searchQueryLength], cut between two words when it can be.
String typedFrom(String heard) {
  final typed = heard.toLowerCase().trim();
  if (typed.length <= searchQueryLength) return typed;
  // One character more: a word that ends right at the limit is whole.
  final cut = typed.substring(0, searchQueryLength + 1).lastIndexOf(' ');
  return typed.substring(0, cut > 0 ? cut : searchQueryLength).trimRight();
}
