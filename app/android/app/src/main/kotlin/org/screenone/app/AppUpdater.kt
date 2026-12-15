package org.screenone.app

import android.app.Activity
import android.app.PendingIntent
import android.content.ActivityNotFoundException
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.pm.PackageInstaller
import android.content.pm.PackageManager
import android.content.pm.Signature
import android.os.Build
import android.os.Environment
import android.os.StatFs
import android.util.Log
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.security.MessageDigest
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors

/**
 * Installs a new version of the app through the system (DECISIONS.md, point 2), for `AndroidUpdateInstaller`.
 *
 * The APK the app downloaded is checked against the SHA-256 the release gives, written into a session of the package
 * installer, and committed: the system then asks the viewer to confirm, and to allow the app to install apps when it
 * may not yet. What the system says comes back to [UpdateStatusReceiver].
 *
 * It also tells the certificate that signs this copy of the app: the system replaces it only with an APK signed by the
 * same one.
 */
internal class AppUpdater(private val activity: Activity) : AutoCloseable {
    private val work: ExecutorService = Executors.newSingleThreadExecutor()

    /** The answer the app waits for, the session it is about, and how many attempts were made. */
    private var pending: MethodChannel.Result? = null
    private var session: Int? = null
    private var attempts = 0

    init {
        active = this
    }

    fun handle(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "certificate" -> result.success(certificate())
            "install" -> {
                val path = call.argument<String>("path")
                if (path == null) {
                    result.error("argument", "No APK to install.", null)
                } else {
                    install(File(path), call.argument<String>("sha256"), result)
                }
            }
            else -> result.notImplemented()
        }
    }

    override fun close() {
        if (active === this) active = null
        finish(CANCELLED)
        work.shutdown()
    }

    /** The SHA-256 fingerprint of the certificate that signs this copy, in lowercase hexadecimal; null with several. */
    @Suppress("DEPRECATION")
    private fun certificate(): String? {
        val manager = activity.packageManager
        val signers: Array<Signature>? = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            manager.getPackageInfo(activity.packageName, PackageManager.GET_SIGNING_CERTIFICATES)
                .signingInfo?.apkContentsSigners
        } else {
            manager.getPackageInfo(activity.packageName, PackageManager.GET_SIGNATURES).signatures
        }
        val only = signers?.singleOrNull() ?: return null
        return hex(MessageDigest.getInstance("SHA-256").digest(only.toByteArray()))
    }

    private fun install(apk: File, sha256: String?, result: MethodChannel.Result) {
        // An attempt the viewer left without answering is over.
        finish(CANCELLED)
        pending = result
        val attempt = ++attempts
        work.execute {
            val failed = try {
                commit(apk, sha256) { id -> activity.runOnUiThread { if (attempt == attempts) session = id } }
            } catch (error: Exception) {
                // The session could not be written, or the system does not let this app install.
                Log.w(TAG, "The update could not be handed to the system.", error)
                REFUSED
            }
            if (failed != null) activity.runOnUiThread { if (attempt == attempts) finish(failed) }
        }
    }

    /**
     * Writes [apk] into a new session, tells [opened] its id, and commits it: null once committed, as the system
     * answers later; else what failed before.
     */
    private fun commit(apk: File, sha256: String?, opened: (Int) -> Unit): String? {
        if (!apk.isFile) return DAMAGED
        if (sha256 != null && digest(apk) != sha256) return DAMAGED
        // The system copies the APK before it installs it.
        if (StatFs(Environment.getDataDirectory().path).availableBytes < apk.length()) return NO_ROOM
        val installer = activity.packageManager.packageInstaller
        // The sessions an earlier attempt left.
        for (left in installer.mySessions) installer.abandonSession(left.sessionId)
        val params = PackageInstaller.SessionParams(PackageInstaller.SessionParams.MODE_FULL_INSTALL).apply {
            setAppPackageName(activity.packageName)
            setSize(apk.length())
        }
        val id = installer.createSession(params)
        installer.openSession(id).use { written ->
            try {
                apk.inputStream().use { input ->
                    written.openWrite(APK_NAME, 0, apk.length()).use { output ->
                        input.copyTo(output)
                        written.fsync(output)
                    }
                }
                val status = Intent(activity, UpdateStatusReceiver::class.java)
                // The system adds what it says to the intent: it must be mutable.
                val flags = PendingIntent.FLAG_UPDATE_CURRENT or
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) PendingIntent.FLAG_MUTABLE else 0
                opened(id)
                written.commit(PendingIntent.getBroadcast(activity, id, status, flags).intentSender)
            } catch (error: Exception) {
                written.abandon()
                throw error
            }
        }
        return null
    }

    /** What the system says of the session [id]. */
    private fun onStatus(id: Int, intent: Intent) {
        if (id != session) return
        when (intent.getIntExtra(PackageInstaller.EXTRA_STATUS, PackageInstaller.STATUS_FAILURE)) {
            PackageInstaller.STATUS_PENDING_USER_ACTION -> {
                val confirmation = confirmationOf(intent)
                if (confirmation == null) {
                    finish(REFUSED)
                } else {
                    try {
                        activity.startActivity(confirmation)
                    } catch (missing: ActivityNotFoundException) {
                        // This device has no screen to confirm an installation.
                        finish(REFUSED)
                    }
                }
            }
            PackageInstaller.STATUS_SUCCESS -> finish(INSTALLED)
            PackageInstaller.STATUS_FAILURE_ABORTED -> finish(CANCELLED)
            PackageInstaller.STATUS_FAILURE_STORAGE -> finish(NO_ROOM)
            PackageInstaller.STATUS_FAILURE_INVALID -> finish(DAMAGED)
            else -> finish(REFUSED)
        }
    }

    private fun finish(outcome: String) {
        val result = pending ?: return
        pending = null
        session = null
        result.success(outcome)
    }

    internal companion object {
        /** The updater of the activity shown. */
        private var active: AppUpdater? = null

        private const val APK_NAME = "screen-one.apk"
        private const val TAG = "ScreenOneUpdate"

        // What the app is told: `AndroidUpdateInstaller`.
        private const val INSTALLED = "installed"
        private const val CANCELLED = "cancelled"
        private const val DAMAGED = "damaged"
        private const val NO_ROOM = "noRoom"
        private const val REFUSED = "refused"

        /** What the system says of a session; a session no updater waits for any more is abandoned. */
        fun onStatus(context: Context, intent: Intent) {
            val id = intent.getIntExtra(PackageInstaller.EXTRA_SESSION_ID, -1)
            val updater = active
            if (updater != null && updater.session == id) {
                updater.onStatus(id, intent)
            } else if (id != -1 &&
                intent.getIntExtra(PackageInstaller.EXTRA_STATUS, PackageInstaller.STATUS_FAILURE) ==
                PackageInstaller.STATUS_PENDING_USER_ACTION
            ) {
                context.packageManager.packageInstaller.abandonSession(id)
            }
        }

        @Suppress("DEPRECATION")
        private fun confirmationOf(intent: Intent): Intent? =
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                intent.getParcelableExtra(Intent.EXTRA_INTENT, Intent::class.java)
            } else {
                intent.getParcelableExtra(Intent.EXTRA_INTENT)
            }

        private fun digest(file: File): String {
            val digest = MessageDigest.getInstance("SHA-256")
            file.inputStream().use { input ->
                val buffer = ByteArray(64 * 1024)
                while (true) {
                    val read = input.read(buffer)
                    if (read < 0) break
                    digest.update(buffer, 0, read)
                }
            }
            return hex(digest.digest())
        }

        private fun hex(bytes: ByteArray) = bytes.joinToString("") { "%02x".format(it) }
    }
}

/**
 * Receives what the package installer says of the session the app committed ([AppUpdater]). It is not exported: only
 * the system, through the app's own pending intent, reaches it.
 */
class UpdateStatusReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) = AppUpdater.onStatus(context, intent)
}
