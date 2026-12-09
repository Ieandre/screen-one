package org.screenone.essais.essai_etape0

import android.os.Bundle
import android.os.Process
import android.os.SystemClock
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // Pendant l'essai, l'économiseur d'écran de Google TV ne doit pas couper les mesures.
        window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Âge du processus (ms) : /proc/uptime est interdit aux applis depuis Android 14.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "essai/age").setMethodCallHandler { _, res ->
            res.success(SystemClock.elapsedRealtime() - Process.getStartElapsedRealtime())
        }
    }
}
