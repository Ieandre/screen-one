package org.screenone.essais.essai_exo

import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.os.SystemClock
import android.view.Gravity
import android.view.SurfaceView
import android.view.View
import android.view.WindowManager
import android.widget.FrameLayout
import androidx.media3.common.AudioAttributes
import androidx.media3.common.C
import androidx.media3.common.Format
import androidx.media3.common.MediaItem
import androidx.media3.common.MimeTypes
import androidx.media3.common.PlaybackException
import androidx.media3.common.Player
import androidx.media3.common.TrackSelectionOverride
import androidx.media3.common.Tracks
import androidx.media3.common.VideoSize
import androidx.media3.common.text.CueGroup
import androidx.media3.common.util.UnstableApi
import androidx.media3.datasource.DefaultHttpDataSource
import androidx.media3.exoplayer.DecoderReuseEvaluation
import androidx.media3.exoplayer.DefaultLoadControl
import androidx.media3.exoplayer.DefaultRenderersFactory
import androidx.media3.exoplayer.ExoPlayer
import androidx.media3.exoplayer.analytics.AnalyticsListener
import androidx.media3.exoplayer.source.DefaultMediaSourceFactory
import androidx.media3.exoplayer.trackselection.DefaultTrackSelector
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.android.RenderMode
import io.flutter.embedding.android.TransparencyMode
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

/**
 * Essai de lecture (étape 0) avec ExoPlayer (Jetpack Media3).
 *
 * Mise en couches : la vidéo a sa propre surface (SurfaceView), composée par la puce de la box à la résolution de la
 * vidéo ; l'interface Flutter est dessinée sur une surface transparente placée au-dessus. Aucune vue native n'est
 * insérée dans l'arbre de Flutter : pas de « platform view ».
 *
 * Le lecteur ne journalise jamais l'adresse du flux ; les messages d'erreur sont masqués côté Dart.
 */
@UnstableApi
class MainActivity : FlutterActivity() {
    private lateinit var video: SurfaceView
    private var player: ExoPlayer? = null
    private var gen = 0
    private var sink: EventChannel.EventSink? = null
    private val main = Handler(Looper.getMainLooper())
    private var t0 = 0L
    private var posPret = -1L
    private var demarre = false
    private var chutes = 0
    private var tour = 0
    private var aspect = 16f / 9f

    override fun getRenderMode() = RenderMode.surface

    override fun getTransparencyMode() = TransparencyMode.transparent

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // Pendant l'essai, l'économiseur d'écran de Google TV ne doit pas couper la lecture.
        window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
        video = SurfaceView(this)
        val racine = findViewById<FrameLayout>(android.R.id.content)
        racine.addView(video, 0, FrameLayout.LayoutParams(PLEIN, PLEIN, Gravity.CENTER))
        racine.addOnLayoutChangeListener { _, _, _, _, _, _, _, _, _ -> video.post { ajuster() } }
    }

    override fun onDestroy() {
        liberer()
        super.onDestroy()
    }

    /** La vidéo garde ses proportions : la surface est centrée et réduite à la bonne forme. */
    private fun ajuster() {
        val racine = video.parent as? View ?: return
        val w = racine.width
        val h = racine.height
        if (w == 0 || h == 0) return
        val (lw, lh) = if (w.toFloat() / h > aspect) (h * aspect).toInt() to h else w to (w / aspect).toInt()
        val lp = video.layoutParams as FrameLayout.LayoutParams
        if (lp.width != lw || lp.height != lh) {
            lp.width = lw
            lp.height = lh
            lp.gravity = Gravity.CENTER
            video.layoutParams = lp
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val m = flutterEngine.dartExecutor.binaryMessenger
        EventChannel(m, "essai/exo/evenements").setStreamHandler(object : EventChannel.StreamHandler {
            override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
                sink = events
            }

            override fun onCancel(arguments: Any?) {
                sink = null
            }
        })
        MethodChannel(m, "essai/exo").setMethodCallHandler { call, res ->
            when (call.method) {
                "ouvrir" -> {
                    ouvrir(
                        call.argument<Int>("gen")!!,
                        call.argument<String>("url")!!,
                        call.argument<String>("ua"),
                        call.argument<Boolean>("tunnel") == true,
                        call.argument<Boolean>("hls") == true,
                    )
                    res.success(null)
                }
                "liberer" -> {
                    liberer()
                    res.success(null)
                }
                "saut" -> {
                    player?.seekTo(call.argument<Number>("ms")!!.toLong())
                    res.success(null)
                }
                "audio" -> res.success(choisir(C.TRACK_TYPE_AUDIO, call.argument<Int>("i")!!))
                "texte" -> res.success(choisir(C.TRACK_TYPE_TEXT, call.argument<Int>("i")!!))
                "ecran" -> res.success(ecran())
                "fiche" -> res.success(fiche())
                "frequence" -> res.success(frequence(call.argument<Double>("ips") ?: 0.0))
                else -> res.notImplemented()
            }
        }
    }

    private fun envoyer(g: Int, type: String, d: Map<String, Any?> = emptyMap()) {
        sink?.success(HashMap<String, Any?>(d).apply {
            put("t", type)
            put("gen", g)
        })
    }

    private fun ouvrir(g: Int, url: String, ua: String?, tunnel: Boolean, hls: Boolean) {
        liberer()
        gen = g
        t0 = SystemClock.elapsedRealtime()
        posPret = -1
        demarre = false
        chutes = 0
        val http = DefaultHttpDataSource.Factory()
            .setAllowCrossProtocolRedirects(true)
            .setConnectTimeoutMs(10_000)
            .setReadTimeoutMs(15_000)
        if (ua != null) http.setUserAgent(ua)
        val selecteur = DefaultTrackSelector(this)
        selecteur.setParameters(
            selecteur.buildUponParameters()
                .setTunnelingEnabled(tunnel)
                .setTrackTypeDisabled(C.TRACK_TYPE_TEXT, true),
        )
        // Mémoire tampon plafonnée à 64 Mo (au lieu d'environ 130 Mo par défaut) : la box n'a que 256 Mo de tas Java.
        val tampon = DefaultLoadControl.Builder().setTargetBufferBytes(64 * 1024 * 1024).build()
        val p = ExoPlayer.Builder(this, DefaultRenderersFactory(this).setEnableDecoderFallback(true))
            .setMediaSourceFactory(DefaultMediaSourceFactory(http))
            .setTrackSelector(selecteur)
            .setLoadControl(tampon)
            .build()
        p.setAudioAttributes(
            AudioAttributes.Builder().setUsage(C.USAGE_MEDIA).setContentType(C.AUDIO_CONTENT_TYPE_MOVIE).build(),
            true,
        )
        p.addListener(ecouteur(g, p))
        p.addAnalyticsListener(analyse(g))
        p.setVideoSurfaceView(video)
        val item = MediaItem.Builder().setUri(url)
        if (hls) item.setMimeType(MimeTypes.APPLICATION_M3U8)
        p.setMediaItem(item.build())
        p.prepare()
        p.playWhenReady = true
        player = p
        main.post(boucle)
    }

    private fun liberer() {
        main.removeCallbacks(boucle)
        player?.release()
        player = null
    }

    /** Toutes les 50 ms : démarrage (la lecture avance), et toutes les 100 ms l'état envoyé à Flutter. */
    private val boucle = object : Runnable {
        override fun run() {
            val p = player ?: return
            val pos = p.currentPosition
            if (!demarre && posPret >= 0 && p.isPlaying && pos > posPret) {
                demarre = true
                envoyer(gen, "demarrage", mapOf("ms" to SystemClock.elapsedRealtime() - t0))
            }
            if (++tour % 2 == 0) {
                envoyer(
                    gen, "etat",
                    mapOf(
                        "pos" to pos,
                        "tampon" to p.bufferedPosition - pos,
                        "etat" to p.playbackState,
                        "lecture" to p.isPlaying,
                        "chutes" to chutes,
                        "duree" to p.duration,
                    ),
                )
            }
            main.postDelayed(this, 50)
        }
    }

    private fun ecouteur(g: Int, p: ExoPlayer) = object : Player.Listener {
        override fun onPlaybackStateChanged(playbackState: Int) {
            if (playbackState == Player.STATE_READY && posPret < 0) posPret = p.currentPosition
        }

        override fun onPlayerError(error: PlaybackException) {
            envoyer(g, "erreur", mapOf("code" to error.errorCodeName, "message" to "${error.message} / ${error.cause}"))
        }

        override fun onRenderedFirstFrame() {
            envoyer(g, "premiere_image", mapOf("ms" to SystemClock.elapsedRealtime() - t0))
        }

        override fun onVideoSizeChanged(videoSize: VideoSize) {
            if (videoSize.width > 0 && videoSize.height > 0) {
                aspect = videoSize.width * videoSize.pixelWidthHeightRatio / videoSize.height
                video.post { ajuster() }
            }
        }

        override fun onTracksChanged(tracks: Tracks) {
            envoyer(g, "pistes", pistes(tracks))
        }

        override fun onCues(cueGroup: CueGroup) {
            val texte = cueGroup.cues.mapNotNull { it.text?.toString() }.joinToString("\n").trim()
            envoyer(g, "cues", mapOf("texte" to texte, "image" to cueGroup.cues.any { it.bitmap != null }))
        }
    }

    private fun analyse(g: Int) = object : AnalyticsListener {
        override fun onVideoDecoderInitialized(
            eventTime: AnalyticsListener.EventTime,
            decoderName: String,
            initializedTimestampMs: Long,
            initializationDurationMs: Long,
        ) {
            envoyer(g, "decodeur", mapOf("piste" to "video", "nom" to decoderName))
        }

        override fun onAudioDecoderInitialized(
            eventTime: AnalyticsListener.EventTime,
            decoderName: String,
            initializedTimestampMs: Long,
            initializationDurationMs: Long,
        ) {
            envoyer(g, "decodeur", mapOf("piste" to "audio", "nom" to decoderName))
        }

        override fun onVideoInputFormatChanged(
            eventTime: AnalyticsListener.EventTime,
            format: Format,
            decoderReuseEvaluation: DecoderReuseEvaluation?,
        ) {
            envoyer(
                g, "format",
                mapOf(
                    "piste" to "video",
                    "mime" to format.sampleMimeType,
                    "codecs" to format.codecs,
                    "w" to format.width,
                    "h" to format.height,
                    "fps" to format.frameRate.toDouble(),
                    "transfert" to (format.colorInfo?.colorTransfer ?: -1),
                    "debit" to format.bitrate,
                ),
            )
        }

        override fun onAudioInputFormatChanged(
            eventTime: AnalyticsListener.EventTime,
            format: Format,
            decoderReuseEvaluation: DecoderReuseEvaluation?,
        ) {
            envoyer(
                g, "format",
                mapOf("piste" to "audio", "mime" to format.sampleMimeType, "canaux" to format.channelCount),
            )
        }

        override fun onDroppedVideoFrames(eventTime: AnalyticsListener.EventTime, droppedFrames: Int, elapsedMs: Long) {
            chutes += droppedFrames
        }
    }

    private fun pistes(t: Tracks): Map<String, Any?> {
        fun liste(type: Int) = t.groups.filter { it.type == type }.map { gr ->
            val f = gr.getTrackFormat(0)
            mapOf(
                "langue" to f.language,
                "mime" to f.sampleMimeType,
                "codecs" to f.codecs,
                "label" to f.label,
                "force" to ((f.selectionFlags and C.SELECTION_FLAG_FORCED) != 0),
                "choisie" to gr.isSelected,
                "lisible" to gr.isTrackSupported(0),
                "canaux" to f.channelCount,
            )
        }
        return mapOf("audio" to liste(C.TRACK_TYPE_AUDIO), "texte" to liste(C.TRACK_TYPE_TEXT))
    }

    /** Choisit la i-ème piste audio ou de sous-titres ; i < 0 coupe les sous-titres. */
    private fun choisir(type: Int, i: Int): Map<String, Any?> {
        val p = player ?: return mapOf("ok" to false)
        val groupes = p.currentTracks.groups.filter { it.type == type }
        val b = p.trackSelectionParameters.buildUpon()
        if (i < 0 || i >= groupes.size) {
            b.clearOverridesOfType(type)
            if (type == C.TRACK_TYPE_TEXT) b.setTrackTypeDisabled(type, true)
            p.trackSelectionParameters = b.build()
            return mapOf("ok" to (i < 0))
        }
        val gr = groupes[i]
        b.setTrackTypeDisabled(type, false).setOverrideForType(TrackSelectionOverride(gr.mediaTrackGroup, 0))
        p.trackSelectionParameters = b.build()
        return mapOf("ok" to true, "lisible" to gr.isTrackSupported(0))
    }

    /** Écran : formats HDR acceptés (1 Dolby Vision, 2 HDR10, 3 HLG, 4 HDR10+) et mode d'affichage. */
    @Suppress("DEPRECATION")
    private fun ecran(): Map<String, Any?> {
        val d = if (Build.VERSION.SDK_INT >= 30) display else windowManager.defaultDisplay
        val mode = d?.mode
        return mapOf(
            "hdr" to (d?.hdrCapabilities?.supportedHdrTypes?.toList() ?: emptyList<Int>()),
            "w" to mode?.physicalWidth,
            "h" to mode?.physicalHeight,
            "hz" to mode?.refreshRate?.toDouble(),
        )
    }

    /** Device sheet, kept on the PC so that the app can be designed without the box. */
    @Suppress("DEPRECATION")
    private fun fiche(): Map<String, Any?> {
        val decodeurs = mutableListOf<Map<String, Any?>>()
        for (info in android.media.MediaCodecList(android.media.MediaCodecList.ALL_CODECS).codecInfos) {
            if (info.isEncoder) continue
            for (type in info.supportedTypes) {
                val caps = try { info.getCapabilitiesForType(type) } catch (e: Exception) { null } ?: continue
                val v = caps.videoCapabilities
                decodeurs.add(mapOf(
                    "nom" to info.name,
                    "type" to type,
                    "materiel" to (if (Build.VERSION.SDK_INT >= 29) info.isHardwareAccelerated else null),
                    "alias" to (if (Build.VERSION.SDK_INT >= 29) info.isAlias else null),
                    "largeur_max" to v?.supportedWidths?.upper,
                    "hauteur_max" to v?.supportedHeights?.upper,
                    "ips_max_4k" to (try { v?.getSupportedFrameRatesFor(3840, 2160)?.upper } catch (e: Exception) { null }),
                    "ips_max_1080p" to (try { v?.getSupportedFrameRatesFor(1920, 1080)?.upper } catch (e: Exception) { null }),
                    "profils" to caps.profileLevels.map { "${it.profile}/${it.level}" }.distinct(),
                    "tunnel" to caps.isFeatureSupported(android.media.MediaCodecInfo.CodecCapabilities.FEATURE_TunneledPlayback),
                    "securise" to caps.isFeatureSupported(android.media.MediaCodecInfo.CodecCapabilities.FEATURE_SecurePlayback),
                    "canaux_max" to caps.audioCapabilities?.maxInputChannelCount,
                    "instances_max" to caps.maxSupportedInstances,
                ))
            }
        }
        val am = getSystemService(AUDIO_SERVICE) as android.media.AudioManager
        val sorties = am.getDevices(android.media.AudioManager.GET_DEVICES_OUTPUTS).map {
            mapOf("type" to it.type, "nom" to it.productName.toString(), "encodages" to it.encodings.toList(),
                "canaux" to it.channelCounts.toList(), "frequences" to it.sampleRates.toList())
        }
        // Audio sent untouched to the TV or amplifier (passthrough), for each format, in 5.1 at 48 kHz.
        val direct = mutableMapOf<String, Any?>()
        if (Build.VERSION.SDK_INT >= 29) {
            val attrs = android.media.AudioAttributes.Builder()
                .setUsage(android.media.AudioAttributes.USAGE_MEDIA)
                .setContentType(android.media.AudioAttributes.CONTENT_TYPE_MOVIE).build()
            val formats = listOf(
                "ac3" to android.media.AudioFormat.ENCODING_AC3,
                "eac3" to android.media.AudioFormat.ENCODING_E_AC3,
                "eac3_joc" to android.media.AudioFormat.ENCODING_E_AC3_JOC,
                "dts" to android.media.AudioFormat.ENCODING_DTS,
                "dts_hd" to android.media.AudioFormat.ENCODING_DTS_HD,
                "truehd" to android.media.AudioFormat.ENCODING_DOLBY_TRUEHD,
                "ac4" to android.media.AudioFormat.ENCODING_AC4,
            )
            for ((nom, enc) in formats) {
                direct[nom] = try {
                    android.media.AudioTrack.isDirectPlaybackSupported(
                        android.media.AudioFormat.Builder().setEncoding(enc).setSampleRate(48000)
                            .setChannelMask(android.media.AudioFormat.CHANNEL_OUT_5POINT1).build(), attrs)
                } catch (e: Exception) { "erreur" }
            }
        }
        val d = if (Build.VERSION.SDK_INT >= 30) display else windowManager.defaultDisplay
        val act = getSystemService(ACTIVITY_SERVICE) as android.app.ActivityManager
        val mem = android.app.ActivityManager.MemoryInfo().also { act.getMemoryInfo(it) }
        return mapOf(
            "modele" to Build.MODEL,
            "fabricant" to Build.MANUFACTURER,
            "materiel" to Build.HARDWARE,
            "puce" to (if (Build.VERSION.SDK_INT >= 31) "${Build.SOC_MANUFACTURER} ${Build.SOC_MODEL}" else null),
            "abis" to Build.SUPPORTED_ABIS.toList(),
            "android" to Build.VERSION.RELEASE,
            "api" to Build.VERSION.SDK_INT,
            "memoire_totale_mo" to mem.totalMem / 1048576,
            "memoire_libre_mo" to mem.availMem / 1048576,
            "memoire_seuil_mo" to mem.threshold / 1048576,
            "memoire_classe_mo" to act.memoryClass,
            "memoire_classe_grande_mo" to act.largeMemoryClass,
            "petite_memoire" to act.isLowRamDevice,
            "ecran_modes" to (d?.supportedModes?.map { "${it.physicalWidth}x${it.physicalHeight}@${"%.2f".format(it.refreshRate)}" } ?: emptyList()),
            "ecran_hdr" to (d?.hdrCapabilities?.supportedHdrTypes?.toList() ?: emptyList<Int>()),
            "ecran_densite" to resources.displayMetrics.densityDpi,
            "fonctions" to packageManager.systemAvailableFeatures.map { if (it.name != null) "${it.name}${if (it.version != 0) "=" + it.version else ""}" else "gles=${it.reqGlEsVersion.toString(16)}" }.sorted(),
            "sorties_audio" to sorties,
            "audio_direct_5_1" to direct,
            "decodeurs" to decodeurs,
        )
    }

    /** Asks the display for the mode whose refresh rate matches the video (same resolution); 0 gives control back. */
    @Suppress("DEPRECATION")
    private fun frequence(ips: Double): Map<String, Any?> {
        val d = if (Build.VERSION.SDK_INT >= 30) display else windowManager.defaultDisplay
        val actuel = d?.mode
        val lp = window.attributes
        val pref = if (Build.VERSION.SDK_INT >= 31)
            (getSystemService(DISPLAY_SERVICE) as android.hardware.display.DisplayManager).matchContentFrameRateUserPreference
        else null
        if (ips <= 0.0 || actuel == null || d == null) {
            lp.preferredDisplayModeId = 0
            window.attributes = lp
            return mapOf("demande" to 0.0, "preference" to pref)
        }
        fun ecart(r: Float) = (1..3).minOf { k -> kotlin.math.abs(r - ips * k) }
        val choix = d.supportedModes
            .filter { it.physicalWidth == actuel.physicalWidth && it.physicalHeight == actuel.physicalHeight }
            .filter { ecart(it.refreshRate) < 0.05 }
            .minWithOrNull(compareBy({ ecart(it.refreshRate) }, { it.refreshRate }))
        if (choix != null) {
            lp.preferredDisplayModeId = choix.modeId
            window.attributes = lp
        }
        return mapOf(
            "demande" to ips,
            "choisi" to choix?.let { "${it.physicalWidth}x${it.physicalHeight}@${"%.3f".format(it.refreshRate)}" },
            "preference" to pref,
        )
    }

    private companion object {
        const val PLEIN = FrameLayout.LayoutParams.MATCH_PARENT
    }
}
