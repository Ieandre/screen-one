import 'package:riverpod_annotation/riverpod_annotation.dart';

/// Reading a provider once, from a notifier.
extension ReadOnce on Ref {
  /// The value of [provider], kept alive until it comes: reading a provider
  /// that nothing listens to may never end, as it goes away at once, and
  /// watching it would build the notifier again at each change.
  Future<T> once<T>(ProviderListenable<Future<T>> provider) async {
    final subscription = listen(provider, (_, _) {});
    try {
      return await subscription.read();
    } finally {
      subscription.close();
    }
  }
}
