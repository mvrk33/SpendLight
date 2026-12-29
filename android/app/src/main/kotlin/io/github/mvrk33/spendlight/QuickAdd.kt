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
        HomeWidget(context).draw()
    }

    fun forbid() {
        val kept = listOf(file, temporary).filter { it.exists() && !it.delete() }
        if (kept.isNotEmpty()) throw IllegalStateException("Could not delete")
        HomeWidget(context).draw()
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

    fun undo(id: String) {
        inbox.undo(id)
        if (added?.id == id) added = null
        redraw()
    }

    /** From here on Undo is in the app, and no longer on the widget. */
    fun take(): List<QuickInbox.Entry> {
        added = null
        return inbox.take()
    }

    fun redraw() = try {
        HomeWidget(context).draw()
    } catch (_: Exception) {
        // It is drawn again a few times a day in any case.
    }

    data class Added(val id: String, val said: String, val at: Long)

    companion object {
        /** How long the widget says that something was added. */
        const val SHOWN_FOR = 7_000L

        /** Only in memory: it is not encrypted. */
        @Volatile private var added: Added? = null

        /** A usual one that was tapped and waits for the PIN, only in memory. */
        @Volatile var held: String? = null

        val justAdded: Added?
            get() = added?.takeIf { SystemClock.elapsedRealtime() - it.at < SHOWN_FOR }

        fun mayAdd(isAllowedWithoutPin: Boolean, hasLock: Boolean) = !hasLock || isAllowedWithoutPin

        /** A new expense like the usual one that was tapped. */
        fun entryFrom(usual: JSONObject, now: Long): JSONObject = JSONObject()
            .put("id", UUID.randomUUID().toString())
            .put("amount", usual.getLong("amount"))
            .put("note", usual.getString("note"))
            .put("category", usual.getString("category"))
            .put("day", HomeWidget.dayOf(now))
            .put("at", now)
    }
}

/** A usual expense or Undo, tapped on the widget. No other app can send either. */
class QuickAddReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val app = context.applicationContext
        val quick = QuickAdd(app)
        val about = intent.getStringExtra(EXTRA) ?: return
        try {
            when (intent.action) {
                ACTION_USUAL -> {
                    // The same one twice within a moment is a finger that slipped.
                    val now = SystemClock.elapsedRealtime()
                    if (about == last && now - lastAt < SLIP) return
                    last = about
                    lastAt = now
                    val usual = HomeWidget(app).usual(about)
                    val isAdded = usual != null && quick.add(
                        QuickAdd.entryFrom(usual, System.currentTimeMillis()),
                        said = usual.getString("label") + " " + usual.getString("text"),
                    )
                    if (!isAdded) return quick.redraw()
                    // Keeps the app awake until the widget is back to normal.
                    val pending = goAsync()
                    Handler(Looper.getMainLooper()).postDelayed({ pending.finish() }, QuickAdd.SHOWN_FOR + 500)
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
        private const val SLIP = 1_200L
        private var last: String? = null
        private var lastAt = 0L

        fun pending(context: Context, request: Int, action: String, about: String): PendingIntent =
            PendingIntent.getBroadcast(
                context, request,
                Intent(context, QuickAddReceiver::class.java).setAction(action).putExtra(EXTRA, about),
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

    fun attach(messenger: BinaryMessenger) {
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
                        "done" -> {
                            @Suppress("UNCHECKED_CAST")
                            quick.inbox.done(call.arguments as List<String>)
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

    fun detach() {
        channel?.setMethodCallHandler(null)
        channel = null
    }
}
