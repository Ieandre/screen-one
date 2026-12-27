package org.screenone.app

import android.content.ActivityNotFoundException
import android.content.Context
import android.content.Intent
import android.graphics.Region
import android.net.ConnectivityManager
import android.net.NetworkCapabilities
import android.os.Build
import android.os.Bundle
import android.provider.Settings
import android.view.View
import android.view.ViewGroup.LayoutParams.MATCH_PARENT
import android.widget.FrameLayout
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.android.FlutterSurfaceView
import io.flutter.embedding.android.RenderMode
import io.flutter.embedding.android.TransparencyMode
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

/**
 * Draws Flutter on a transparent surface: the picture of the player lies under it, on a surface of its own, at the
 * definition of the stream (screen_one_player, DECISIONS.md, point 9). The screens paint their own background.
 *
 * It also tells the app what the system knows of the network (`DeviceNetwork`), installs its new versions
 * ([AppUpdater]), has the system listen to the viewer for the search ([VoiceSearch]), plays the sound of the opening
 * ([OpeningSound]), and hands the launch screen of the system over to the opening of the app without a fade.
 */
class MainActivity : FlutterActivity() {
    private var updater: AppUpdater? = null
    private var voice: VoiceSearch? = null
    private var sound: OpeningSound? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            // The first frame of Flutter shows the same S¹ at the same place (Ouverture.dc.html): the launch screen of
            // the system goes at once, rather than fading over it.
            splashScreen.setOnExitAnimationListener { it.remove() }
        }
        super.onCreate(savedInstanceState)
    }

    override fun getRenderMode() = RenderMode.surface

    override fun getTransparencyMode() = TransparencyMode.transparent

    /**
     * Puts the Flutter surface just under the window rather than over it, still over the picture of the player: the
     * window shows it through a hole ([SeeThrough]), and the system no longer composes the window. Over it, the
     * transparent surface left the window under it to be composed again at each frame, by the graphics processor on
     * many devices, which took from the app's own drawing (CLAUDE.md, « Performance »).
     */
    override fun onFlutterSurfaceViewCreated(flutterSurfaceView: FlutterSurfaceView) {
        super.onFlutterSurfaceViewCreated(flutterSurfaceView)
        flutterSurfaceView.setZOrderMediaOverlay(true)
    }

    /** The Flutter view, which [FlutterActivity] sets, in a [SeeThrough]. */
    override fun setContentView(view: View) {
        super.setContentView(SeeThrough(this).apply { addView(view, MATCH_PARENT, MATCH_PARENT) })
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "org.screenone.app/device")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "hasInternet" -> result.success(hasInternet())
                    "openNetworkSettings" -> {
                        openNetworkSettings()
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
        val updater = AppUpdater(this)
        this.updater?.close()
        this.updater = updater
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "org.screenone.app/update")
            .setMethodCallHandler(updater::handle)
        val voice = VoiceSearch(this)
        this.voice?.close()
        this.voice = voice
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "org.screenone.app/voice")
            .setMethodCallHandler(voice::handle)
        EventChannel(flutterEngine.dartExecutor.binaryMessenger, "org.screenone.app/voice/events")
            .setStreamHandler(voice)
        val sound = OpeningSound()
        this.sound?.close()
        this.sound = sound
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "org.screenone.app/sound")
            .setMethodCallHandler(sound::handle)
    }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<String>, grantResults: IntArray) {
        if (voice?.onPermissionsResult(requestCode, grantResults) == true) return
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
    }

    override fun onStop() {
        voice?.onStop()
        super.onStop()
    }

    override fun onDestroy() {
        updater?.close()
        updater = null
        voice?.close()
        voice = null
        sound?.close()
        sound = null
        super.onDestroy()
    }

    /**
     * Whether the active network reaches internet: true once the system has checked it, false without a network,
     * null when the system has not checked it (some boxes never do).
     */
    private fun hasInternet(): Boolean? {
        val connectivity = getSystemService(ConnectivityManager::class.java) ?: return null
        val network = connectivity.activeNetwork ?: return false
        val capabilities = connectivity.getNetworkCapabilities(network) ?: return false
        return when {
            capabilities.hasCapability(NetworkCapabilities.NET_CAPABILITY_VALIDATED) -> true
            capabilities.hasCapability(NetworkCapabilities.NET_CAPABILITY_INTERNET) -> null
            else -> false
        }
    }

    /** The settings of the network; on a box without them, the settings of the device. */
    private fun openNetworkSettings() {
        for (action in listOf(Settings.ACTION_WIRELESS_SETTINGS, Settings.ACTION_SETTINGS)) {
            try {
                startActivity(Intent(action))
                return
            } catch (missing: ActivityNotFoundException) {
                // This box has no such page: the next one.
                continue
            }
        }
    }
}

/**
 * Tells the window that it is transparent over its whole area: the surfaces under the window, Flutter's and the
 * player's, show through it, and the system leaves the window out. The Flutter surface tells the window the contrary,
 * to keep the highlight of TalkBack (flutter/flutter#73413), which the Flutter screens cover anyway.
 */
private class SeeThrough(context: Context) : FrameLayout(context) {
    private val location = IntArray(2)

    override fun gatherTransparentRegion(region: Region?): Boolean {
        super.gatherTransparentRegion(region)
        if (region != null && width > 0 && height > 0) {
            getLocationInWindow(location)
            region.op(location[0], location[1], location[0] + width, location[1] + height, Region.Op.UNION)
        }
        return false
    }
}
