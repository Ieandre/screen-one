package org.screenone.player

import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertNull

internal class DisplayModesTest {
    /** The refresh rates of a 4K television, as Android gives them. */
    private val television = listOf(23.976f, 24f, 25f, 29.97f, 30f, 50f, 59.94f, 60f)

    private fun choose(frameRate: Float, current: Float = 59.94f) = DisplayModes.choose(frameRate, current, television)

    @Test
    fun `a film gets its own rate, as in a cinema`() {
        assertEquals(24f, choose(24f))
        assertEquals(23.976f, choose(23.976f))
    }

    @Test
    fun `the highest rate wins, for smooth screens over the picture`() {
        assertEquals(50f, choose(25f))
        assertEquals(59.94f, choose(29.97f, current = 50f))
        assertEquals(60f, choose(30f))
    }

    @Test
    fun `the screen keeps a rate that already fits`() {
        assertNull(choose(29.97f, current = 59.94f))
        assertNull(choose(25f, current = 50f))
        assertNull(choose(50f, current = 50f))
    }

    @Test
    fun `nothing changes without a rate that fits, or a known frame rate`() {
        assertNull(DisplayModes.choose(23.976f, current = 60f, available = listOf(50f, 60f)))
        assertNull(choose(0f))
        assertNull(choose(-1f))
    }
}
