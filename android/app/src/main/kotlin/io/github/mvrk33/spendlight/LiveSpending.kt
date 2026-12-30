package io.github.mvrk33.spendlight

import android.app.AlarmManager
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.Bundle
import android.os.SystemClock
import android.provider.Settings
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat
import androidx.core.graphics.drawable.IconCompat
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
    /** For the card: "₹1,240", "of ₹2,000" and "₹760 left". Empty when amounts are hidden. */
    val sum: String = "",
    val measure: String = "",
    val rest: String = "",
    /** In place of [rest] while something is not counted yet. */
    val waitingRest: String = "",
    /** Where the budget ends in a bar that is full, or null while no more was spent. */
    val limit: Int? = null,
    /** One of `assets/icons3d`. */
    val picture: String = "",
    val colour: Int = BLUE,
    val overColour: Int = BLUE,
    /** Only there if the user wants them in view. */
    val latest: List<LiveRow> = emptyList(),
    val next: LiveRow? = null,
) {
    val shownColour: Int get() = if (limit == null) colour else overColour

    fun textFor(isWaiting: Boolean) = if (isWaiting && waiting.isNotEmpty()) waiting else text

    /** "₹450+", as there is no room for words. */
    fun shortFor(isWaiting: Boolean) =
        if (isWaiting && waiting.isNotEmpty() && short.isNotEmpty() && short.length < SHORT) "$short+" else short

    /** The first moment after its last day, on the phone's clock. */
    fun end(): Long = Reminders.momentOf(until, 24 * 60)

    fun isOver(now: Long): Boolean = now >= end()

    companion object {
        const val WHOLE = 1000

        /** The one of the app. */
        const val BLUE = 0xFF4455D6.toInt()
        private const val MOST_ROWS = 3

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
                // Versions before this card did not write these.
                sum = json.optString("sum"),
                measure = json.optString("measure"),
                rest = json.optString("rest"),
                waitingRest = json.optString("waitingRest"),
                limit = if (json.isNull("limit")) null else json.getInt("limit").coerceIn(1, WHOLE - 1),
                picture = json.optString("picture").ifEmpty { "wallet" },
                colour = colourOf(json, "colour"),
                overColour = colourOf(json, "overColour"),
                latest = json.optJSONArray("latest")?.let { all ->
                    (0 until minOf(all.length(), MOST_ROWS)).map { LiveRow.from(all.getJSONObject(it)) }
                } ?: emptyList(),
                next = json.optJSONObject("next")?.let(LiveRow::from),
            ).also { it.end() }
        } catch (_: Exception) {
            null
        }

        private fun colourOf(json: JSONObject, name: String): Int =
            if (json.isNull(name)) BLUE else json.getInt(name) or 0xFF000000.toInt()
    }
}

/** An expense or a cost on the opened card. A cost without a plan has no [amount]. */
internal data class LiveRow(val name: String, val amount: String, val picture: String) {
    val all: String get() = if (amount.isEmpty()) name else "$name $amount"

    companion object {
        fun from(json: JSONObject) =
            LiveRow(json.getString("name"), json.getString("amount"), json.getString("picture"))
    }
}

/**
 * What Android 16 says at the top of the screen and in a frame of its own, where an
 * app may only give words, pictures and colours.
 */
internal data class LivePromoted(
    val title: String,
    val text: String,
    /** For a note without a bar, which has room for more. */
    val long: String,
    /**
     * The parts of the bar with their colours, or empty without one. Android has no
     * room for the last expenses beside a bar, and whoever wants them gets them.
     */
    val parts: List<Pair<Int, Int>>,
) {
    companion object {
        fun of(note: LiveNote, face: LiveFace): LivePromoted {
            val text = if (face.isPlain) face.title else listOfNotNull(
                face.rest.ifEmpty { null }, note.title, face.next?.all,
            ).joinToString(" · ")
            return LivePromoted(
                title = if (face.isPlain) note.title else note.text,
                text = text,
                long = (listOf(text) + face.latest.map(LiveRow::all)).joinToString("\n"),
                parts = when {
                    face.done == null || face.latest.isNotEmpty() -> emptyList()
                    note.limit == null -> listOf(LiveNote.WHOLE to note.colour)
                    // What was planned, and what came on top of it.
                    else -> listOf(
                        note.limit to note.colour, LiveNote.WHOLE - note.limit to note.overColour,
                    )
                },
            )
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
        if (before != note || !isRight(note)) keep(stored, note, now) else arm(note)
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

    /** Something from the widget is not counted yet. */
    private fun isWaiting() = QuickAdd(context).isWaiting()

    private fun isShown() = shown() != null

    private fun shown() = notifications.activeNotifications.firstOrNull { it.tag == TAG }

    /** Not after larger words were chosen, or another way to show it. */
    private fun isRight(note: LiveNote) = shown()?.notification?.extras?.getInt(DRAWN) ==
        drawn(note, isWaiting())

    private fun drawn(note: LiveNote, isWaiting: Boolean): Int {
        val screen = context.resources.configuration
        return listOf(
            note, isWaiting, isPromoted(), screen.fontScale, screen.densityDpi, screen.smallestScreenWidthDp,
        ).hashCode()
    }

    /**
     * Whether Android 16 may show it at the top of the screen. It then has to draw it
     * by itself, without a view of ours and without colouring all of it. The user can
     * turn this off, and gets the coloured card.
     */
    private fun isPromoted() = Build.VERSION.SDK_INT >= Build.VERSION_CODES.BAKLAVA &&
        NotificationManagerCompat.from(context).canPostPromotedNotifications()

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
        val isWaiting = isWaiting()
        val face = LiveFace.of(note, isWaiting)
        val words = LivePromoted.of(note, face)
        val add = AddExpense.pending(context, REQUEST_ADD, AddExpense.ADD_LIVE)
        val end = broadcast(REQUEST_END, ACTION_END)
        val builder = NotificationCompat.Builder(context, CHANNEL)
            .setSmallIcon(R.drawable.ic_reminder)
            .setColor(note.shownColour)
            .setContentTitle(words.title)
            .setContentText(words.text)
            .setContentIntent(AddExpense.pending(context, REQUEST_OPEN, AddExpense.OPEN_LIVE))
            .setDeleteIntent(broadcast(REQUEST_SWIPED, ACTION_SWIPED))
            .setOngoing(true)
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
            .addExtras(Bundle().apply { putInt(DRAWN, drawn(note, isWaiting)) })
        // The card has its own as long as it fills everything.
        if (LiveCard.isFramed) builder.addAction(0, note.add, add).addAction(0, note.end, end)
        if (isPromoted()) {
            val short = note.shortFor(isWaiting)
            builder.setRequestPromotedOngoing(true)
            if (short.isNotEmpty()) builder.setShortCriticalText(short)
            val pictures = LivePictures(context)
            builder.setLargeIcon(pictures.tile(note.picture, note.shownColour))
            builder.setStyle(
                if (words.parts.isEmpty()) NotificationCompat.BigTextStyle().bigText(words.long)
                else NotificationCompat.ProgressStyle()
                    .setProgressSegments(
                        words.parts.map { (length, colour) ->
                            NotificationCompat.ProgressStyle.Segment(length).setColor(colour)
                        },
                    )
                    .setProgressTrackerIcon(
                        IconCompat.createWithBitmap(pictures.tracker(note.picture, note.shownColour)),
                    )
                    .setProgress(note.done ?: 0),
            )
        } else {
            val card = LiveCard(context, note, face)
            builder.setCustomContentView(card.folded()).setCustomBigContentView(card.opened(add, end))
            if (LiveCard.isFramed) builder.setStyle(NotificationCompat.DecoratedCustomViewStyle())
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
        private const val DRAWN = "spendlight.drawn"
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
    private val ended: () -> Unit = { onMain { channel?.invokeMethod("ended", null) } }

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
