package org.screenone.player

import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertNull

internal class SubtitleTimingTest {
    /** The clock of the tests: it runs the tasks when told. */
    private class FakeScheduler : Scheduler {
        val waiting = mutableListOf<Pair<Long, Runnable>>()

        override fun post(delayMs: Long, task: Runnable) {
            waiting.add(delayMs to task)
        }

        override fun cancel(task: Runnable) {
            waiting.removeAll { it.second == task }
        }

        fun runNext() {
            val (_, task) = waiting.removeAt(0)
            task.run()
        }
    }

    private class Stream {
        var positionUs: Long? = 0L
        var speed = 1f
        var playing = true
        val shown = mutableListOf<List<String>>()
    }

    private fun delayed(clock: Scheduler, stream: Stream) = DelayedSubtitles(
        clock,
        position = { stream.positionUs },
        speed = { stream.speed },
        playing = { stream.playing },
        show = { stream.shown.add(it) },
    )

    @Test
    fun `the timeline tells the lines shown at any time`() {
        val timeline = CueTimeline()
        timeline.add(1_000_000, listOf("Bonjour."))
        timeline.add(3_000_000, emptyList())
        timeline.add(5_000_000, listOf("Au revoir."))

        assertEquals(emptyList(), timeline.linesAt(500_000))
        assertEquals(listOf("Bonjour."), timeline.linesAt(1_000_000))
        assertEquals(listOf("Bonjour."), timeline.linesAt(2_999_999))
        assertEquals(emptyList(), timeline.linesAt(4_000_000))
        assertEquals(listOf("Au revoir."), timeline.linesAt(9_000_000))
        assertEquals(3_000_000, timeline.nextChangeAfter(1_000_000))
        assertNull(timeline.nextChangeAfter(5_000_000))
    }

    @Test
    fun `the timeline forgets what is past, but what is still shown`() {
        val timeline = CueTimeline()
        timeline.add(1_000_000, listOf("Bonjour."))
        timeline.add(5_000_000, listOf("Au revoir."))

        timeline.forgetBefore(6_000_000)

        assertEquals(listOf("Au revoir."), timeline.linesAt(6_000_000))
        assertEquals(emptyList(), timeline.linesAt(2_000_000))
    }

    @Test
    fun `without a delay, the lines show as they come`() {
        val clock = FakeScheduler()
        val stream = Stream()
        val subtitles = delayed(clock, stream)

        stream.positionUs = 1_000_000
        subtitles.add(1_000_000, listOf("Bonjour."))

        assertEquals(listOf(listOf("Bonjour.")), stream.shown)
    }

    @Test
    fun `later, the lines wait for their time, at the speed of the playback`() {
        val clock = FakeScheduler()
        val stream = Stream()
        val subtitles = delayed(clock, stream)
        subtitles.setDelay(500_000)
        stream.speed = 1.25f

        stream.positionUs = 1_000_000
        subtitles.add(1_000_000, listOf("Bonjour."))

        assertEquals(emptyList(), stream.shown)
        assertEquals(400L, clock.waiting.single().first)

        stream.positionUs = 1_500_000
        clock.runNext()
        assertEquals(listOf(listOf("Bonjour.")), stream.shown)
    }

    @Test
    fun `earlier, the lines read ahead show at once`() {
        val clock = FakeScheduler()
        val stream = Stream()
        val subtitles = delayed(clock, stream)
        subtitles.setDelay(-2_000_000)
        assertEquals(2_000_000, subtitles.readAheadUs)

        stream.positionUs = 1_000_000
        subtitles.add(3_000_000, listOf("Bonjour."))

        assertEquals(listOf(listOf("Bonjour.")), stream.shown)
    }

    @Test
    fun `a delay changed shows again what was received`() {
        val clock = FakeScheduler()
        val stream = Stream()
        val subtitles = delayed(clock, stream)
        stream.positionUs = 1_000_000
        subtitles.add(1_000_000, listOf("Bonjour."))
        stream.positionUs = 3_000_000
        subtitles.add(3_000_000, listOf("Au revoir."))

        subtitles.setDelay(1_500_000)

        assertEquals(listOf(listOf("Bonjour."), listOf("Au revoir."), listOf("Bonjour.")), stream.shown)
    }

    @Test
    fun `paused, nothing is waited for, and a jump forgets what was received`() {
        val clock = FakeScheduler()
        val stream = Stream()
        val subtitles = delayed(clock, stream)
        subtitles.setDelay(500_000)
        stream.playing = false

        stream.positionUs = 1_000_000
        subtitles.add(1_000_000, listOf("Bonjour."))
        assertEquals(emptyList(), clock.waiting)

        stream.positionUs = 2_000_000
        subtitles.refresh()
        assertEquals(listOf(listOf("Bonjour.")), stream.shown)

        subtitles.reset()
        assertEquals(listOf(listOf("Bonjour."), emptyList()), stream.shown)
    }

    @Test
    fun `the delay stops at 30 s each way`() {
        val subtitles = delayed(FakeScheduler(), Stream())

        subtitles.setDelay(-45_000_000)

        assertEquals(30_000_000, subtitles.readAheadUs)
    }
}
