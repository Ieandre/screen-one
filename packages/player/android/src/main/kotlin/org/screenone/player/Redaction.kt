package org.screenone.player

/**
 * Hides addresses and server names in a text bound for the log.
 *
 * Stream addresses hold the credentials of the source, and server names tell who the provider is: neither ever
 * reaches a log (CLAUDE.md, « Masquage »). The redaction errs on the safe side: it may hide harmless text, never an
 * address.
 */
internal object Redaction {
    /** Placeholder for what is hidden. */
    const val HIDDEN = "<hidden>"

    private val address = Regex("""[A-Za-z][A-Za-z0-9+.-]*://\S*""")
    private val hostName = Regex("""\b(?:[A-Za-z0-9-]+\.)+[A-Za-z]{2,}(?::\d+)?\b""")
    private val ipAddress = Regex("""\b\d{1,3}(?:\.\d{1,3}){3}(?::\d+)?\b|\[[0-9A-Fa-f:]+](?::\d+)?""")

    /** [text] with every address, server name and IP address hidden. */
    fun redact(text: String): String =
        listOf(address, ipAddress, hostName).fold(text) { redacted, pattern -> pattern.replace(redacted, HIDDEN) }

    /**
     * The kinds of [error] and of its causes, without their messages: those often hold an address, such as the server
     * that could not be reached.
     */
    fun describe(error: Throwable): String =
        generateSequence(error) { it.cause }.take(MAX_CAUSES).joinToString(" < ") { it.javaClass.simpleName }

    private const val MAX_CAUSES = 8
}
