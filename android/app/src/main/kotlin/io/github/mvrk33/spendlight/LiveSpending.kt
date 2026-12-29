package io.github.mvrk33.spendlight

import android.app.AlarmManager
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.SystemClock
import android.provider.Settings
import androidx.core.app.NotificationCompat
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileOutputStream
import org.json.JSONObject

/** What the live notification says, in words that the open app prepared. */
internal data class LiveNote(
    /** Which start it belongs to. */
    val id: Long,
    /** The last day, as `YYYY-MM-DD`. */
    val until: String,
    val title: String,
    val text: String,
    /** For the small capsule in the status bar, or empty. */
    val short: String,
    /** How much of the limit is spent, out of [WHOLE], or null without one. */
    val done: Int?,
    val isOnLockScreen: Boolean,
    val channel: String,
    val add: String,
    val end: String,
    /** In place of [text] while something from the widget is not counted yet. */
    val waiting: String = "",
) {
    fun textFor(isWaiting: Boolean) = if (isWaiting && waiting.isNotEmpty()) waiting else text

    /** "₹450+", as there is no room for words. */
    fun shortFor(isWaiting: Boolean) =
        if (isWaiting && waiting.isNotEmpty() && short.isNotEmpty() && short.length < SHORT) "$short+" else short

    /** The first moment after its last day, on the phone's clock. */
    fun end(): Long = Reminders.momentOf(until, 24 * 60)

    fun isOver(now: Long): Boolean = now >= end()

    companion object {
        const val WHOLE = 1000

        /** The most that surely fits into the capsule. */
        const val SHORT = 7

        /** Null for one that is damaged. */
        fun from(json: JSONObject): LiveNote? = try {
            val short = json.getString("short")
            LiveNote(
                id = json.getLong("id"),
                until = json.getString("until"),
                title = json.getString("title"),
                text = json.getString("text"),
                // Half an amount would be another amount.
                short = if (short.length <= SHORT) short else "",
                done = if (json.isNull("done")) null else json.getInt("done").coerceIn(0, WHOLE),
                isOnLockScreen = json.getBoolean("lock"),
                channel = json.getString("channel"),
                add = json.getString("add"),
                end = json.getString("end"),
                waiting = json.optString("waiting"),
            ).also { it.end() }
        } catch (_: Exception) {
            null
        }
    }
}

/** What has to happen to a note that is there. */
internal enum class LiveStep {
    SHOW, END;

    companion object {
        /**
         * One that was swiped away never comes back. Android also takes it off
         * the screen when the phone starts or the app is updated, and only then
         * is it put back.
         */
        fun of(note: LiveNote, now: Long, isShown: Boolean, isSameSession: Boolean) = when {
            note.isOver(now) -> END
            !isShown && isSameSession -> END
            else -> SHOW
        }
    }
}

/**
 * Keeps in view what is being spent right now, on an occasion or while shopping.
 *
 * Only the user starts it. What it says is kept in one small file outside the
 * encrypted database, because it has to stay right while the app is closed. The
 * file is only there as long as the notification is, and whatever ends one ends
 * the other: "End", a swipe, the end of its last day, or the app.
 */
class LiveSpending(private val context: Context) {
    private val file = File(context.noBackupFilesDir, "live_spending.json")

    /** Left behind when the phone stops the app in the middle of writing. */
    private val temporary = File(file.path + ".tmp")
    private val notifications = context.getSystemService(NotificationManager::class.java)
    private val alarms = context.getSystemService(AlarmManager::class.java)

    /** False when the phone shows no such notifications. Nothing is kept then. */
    fun start(json: String, now: Long = System.currentTimeMillis()): Boolean = synchronized(lock) {
        val stored = JSONObject(json)
        val note = requireNotNull(LiveNote.from(stored))
        createChannel(note.channel)
        if (!isAllowed() || note.isOver(now)) return@synchronized false
        // Not the one before, with other words in the capsule.
        notifications.cancel(TAG, ID)
        keep(stored, note, now)
        true
    }

    /** False when it has ended meanwhile. Only [start] can begin it again. */
    fun update(json: String, now: Long = System.currentTimeMillis()): Boolean = synchronized(lock) {
        val before = read() ?: return@synchronized false
        val stored = JSONObject(json)
        val note = requireNotNull(LiveNote.from(stored))
        if (before.id != note.id) return@synchronized false
        if (stepFor(note, now) == LiveStep.END) {
            end()
            return@synchronized false
        }
        createChannel(note.channel)
        if (before != note || !isShown()) keep(stored, note, now) else arm(note)
        true
    }

    /** After a restart or an update of the app, or when the clock has changed. */
    fun check(now: Long = System.currentTimeMillis()) = synchronized(lock) {
        val note = read()
        when {
            note == null -> if (file.exists()) end()
            stepFor(note, now) == LiveStep.END -> end()
            else -> keep(JSONObject(file.readText()), note, now)
        }
    }

    fun end() = synchronized(lock) {
        alarms.cancel(alarm())
        notifications.cancel(TAG, ID)
        val kept = listOf(file, temporary).filter { it.exists() && !it.delete() }
        if (kept.isNotEmpty()) throw IllegalStateException("Could not delete")
    }

    private fun keep(stored: JSONObject, note: LiveNote, now: Long) {
        try {
            write(stored.put(SESSION, session()))
            show(note, now)
            arm(note)
        } catch (e: Exception) {
            // Amounts that are no longer right are worse than none.
            end()
            throw e
        }
    }

    private fun stepFor(note: LiveNote, now: Long) = LiveStep.of(
        note, now,
        // It takes Android a moment to list a new one.
        isShown = isShown() || SystemClock.elapsedRealtime() - shownAt < MOMENT,
        isSameSession = try {
            JSONObject(file.readText()).optString(SESSION) == session()
        } catch (_: Exception) {
            true
        },
    )

    private fun isShown() = notifications.activeNotifications.any { it.tag == TAG }

    /** Another one after each start of the phone and each update of the app. */
    private fun session(): String {
        val boot = Settings.Global.getInt(context.contentResolver, Settings.Global.BOOT_COUNT, 0)
        val installed = context.packageManager.getPackageInfo(context.packageName, 0).lastUpdateTime
        return "$boot/$installed"
    }

    private fun isAllowed(): Boolean = notifications.areNotificationsEnabled() &&
        (Build.VERSION.SDK_INT < Build.VERSION_CODES.O ||
            notifications.getNotificationChannel(CHANNEL)?.importance !=
            NotificationManager.IMPORTANCE_NONE)

    private fun show(note: LiveNote, now: Long) {
        shownAt = SystemClock.elapsedRealtime()
        val isWaiting = QuickAdd(context).inbox.isWaiting()
        val text = note.textFor(isWaiting)
        val short = note.shortFor(isWaiting)
        val builder = NotificationCompat.Builder(context, CHANNEL)
            .setSmallIcon(R.drawable.ic_reminder)
            .setContentTitle(note.title)
            .setContentText(text)
            .setContentIntent(AddExpense.pending(context, REQUEST_OPEN, AddExpense.OPEN_LIVE))
            .addAction(0, note.add, AddExpense.pending(context, REQUEST_ADD, AddExpense.ADD_LIVE))
            .addAction(0, note.end, broadcast(REQUEST_END, ACTION_END))
            .setDeleteIntent(broadcast(REQUEST_SWIPED, ACTION_SWIPED))
            .setOngoing(true)
            .setRequestPromotedOngoing(true)
            .setOnlyAlertOnce(true)
            .setShowWhen(false)
            // It stays on this phone, and does not go on to a watch.
            .setLocalOnly(true)
            .setCategory(NotificationCompat.CATEGORY_STATUS)
            .setPriority(NotificationCompat.PRIORITY_LOW)
            // Many phones show on the lock screen whatever is only private.
            .setVisibility(
                if (note.isOnLockScreen) NotificationCompat.VISIBILITY_PUBLIC
                else NotificationCompat.VISIBILITY_SECRET,
            )
            .setTimeoutAfter(note.end() - now)
        if (short.isNotEmpty()) builder.setShortCriticalText(short)
        val done = note.done
        when {
            done == null -> builder.setStyle(NotificationCompat.BigTextStyle().bigText(text))
            Build.VERSION.SDK_INT >= Build.VERSION_CODES.BAKLAVA -> builder.setStyle(
                NotificationCompat.ProgressStyle()
                    .addProgressSegment(NotificationCompat.ProgressStyle.Segment(LiveNote.WHOLE))
                    .setProgress(done),
            )
            // As long as it is not opened up, a bar takes the place of the text there.
            // The amount is what it is for, so that becomes the title.
            else -> builder.setProgress(LiveNote.WHOLE, done, false)
                .setContentTitle(text).setContentText(note.title)
        }
        notifications.notify(TAG, ID, builder.build())
    }

    /** Android ends it by itself since version 8. This also takes the file away. */
    private fun arm(note: LiveNote) =
        // Needs no permission. It can come a little late.
        alarms.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, note.end(), alarm())

    private fun alarm() = broadcast(REQUEST_OVER, ACTION_OVER)

    private fun broadcast(request: Int, action: String): PendingIntent = PendingIntent.getBroadcast(
        context, request, Intent(context, LiveReceiver::class.java).setAction(action), HomeWidget.FLAGS,
    )

    /** Quiet: it makes no sound and does not cover anything. */
    private fun createChannel(name: String) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        notifications.createNotificationChannel(
            NotificationChannel(CHANNEL, name, NotificationManager.IMPORTANCE_LOW)
                .apply { setShowBadge(false) },
        )
    }

    private fun read(): LiveNote? = try {
        if (file.exists()) LiveNote.from(JSONObject(file.readText())) else null
    } catch (_: Exception) {
        null
    }

    private fun write(stored: JSONObject) {
        FileOutputStream(temporary).use { out ->
            out.write(stored.toString().toByteArray())
            out.flush()
            out.fd.sync()
        }
        if (!temporary.renameTo(file)) throw IllegalStateException("Could not store")
    }

    internal companion object {
        const val CHANNEL = "live_spending"
        const val TAG = "live"
        const val ID = 1
        const val ACTION_END = "io.github.mvrk33.spendlight.LIVE_END"
        const val ACTION_SWIPED = "io.github.mvrk33.spendlight.LIVE_SWIPED"
        const val ACTION_OVER = "io.github.mvrk33.spendlight.LIVE_OVER"
        private const val SESSION = "session"
        private const val REQUEST_OPEN = 31
        private const val REQUEST_ADD = 32
        private const val REQUEST_END = 33
        private const val REQUEST_SWIPED = 34
        private const val REQUEST_OVER = 35
        private const val MOMENT = 5_000L

        /** The receiver and the open app can both be at work. */
        private val lock = Any()

        @Volatile private var shownAt = -MOMENT

        /** Told when it ended outside of the app. */
        @Volatile var onEnded: (() -> Unit)? = null
    }
}

/** Runs without starting the app itself. */
class LiveReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val live = LiveSpending(context.applicationContext)
        try {
            when (intent.action) {
                LiveSpending.ACTION_END, LiveSpending.ACTION_SWIPED -> live.end()
                // The alarm, a restart, an update, or another time or zone.
                LiveSpending.ACTION_OVER,
                Intent.ACTION_BOOT_COMPLETED,
                Intent.ACTION_MY_PACKAGE_REPLACED,
                Intent.ACTION_TIMEZONE_CHANGED,
                Intent.ACTION_TIME_CHANGED,
                -> live.check()
            }
        } catch (_: Exception) {
            // "Spendlight stopped" would help nobody here.
        }
        LiveSpending.onEnded?.invoke()
    }
}

/** What the app itself asks of it, and hears from outside. */
class LiveChannel(private val context: Context) {
    private val live = LiveSpending(context)
    private var channel: MethodChannel? = null
    private val ended: () -> Unit = { channel?.invokeMethod("ended", null) }

    fun attach(messenger: BinaryMessenger) {
        LiveSpending.onEnded = ended
        channel = MethodChannel(messenger, "spendlight/live").apply {
            setMethodCallHandler { call, result ->
                try {
                    when (call.method) {
                        "start" -> result.success(live.start(call.arguments as String))
                        "update" -> result.success(live.update(call.arguments as String))
                        "end" -> {
                            live.end()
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

    /** Another activity may have taken over by now. */
    fun detach() {
        if (LiveSpending.onEnded === ended) LiveSpending.onEnded = null
        channel?.setMethodCallHandler(null)
        channel = null
    }
}
