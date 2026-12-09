package org.screenone.player

import androidx.annotation.OptIn
import androidx.media3.common.util.Log
import androidx.media3.common.util.UnstableApi

/**
 * The log of ExoPlayer, with addresses and server names hidden (see [Redaction]).
 *
 * ExoPlayer logs its errors with their causes, whose messages can name the server, such as « Unable to resolve host
 * … ». Only warnings and errors are kept.
 */
@OptIn(UnstableApi::class)
internal object RedactingLogger : Log.Logger {
    /** Sends the log of ExoPlayer through this logger, for the whole app. */
    fun install() {
        Log.setLogger(this)
        Log.setLogLevel(Log.LOG_LEVEL_WARNING)
    }

    override fun d(tag: String, message: String, throwable: Throwable?) {
        android.util.Log.d(tag, line(message, throwable))
    }

    override fun i(tag: String, message: String, throwable: Throwable?) {
        android.util.Log.i(tag, line(message, throwable))
    }

    override fun w(tag: String, message: String, throwable: Throwable?) {
        android.util.Log.w(tag, line(message, throwable))
    }

    override fun e(tag: String, message: String, throwable: Throwable?) {
        android.util.Log.e(tag, line(message, throwable))
    }

    private fun line(message: String, throwable: Throwable?): String {
        val text = Redaction.redact(message)
        return if (throwable == null) text else "$text [${Redaction.describe(throwable)}]"
    }
}
