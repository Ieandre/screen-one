package org.screenone.player

import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertTrue

internal class EngineSetupTest {
    @Test
    fun `the reserves are named as on the Dart side`() {
        assertEquals(Reserve.SHORT, Reserve.named("short"))
        assertEquals(Reserve.NORMAL, Reserve.named("normal"))
        assertEquals(Reserve.LONG, Reserve.named("long"))
    }

    @Test
    fun `a longer reserve waits longer, at the start and after a wait`() {
        assertTrue(Reserve.SHORT.startMs < Reserve.NORMAL.startMs)
        assertTrue(Reserve.NORMAL.startMs < Reserve.LONG.startMs)
        assertTrue(Reserve.SHORT.restartMs < Reserve.NORMAL.restartMs)
        assertTrue(Reserve.NORMAL.restartMs < Reserve.LONG.restartMs)
        for (reserve in Reserve.entries) assertTrue(reserve.startMs <= reserve.restartMs)
    }

    @Test
    fun `the decoders of the processor come first, each group in its order`() {
        val decoders = listOf("chip.a", "soft.a", "chip.b", "soft.b")

        assertEquals(
            listOf("soft.a", "soft.b", "chip.a", "chip.b"),
            softwareFirst(decoders) { it.startsWith("soft") },
        )
    }
}
