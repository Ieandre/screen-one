package org.screenone.player

import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * The player of Screen One on Android: ExoPlayer, driven from `exo_media_player.dart`.
 *
 * Commands come on the method channel; what happens to the stream goes back on the event channel. The picture is
 * drawn under the Flutter screens of the activity (see [VideoLayer]).
 */
class ScreenOnePlayerPlugin : FlutterPlugin, ActivityAware, MethodChannel.MethodCallHandler, EventChannel.StreamHandler {
    private var methods: MethodChannel? = null
    private var events: EventChannel? = null
    private var sink: EventChannel.EventSink? = null
    private var playback: Playback? = null
    private var layer: VideoLayer? = null

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        RedactingLogger.install()
        playback = Playback(binding.applicationContext) { event -> sink?.success(event) }
        methods = MethodChannel(binding.binaryMessenger, METHODS).also { it.setMethodCallHandler(this) }
        events = EventChannel(binding.binaryMessenger, EVENTS).also { it.setStreamHandler(this) }
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        methods?.setMethodCallHandler(null)
        events?.setStreamHandler(null)
        methods = null
        events = null
        playback?.release()
        playback = null
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        val layer = VideoLayer(binding.activity)
        this.layer = layer
        playback?.setHost(layer)
    }

    override fun onDetachedFromActivityForConfigChanges() = onDetachedFromActivity()

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) = onAttachedToActivity(binding)

    override fun onDetachedFromActivity() {
        playback?.setHost(null)
        layer?.remove()
        layer = null
    }

    override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
        sink = events
    }

    override fun onCancel(arguments: Any?) {
        sink = null
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        val playback = playback ?: return result.error("detached", "The player is detached from the engine.", null)
        when (call.method) {
            "open" -> playback.open(openRequest(call))
            "play" -> playback.play()
            "pause" -> playback.pause()
            "seek" -> playback.seek(call.argument<Number>("ms")!!.toLong())
            "selectTrack" -> playback.selectTrack(call.argument<String>("type")!!, call.argument<String>("id"))
            "frameRateMatching" -> playback.setFrameRateMatching(call.argument<Boolean>("enabled")!!)
            "pictureFit" -> playback.setPictureFit(PictureFit.named(call.argument<String>("fit")!!))
            "speed" -> playback.setSpeed(call.argument<Number>("speed")!!.toFloat())
            "subtitleDelay" -> playback.setSubtitleDelay(call.argument<Number>("ms")!!.toLong())
            "stop" -> playback.stop()
            "release" -> playback.release()
            else -> return result.notImplemented()
        }
        result.success(null)
    }

    private fun openRequest(call: MethodCall) = OpenRequest(
        session = call.argument<Int>("session")!!,
        address = call.argument<String>("address")!!,
        live = call.argument<Boolean>("live")!!,
        hls = call.argument<Boolean>("hls")!!,
        userAgent = call.argument<String>("userAgent"),
        headers = call.argument<Map<String, String>>("headers")!!,
        startMs = call.argument<Number>("startMs")?.toLong(),
        audioLanguages = call.argument<List<String>>("audioLanguages")!!,
        subtitleLanguages = call.argument<List<String>>("subtitleLanguages")!!,
        tunneling = call.argument<Boolean>("tunneling")!!,
        engine = EngineSetup(
            hardwareDecoding = call.argument<Boolean>("hardwareDecoding")!!,
            reserve = Reserve.named(call.argument<String>("reserve")!!),
        ),
        maxHeight = call.argument<Int>("maxHeight"),
    )

    private companion object {
        const val METHODS = "org.screenone.player"
        const val EVENTS = "org.screenone.player/events"
    }
}
