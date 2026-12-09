package org.screenone.app

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.android.RenderMode
import io.flutter.embedding.android.TransparencyMode

/**
 * Draws Flutter on a transparent surface: the picture of the player lies under it, on a surface of its own, at the
 * definition of the stream (screen_one_player, DECISIONS.md, point 9). The screens paint their own background.
 */
class MainActivity : FlutterActivity() {
    override fun getRenderMode() = RenderMode.surface

    override fun getTransparencyMode() = TransparencyMode.transparent
}
