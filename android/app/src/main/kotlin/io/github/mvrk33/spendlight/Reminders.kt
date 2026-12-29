package io.github.mvrk33.spendlight

import android.app.ActivityManager
import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.Settings
import java.io.File
import java.io.FileOutputStream
import java.util.Calendar
import org.json.JSONArray
import org.json.JSONObject

/**
 * Shows reminders that the open app prepared.
 *
 * The database is closed while the app is locked, so everything a reminder says
 * is kept in one small file outside it. By default that is only how many bills
 * are due and when. Nothing here can read the database or its key.
 *
 * Only the next reminder has an alarm. Alarms may come late, so the texts name
 * dates and never say "today".
 */
class Reminders(private val context: Context) {
    private class Item(json: JSONObject) {
        val id = json.getInt("id")
        val minute = json.getInt("minute")
        val at = momentOf(json.getString("day"), minute)
        /** The first moment at which it is no longer of use. */
        val end = momentOf(json.getString("until"), 24 * 60)
        val title: String = json.getString("title")
        val text: String = json.getString("text")
        val open: String = json.getString("open")
    }

    private val file = File(context.noBackupFilesDir, "reminders.json")

    /** Left behind when the phone stops the app in the middle of writing. */
    private val temporary = File(file.path + ".tmp")
    private val notifications = context.getSystemService(NotificationManager::class.java)
    private val alarms = context.getSystemService(AlarmManager::class.java)

    /** Replaces everything that was planned. */
    fun replace(plan: String, now: Long = System.currentTimeMillis()) = synchronized(lock) {
        val old = read()
        val oldTexts = texts(old)
        val new = JSONObject(plan)
        val newTexts = texts(new)
        val shown = ids(old, SHOWN)
        val oldPassed = ids(old, PASSED)
        // What is on the screen but settled, or says something else by now.
        for (id in shown) {
            if (newTexts[id] != oldTexts[id]) notifications.cancel(TAG, id)
        }
        // Their moment had passed before they were planned. The user is in the
        // app right now, so there is nothing to say. One that was planned and is
        // only late still comes. Worked out anew each time, because a later time
        // of day can bring today's reminder back.
        val oldItems = items(old).associateBy { it.id }
        val passed = items(new).filter { item ->
            val before = oldItems[item.id]
            item.at <= now && (before == null || item.id in oldPassed || before.at > now)
        }.map { it.id }
        // The same for one that was shown before the time was moved.
        val done = items(new).filter {
            it.id in shown && (it.at <= now || it.minute == oldItems[it.id]?.minute)
        }.map { it.id }
        new.put(SHOWN, JSONArray(done)).put(PASSED, JSONArray(passed))
        write(new)
        createChannel(new.getString("channel"))
        arm(now)
    }

    fun clear() = synchronized(lock) {
        alarms.cancel(alarm(ACTION_SHOW))
        alarms.cancel(alarm(ACTION_TEST))
        // Not what the live notification keeps in view.
        for (shown in notifications.activeNotifications) {
            if (shown.tag == TAG) notifications.cancel(TAG, shown.id)
        }
        val kept = listOf(file, temporary).filter { it.exists() && !it.delete() }
        if (kept.isNotEmpty()) throw IllegalStateException("Could not delete")
    }

    /** Shows what is due, also when it is late, and sets the next alarm. */
    fun showDue(now: Long = System.currentTimeMillis()) = synchronized(lock) {
        val plan = read()
        val shown = ids(plan, SHOWN).toMutableSet()
        val passed = ids(plan, PASSED)
        for (item in items(plan)) {
            if (item.at > now || item.end <= now || item.id in passed) continue
            if (!shown.add(item.id)) continue
            show(item.id, item.title, item.text, item.open, plan.getString("hidden"), item.end - now)
        }
        plan.put(SHOWN, JSONArray(shown.toList()))
        try {
            if (plan.has("items")) write(plan)
        } finally {
            // Also on a full phone. Otherwise none would ever come again.
            arm(now, plan)
        }
    }

    /** Takes the same way as a real one, or it would prove very little. */
    fun test(title: String, text: String, channel: String) {
        createChannel(channel)
        val intent = alarmIntent(ACTION_TEST).putExtra("title", title).putExtra("text", text)
        alarms.setAndAllowWhileIdle(
            AlarmManager.RTC_WAKEUP,
            System.currentTimeMillis() + 60_000,
            PendingIntent.getBroadcast(context, REQUEST_TEST, intent, FLAGS),
        )
    }

    fun showTest(intent: Intent) {
        val title = intent.getStringExtra("title") ?: return
        val text = intent.getStringExtra("text") ?: return
        show(ID_TEST, title, text, open = "", hidden = "", millis = 60 * 60_000)
    }

    fun status(): Map<String, Boolean> {
        val channelIsOff = Build.VERSION.SDK_INT >= Build.VERSION_CODES.O &&
            notifications.getNotificationChannel(CHANNEL)?.importance ==
            NotificationManager.IMPORTANCE_NONE
        val isStopped = Build.VERSION.SDK_INT >= Build.VERSION_CODES.P &&
            context.getSystemService(ActivityManager::class.java).isBackgroundRestricted
        return mapOf(
            "allowed" to (notifications.areNotificationsEnabled() && !channelIsOff),
            "stopped" to isStopped,
        )
    }

    fun settingsIntent(ofApp: Boolean): Intent =
        if (!ofApp && Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS)
                .putExtra(Settings.EXTRA_APP_PACKAGE, context.packageName)
        } else {
            Intent(
                Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                Uri.fromParts("package", context.packageName, null),
            )
        }

    private fun arm(now: Long, plan: JSONObject = read()) {
        val done = ids(plan, SHOWN) + ids(plan, PASSED)
        val next = items(plan).filter { it.id !in done && it.end > now }.minOfOrNull { it.at }
        val pending = alarm(ACTION_SHOW)
        if (next == null) {
            alarms.cancel(pending)
        } else {
            // Needs no permission. It can come up to an hour late.
            alarms.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, next, pending)
        }
    }

    private fun alarmIntent(action: String) =
        Intent(context, ReminderReceiver::class.java).setAction(action)

    private fun alarm(action: String): PendingIntent = PendingIntent.getBroadcast(
        context, if (action == ACTION_TEST) REQUEST_TEST else REQUEST_SHOW, alarmIntent(action), FLAGS,
    )

    private fun show(id: Int, title: String, text: String, open: String, hidden: String, millis: Long) {
        val tap = Intent(context, MainActivity::class.java)
            .setAction(ACTION_OPEN)
            .putExtra(EXTRA_OPEN, open)
            // Closes a file picker that is on top, instead of starting the app
            // a second time.
            .addFlags(
                Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP or
                    Intent.FLAG_ACTIVITY_SINGLE_TOP,
            )
        val builder = builder()
            .setSmallIcon(R.drawable.ic_reminder)
            .setContentTitle(title)
            .setContentText(text)
            .setStyle(Notification.BigTextStyle().bigText(text))
            .setContentIntent(PendingIntent.getActivity(context, id, tap, FLAGS))
            .setAutoCancel(true)
            .setLocalOnly(true)
            .setCategory(Notification.CATEGORY_REMINDER)
            .setVisibility(Notification.VISIBILITY_PRIVATE)
            // For lock screens that hide private content.
            .setPublicVersion(
                builder().setSmallIcon(R.drawable.ic_reminder)
                    .setContentTitle(hidden.ifEmpty { title }).build(),
            )
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) builder.setTimeoutAfter(millis)
        notifications.notify(TAG, id, builder.build())
    }

    @Suppress("DEPRECATION")
    private fun builder() = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
        Notification.Builder(context, CHANNEL)
    } else {
        Notification.Builder(context)
    }

    private fun createChannel(name: String) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        notifications.createNotificationChannel(
            NotificationChannel(CHANNEL, name, NotificationManager.IMPORTANCE_DEFAULT),
        )
    }

    // The file. A damaged one counts as empty: this runs while the app is
    // closed, where a crash would only confuse.

    private fun read(): JSONObject = try {
        if (file.exists()) JSONObject(file.readText()) else JSONObject()
    } catch (_: Exception) {
        JSONObject()
    }

    private fun write(plan: JSONObject) {
        try {
            FileOutputStream(temporary).use { out ->
                out.write(plan.toString().toByteArray())
                out.flush()
                out.fd.sync()
            }
            if (!temporary.renameTo(file)) throw IllegalStateException("Could not store reminders")
        } catch (e: Exception) {
            temporary.delete()
            throw e
        }
    }

    private fun items(plan: JSONObject): List<Item> = try {
        val array = plan.optJSONArray("items") ?: JSONArray()
        (0 until array.length()).map { Item(array.getJSONObject(it)) }
    } catch (_: Exception) {
        emptyList()
    }

    private fun texts(plan: JSONObject) = items(plan).associate { it.id to it.title + "\n" + it.text }

    private fun ids(plan: JSONObject, name: String): Set<Int> {
        val array = plan.optJSONArray(name) ?: return emptySet()
        return (0 until array.length()).map { array.optInt(it) }.toSet()
    }

    internal companion object {
        const val CHANNEL = "bill_reminders"
        const val ACTION_SHOW = "io.github.mvrk33.spendlight.SHOW_REMINDERS"
        const val ACTION_TEST = "io.github.mvrk33.spendlight.TEST_REMINDER"
        const val ACTION_OPEN = "io.github.mvrk33.spendlight.OPEN_REMINDER"
        const val EXTRA_OPEN = "open"
        const val TAG = "bills"
        const val SHOWN = "shown"
        const val PASSED = "passed"
        const val ID_TEST = 1
        const val REQUEST_SHOW = 1
        const val REQUEST_TEST = 2
        const val FLAGS = PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT

        /** The receiver and the open app can both be at work. */
        private val lock = Any()

        /** On the phone's clock, wherever it is now. */
        fun momentOf(day: String, minute: Int): Long {
            val (year, month, date) = day.split("-").map(String::toInt)
            return Calendar.getInstance().apply {
                clear()
                set(year, month - 1, date, minute / 60, minute % 60)
            }.timeInMillis
        }
    }
}

/** Runs without starting the app itself. */
class ReminderReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val reminders = Reminders(context.applicationContext)
        try {
            when (intent.action) {
                Reminders.ACTION_TEST -> reminders.showTest(intent)
                // The alarm, a restart, an update, or another time or zone.
                Reminders.ACTION_SHOW,
                Intent.ACTION_BOOT_COMPLETED,
                Intent.ACTION_MY_PACKAGE_REPLACED,
                Intent.ACTION_TIMEZONE_CHANGED,
                Intent.ACTION_TIME_CHANGED,
                -> reminders.showDue()
            }
        } catch (_: Exception) {
            // "Spendlight stopped" would help nobody here. The next start of the
            // app plans everything again.
        }
    }
}
