package org.screenone.player

import android.content.Context
import android.os.Looper
import androidx.annotation.OptIn
import androidx.media3.common.util.UnstableApi
import androidx.media3.exoplayer.DefaultRenderersFactory
import androidx.media3.exoplayer.ForwardingRenderer
import androidx.media3.exoplayer.Renderer
import androidx.media3.exoplayer.text.TextOutput
import java.util.TreeMap

/**
 * A renderer of subtitles that reads them [readAheadUs] ahead of the playback, to show them earlier than the stream
 * says: ExoPlayer has no delay of its own (DECISIONS.md, point 6).
 *
 * It reads what the player has already received: right after a seek, or when the data received ahead is short, the
 * first subtitles may come too late to be shown earlier.
 */
@OptIn(UnstableApi::class)
internal class ReadAheadTextRenderer(renderer: Renderer) : ForwardingRenderer(renderer) {
    /** Set on the main thread, read on the playback thread. */
    @Volatile
    var readAheadUs = 0L

    override fun render(positionUs: Long, elapsedRealtimeUs: Long) {
        super.render(positionUs + readAheadUs, elapsedRealtimeUs)
    }
}

/** The renderers of ExoPlayer, with the subtitles in [ReadAheadTextRenderer]s, kept in [textRenderers]. */
@OptIn(UnstableApi::class)
internal class ReadAheadRenderersFactory(context: Context) : DefaultRenderersFactory(context) {
    /** The renderers of subtitles of the player built from this factory. */
    val textRenderers = mutableListOf<ReadAheadTextRenderer>()

    override fun buildTextRenderers(
        context: Context,
        output: TextOutput,
        outputLooper: Looper,
        extensionRendererMode: Int,
        out: ArrayList<Renderer>,
    ) {
        val built = ArrayList<Renderer>()
        super.buildTextRenderers(context, output, outputLooper, extensionRendererMode, built)
        for (renderer in built) {
            val readAhead = ReadAheadTextRenderer(renderer)
            textRenderers.add(readAhead)
            out.add(readAhead)
        }
    }
}

/**
 * The subtitles of a stream along its time, in microseconds from the start of its period: each change, with the
 * lines shown from then on.
 */
internal class CueTimeline {
    private val changes = TreeMap<Long, List<String>>()

    /** From [timeUs] on, [lines] are shown; none when empty. */
    fun add(timeUs: Long, lines: List<String>) {
        changes[timeUs] = lines
    }

    /** Forgets every change: the stream jumped, or changed. */
    fun clear() = changes.clear()

    /** The lines shown at [timeUs]. */
    fun linesAt(timeUs: Long): List<String> = changes.floorEntry(timeUs)?.value ?: emptyList()

    /** When the lines change after [timeUs]; null when no change is known yet. */
    fun nextChangeAfter(timeUs: Long): Long? = changes.higherKey(timeUs)

    /** Forgets the changes before [timeUs], but the one still shown then. */
    fun forgetBefore(timeUs: Long) {
        val shown = changes.floorKey(timeUs) ?: return
        changes.headMap(shown).clear()
    }
}

/**
 * Shows the subtitles [delayUs] later than the stream says, earlier when it is negative: the lines the renderer gives
 * go through a [CueTimeline], read at the [position] of the playback, minus the delay. Each change is shown at its
 * time, by [show], on the thread of the [clock].
 *
 * Earlier subtitles are read ahead by the [ReadAheadTextRenderer]s; later ones are kept until their time.
 */
internal class DelayedSubtitles(
    private val clock: Scheduler,
    /** Where the playback is, from the start of its period; null without a stream. */
    private val position: () -> Long?,
    /** How fast the playback goes, while it is [playing]. */
    private val speed: () -> Float,
    private val playing: () -> Boolean,
    private val show: (List<String>) -> Unit,
) {
    private val timeline = CueTimeline()
    private var shown = emptyList<String>()
    private var delayUs = 0L

    /** How far ahead of the playback the renderers read: as far as the subtitles are shown earlier. */
    val readAheadUs get() = (-delayUs).coerceAtLeast(0L)

    /** Shows the subtitles [delayUs] later from now on. */
    fun setDelay(delayUs: Long) {
        this.delayUs = delayUs.coerceIn(-MAX_DELAY_US, MAX_DELAY_US)
        refresh()
    }

    /** The renderer gives [lines], shown from [timeUs] on. */
    fun add(timeUs: Long, lines: List<String>) {
        timeline.add(timeUs, lines)
        refresh()
    }

    /** The stream jumped, or its subtitles changed: what was received no longer holds. */
    fun reset() {
        timeline.clear()
        refresh()
    }

    /** No more stream: nothing is shown, nothing is waited for. */
    fun stop() {
        clock.cancel(tick)
        timeline.clear()
        shown = emptyList()
    }

    /** Shows the lines due now, and waits for the next change while the playback goes on. */
    fun refresh() {
        clock.cancel(tick)
        val position = position() ?: return
        val at = position - delayUs
        val lines = timeline.linesAt(at)
        if (lines != shown) {
            shown = lines
            show(lines)
        }
        // What may be shown again if the delay grows, up to its most.
        timeline.forgetBefore(position - MAX_DELAY_US)
        if (!playing()) return
        val next = timeline.nextChangeAfter(at) ?: return
        val waitMs = ((next - at) / speed().coerceAtLeast(MIN_SPEED) / MICROS_PER_MILLI).toLong()
        clock.post(waitMs.coerceIn(MIN_WAIT_MS, MAX_WAIT_MS), tick)
    }

    private val tick = Runnable { refresh() }

    companion object {
        /** The longest delay, each way (DECISIONS.md, point 6). */
        const val MAX_DELAY_US = 30_000_000L

        private const val MICROS_PER_MILLI = 1000f
        private const val MIN_SPEED = 0.1f
        private const val MIN_WAIT_MS = 10L

        /** The clock of the playback drifts a little: the lines due are checked again at least this often. */
        private const val MAX_WAIT_MS = 1000L
    }
}

/** Runs tasks later, on one thread: the main thread of Android, a stand-in in the tests. */
internal interface Scheduler {
    /** Runs [task] in [delayMs]. */
    fun post(delayMs: Long, task: Runnable)

    /** Forgets [task], if it waits. */
    fun cancel(task: Runnable)
}
