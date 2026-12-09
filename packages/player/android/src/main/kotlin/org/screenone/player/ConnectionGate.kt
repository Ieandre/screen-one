package org.screenone.player

import java.io.IOException
import java.io.InterruptedIOException
import java.util.concurrent.TimeUnit
import java.util.concurrent.locks.ReentrantLock
import kotlin.concurrent.withLock

/**
 * Lets the connections of one stream at a time reach the network.
 *
 * Many subscriptions allow a single connection. If the next stream connects before the previous one has let go, the
 * server refuses it, or cuts it soon after. ExoPlayer closes the connections of a replaced stream on its loading
 * threads, a little later: the first connection of the next stream waits here until they are closed.
 *
 * Each stream is a session. Its own connections never wait for each other: an HLS stream loads its playlist and its
 * segments side by side.
 */
internal class ConnectionGate(private val maxWaitMs: Long = DEFAULT_MAX_WAIT_MS) {
    private val lock = ReentrantLock()
    private val changed = lock.newCondition()

    /** Number of open connections of each session that holds one. */
    private val open = HashMap<Long, Int>()
    private var current = 0L

    /** Makes [session] the current stream: the earlier ones may no longer connect. */
    fun begin(session: Long) = lock.withLock {
        current = session
        changed.signalAll()
    }

    /**
     * Waits until no other session holds a connection, then counts one more for [session].
     *
     * Stops waiting after [maxWaitMs]: a connection that does not close must not keep the next stream from playing.
     *
     * @throws IOException when [session] is no longer the current stream.
     * @throws InterruptedIOException when its loading is cancelled while it waits.
     */
    fun acquire(session: Long) = lock.withLock {
        var leftNs = TimeUnit.MILLISECONDS.toNanos(maxWaitMs)
        while (true) {
            if (session != current) throw IOException("A newer stream replaced this one.")
            if (open.keys.all { it == session } || leftNs <= 0L) break
            try {
                leftNs = changed.awaitNanos(leftNs)
            } catch (interrupted: InterruptedException) {
                Thread.currentThread().interrupt()
                throw InterruptedIOException("Loading cancelled while waiting for the network.")
            }
        }
        open[session] = (open[session] ?: 0) + 1
    }

    /** Counts one connection of [session] fewer. */
    fun release(session: Long) = lock.withLock {
        val count = open[session] ?: return@withLock
        if (count > 1) open[session] = count - 1 else open.remove(session)
        changed.signalAll()
    }

    /** Number of open connections of [session]. */
    fun openConnections(session: Long): Int = lock.withLock { open[session] ?: 0 }

    companion object {
        /** Longest wait for the previous stream to let go. */
        const val DEFAULT_MAX_WAIT_MS = 3_000L
    }
}
