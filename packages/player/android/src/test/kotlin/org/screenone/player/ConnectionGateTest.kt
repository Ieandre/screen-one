package org.screenone.player

import java.io.IOException
import java.io.InterruptedIOException
import java.util.concurrent.CompletableFuture
import java.util.concurrent.TimeUnit
import kotlin.concurrent.thread
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertFalse
import kotlin.test.assertIs
import kotlin.test.assertTrue

internal class ConnectionGateTest {
    /** Runs [block] on its own thread, as a loading thread of ExoPlayer; the result tells how it ended. */
    private fun onLoader(block: () -> Unit): CompletableFuture<Throwable?> {
        val done = CompletableFuture<Throwable?>()
        thread {
            try {
                block()
                done.complete(null)
            } catch (error: Throwable) {
                done.complete(error)
            }
        }
        return done
    }

    private fun millisSince(startNs: Long) = TimeUnit.NANOSECONDS.toMillis(System.nanoTime() - startNs)

    @Test
    fun `the connections of one stream never wait for each other`() {
        val gate = ConnectionGate(maxWaitMs = 5_000)
        gate.begin(1)
        val start = System.nanoTime()

        gate.acquire(1)
        gate.acquire(1)

        assertTrue(millisSince(start) < 1_000)
        assertEquals(2, gate.openConnections(1))
    }

    @Test
    fun `the next stream waits until the previous one has let go`() {
        val gate = ConnectionGate(maxWaitMs = 5_000)
        gate.begin(1)
        gate.acquire(1)
        gate.acquire(1)
        gate.begin(2)
        val start = System.nanoTime()

        val next = onLoader { gate.acquire(2) }
        Thread.sleep(200)
        gate.release(1)
        Thread.sleep(200)
        assertFalse(next.isDone)
        gate.release(1)

        assertEquals(null, next.get(2, TimeUnit.SECONDS))
        assertTrue(millisSince(start) in 400..4_000)
        assertEquals(0, gate.openConnections(1))
        assertEquals(1, gate.openConnections(2))
    }

    @Test
    fun `stops waiting for a connection that does not close`() {
        val gate = ConnectionGate(maxWaitMs = 300)
        gate.begin(1)
        gate.acquire(1)
        gate.begin(2)
        val start = System.nanoTime()

        gate.acquire(2)

        assertTrue(millisSince(start) in 250..3_000)
        assertEquals(1, gate.openConnections(2))
    }

    @Test
    fun `a replaced stream may no longer connect`() {
        val gate = ConnectionGate()
        gate.begin(1)
        gate.begin(2)

        assertFailsWith<IOException> { gate.acquire(1) }
    }

    @Test
    fun `a replaced stream that waits is told at once`() {
        val gate = ConnectionGate(maxWaitMs = 5_000)
        gate.begin(1)
        gate.acquire(1)
        gate.begin(2)
        val waiting = onLoader { gate.acquire(2) }
        Thread.sleep(100)

        gate.begin(3)

        assertIs<IOException>(waiting.get(2, TimeUnit.SECONDS))
        assertEquals(0, gate.openConnections(2))
    }

    @Test
    fun `a cancelled loading stops waiting`() {
        val gate = ConnectionGate(maxWaitMs = 5_000)
        gate.begin(1)
        gate.acquire(1)
        gate.begin(2)
        var loader: Thread? = null
        val waiting = onLoader {
            loader = Thread.currentThread()
            gate.acquire(2)
        }
        Thread.sleep(100)

        loader!!.interrupt()

        assertIs<InterruptedIOException>(waiting.get(2, TimeUnit.SECONDS))
    }

    @Test
    fun `releasing a connection never counted changes nothing`() {
        val gate = ConnectionGate()
        gate.begin(1)
        gate.acquire(1)

        gate.release(7)

        assertEquals(1, gate.openConnections(1))
    }
}
