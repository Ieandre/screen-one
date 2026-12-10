package org.screenone.player

import kotlin.test.Test
import kotlin.test.assertEquals

internal class PictureFitTest {
    /** A Full HD screen. */
    private fun size(fit: PictureFit, aspectRatio: Float) = fit.size(1920, 1080, aspectRatio)

    @Test
    fun `the original keeps the shape of the picture, whole`() {
        assertEquals(1920 to 1080, size(PictureFit.ORIGINAL, 16f / 9f))
        assertEquals(1440 to 1080, size(PictureFit.ORIGINAL, 4f / 3f))
        assertEquals(1920 to 822, size(PictureFit.ORIGINAL, 2.335f))
    }

    @Test
    fun `fill keeps the shape of the picture, over the whole screen`() {
        assertEquals(1920 to 1080, size(PictureFit.FILL, 16f / 9f))
        assertEquals(1920 to 1440, size(PictureFit.FILL, 4f / 3f))
        assertEquals(2522 to 1080, size(PictureFit.FILL, 2.335f))
    }

    @Test
    fun `stretch takes the shape of the screen`() {
        assertEquals(1920 to 1080, size(PictureFit.STRETCH, 4f / 3f))
        assertEquals(1920 to 1080, size(PictureFit.STRETCH, 2.335f))
    }

    @Test
    fun `is named as on the Dart side`() {
        assertEquals(PictureFit.ORIGINAL, PictureFit.named("original"))
        assertEquals(PictureFit.FILL, PictureFit.named("fill"))
        assertEquals(PictureFit.STRETCH, PictureFit.named("stretch"))
    }
}
