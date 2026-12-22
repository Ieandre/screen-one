package org.screenone.app

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.ComponentName
import android.content.Intent
import android.content.pm.PackageManager
import android.speech.RecognizerIntent
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.Locale

/**
 * Has the system listen to the viewer, for the search.
 *
 * The system shows its own screen, opens the microphone (the one of the remote, on a TV box) and gives back the text it
 * understood: the app never hears the voice, and needs no permission for the microphone. A device without such a
 * screen tells so ([available]), and the search then offers no voice.
 */
internal class VoiceSearch(private val activity: Activity) : AutoCloseable {
    /** The answer the app waits for, while the system listens. */
    private var pending: MethodChannel.Result? = null

    fun handle(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "available" -> result.success(available())
            "listen" -> listen(call.argument<String>("language"), call.argument<String>("prompt"), result)
            else -> result.notImplemented()
        }
    }

    /** Takes what the screen of the system answered; false when it is the answer to another request. */
    fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?): Boolean {
        if (requestCode != REQUEST) return false
        val result = pending ?: return true
        pending = null
        when (resultCode) {
            Activity.RESULT_OK ->
                result.success(data?.getStringArrayListExtra(RecognizerIntent.EXTRA_RESULTS)?.firstOrNull())
            // Left without a word, or nothing understood.
            Activity.RESULT_CANCELED, RecognizerIntent.RESULT_NO_MATCH -> result.success(null)
            RecognizerIntent.RESULT_NETWORK_ERROR -> result.error(OFFLINE, "The speech needs the network.", null)
            else -> result.error(UNAVAILABLE, "The system could not listen: $resultCode.", null)
        }
        return true
    }

    override fun close() {
        pending?.success(null)
        pending = null
    }

    private fun available() = listener() != null

    /**
     * The screen that listens; null when the device has none.
     *
     * Several apps may have one: Google TV has its search and its speech synthesis. The system would then ask the viewer
     * which to open, each time: the search of the TV is taken, else the first.
     */
    private fun listener(): ComponentName? {
        val manager = activity.packageManager
        val request = Intent(RecognizerIntent.ACTION_RECOGNIZE_SPEECH)
        val screens = manager.queryIntentActivities(request, PackageManager.MATCH_DEFAULT_ONLY)
            .map { ComponentName(it.activityInfo.packageName, it.activityInfo.name) }
        // The only one, or the one the viewer chose; the question of the system is not one of them.
        val chosen = request.resolveActivity(manager)
        return screens.find { it == chosen }
            ?: screens.find { it.packageName == TV_SEARCH }
            ?: screens.firstOrNull()
    }

    private fun listen(language: String?, prompt: String?, result: MethodChannel.Result) {
        // A request the system never answered is over.
        close()
        val intent = Intent(RecognizerIntent.ACTION_RECOGNIZE_SPEECH)
            .setComponent(listener())
            .putExtra(RecognizerIntent.EXTRA_LANGUAGE_MODEL, RecognizerIntent.LANGUAGE_MODEL_WEB_SEARCH)
            .putExtra(RecognizerIntent.EXTRA_MAX_RESULTS, 1)
        if (language != null) intent.putExtra(RecognizerIntent.EXTRA_LANGUAGE, spoken(language))
        if (prompt != null) intent.putExtra(RecognizerIntent.EXTRA_PROMPT, prompt)
        pending = result
        try {
            activity.startActivityForResult(intent, REQUEST)
        } catch (missing: ActivityNotFoundException) {
            fail("No screen of the system listens.")
        } catch (refused: SecurityException) {
            fail("The system does not let the app have it listen.")
        }
    }

    private fun fail(message: String) {
        pending?.error(UNAVAILABLE, message, null)
        pending = null
    }

    /** [language] as spoken where the device is, when the device speaks it: « fr-CA » rather than « fr ». */
    private fun spoken(language: String): String {
        val device = Locale.getDefault()
        return if (device.language == Locale.forLanguageTag(language).language) device.toLanguageTag() else language
    }

    private companion object {
        /** Tells the answer of the system from those the plugins wait for. */
        const val REQUEST = 0x5631

        /** The search of Google TV and Android TV. */
        const val TV_SEARCH = "com.google.android.katniss"

        // What the app is told: `AndroidVoiceInput`.
        const val OFFLINE = "offline"
        const val UNAVAILABLE = "unavailable"
    }
}
