package org.screenone.app

import android.Manifest
import android.app.Activity
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.speech.RecognitionListener
import android.speech.RecognizerIntent
import android.speech.SpeechRecognizer
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.Locale

/**
 * Has the speech service of the system listen to the viewer, for the search.
 *
 * The service opens the microphone (the one of the remote, on a TV box) and gives back the words it understands, as they
 * come: the app is never handed the sound, though the system asks the viewer to allow it the microphone, once. The app
 * shows the words itself: the voice screen of Google TV, asked first, understood what was said on the reference box,
 * then neither showed it nor gave it back.
 *
 * The app is told, on an event channel, how loud the voice is (a number, from 0 to 1) and all the words understood so
 * far (a text); the channel ends once the viewer has spoken, or said nothing.
 */
internal class VoiceSearch(private val activity: Activity) :
    EventChannel.StreamHandler,
    RecognitionListener,
    AutoCloseable {
    private val main = Handler(Looper.getMainLooper())

    /** Where the app listens to what is understood, and the language it asked for. */
    private var sink: EventChannel.EventSink? = null
    private var language: String? = null

    private var recognizer: SpeechRecognizer? = null

    /** Ends a search whose service says nothing more. */
    private val giveUp = Runnable { end() }

    fun handle(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "available" -> result.success(SpeechRecognizer.isRecognitionAvailable(activity))
            else -> result.notImplemented()
        }
    }

    override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
        sink = events
        language = arguments as? String
        if (activity.checkSelfPermission(Manifest.permission.RECORD_AUDIO) == PackageManager.PERMISSION_GRANTED) {
            start()
        } else {
            activity.requestPermissions(arrayOf(Manifest.permission.RECORD_AUDIO), REQUEST)
        }
    }

    override fun onCancel(arguments: Any?) {
        sink = null
        release()
    }

    /** Takes what the viewer answered for the microphone; false when it is the answer to another request. */
    fun onPermissionsResult(requestCode: Int, grants: IntArray): Boolean {
        if (requestCode != REQUEST) return false
        // Given up meanwhile.
        if (sink == null) return true
        when (grants.firstOrNull()) {
            PackageManager.PERMISSION_GRANTED -> start()
            // Left without an answer.
            null -> end()
            else -> fail(REFUSED, "The viewer does not allow the microphone.")
        }
        return true
    }

    /** Stops listening once the app is out of sight; not while the viewer answers for the microphone. */
    fun onStop() {
        if (recognizer != null) end()
    }

    override fun close() = end()

    private fun start() {
        release()
        val intent = Intent(RecognizerIntent.ACTION_RECOGNIZE_SPEECH)
            .putExtra(RecognizerIntent.EXTRA_LANGUAGE_MODEL, RecognizerIntent.LANGUAGE_MODEL_WEB_SEARCH)
            .putExtra(RecognizerIntent.EXTRA_PARTIAL_RESULTS, true)
            .putExtra(RecognizerIntent.EXTRA_MAX_RESULTS, 1)
        language?.let { intent.putExtra(RecognizerIntent.EXTRA_LANGUAGE, spoken(it)) }
        recognizer = SpeechRecognizer.createSpeechRecognizer(activity).also {
            it.setRecognitionListener(this)
            it.startListening(intent)
        }
    }

    private fun release() {
        main.removeCallbacks(giveUp)
        recognizer?.destroy()
        recognizer = null
    }

    private fun end() {
        release()
        sink?.endOfStream()
        sink = null
    }

    private fun fail(code: String, message: String) {
        release()
        sink?.error(code, message, null)
        sink?.endOfStream()
        sink = null
    }

    /** Tells the words of [results], if any. */
    private fun tell(results: Bundle?) {
        val words = results?.getStringArrayList(SpeechRecognizer.RESULTS_RECOGNITION)?.firstOrNull()
        if (!words.isNullOrBlank()) sink?.success(words)
    }

    /** [language] as spoken where the device is, when the device speaks it: « fr-CA » rather than « fr ». */
    private fun spoken(language: String): String {
        val device = Locale.getDefault()
        return if (device.language == Locale.forLanguageTag(language).language) device.toLanguageTag() else language
    }

    // ---------- What the speech service says

    override fun onRmsChanged(rmsdB: Float) {
        sink?.success(((rmsdB - QUIET) / (LOUD - QUIET)).coerceIn(0f, 1f).toDouble())
    }

    override fun onPartialResults(partialResults: Bundle?) = tell(partialResults)

    override fun onEndOfSpeech() {
        main.removeCallbacks(giveUp)
        main.postDelayed(giveUp, ANSWER_MS)
    }

    override fun onResults(results: Bundle?) {
        tell(results)
        end()
    }

    override fun onError(error: Int) {
        when (error) {
            // Nothing said, or nothing understood.
            SpeechRecognizer.ERROR_NO_MATCH, SpeechRecognizer.ERROR_SPEECH_TIMEOUT -> end()
            SpeechRecognizer.ERROR_NETWORK, SpeechRecognizer.ERROR_NETWORK_TIMEOUT ->
                fail(OFFLINE, "The speech service needs the network.")
            SpeechRecognizer.ERROR_INSUFFICIENT_PERMISSIONS ->
                fail(REFUSED, "The speech service may not use the microphone.")
            SpeechRecognizer.ERROR_LANGUAGE_NOT_SUPPORTED, SpeechRecognizer.ERROR_LANGUAGE_UNAVAILABLE ->
                if (language == null) {
                    fail(UNAVAILABLE, "The speech service has no language.")
                } else {
                    // The language of the device, rather than the one of the app.
                    language = null
                    main.post { if (sink != null) start() }
                }
            else -> fail(UNAVAILABLE, "The speech service could not listen: $error.")
        }
    }

    override fun onReadyForSpeech(params: Bundle?) = Unit

    override fun onBeginningOfSpeech() = Unit

    override fun onBufferReceived(buffer: ByteArray?) = Unit

    override fun onEvent(eventType: Int, params: Bundle?) = Unit

    private companion object {
        /** Tells the answer for the microphone from those the plugins wait for. */
        const val REQUEST = 0x5631

        /** How long the service may take to answer, once the viewer stopped speaking. */
        const val ANSWER_MS = 4000L

        /** The level of a silence, and of a loud voice, as the speech services tell it. */
        const val QUIET = -2f
        const val LOUD = 10f

        // What the app is told: `AndroidVoiceInput`.
        const val OFFLINE = "offline"
        const val REFUSED = "refused"
        const val UNAVAILABLE = "unavailable"
    }
}
