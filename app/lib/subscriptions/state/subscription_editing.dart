import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:screen_one_core/screen_one_core.dart';

part 'subscription_editing.g.dart';

/// The subscription being edited, from the settings, through the screens
/// that add one (« Modifier l'abonnement »): it keeps its id, and what was
/// kept under it. Null to add a new one.
@Riverpod(keepAlive: true)
class SubscriptionEditing extends _$SubscriptionEditing {
  @override
  SourceId? build() => null;

  /// The screens that add a subscription edit [id].
  void edit(SourceId id) {
    if (id != state) state = id;
  }

  /// The screens that add a subscription add a new one.
  void add() => state = null;
}
