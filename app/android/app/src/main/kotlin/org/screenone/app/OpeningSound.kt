package org.screenone.app

import android.media.AudioAttributes
import android.media.AudioFormat
import android.media.AudioTimestamp
import android.media.AudioTrack
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.util.Log
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors

/**
 * Plays the sound of the opening, for `DeviceOpeningSound`.
 *
 * A silent track plays from [prepare] on: it keeps the sound output awake, which takes long to wake up on many boxes,
 * and tells how late the output is, for the picture to wait for the sound.
 */
internal class OpeningSound : AutoCloseable {
    private val work: ExecutorService = Executors.newSingleThreadExecutor()
    private val main = Handler(Looper.getMainLooper())

    /** On [work] only. */
    private val cues = mutableMapOf<String, AudioTrack>()
    private var silence: AudioTrack? = null

    fun handle(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "prepare" -> {
                val samples = call.arguments<Map<String, ByteArray>>().orEmpty()
                answer(result) { prepare(samples) }
            }
            "play" -> {
                val cue = call.arguments<String>()
                answer(result) { play(cue) }
            }
            "release" -> answer(result) {
                release()
                null
            }
            else -> result.notImplemented()
        }
    }

    override fun close() {
        work.execute(::release)
        work.shutdown()
    }

    /** Answers with what [task] returns, once done away from the thread of the interface. */
    private fun answer(result: MethodChannel.Result, task: () -> Int?) {
        work.execute {
            val latency = try {
                task()
            } catch (refused: RuntimeException) {
                // A box without a free sound output: the app opens in silence.
                Log.w(TAG, "The opening has no sound: ${refused.javaClass.simpleName}")
                release()
                null
            }
            main.post { result.success(latency) }
        }
    }

    private fun prepare(samples: Map<String, ByteArray>): Int {
        release()
        silence = track(ByteArray(SILENCE_FRAMES * FRAME_BYTES)).apply {
            setLoopPoints(0, SILENCE_FRAMES, -1)
            play()
        }
        samples.mapValuesTo(cues) { (_, bytes) -> track(bytes) }
        return USUAL_LATENCY_MS
    }

    private fun play(cue: String?): Int? {
        val track = cues[cue] ?: return null
        track.play()
        return latency()
    }

    private fun release() {
        cues.values.forEach(AudioTrack::release)
        cues.clear()
        silence?.release()
        silence = null
    }

    /** A track that holds [bytes] whole, ready to start at once. */
    private fun track(bytes: ByteArray): AudioTrack {
        val builder = AudioTrack.Builder()
            .setAudioAttributes(
                AudioAttributes.Builder()
                    .setUsage(AudioAttributes.USAGE_MEDIA)
                    .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                    .build(),
            )
            .setAudioFormat(
                AudioFormat.Builder()
                    .setEncoding(AudioFormat.ENCODING_PCM_16BIT)
                    .setSampleRate(SAMPLE_RATE)
                    .setChannelMask(AudioFormat.CHANNEL_OUT_STEREO)
                    .build(),
            )
            .setTransferMode(AudioTrack.MODE_STATIC)
            .setBufferSizeInBytes(bytes.size)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            builder.setPerformanceMode(AudioTrack.PERFORMANCE_MODE_LOW_LATENCY)
        }
        val track = builder.build()
        val written = track.write(bytes, 0, bytes.size)
        if (written != bytes.size) {
            track.release()
            throw IllegalStateException("The sound could not be loaded: $written")
        }
        return track
    }

    /**
     * How long what is played now takes to be heard, in milliseconds: how far the silence was read, less how far it
     * was let out. The usual latency while the box does not tell, or tells nonsense.
     */
    private fun latency(): Int {
        val silence = silence ?: return USUAL_LATENCY_MS
        val out = AudioTimestamp()
        if (!silence.getTimestamp(out) || out.framePosition <= 0) return USUAL_LATENCY_MS
        val outNow = out.framePosition + (System.nanoTime() - out.nanoTime) * SAMPLE_RATE / 1_000_000_000
        val ms = (silence.playbackHeadPosition - outNow) * 1000 / SAMPLE_RATE
        return if (ms in 1..LONGEST_LATENCY_MS) ms.toInt() else USUAL_LATENCY_MS
    }

    private companion object {
        const val TAG = "OpeningSound"
        const val SAMPLE_RATE = 48_000
        const val FRAME_BYTES = 4
        const val SILENCE_FRAMES = SAMPLE_RATE / 2
        const val USUAL_LATENCY_MS = 80
        const val LONGEST_LATENCY_MS = 400L
    }
}
