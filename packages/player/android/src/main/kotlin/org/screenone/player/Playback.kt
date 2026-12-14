package org.screenone.player

import android.content.Context
import android.os.Handler
import android.os.Looper
import androidx.annotation.OptIn
import androidx.media3.common.AudioAttributes
import androidx.media3.common.C
import androidx.media3.common.Format
import androidx.media3.common.MediaItem
import androidx.media3.common.MimeTypes
import androidx.media3.common.PlaybackException
import androidx.media3.common.PlaybackParameters
import androidx.media3.common.Player
import androidx.media3.common.Timeline
import androidx.media3.common.TrackSelectionOverride
import androidx.media3.common.Tracks
import androidx.media3.common.VideoSize
import androidx.media3.common.text.CueGroup
import androidx.media3.common.util.StuckPlayerException
import androidx.media3.common.util.UnstableApi
import androidx.media3.datasource.DefaultHttpDataSource
import androidx.media3.datasource.HttpDataSource
import androidx.media3.exoplayer.DecoderReuseEvaluation
import androidx.media3.exoplayer.DefaultLoadControl
import androidx.media3.exoplayer.ExoPlayer
import androidx.media3.exoplayer.analytics.AnalyticsListener
import androidx.media3.exoplayer.mediacodec.MediaCodecInfo
import androidx.media3.exoplayer.mediacodec.MediaCodecSelector
import androidx.media3.exoplayer.source.DefaultMediaSourceFactory
import androidx.media3.exoplayer.trackselection.DefaultTrackSelector
import kotlin.math.roundToInt

/** A stream to play, as the Dart side asks for it. */
internal data class OpenRequest(
    /** The number the Dart side gives the stream; every message about it carries it. */
    val session: Int,
    val address: String,
    val live: Boolean,
    val hls: Boolean,
    val userAgent: String?,
    val headers: Map<String, String>,
    val startMs: Long?,
    val audioLanguages: List<String>,
    val subtitleLanguages: List<String>,
    val tunneling: Boolean,
    val engine: EngineSetup,
    /** The tallest picture chosen among the renditions of the stream, in lines; null for no limit. */
    val maxHeight: Int?,
) {
    /** Never shows the address or the headers: they hold the credentials of the source. */
    override fun toString() = "OpenRequest(session=$session, live=$live, hls=$hls)"
}

/** How much of a stream ExoPlayer receives before it plays, at its start and after it waited for data. */
@OptIn(UnstableApi::class)
internal enum class Reserve(val startMs: Int, val restartMs: Int) {
    /** Half the default: the stream starts sooner. */
    SHORT(500, 1_000),

    /** The default of ExoPlayer. */
    NORMAL(DefaultLoadControl.DEFAULT_BUFFER_FOR_PLAYBACK_MS, DefaultLoadControl.DEFAULT_BUFFER_FOR_PLAYBACK_AFTER_REBUFFER_MS),

    /** Four times the default, for an unsteady connection. */
    LONG(4_000, 8_000),
    ;

    companion object {
        /** The reserve named [name] on the Dart side. */
        fun named(name: String): Reserve = valueOf(name.uppercase())
    }
}

/** What an ExoPlayer is built with: changing it makes a new one, at the next stream. */
internal data class EngineSetup(
    /** Whether the chip decodes the picture; else the processor does, when it can. */
    val hardwareDecoding: Boolean,
    val reserve: Reserve,
)

/**
 * Plays the streams with ExoPlayer, one at a time, and tells the Dart side what happens through [emit].
 *
 * Everything runs on the main thread, as ExoPlayer asks.
 */
@OptIn(UnstableApi::class)
internal class Playback(private val context: Context, private val emit: (Map<String, Any?>) -> Unit) {
    private val gate = ConnectionGate()
    private val main = Handler(Looper.getMainLooper())
    private var player: ExoPlayer? = null
    private var builtWith: EngineSetup? = null
    private var trackSelector: DefaultTrackSelector? = null
    private var textRenderers = emptyList<ReadAheadTextRenderer>()
    private var host: VideoHost? = null
    private val period = Timeline.Period()

    /** The number the Dart side gave the current stream. */
    private var session = 0

    /** The number of the current stream for the [gate]: it only grows, whatever the Dart side does. */
    private var gateSession = 0L
    private var playing = false
    private var frameRateMatching = true
    private var pictureFit = PictureFit.ORIGINAL
    private var frameRate = 0f

    /** How fast the streams play: it holds from one to the next. */
    private var speed = 1f

    private val subtitles = DelayedSubtitles(
        object : Scheduler {
            override fun post(delayMs: Long, task: Runnable) {
                main.postDelayed(task, delayMs)
            }

            override fun cancel(task: Runnable) = main.removeCallbacks(task)
        },
        position = ::periodPositionUs,
        speed = { speed },
        playing = { player?.isPlaying == true },
        show = { lines -> send("cues", mapOf("lines" to lines)) },
    )

    /** Draws the picture on [host], or nowhere when null. */
    fun setHost(host: VideoHost?) {
        val player = player
        if (player != null) this.host?.detach(player)
        this.host = host
        host?.setPictureFit(pictureFit)
        if (host != null && player != null) {
            host.attach(player)
            host.show(playing)
            host.keepScreenOn(player.isPlaying)
        }
    }

    fun open(request: OpenRequest) {
        if (player != null && builtWith != request.engine) release()
        val player = player ?: build(request.engine)
        val trackSelector = trackSelector!!
        session = request.session
        playing = true
        frameRate = 0f
        gateSession++
        gate.begin(gateSession)
        subtitles.stop()
        trackSelector.parameters = trackSelector.buildUponParameters()
            .clearOverrides()
            // In tunnel mode the chip plays the sound at its own pace: another speed needs the tunnel off.
            // The decoders of the processor never play in tunnel mode.
            .setTunnelingEnabled(request.tunneling && request.engine.hardwareDecoding && speed == 1f)
            .setPreferredAudioLanguages(*request.audioLanguages.toTypedArray())
            .setPreferredTextLanguages(*request.subtitleLanguages.toTypedArray())
            .setTrackTypeDisabled(C.TRACK_TYPE_TEXT, request.subtitleLanguages.isEmpty())
            .apply {
                val maxHeight = request.maxHeight
                if (maxHeight == null) clearVideoSizeConstraints() else setMaxVideoSize(Int.MAX_VALUE, maxHeight)
            }
            .build()
        val http = DefaultHttpDataSource.Factory()
            .setAllowCrossProtocolRedirects(true)
            .setConnectTimeoutMs(CONNECT_TIMEOUT_MS)
            .setReadTimeoutMs(READ_TIMEOUT_MS)
            .setDefaultRequestProperties(request.headers)
        request.userAgent?.let(http::setUserAgent)
        val item = MediaItem.Builder().setUri(request.address)
        if (request.hls) item.setMimeType(MimeTypes.APPLICATION_M3U8)
        val source = DefaultMediaSourceFactory(GatedDataSource.Factory(http, gate, gateSession))
            .createMediaSource(item.build())
        player.setMediaSource(source, request.startMs ?: C.TIME_UNSET)
        player.setPlaybackSpeed(speed)
        player.prepare()
        player.playWhenReady = true
        host?.show(true)
    }

    fun play() {
        player?.play()
    }

    fun pause() {
        player?.pause()
    }

    fun seek(positionMs: Long) {
        player?.seekTo(positionMs)
    }

    /**
     * Plays the audio track, or shows the subtitle track, that [id] names in the last list sent, `group:track`; no
     * subtitles when [id] is null. An [id] from an older list, which the stream has changed since, is ignored: the new
     * list is on its way to the Dart side.
     */
    fun selectTrack(type: String, id: String?) {
        val player = player ?: return
        val trackSelector = trackSelector!!
        val trackType = if (type == "audio") C.TRACK_TYPE_AUDIO else C.TRACK_TYPE_TEXT
        val parameters = trackSelector.buildUponParameters()
        if (id == null) {
            parameters.clearOverridesOfType(trackType).setTrackTypeDisabled(trackType, true)
        } else {
            val (groupIndex, trackIndex) = id.split(':').map(String::toInt)
            val group = player.currentTracks.groups.getOrNull(groupIndex)
            if (group == null || group.type != trackType || trackIndex >= group.length) return
            parameters.setTrackTypeDisabled(trackType, false)
                .setOverrideForType(TrackSelectionOverride(group.mediaTrackGroup, trackIndex))
        }
        trackSelector.parameters = parameters.build()
        if (trackType == C.TRACK_TYPE_TEXT) subtitles.reset()
    }

    /** Plays the streams at [speed], from now on; the tunnel mode is left for this stream when it is not 1. */
    fun setSpeed(speed: Float) {
        this.speed = speed
        val player = player ?: return
        val trackSelector = trackSelector!!
        if (speed != 1f && trackSelector.parameters.tunnelingEnabled) {
            trackSelector.parameters = trackSelector.buildUponParameters().setTunnelingEnabled(false).build()
        }
        player.setPlaybackSpeed(speed)
    }

    /** Shows the subtitles [delayMs] later than the streams say, earlier when negative, from now on. */
    fun setSubtitleDelay(delayMs: Long) {
        subtitles.setDelay(delayMs * MICROS_PER_MILLI)
        for (renderer in textRenderers) renderer.readAheadUs = subtitles.readAheadUs
    }

    fun setFrameRateMatching(enabled: Boolean) {
        frameRateMatching = enabled
        if (!enabled) {
            host?.resetFrameRate()
        } else if (frameRate > 0f && playing) {
            host?.matchFrameRate(frameRate)
        }
    }

    /** How the picture fills the screen, from now on, whatever the stream. */
    fun setPictureFit(fit: PictureFit) {
        pictureFit = fit
        host?.setPictureFit(fit)
    }

    /** Closes the stream; the screen goes back to its own refresh rate. */
    fun stop() {
        playing = false
        gateSession++
        gate.begin(gateSession)
        main.removeCallbacks(progress)
        subtitles.stop()
        player?.stop()
        player?.clearMediaItems()
        host?.show(false)
        host?.keepScreenOn(false)
        host?.resetFrameRate()
    }

    /** Frees ExoPlayer; the next [open] makes a new one. */
    fun release() {
        stop()
        val player = player ?: return
        host?.detach(player)
        player.release()
        this.player = null
        builtWith = null
        trackSelector = null
        textRenderers = emptyList()
    }

    private fun build(setup: EngineSetup): ExoPlayer {
        val trackSelector = DefaultTrackSelector(context)
        val renderers = ReadAheadRenderersFactory(context)
        renderers.setEnableDecoderFallback(true)
        if (!setup.hardwareDecoding) renderers.setMediaCodecSelector(SoftwareFirst)
        val loadControl = DefaultLoadControl.Builder()
            .setTargetBufferBytes(TARGET_BUFFER_BYTES)
            .setBufferDurationsMs(
                DefaultLoadControl.DEFAULT_MIN_BUFFER_MS,
                DefaultLoadControl.DEFAULT_MAX_BUFFER_MS,
                setup.reserve.startMs,
                setup.reserve.restartMs,
            )
            .build()
        val player = ExoPlayer.Builder(context, renderers)
            .setTrackSelector(trackSelector)
            .setLoadControl(loadControl)
            .build()
        player.setAudioAttributes(
            AudioAttributes.Builder().setUsage(C.USAGE_MEDIA).setContentType(C.AUDIO_CONTENT_TYPE_MOVIE).build(),
            true,
        )
        player.addListener(listener)
        player.addAnalyticsListener(analytics)
        host?.attach(player)
        this.player = player
        builtWith = setup
        this.trackSelector = trackSelector
        textRenderers = renderers.textRenderers.toList()
        for (renderer in textRenderers) renderer.readAheadUs = subtitles.readAheadUs
        return player
    }

    /** Where the stream is, from the start of its period, as the times of the subtitles are told. */
    private fun periodPositionUs(): Long? {
        val player = player ?: return null
        if (!playing) return null
        val timeline = player.currentTimeline
        val periodStartUs =
            if (timeline.isEmpty) 0L else timeline.getPeriod(player.currentPeriodIndex, period).positionInWindowUs
        return player.currentPosition * MICROS_PER_MILLI - periodStartUs
    }

    private fun send(type: String, values: Map<String, Any?> = emptyMap()) {
        emit(values + mapOf("type" to type, "session" to session))
    }

    private fun sendState() {
        val player = player ?: return
        send("state", mapOf("state" to player.playbackState, "playWhenReady" to player.playWhenReady))
    }

    private fun sendProgress() {
        val player = player ?: return
        val duration = player.duration
        send(
            "progress",
            mapOf(
                "position" to player.currentPosition,
                "buffered" to player.bufferedPosition,
                "duration" to if (duration == C.TIME_UNSET) -1L else duration,
            ),
        )
    }

    /** Sends where the stream is, twice a second while it plays. */
    private val progress = object : Runnable {
        override fun run() {
            val player = player ?: return
            sendProgress()
            if (player.isPlaying) main.postDelayed(this, PROGRESS_INTERVAL_MS)
        }
    }

    private val listener = object : Player.Listener {
        /** The position and the length first: the new phase comes with them already known. */
        override fun onPlaybackStateChanged(playbackState: Int) {
            sendProgress()
            sendState()
        }

        override fun onPlayWhenReadyChanged(playWhenReady: Boolean, reason: Int) = sendState()

        /** Sends the position at once, then twice a second while the stream plays. */
        override fun onIsPlayingChanged(isPlaying: Boolean) {
            host?.keepScreenOn(isPlaying)
            main.removeCallbacks(progress)
            main.post(progress)
            subtitles.refresh()
        }

        override fun onPositionDiscontinuity(
            oldPosition: Player.PositionInfo,
            newPosition: Player.PositionInfo,
            reason: Int,
        ) {
            sendProgress()
            if (reason == Player.DISCONTINUITY_REASON_SEEK || reason == Player.DISCONTINUITY_REASON_SEEK_ADJUSTMENT) {
                subtitles.reset()
            }
        }

        override fun onPlaybackParametersChanged(playbackParameters: PlaybackParameters) {
            send("speed", mapOf("speed" to playbackParameters.speed.toDouble()))
            subtitles.refresh()
        }

        override fun onRenderedFirstFrame() = send("firstFrame")

        override fun onVideoSizeChanged(videoSize: VideoSize) {
            if (videoSize.width > 0 && videoSize.height > 0) {
                host?.setAspectRatio(videoSize.width * videoSize.pixelWidthHeightRatio / videoSize.height)
            }
        }

        override fun onTracksChanged(tracks: Tracks) = send("tracks", Messages.tracks(tracks))

        /** The subtitles go through their delay before they are sent. */
        override fun onCues(cueGroup: CueGroup) {
            val timeUs = cueGroup.presentationTimeUs.takeUnless { it == C.TIME_UNSET } ?: periodPositionUs() ?: return
            subtitles.add(timeUs, Messages.lines(cueGroup))
        }

        override fun onPlayerError(error: PlaybackException) = recover(error)
    }

    private val analytics = object : AnalyticsListener {
        override fun onVideoInputFormatChanged(
            eventTime: AnalyticsListener.EventTime,
            format: Format,
            decoderReuseEvaluation: DecoderReuseEvaluation?,
        ) {
            if (format.width <= 0 || format.height <= 0) return
            send("video", Messages.video(format))
            frameRate = format.frameRate.coerceAtLeast(0f)
            // A stream that does not tell its frame rate gets the screen's own rate, rather than the one of the
            // film played before it.
            if (frameRateMatching && frameRate > 0f) host?.matchFrameRate(frameRate) else host?.resetFrameRate()
        }
    }

    /**
     * Gets over the errors that have a cure, and sends the others.
     *
     * - A live stream that fell behind the window of its playlist starts again at the live edge.
     * - In tunnel mode, some streams do not play: a sound track that does not start, a decoder that refuses the
     *   stream, or no progress at all (DECISIONS.md, point 8). The stream starts again without the tunnel, where it was.
     */
    private fun recover(error: PlaybackException) {
        val player = player ?: return
        val trackSelector = trackSelector!!
        when {
            error.errorCode == PlaybackException.ERROR_CODE_BEHIND_LIVE_WINDOW -> {
                player.seekToDefaultPosition()
                player.prepare()
            }

            trackSelector.parameters.tunnelingEnabled && Messages.curedWithoutTunnel(error) -> {
                trackSelector.parameters = trackSelector.buildUponParameters().setTunnelingEnabled(false).build()
                player.prepare()
            }

            else -> send("error", Messages.error(error))
        }
    }

    private companion object {
        const val CONNECT_TIMEOUT_MS = 10_000
        const val READ_TIMEOUT_MS = 15_000
        const val PROGRESS_INTERVAL_MS = 500L
        const val MICROS_PER_MILLI = 1000L

        /** About half the default: the box has a Java heap of 256 MB (DECISIONS.md, point 8). */
        const val TARGET_BUFFER_BYTES = 64 * 1024 * 1024
    }
}

/**
 * The decoders of the processor first, then those of the chip, for the streams the processor cannot decode: the
 * chip of some devices decodes some streams badly.
 */
@OptIn(UnstableApi::class)
internal object SoftwareFirst : MediaCodecSelector {
    override fun getDecoderInfos(
        mimeType: String,
        requiresSecureDecoder: Boolean,
        requiresTunnelingDecoder: Boolean,
    ): List<MediaCodecInfo> = softwareFirst(
        MediaCodecSelector.DEFAULT.getDecoderInfos(mimeType, requiresSecureDecoder, requiresTunnelingDecoder),
    ) { it.softwareOnly }
}

/** [decoders] with those that [isSoftware] first, each group in its order. */
internal fun <T> softwareFirst(decoders: List<T>, isSoftware: (T) -> Boolean): List<T> =
    decoders.sortedBy { if (isSoftware(it)) 0 else 1 }

/** What the Dart side receives about the stream, as maps (see `exo_events.dart`). */
@OptIn(UnstableApi::class)
internal object Messages {
    private val imageSubtitles = setOf(
        MimeTypes.APPLICATION_PGS,
        MimeTypes.APPLICATION_DVBSUBS,
        MimeTypes.APPLICATION_VOBSUB,
    )

    fun tracks(tracks: Tracks): Map<String, Any?> {
        val audio = mutableListOf<Map<String, Any?>>()
        val text = mutableListOf<Map<String, Any?>>()
        tracks.groups.forEachIndexed { groupIndex, group ->
            val list = when (group.type) {
                C.TRACK_TYPE_AUDIO -> audio
                C.TRACK_TYPE_TEXT -> text
                else -> return@forEachIndexed
            }
            for (trackIndex in 0 until group.length) {
                val format = group.getTrackFormat(trackIndex)
                list.add(
                    mapOf(
                        "id" to "$groupIndex:$trackIndex",
                        "language" to format.language?.takeUnless { it == C.LANGUAGE_UNDETERMINED },
                        "label" to format.label,
                        "codec" to format.sampleMimeType,
                        "channels" to format.channelCount,
                        "selected" to group.isTrackSelected(trackIndex),
                        "supported" to group.isTrackSupported(trackIndex),
                        "forced" to (format.selectionFlags and C.SELECTION_FLAG_FORCED != 0),
                        "description" to (format.roleFlags and C.ROLE_FLAG_DESCRIBES_VIDEO != 0),
                        "image" to (format.sampleMimeType in imageSubtitles),
                    ),
                )
            }
        }
        return mapOf("audio" to audio, "text" to text)
    }

    /** The text of the subtitles on screen, line by line. Subtitles made of pictures come later. */
    fun lines(cues: CueGroup): List<String> =
        cues.cues.mapNotNull { it.text?.toString() }.flatMap { it.lines() }.map(String::trim).filter(String::isNotEmpty)

    fun video(format: Format): Map<String, Any?> = mapOf(
        "width" to (format.width * format.pixelWidthHeightRatio).roundToInt(),
        "height" to format.height,
        "frameRate" to format.frameRate.toDouble(),
        "hdr" to when {
            format.sampleMimeType == MimeTypes.VIDEO_DOLBY_VISION -> 3
            format.colorInfo?.colorTransfer == C.COLOR_TRANSFER_ST2084 -> 1
            format.colorInfo?.colorTransfer == C.COLOR_TRANSFER_HLG -> 2
            else -> 0
        },
        "codec" to format.sampleMimeType,
    )

    /** The error, without its message, which may hold the address of the stream. */
    fun error(error: PlaybackException): Map<String, Any?> = mapOf(
        "code" to error.errorCode,
        "name" to error.errorCodeName,
        "status" to causes(error).filterIsInstance<HttpDataSource.InvalidResponseCodeException>()
            .firstOrNull()?.responseCode,
        "stuck" to causes(error).any { it is StuckPlayerException },
    )

    /** Whether the stream may play without the tunnel mode (see `Playback.recover`). */
    fun curedWithoutTunnel(error: PlaybackException): Boolean =
        error.errorCode in tunnelErrors || causes(error).any { it is StuckPlayerException }

    private val tunnelErrors = setOf(
        PlaybackException.ERROR_CODE_AUDIO_TRACK_INIT_FAILED,
        PlaybackException.ERROR_CODE_AUDIO_TRACK_WRITE_FAILED,
        PlaybackException.ERROR_CODE_DECODER_INIT_FAILED,
        PlaybackException.ERROR_CODE_DECODING_FAILED,
    )

    private fun causes(error: Throwable): Sequence<Throwable> = generateSequence(error) { it.cause }.take(MAX_CAUSES)

    private const val MAX_CAUSES = 8
}
