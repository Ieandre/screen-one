package org.screenone.player

import android.net.Uri
import androidx.annotation.OptIn
import androidx.media3.common.util.UnstableApi
import androidx.media3.datasource.DataSource
import androidx.media3.datasource.DataSpec
import androidx.media3.datasource.TransferListener

/** A connection of stream [session], opened only when the [gate] lets it (see [ConnectionGate]). */
@OptIn(UnstableApi::class)
internal class GatedDataSource(
    private val upstream: DataSource,
    private val gate: ConnectionGate,
    private val session: Long,
) : DataSource {
    private var counted = false

    override fun addTransferListener(transferListener: TransferListener) =
        upstream.addTransferListener(transferListener)

    override fun open(dataSpec: DataSpec): Long {
        gate.acquire(session)
        counted = true
        return upstream.open(dataSpec)
    }

    override fun read(buffer: ByteArray, offset: Int, length: Int): Int = upstream.read(buffer, offset, length)

    override fun getUri(): Uri? = upstream.uri

    override fun getResponseHeaders(): Map<String, List<String>> = upstream.responseHeaders

    /** ExoPlayer calls it after every [open], even one that failed. */
    override fun close() {
        try {
            upstream.close()
        } finally {
            if (counted) {
                counted = false
                gate.release(session)
            }
        }
    }

    /** Makes the connections of stream [session]. */
    class Factory(
        private val upstream: DataSource.Factory,
        private val gate: ConnectionGate,
        private val session: Long,
    ) : DataSource.Factory {
        override fun createDataSource(): DataSource = GatedDataSource(upstream.createDataSource(), gate, session)
    }
}
