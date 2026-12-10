package org.screenone.player

import android.app.Activity
import android.os.Build
import android.view.Display
import android.view.Gravity
import android.view.SurfaceView
import android.view.View
import android.view.WindowManager
import android.widget.FrameLayout
import androidx.annotation.OptIn
import androidx.media3.common.util.UnstableApi
import androidx.media3.exoplayer.ExoPlayer
import java.util.Locale
import kotlin.math.abs
import kotlin.math.roundToInt

/** What the player needs from the screen: a surface for the picture, and the window. */
internal interface VideoHost {
    /** Draws the picture of [player] on this screen. */
    fun attach(player: ExoPlayer)

    /** Stops drawing the picture of [player] here. */
    fun detach(player: ExoPlayer)

    /** Shows the surface of the picture, or hides it when nothing plays. */
    fun show(visible: Boolean)

    /** Gives the surface the shape of the picture: width over height, pixel shape included. */
    fun setAspectRatio(ratio: Float)

    /** How the picture fills the screen. */
    fun setPictureFit(fit: PictureFit)

    /** Keeps the screen saver away while a stream plays. */
    fun keepScreenOn(on: Boolean)

    /** Switches the screen to a refresh rate made for [frameRate] frames per second, when it has one. */
    fun matchFrameRate(frameRate: Float)

    /** Gives the screen back its own refresh rate. */
    fun resetFrameRate()
}

/**
 * The surface of the picture, under the Flutter screens.
 *
 * The app's activity draws Flutter on a transparent surface; this one lies under it, in the content view. The device
 * composes the picture itself, at the definition of the stream (4K, HDR), without going through Flutter: no platform
 * view (DECISIONS.md, point 9).
 */
@OptIn(UnstableApi::class)
internal class VideoLayer(private val activity: Activity) : VideoHost {
    private val root: FrameLayout = activity.findViewById(android.R.id.content)
    private val surface = SurfaceView(activity).apply { visibility = View.GONE }
    private var aspectRatio = DEFAULT_ASPECT_RATIO
    private var pictureFit = PictureFit.ORIGINAL
    private var removed = false
    private val onLayout = View.OnLayoutChangeListener { _, _, _, _, _, _, _, _, _ -> surface.post { layOut() } }

    init {
        root.addOnLayoutChangeListener(onLayout)
        // Flutter sets its own view once the plugins have started, which takes away what was put there before.
        root.post { addSurface() }
    }

    /** Puts the surface under the app's view, unless it is there, or the layer was removed. */
    private fun addSurface() {
        if (removed || surface.parent != null) return
        root.addView(surface, 0, FrameLayout.LayoutParams(FULL, FULL, Gravity.CENTER))
        layOut()
    }

    /** Takes the surface away from the screen, and gives the window back its settings. */
    fun remove() {
        removed = true
        keepScreenOn(false)
        resetFrameRate()
        root.removeOnLayoutChangeListener(onLayout)
        root.removeView(surface)
    }

    override fun attach(player: ExoPlayer) = player.setVideoSurfaceView(surface)

    override fun detach(player: ExoPlayer) = player.clearVideoSurfaceView(surface)

    override fun show(visible: Boolean) {
        if (visible) addSurface()
        surface.visibility = if (visible) View.VISIBLE else View.GONE
    }

    override fun setAspectRatio(ratio: Float) {
        if (ratio <= 0f || ratio == aspectRatio) return
        aspectRatio = ratio
        layOut()
    }

    override fun setPictureFit(fit: PictureFit) {
        if (fit == pictureFit) return
        pictureFit = fit
        layOut()
    }

    /** The surface is centred, at the size of the [pictureFit]: past the edges of the screen, the picture is cut. */
    private fun layOut() {
        val width = root.width
        val height = root.height
        if (width == 0 || height == 0) return
        val (fitWidth, fitHeight) = pictureFit.size(width, height, aspectRatio)
        val params = surface.layoutParams as FrameLayout.LayoutParams
        if (params.width == fitWidth && params.height == fitHeight) return
        params.width = fitWidth
        params.height = fitHeight
        params.gravity = Gravity.CENTER
        surface.layoutParams = params
    }

    override fun keepScreenOn(on: Boolean) {
        if (on) {
            activity.window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
        } else {
            activity.window.clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
        }
    }

    override fun matchFrameRate(frameRate: Float) {
        val display = display() ?: return
        val current = display.mode
        val modes = display.supportedModes.filter {
            it.physicalWidth == current.physicalWidth && it.physicalHeight == current.physicalHeight
        }
        val choice = DisplayModes.choose(
            frameRate,
            current = current.refreshRate,
            available = modes.map { it.refreshRate },
        ) ?: return
        val mode = modes.first { it.refreshRate == choice }
        setPreferredMode(mode.modeId)
    }

    override fun resetFrameRate() = setPreferredMode(0)

    private fun setPreferredMode(modeId: Int) {
        val attributes = activity.window.attributes
        if (attributes.preferredDisplayModeId == modeId) return
        attributes.preferredDisplayModeId = modeId
        activity.window.attributes = attributes
    }

    @Suppress("DEPRECATION") // Activity.getDisplay() only exists from Android 11.
    private fun display(): Display? =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) activity.display else activity.windowManager.defaultDisplay

    private companion object {
        const val FULL = FrameLayout.LayoutParams.MATCH_PARENT
        const val DEFAULT_ASPECT_RATIO = 16f / 9f
    }
}

/** How the picture fills the screen, when their shapes differ; named as on the Dart side. */
internal enum class PictureFit {
    /** Whole, with its own shape: black bands on the sides, or above and below. */
    ORIGINAL,

    /** The whole screen, with its own shape: what goes past the edges is cut. */
    FILL,

    /** The whole screen, the picture stretched to its shape. */
    STRETCH,
    ;

    /** The size of a picture of [aspectRatio] on a screen [width] by [height], in pixels: tested on the computer. */
    fun size(width: Int, height: Int, aspectRatio: Float): Pair<Int, Int> {
        val wider = width.toFloat() / height > aspectRatio
        val toHeight = (height * aspectRatio).roundToInt() to height
        val toWidth = width to (width / aspectRatio).roundToInt()
        return when (this) {
            ORIGINAL -> if (wider) toHeight else toWidth
            FILL -> if (wider) toWidth else toHeight
            STRETCH -> width to height
        }
    }

    companion object {
        /** The fit named [name] on the Dart side: `original`, `fill` or `stretch`. */
        fun named(name: String): PictureFit = valueOf(name.uppercase(Locale.ROOT))
    }
}

/** The choice of a refresh rate for a frame rate, without the screen: tested on the computer. */
internal object DisplayModes {
    /** Two rates closer than this are the same: 23.976 and 24 are not. */
    private const val SAME_RATE = 0.01f

    /**
     * The refresh rate among [available] that shows [frameRate] frames per second evenly, each frame the same number
     * of times; null to keep the [current] one, which does it already, or when none does.
     *
     * Among rates that do, the highest wins: 50 Hz rather than 25 for a channel at 25 frames per second, so that the
     * screens drawn over the picture stay smooth.
     */
    fun choose(frameRate: Float, current: Float, available: List<Float>): Float? {
        if (frameRate <= 0f || shows(frameRate, current)) return null
        return available.filter { shows(frameRate, it) }.maxOrNull()
    }

    private fun shows(frameRate: Float, refreshRate: Float): Boolean {
        val times = Math.round(refreshRate / frameRate)
        return times >= 1 && abs(refreshRate - frameRate * times) < SAME_RATE * times
    }
}
