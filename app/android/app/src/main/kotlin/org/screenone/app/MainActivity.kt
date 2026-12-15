package org.screenone.app

import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.ConnectivityManager
import android.net.NetworkCapabilities
import android.os.Build
import android.os.Bundle
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.android.RenderMode
import io.flutter.embedding.android.TransparencyMode
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Draws Flutter on a transparent surface: the picture of the player lies under it, on a surface of its own, at the
 * definition of the stream (screen_one_player, DECISIONS.md, point 9). The screens paint their own background.
 *
 * It also tells the app what the system knows of the network (`DeviceNetwork`), installs its new versions
 * ([AppUpdater]), and hands the launch screen of the system over to the opening of the app without a fade.
 */
class MainActivity : FlutterActivity() {
    private var updater: AppUpdater? = null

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
    }

    override fun onDestroy() {
        updater?.close()
        updater = null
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
