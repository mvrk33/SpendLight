package io.github.mvrk33.spendlight

import android.content.ContentProvider
import android.content.ContentValues
import android.content.Context
import android.content.pm.PackageManager
import android.database.Cursor
import android.net.Uri
import android.os.Binder
import android.os.Bundle
import android.os.SystemClock
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileOutputStream
import java.security.MessageDigest
import org.json.JSONArray
import org.json.JSONObject

/**
 * The one door for Event Counter, an app for dates of the same maker. It asks,
 * and Spendlight never contacts it.
 *
 * Every app can knock here, so each call first makes sure who is there. It then
 * gets no further than a wish that is remembered, and a small file that is only
 * there when the user shares something. Nothing here can read the database.
 */
class LinkProvider : ContentProvider() {
    override fun onCreate() = true

    override fun call(method: String, arg: String?, extras: Bundle?): Bundle? {
        val context = context ?: return null
        // From Android itself, and never from what the caller says about itself.
        if (!EventCounter(context).isCaller(Binder.getCallingUid())) {
            throw SecurityException("Not allowed")
        }
        val file = LinkFile(context)
        return when (method) {
            "hello" -> Bundle().apply {
                val shared = file.read()
                putInt("version", 1)
                putBoolean("shares", shared != null)
                putBoolean("amounts", shared?.optBoolean(LinkFile.AMOUNTS) == true)
            }
            "ask" -> Bundle().apply {
                putBoolean("ok", LinkWish.ask { extras?.getString(it) })
            }
            "dates" -> Bundle().apply {
                val today = HomeWidget.dayOf(System.currentTimeMillis())
                file.read()?.let { putString("json", LinkFile.stillToCome(it, today)) }
            }
            else -> null
        }
    }

    // Nothing else is offered.

    override fun query(
        uri: Uri, projection: Array<out String>?, selection: String?,
        selectionArgs: Array<out String>?, sortOrder: String?,
    ): Cursor? = null

    override fun getType(uri: Uri): String? = null

    override fun insert(uri: Uri, values: ContentValues?): Uri? = null

    override fun bulkInsert(uri: Uri, values: Array<out ContentValues>) = 0

    override fun delete(uri: Uri, selection: String?, selectionArgs: Array<out String>?) = 0

    override fun update(
        uri: Uri, values: ContentValues?, selection: String?, selectionArgs: Array<out String>?,
    ) = 0
}

/** Tells the real Event Counter from any other app. */
class EventCounter(private val context: Context) {
    private val packages = context.packageManager

    /** Whether it is on this phone. */
    fun isInstalled(): Boolean = isReal(PACKAGE)

    fun isCaller(uid: Int): Boolean =
        packages.getPackagesForUid(uid)?.contains(PACKAGE) == true && isReal(PACKAGE)

    private fun isReal(name: String): Boolean =
        isTrusted(signersOf(name), own = signersOf(context.packageName))

    /** The SHA-256 of whoever signs it now. Empty when it is not there. */
    private fun signersOf(name: String): Set<String> = try {
        Updates.signersOf(packages.getPackageInfo(name, Updates.SIGNERS))
            .map { sha256(it.toByteArray()) }.toSet()
    } catch (_: PackageManager.NameNotFoundException) {
        emptySet()
    }

    internal companion object {
        const val PACKAGE = "com.mvrk.event_counter"
        const val SIGNER = "19371c1fecf436d37b6480f66320d6653f69bffb9ba3d62bc764a955c3f78f80"

        /**
         * Signed with the key of its releases, or with the same one as this app,
         * so that builds signed with the debug key work with each other. One of
         * several signers is not enough.
         */
        fun isTrusted(signers: Set<String>, own: Set<String>): Boolean =
            signers.isNotEmpty() && (signers == setOf(SIGNER) || signers == own)

        fun sha256(bytes: ByteArray): String =
            MessageDigest.getInstance("SHA-256").digest(bytes).joinToString("") { "%02x".format(it) }
    }
}

/**
 * What Event Counter wants to be opened, until the app has taken it. Only kept
 * in here, like [AddExpense], and not in what [MainActivity] is started with,
 * where any app could put it. The app asks for the PIN first in any case.
 */
internal object LinkWish {
    private const val LASTS = 60_000L
    private const val LONGEST_NAME = 80
    private const val LONGEST = 100
    private val whats = setOf("occasion", "goal", "expense", "open")

    private var wish: Map<String, String>? = null
    private var askedAt = 0L

    val isAsked: Boolean
        @Synchronized get() = wish != null && SystemClock.elapsedRealtime() - askedAt < LASTS

    /** Takes the place of an older one. False when nobody knows what it means. */
    fun ask(read: (String) -> String?): Boolean {
        val new = checked(read) ?: return false
        synchronized(this) {
            wish = new
            askedAt = SystemClock.elapsedRealtime()
        }
        return true
    }

    /** Only told once. */
    @Synchronized
    fun take(): Map<String, String>? = wish.takeIf { isAsked }.also { wish = null }

    /** What there is room for in a form. What the texts mean is looked at later. */
    fun checked(read: (String) -> String?): Map<String, String>? {
        val what = read("what")
        if (what !in whats) return null
        return buildMap {
            put("what", what!!)
            for (key in listOf("name", "day", "kind", "eventId", "id")) {
                val text = clean(read(key), if (key == "name") LONGEST_NAME else LONGEST)
                if (text.isNotEmpty()) put(key, text)
            }
        }
    }

    fun clean(text: String?, longest: Int): String {
        val plain = text.orEmpty().filterNot(Char::isISOControl).trim().take(longest)
        // Half of an emoji is not a letter.
        return (if (plain.lastOrNull()?.isHighSurrogate() == true) plain.dropLast(1) else plain).trim()
    }
}

/**
 * What the user shares, written by the open app. Event Counter can ask while the
 * database is closed. Without sharing there is no file.
 */
class LinkFile(context: Context) {
    private val file = File(context.noBackupFilesDir, "event_counter.json")

    /** Left behind when the phone stops the app in the middle of writing. */
    private val temporary = File(file.path + ".tmp")

    fun write(text: String) = synchronized(lock) {
        // Nothing that cannot be read again.
        JSONObject(text)
        try {
            FileOutputStream(temporary).use { out ->
                out.write(text.toByteArray())
                out.flush()
                out.fd.sync()
            }
            if (!temporary.renameTo(file)) throw IllegalStateException("Could not store dates")
        } catch (e: Exception) {
            temporary.delete()
            throw e
        }
    }

    fun clear() = synchronized(lock) {
        val kept = listOf(file, temporary).filter { it.exists() && !it.delete() }
        if (kept.isNotEmpty()) throw IllegalStateException("Could not delete")
    }

    /** Null when nothing is shared. A damaged file counts as nothing. */
    fun read(): JSONObject? = synchronized(lock) {
        try {
            if (file.exists()) JSONObject(file.readText()) else null
        } catch (_: Exception) {
            null
        }
    }

    internal companion object {
        const val AMOUNTS = "amounts"
        private val lock = Any()

        /**
         * Without the days that have passed since it was written. A bill is kept
         * with its next few days, and only the first of them is told.
         */
        fun stillToCome(shared: JSONObject, today: String): String {
            val dates = shared.optJSONArray("dates") ?: JSONArray()
            val left = (0 until dates.length()).mapNotNull(dates::optJSONObject)
                // Written as 2027-01-31, so they sort like text.
                .filter { it.optString("day") >= today }
                .sortedBy { it.optString("day") }
                .distinctBy { it.optString("id") }
            return JSONObject()
                .put("version", 1)
                .put("dates", JSONArray(left))
                .put("budgets", shared.optJSONArray("budgets") ?: JSONArray())
                .put("goals", shared.optJSONArray("goals") ?: JSONArray())
                .toString()
        }
    }
}

/** What the app itself asks, and hears from outside. */
class LinkChannel(private val context: Context) {
    private var channel: MethodChannel? = null

    fun attach(messenger: BinaryMessenger) {
        val file = LinkFile(context)
        channel = MethodChannel(messenger, "spendlight/link").apply {
            setMethodCallHandler { call, result ->
                try {
                    when (call.method) {
                        "isInstalled" -> result.success(EventCounter(context).isInstalled())
                        "share" -> {
                            file.write(call.arguments as String)
                            result.success(null)
                        }
                        "clear" -> {
                            file.clear()
                            result.success(null)
                        }
                        "takeWish" -> result.success(LinkWish.take())
                        else -> result.notImplemented()
                    }
                } catch (e: Exception) {
                    // The class name only. Messages could carry private details.
                    result.error("failed", e.javaClass.simpleName, null)
                }
            }
        }
    }

    fun detach() {
        channel?.setMethodCallHandler(null)
        channel = null
    }

    fun tellAsked() {
        if (LinkWish.isAsked) channel?.invokeMethod("asked", null)
    }
}
