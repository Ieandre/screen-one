import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

/// The color of the avatar of [profile].
AvatarColor avatarColorOf(Profile profile) => avatarColorAt(profile.color);

/// The color of the avatars at [index], among [AvatarColor.values].
AvatarColor avatarColorAt(int index) =>
    AvatarColor.values[index % AvatarColor.values.length];

/// Under the avatar of a child's profile: « Enfant, jusqu'à 10 ans »; null
/// for a grown-up's.
String? kidDetailOf(AppLocalizations text, KidLimit kid) => switch (kid) {
  KidLimit.none => null,
  KidLimit.upTo10 => text.profileKidUpTo10Label,
  KidLimit.upTo12 => text.profileKidUpTo12Label,
};

/// Selects [node] once the screen is built again, and shows it. A panel
/// that opens or closes lets what it holds, or the screen under it, be
/// selected only then: asked before, the selection would be lost. A panel
/// that slides in builds its choices a frame later: tried for a few
/// [frames].
void selectOnceBuilt(FocusNode node, {int frames = 3}) {
  WidgetsBinding.instance
    ..addPostFrameCallback((_) {
      if (node.hasFocus) return;
      if (node.context?.mounted ?? false) {
        node.requestFocus();
      } else if (frames > 1) {
        selectOnceBuilt(node, frames: frames - 1);
      }
    })
    ..scheduleFrame();
}

/// A message shown a while at the top of a screen: « Profil « Léo » créé ».
mixin ShownMessage<T extends StatefulWidget> on State<T> {
  String? _message;
  var _messageShown = false;
  Timer? _hideMessage;

  /// The message, shown or fading out.
  Widget? get messageToast => switch (_message) {
    final message? => NotificationToast(message, visible: _messageShown),
    null => null,
  };

  /// Shows [message] for a while.
  void showMessage(String message) {
    setState(() {
      _message = message;
      _messageShown = true;
    });
    _hideMessage?.cancel();
    _hideMessage = Timer(ScreenOneMotion.notification, () {
      if (mounted) setState(() => _messageShown = false);
    });
  }

  @override
  void dispose() {
    _hideMessage?.cancel();
    super.dispose();
  }
}
