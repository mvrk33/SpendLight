package io.github.mvrk33.spendlight

import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.os.SystemClock
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.android.FlutterActivityLaunchConfigs.BackgroundMode
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileOutputStream
import java.util.UUID
import org.json.JSONObject

/**
 * Adding an expense on the home screen itself.
 *
 * The app allows it with a small file, which says nothing about anybody's money:
 * the currency, the region, how the app looks and which categories are there. With
 * an app lock the user has to allow it as well. Whether there is a lock is looked
 * up each time, and not taken from that file, so that a new lock counts at once.
 * Only this app can get here, for the reasons that [AddExpense] gives.
 */
internal class QuickAdd(private val context: Context) {
    private val file = File(context.noBackupFilesDir, "quick_add.json")
    private val temporary = File(file.path + ".tmp")
    val inbox = QuickInbox(File(context.noBackupFilesDir, "inbox"), KeystoreSealer())

    /** Null when the app has not allowed it, or the file is damaged. */
    fun settings(): String? = try {
        if (file.exists()) file.readText().also { JSONObject(it) } else null
    } catch (_: Exception) {
        null
    }

    /** Without it the PIN comes first, in the app. */
    fun mayAdd(): Boolean {
        val settings = settings() ?: return false
        val hasLock = File(File(context.noBackupFilesDir, "vault"), "lock" + KeyVault.SUFFIX).exists()
        return mayAdd(JSONObject(settings).optBoolean("withoutPin", false), hasLock)
    }

    /** Whether the PIN comes before anything that is added from outside. */
    val isLocked: Boolean
        get() = File(File(context.noBackupFilesDir, "vault"), "lock" + KeyVault.SUFFIX).exists() && !mayAdd()

    /**
     * From a shared receipt. It is in the encrypted inbox in any case, and the app only
     * takes it once it is open. Says what an open app has made of it. Not for the main
     * thread, which has to be free for that.
     */
    fun addReceipt(id: String, entry: String): Outcome {
        // It may have been undone before, and is shared again on purpose.
        inbox.add(id, entry, isAgain = true)
        known.remove(id)
        redraw()
        val tell = onUndone ?: return Outcome.WAITS
        tell()
        val until = SystemClock.elapsedRealtime() + SAVED_WITHIN
        while (SystemClock.elapsedRealtime() < until) {
            if (!inbox.has(id)) return if (known.remove(id)) Outcome.KNOWN else Outcome.SAVED
            Thread.sleep(50)
        }
        return Outcome.WAITS
    }

    enum class Outcome { WAITS, SAVED, KNOWN }

    /** What is offered on the widget for it: built-in categories, and nothing of the user's own. */
    internal fun tiles(): List<Tile> {
        val all = settings()?.let { JSONObject(it).optJSONArray("tiles") } ?: return emptyList()
        return (0 until all.length()).mapNotNull(all::optJSONObject)
            .map { Tile(it.optString("key"), it.optString("label"), it.optString("icon")) }
            .filter { it.key.isNotEmpty() }
    }

    internal data class Tile(val key: String, val label: String, val icon: String)

    /** Whether what is left is without something that waits here. */
    fun isWaiting(): Boolean = inbox.isWaiting(except = WidgetCards(context).ticksWithoutEffect(CardKind.TODAY))

    fun allow(settings: String) {
        JSONObject(settings)
        try {
            FileOutputStream(temporary).use { out ->
                out.write(settings.toByteArray())
                out.flush()
                out.fd.sync()
            }
            if (!temporary.renameTo(file)) throw IllegalStateException("Could not store")
        } catch (e: Exception) {
            temporary.delete()
            // An older one could allow more than the user wants now.
            file.delete()
            throw e
        }
        draw()
    }

    fun forbid() {
        val kept = listOf(file, temporary).filter { it.exists() && !it.delete() }
        if (kept.isNotEmpty()) throw IllegalStateException("Could not delete")
        draw()
    }

    private fun draw() = try {
        HomeWidget(context).draw()
    } finally {
        WidgetCards(context).draw()
    }

    /** Also what was added and not taken yet. */
    fun erase() {
        added = null
        held = null
        inbox.clear()
        forbid()
    }

    /** [said] is only for the widget, when it shows amounts. */
    fun add(entry: JSONObject, said: String): Boolean {
        if (!mayAdd()) return false
        val id = entry.getString("id")
        inbox.add(id, entry.toString())
        added = Added(id, said, SystemClock.elapsedRealtime())
        // It is saved, whatever becomes of the widget.
        redraw()
        try {
            HomeWidget(context).drawLater()
        } catch (_: Exception) {
            // Only for when the phone stops the app before the next line has run.
        }
        Handler(Looper.getMainLooper()).postDelayed({ redraw() }, SHOWN_FOR)
        return true
    }

    /**
     * A bill that was paid, or money that came back. Its ID is that of the tap, see
     * [CardPlan.entryOf]. The widget says that it waits, with Undo, until the app
     * has saved it.
     */
    fun tick(entry: JSONObject): Boolean {
        if (!mayAdd()) return false
        inbox.add(entry.getString("id"), entry.toString(), isAgain = true)
        redraw()
        return true
    }

    /** Also when the app has it already, which then takes it back. */
    fun undo(id: String) {
        val isTaken = inbox.undo(id)
        if (added?.id == id) added = null
        redraw()
        if (isTaken) onUndone?.invoke()
    }

    /** Keeps the usual one with this [key] until the PIN was entered. */
    fun hold(key: String, id: String?): Boolean {
        val usual = HomeWidget(context).usual(key)
        held = usual?.let { entryFrom(it, System.currentTimeMillis(), id).toString() }
        // The next tap is another expense.
        redraw()
        return usual != null
    }

    /** From here on Undo is in the app, and no longer on the widget. */
    fun take(): List<QuickInbox.Entry> {
        added = null
        return inbox.take()
    }

    /** The widget, and the live notification, which may not count it yet either. */
    fun redraw() {
        try {
            HomeWidget(context).draw()
        } catch (_: Exception) {
            // It is drawn again a few times a day in any case.
        }
        try {
            WidgetCards(context).draw()
        } catch (_: Exception) {
            // The same.
        }
        try {
            LiveSpending(context).check()
        } catch (_: Exception) {
            // The app tells it anew when it is open.
        }
    }

    data class Added(val id: String, val said: String, val at: Long)

    companion object {
        /** How long the widget says that something was added. */
        const val SHOWN_FOR = 7_000L

        /** An app that is open but locked does not save it at all. */
        private const val SAVED_WITHIN = 2_000L

        /** Receipts that the app had before, until their notification says so. */
        private val known: MutableSet<String> = java.util.concurrent.ConcurrentHashMap.newKeySet()

        /** Only in memory: it is not encrypted. */
        @Volatile private var added: Added? = null

        /** A usual one that was tapped and waits for the PIN, only in memory. */
        @Volatile var held: String? = null

        /** Told when the open app has to take one back. */
        @Volatile var onUndone: (() -> Unit)? = null

        /** For every way in which a usual one can be tapped. */
        val taps = Taps(SystemClock::elapsedRealtime)

        val justAdded: Added?
            get() = added?.takeIf { SystemClock.elapsedRealtime() - it.at < SHOWN_FOR }

        fun markKnown(ids: List<String>) {
            known += ids
        }

        fun mayAdd(isAllowedWithoutPin: Boolean, hasLock: Boolean) = !hasLock || isAllowedWithoutPin

        /**
         * A new expense like the usual one that was tapped. Each drawing of the
         * widget brings an [id] for it, so that two taps on the same drawing are
         * one expense, however late the second one arrives.
         */
        fun entryFrom(usual: JSONObject, now: Long, id: String?): JSONObject = JSONObject()
            .put("id", id ?: UUID.randomUUID().toString())
            .put("amount", usual.getLong("amount"))
            .put("note", usual.getString("note"))
            .put("category", usual.getString("category"))
            .put("day", HomeWidget.dayOf(now))
            .put("at", now)
    }
}

/**
 * The running app can only be told something on the main thread, and a receipt is read on
 * another one. Anything else ends in an exception.
 */
internal fun onMain(action: () -> Unit) {
    val main = Looper.getMainLooper()
    if (Looper.myLooper() == main) action() else Handler(main).post(action)
}

/** Tells a finger that slipped from a second expense. */
internal class Taps(private val clock: () -> Long) {
    private var last: String? = null
    private var at = 0L

    /** Whether the same one was tapped a moment ago. */
    fun isSlip(key: String): Boolean = synchronized(this) {
        val now = clock()
        val isSlip = key == last && now - at < SLIP
        if (!isSlip) {
            last = key
            at = now
        }
        isSlip
    }

    companion object {
        const val SLIP = 1_200L
    }
}

/**
 * A usual expense or Undo, tapped on the widget. No other app can send either.
 * It is done at once: Android holds back the next tap until then.
 */
class QuickAddReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val app = context.applicationContext
        val quick = QuickAdd(app)
        val about = intent.getStringExtra(EXTRA) ?: return
        try {
            when (intent.action) {
                ACTION_USUAL -> {
                    if (QuickAdd.taps.isSlip(about)) return
                    val usual = HomeWidget(app).usual(about)
                    val isAdded = usual != null && quick.add(
                        QuickAdd.entryFrom(usual, System.currentTimeMillis(), intent.getStringExtra(EXTRA_ID)),
                        said = usual.getString("label") + " " + usual.getString("text"),
                    )
                    if (!isAdded) quick.redraw()
                }
                ACTION_UNDO -> quick.undo(about)
            }
        } catch (_: Exception) {
            // Nothing was added, and the widget does not say so either.
            quick.redraw()
        }
    }

    internal companion object {
        const val ACTION_USUAL = "io.github.mvrk33.spendlight.ADD_USUAL"
        const val ACTION_UNDO = "io.github.mvrk33.spendlight.UNDO_ADDED"
        const val EXTRA = "about"

        /** The ID for the expense, new with each drawing. */
        const val EXTRA_ID = "id"

        fun pending(
            context: Context, request: Int, action: String, about: String, id: String? = null,
        ): PendingIntent = PendingIntent.getBroadcast(
            context, request,
            Intent(context, QuickAddReceiver::class.java).setAction(action)
                .putExtra(EXTRA, about).putExtra(EXTRA_ID, id),
            HomeWidget.FLAGS,
        )
    }
}

/**
 * The small sheet over the home screen. It runs a part of the app of its own,
 * `quickAdd` in main.dart, which never opens the database.
 */
class QuickAddActivity : FlutterActivity() {
    private var channel: MethodChannel? = null

    override fun getDartEntrypointFunctionName() = "quickAdd"

    override fun getInitialRoute() = "/"

    override fun getBackgroundMode() = BackgroundMode.transparent

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            setRecentsScreenshotEnabled(false)
        } else {
            window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        // Not super: the sheet needs none of the plugins, such as that of Google.
        val quick = QuickAdd(applicationContext)
        channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "spendlight/quick_sheet").apply {
            setMethodCallHandler { call, result ->
                try {
                    when (call.method) {
                        // Looked up again: a lock can be new since it was drawn.
                        "settings" -> result.success(if (quick.mayAdd()) quick.settings() else null)
                        "category" -> result.success(intent.getStringExtra(AddExpense.CATEGORY))
                        "add" -> result.success(
                            quick.add(JSONObject(call.argument<String>("entry")!!), call.argument<String>("said")!!),
                        )
                        "close" -> {
                            finish()
                            result.success(null)
                        }
                        else -> result.notImplemented()
                    }
                } catch (e: Exception) {
                    // The class name only. Messages could carry private details.
                    result.error("failed", e.javaClass.simpleName, null)
                }
            }
        }
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        channel?.setMethodCallHandler(null)
        super.cleanUpFlutterEngine(flutterEngine)
    }

    /** What was typed goes with it. Somebody who comes back wants something else. */
    override fun onStop() {
        super.onStop()
        if (!isChangingConfigurations) finish()
    }
}

/** What the open app asks: to allow it, and for what was added meanwhile. */
class QuickAddChannel(context: Context) {
    private val quick = QuickAdd(context)
    private var channel: MethodChannel? = null
    private val undone: () -> Unit = { onMain { channel?.invokeMethod("undone", null) } }

    fun attach(messenger: BinaryMessenger) {
        QuickAdd.onUndone = undone
        channel = MethodChannel(messenger, "spendlight/quick").apply {
            setMethodCallHandler { call, result ->
                try {
                    when (call.method) {
                        "allow" -> {
                            quick.allow(call.arguments as String)
                            result.success(null)
                        }
                        "forbid" -> {
                            quick.forbid()
                            result.success(null)
                        }
                        "erase" -> {
                            quick.erase()
                            result.success(null)
                        }
                        "take" -> result.success(quick.take().associate { it.id to it.json })
                        "done", "known" -> {
                            @Suppress("UNCHECKED_CAST")
                            val ids = call.arguments as List<String>
                            if (call.method == "known") QuickAdd.markKnown(ids)
                            quick.inbox.done(ids)
                            quick.redraw()
                            result.success(null)
                        }
                        "undone" -> result.success(quick.inbox.undone())
                        "forgetUndone" -> {
                            @Suppress("UNCHECKED_CAST")
                            quick.inbox.forgetUndone(call.arguments as List<String>)
                            quick.redraw()
                            result.success(null)
                        }
                        "takeHeld" -> {
                            result.success(QuickAdd.held)
                            QuickAdd.held = null
                        }
                        else -> result.notImplemented()
                    }
                } catch (e: Exception) {
                    // The class name only. Messages could carry private details.
                    result.error("failed", e.javaClass.simpleName, null)
                }
            }
        }
    }

    /** Another activity may have taken over by now. */
    fun detach() {
        if (QuickAdd.onUndone === undone) QuickAdd.onUndone = null
        channel?.setMethodCallHandler(null)
        channel = null
    }
}
