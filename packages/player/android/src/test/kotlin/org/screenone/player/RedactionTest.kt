package org.screenone.player

import java.io.IOException
import java.net.UnknownHostException
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFalse

// Every address below is invented for the tests.

internal class RedactionTest {
    @Test
    fun `hides addresses, with their credentials`() {
        val text = Redaction.redact("Loading http://user:pass@tv.example.net:8080/live/user/pass/1.ts failed")

        assertEquals("Loading <hidden> failed", text)
    }

    @Test
    fun `hides server names and IP addresses alone`() {
        assertEquals("Unable to resolve host <hidden>", Redaction.redact("Unable to resolve host tv.example.net"))
        assertEquals("No answer from <hidden>", Redaction.redact("No answer from 192.168.1.20:8080"))
        assertEquals("No answer from <hidden>", Redaction.redact("No answer from [2001:db8::1]:80"))
    }

    @Test
    fun `keeps the rest of the message`() {
        val text = "Playback error: ERROR_CODE_DECODING_FAILED, 3840x2160 at 23.976 fps"

        assertEquals(text, Redaction.redact(text))
    }

    @Test
    fun `names the causes of an error without their messages`() {
        val error = IOException("http://tv.example.net/1.ts", UnknownHostException("tv.example.net"))

        val description = Redaction.describe(error)

        assertEquals("IOException < UnknownHostException", description)
        assertFalse("example" in description)
    }
}
