package io.github.mvrk33.spendlight

import android.Manifest
import android.annotation.SuppressLint
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.pm.ApplicationInfo
import android.content.pm.PackageInfo
import android.content.pm.PackageInstaller
import android.content.pm.PackageManager
import android.content.pm.Signature
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import androidx.activity.ComponentActivity
import androidx.activity.result.contract.ActivityResultContracts
import androidx.core.content.IntentCompat
import androidx.lifecycle.DefaultLifecycleObserver
import androidx.lifecycle.Lifecycle
import androidx.lifecycle.LifecycleOwner
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.IOException
import java.security.MessageDigest
import java.util.concurrent.Executors

/**
 * Checks a downloaded update and hands it to Android.
 *
 * Android asks the user before it installs anything, and refuses another key by
 * itself. Checking first means that a wrong file never gets that far.
 */
class Updates(private val context: Context) {
    private val packages = context.packageManager
    private val installer get() = packages.packageInstaller

    /** Other apps cannot read it, and Android leaves it out of backups. */
    internal val folder = File(context.noBackupFilesDir, "updates")

    fun info(): Map<String, Any?> {
        if (!folder.isDirectory && !folder.mkdirs()) throw IOException("No storage")
        return mapOf(
            "abis" to Build.SUPPORTED_ABIS.toList(),
            "installer" to installedBy(),
            "package" to context.packageName,
            "versionCode" to versionOf(packages.getPackageInfo(context.packageName, 0)),
            "folder" to folder.canonicalPath,
            "canInstall" to canInstall(),
            "isForPlay" to isForPlay(),
        )
    }

    @Suppress("DEPRECATION")
    private fun installedBy(): String? = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
        packages.getInstallSourceInfo(context.packageName).installingPackageName
    } else {
        packages.getInstallerPackageName(context.packageName)
    }

    /** A build for Google Play has no permission to install, see build.gradle.kts. */
    internal fun isForPlay(): Boolean {
        val own = packages.getPackageInfo(context.packageName, PackageManager.GET_PERMISSIONS)
        return own.requestedPermissions?.contains(PERMISSION) != true
    }

    @Suppress("DEPRECATION")
    fun canInstall(): Boolean = when {
        // Without the permission Android throws at the question itself.
        isForPlay() -> false
        Build.VERSION.SDK_INT >= Build.VERSION_CODES.O -> packages.canRequestPackageInstalls()
        // Android 7 has one switch for all apps.
        else -> Settings.Secure.getInt(
            context.contentResolver, Settings.Secure.INSTALL_NON_MARKET_APPS, 0,
        ) == 1
    }

    fun settingsIntent(): Intent = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
        Intent(
            Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
            Uri.fromParts("package", context.packageName, null),
        )
    } else {
        Intent(Settings.ACTION_SECURITY_SETTINGS)
    }

    /** What is wrong with the file, or null when it may be installed. */
    fun check(path: String): String? {
        val file = fileAt(path) ?: return UNREADABLE
        val new = packages.getPackageArchiveInfo(file.path, SIGNERS) ?: return UNREADABLE
        val own = packages.getPackageInfo(context.packageName, SIGNERS)
        val signers = signersOf(new)
        return when {
            new.packageName != own.packageName -> OTHER_APP
            !isNewer(versionOf(new), versionOf(own)) -> NOT_NEWER
            signers.isEmpty() || signers != signersOf(own) -> OTHER_KEY
            else -> null
        }
    }

    /** Only a file in our own folder, also after following links and "..". */
    private fun fileAt(path: String): File? = try {
        File(path).canonicalFile.takeIf { it.startsWith(folder.canonicalFile) && it.isFile }
    } catch (_: IOException) {
        null
    }

    @Suppress("DEPRECATION")
    private fun versionOf(info: PackageInfo): Long =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            info.longVersionCode
        } else {
            info.versionCode.toLong()
        }

    /**
     * Gives the file to Android, which then asks the user and reports to
     * [UpdateReceiver]. Returns why that was not possible, or null when it was.
     * [onSession] gets the number of the session before Android can report.
     */
    fun install(path: String, sha256: String, onSession: (Int) -> Unit): String? {
        check(path)?.let { return it }
        if (!canInstall()) return BLOCKED
        val session = try {
            stage(File(path), sha256) ?: return WRONG_FILE
        } catch (_: IOException) {
            // The file could just be read, so there was no room for the copy.
            return STORAGE
        } catch (_: SecurityException) {
            // Whoever manages this phone does not allow it.
            return BLOCKED
        }
        try {
            onSession(session)
            installer.openSession(session).use { it.commit(reportTo(session)) }
        } catch (e: Exception) {
            abandon(session)
            throw e
        }
        return null
    }

    /**
     * Copies the file into a new session and returns its number. What is hashed
     * is what goes into the session, so the file cannot change in between. Null,
     * with no session left, when it is not the file that was expected.
     */
    internal fun stage(file: File, sha256: String): Int? {
        clean(all = true)
        val size = file.length()
        val params = PackageInstaller.SessionParams(
            PackageInstaller.SessionParams.MODE_FULL_INSTALL,
        ).apply {
            setAppPackageName(context.packageName)
            setSize(size)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                setInstallReason(PackageManager.INSTALL_REASON_USER)
            }
            // Never without asking, also where Android would allow it.
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                setRequireUserAction(PackageInstaller.SessionParams.USER_ACTION_REQUIRED)
            }
        }
        val id = installer.createSession(params)
        var isRight = false
        try {
            val hash = MessageDigest.getInstance("SHA-256")
            installer.openSession(id).use { session ->
                file.inputStream().use { input ->
                    session.openWrite("app.apk", 0, size).use { out ->
                        val buffer = ByteArray(64 * 1024)
                        while (true) {
                            val count = input.read(buffer)
                            if (count < 0) break
                            hash.update(buffer, 0, count)
                            out.write(buffer, 0, count)
                        }
                        session.fsync(out)
                    }
                }
            }
            val found = hash.digest().joinToString("") { "%02x".format(it) }
            isRight = found.equals(sha256, ignoreCase = true)
        } finally {
            if (!isRight) abandon(id)
        }
        return if (isRight) id else null
    }

    private fun reportTo(session: Int) = PendingIntent.getBroadcast(
        context,
        session,
        // Names our own receiver. Android only fills in how it went, which needs
        // an intent that can be changed.
        Intent(context, UpdateReceiver::class.java),
        PendingIntent.FLAG_UPDATE_CURRENT or
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) PendingIntent.FLAG_MUTABLE else 0,
    ).intentSender

    /**
     * Removes sessions that nobody waits for any more. One that Android already
     * has can be one that the user just agreed to, so it only goes with [all].
     */
    fun clean(all: Boolean) {
        for (session in installer.mySessions) {
            val isWithAndroid =
                Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q && session.isCommitted
            if (all || !isWithAndroid) abandon(session.sessionId)
        }
    }

    fun abandon(session: Int) {
        try {
            installer.abandonSession(session)
        } catch (_: SecurityException) {
            // Gone already.
        }
    }

    /** Whether [intent] opens a page of Android itself. */
    fun isFromSystem(intent: Intent): Boolean {
        val page = packages.resolveActivity(intent, 0)?.activityInfo ?: return false
        return page.applicationInfo.flags and ApplicationInfo.FLAG_SYSTEM != 0
    }

    /** Called by the new version, which has no use for its own file. */
    fun deleteFiles() {
        folder.deleteRecursively()
    }

    internal companion object {
        const val PERMISSION = Manifest.permission.REQUEST_INSTALL_PACKAGES

        const val UNREADABLE = "unreadable"
        const val OTHER_APP = "otherApp"
        const val NOT_NEWER = "notNewer"
        const val OTHER_KEY = "otherKey"

        const val CANCELLED = "cancelled"
        const val BLOCKED = "blocked"
        const val CONFLICT = "conflict"
        const val STORAGE = "storage"
        const val INCOMPATIBLE = "incompatible"
        const val INVALID = "invalid"
        const val WRONG_FILE = "wrongFile"
        const val BUSY = "busy"

        // Android 9 only reads the certificates of a file when it is also asked
        // in the old way.
        @Suppress("DEPRECATION")
        @SuppressLint("PackageManagerGetSignatures")
        val SIGNERS = PackageManager.GET_SIGNATURES or
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                PackageManager.GET_SIGNING_CERTIFICATES
            } else {
                0
            }

        @Suppress("DEPRECATION")
        fun signersOf(info: PackageInfo): Set<Signature> {
            val signers = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                info.signingInfo?.apkContentsSigners
            } else {
                info.signatures
            }
            return signers?.toSet() ?: emptySet()
        }

        /**
         * Flutter adds 1000 or more to the number of a build, depending on the
         * kind of phone a file is for. An old file for another kind can so look
         * newer to Android, and the numbers are compared without that as well.
         */
        fun isNewer(new: Long, own: Long): Boolean =
            new > own && new % PER_KIND > own % PER_KIND

        private const val PER_KIND = 1000

        /** The message of Android stays out. It is not written for the user. */
        fun codeOf(status: Int): String = when (status) {
            PackageInstaller.STATUS_FAILURE_ABORTED -> CANCELLED
            PackageInstaller.STATUS_FAILURE_CONFLICT -> CONFLICT
            PackageInstaller.STATUS_FAILURE_STORAGE -> STORAGE
            PackageInstaller.STATUS_FAILURE_INCOMPATIBLE -> INCOMPATIBLE
            PackageInstaller.STATUS_FAILURE_INVALID -> INVALID
            // Blocked, out of time, or without a reason: Android did not want to.
            else -> BLOCKED
        }
    }
}

/**
 * Joins [Updates] to the app. Lives as long as the activity, because pages of
 * Android open from it. Everything but the work itself runs on the main thread.
 */
class UpdatesChannel(private val activity: ComponentActivity) {
    private val updates by lazy { Updates(activity.applicationContext) }
    private val main = Handler(Looper.getMainLooper())

    private var allowing: MethodChannel.Result? = null
    private var installing: MethodChannel.Result? = null

    /** The question of Android, until the app is in front and can show it. */
    private var question: Intent? = null

    /** The question was closed, and what came of it is not known yet. */
    private var isAnswered = false

    @Volatile private var session = NONE

    // An activity that Android had to make again gets these answers too, but its
    // app has started anew and waits for nothing.
    private val settings =
        activity.registerForActivityResult(ActivityResultContracts.StartActivityForResult()) {
            val result = allowing
            allowing = null
            if (result != null) work(result) { updates.canInstall() }
        }
    private val confirmation =
        activity.registerForActivityResult(ActivityResultContracts.StartActivityForResult()) {
            isAnswered = installing != null
        }

    /**
     * Android reports a yes or no by itself. Some phones can close the question
     * without either, which must not keep the app waiting. The session stays, in
     * case the answer was yes and the phone is slow.
     */
    private val giveUp = Runnable { if (isAnswered) finish(Updates.CANCELLED) }

    fun attach(messenger: BinaryMessenger) {
        current = this
        activity.lifecycle.addObserver(object : DefaultLifecycleObserver {
            override fun onResume(owner: LifecycleOwner) {
                // Whoever is in sight hears from Android, whatever came between.
                current = this@UpdatesChannel
                ask()
                if (isAnswered) main.postDelayed(giveUp, PATIENCE)
            }

            // Android may show something more, such as a check for viruses.
            override fun onPause(owner: LifecycleOwner) = main.removeCallbacks(giveUp)

            override fun onDestroy(owner: LifecycleOwner) {
                if (current === this@UpdatesChannel) current = null
            }
        })
        // From an app that was closed in the middle.
        worker.execute {
            try {
                updates.clean(all = false)
            } catch (_: Exception) {
                // The next update cleans up again.
            }
        }
        MethodChannel(messenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "info" -> work(result) { updates.info() }
                "check" -> work(result) { updates.check(call.argument<String>("path")!!) }
                "allow" -> allow(result)
                "install" -> install(call, result)
                else -> result.notImplemented()
            }
        }
    }

    private fun work(result: MethodChannel.Result, action: () -> Any?) = worker.execute {
        try {
            val value = action()
            main.post { result.success(value) }
        } catch (e: Exception) {
            main.post { fail(result, e) }
        }
    }

    /** The class name only. Messages could carry private details. */
    private fun fail(result: MethodChannel.Result, e: Exception) =
        result.error("failed", e.javaClass.simpleName, null)

    private fun allow(result: MethodChannel.Result) {
        // A build for Google Play has nothing to allow.
        if (allowing != null || updates.isForPlay()) {
            return work(result) { updates.canInstall() }
        }
        try {
            settings.launch(updates.settingsIntent())
            allowing = result
        } catch (e: Exception) {
            fail(result, e)
        }
    }

    private fun install(call: MethodCall, result: MethodChannel.Result) {
        if (installing != null) return result.success(Updates.BUSY)
        installing = result
        worker.execute {
            try {
                val code = updates.install(
                    call.argument<String>("path")!!,
                    call.argument<String>("sha256")!!,
                ) { session = it }
                if (code != null) main.post { finish(code) }
            } catch (e: Exception) {
                main.post {
                    reset()
                    fail(result, e)
                }
            }
        }
    }

    private fun finish(code: String) {
        val result = installing
        reset()
        result?.success(code)
    }

    private fun reset() {
        main.removeCallbacks(giveUp)
        installing = null
        question = null
        isAnswered = false
        session = NONE
    }

    /** What Android says about a session. False when nobody waits for that one. */
    internal fun onStatus(id: Int, status: Int, page: Intent?): Boolean {
        if (installing == null || id != session) return false
        when (status) {
            // Android replaces the app now, and this one ends.
            PackageInstaller.STATUS_SUCCESS -> Unit
            PackageInstaller.STATUS_PENDING_USER_ACTION -> {
                question = page
                if (page == null) refuse() else ask()
            }
            // Everything below zero is a step on the way.
            else -> if (status > 0) finish(Updates.codeOf(status))
        }
        return true
    }

    /**
     * Shows the question of Android, but only over our own app. Coming up over
     * another one would be blocked, and nobody would know what it is about.
     */
    private fun ask() {
        val page = question ?: return
        if (!activity.lifecycle.currentState.isAtLeast(Lifecycle.State.RESUMED)) return
        question = null
        isAnswered = false
        // No flags: it belongs on top of this page and gets no rights to files.
        page.flags = 0
        try {
            if (updates.isFromSystem(page)) return confirmation.launch(page)
        } catch (_: Exception) {
            // The same as a page that is not there.
        }
        refuse()
    }

    /** Without its question an update can never go on. */
    private fun refuse() {
        updates.abandon(session)
        finish(Updates.BLOCKED)
    }

    internal companion object {
        const val CHANNEL = "spendlight/updates"
        const val NONE = -1
        const val PATIENCE = 60_000L

        /** One for all, so that an activity made again waits for the one before. */
        private val worker = Executors.newSingleThreadExecutor()

        /** The one that is open, for [UpdateReceiver]. */
        internal var current: UpdatesChannel? = null
    }
}

/**
 * Hears from Android how an update went. Only Android can reach it. Keep its
 * name: the version before asks Android to report to it.
 */
class UpdateReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val session = intent.getIntExtra(PackageInstaller.EXTRA_SESSION_ID, UpdatesChannel.NONE)
        val status = intent.getIntExtra(
            PackageInstaller.EXTRA_STATUS, PackageInstaller.STATUS_FAILURE,
        )
        val page = IntentCompat.getParcelableExtra(
            intent, Intent.EXTRA_INTENT, Intent::class.java,
        )
        if (UpdatesChannel.current?.onStatus(session, status, page) == true) return
        try {
            val updates = Updates(context.applicationContext)
            when (status) {
                PackageInstaller.STATUS_SUCCESS -> updates.deleteFiles()
                // The app was closed meanwhile, so there is nobody to ask.
                PackageInstaller.STATUS_PENDING_USER_ACTION -> updates.abandon(session)
            }
        } catch (_: Exception) {
            // The next start of the app cleans up.
        }
    }
}
