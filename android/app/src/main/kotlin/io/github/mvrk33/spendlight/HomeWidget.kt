package io.github.mvrk33.spendlight

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.Bundle
import android.util.SizeF
import android.view.View
import android.widget.RemoteViews
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileOutputStream
import java.util.Calendar
import java.util.Locale
import org.json.JSONArray
import org.json.JSONObject

/**
 * The widget on the home screen. It shows what the open app prepared.
 *
 * The database is closed while the app is locked, so what the widget says on
 * each day until the month ends is kept in one small file outside it. That file
 * is only there while a widget is on the home screen and the user wants amounts
 * on it. Without it the widget has a name and a plus, and needs no data at all.
 */
class HomeWidget(private val context: Context) {
    /** What to show. Without an [amount], only [line] or the app's own words. */
    data class Content(
        val line: String,
        val label: String = "",
        val amount: String? = null,
        val lit: Int = 0,
        val isOver: Boolean = false,
        /** The days that were prepared are over, or have not begun. */
        val isLater: Boolean = false,
    )

    private val file = File(context.noBackupFilesDir, "home_widget.json")

    /** Left behind when the phone stops the app in the middle of writing. */
    private val temporary = File(file.path + ".tmp")
    private val manager: AppWidgetManager? = AppWidgetManager.getInstance(context)
    private val alarms = context.getSystemService(AlarmManager::class.java)
    private val provider = ComponentName(context, HomeWidgetProvider::class.java)
    private val words = AppWords(context)

    private fun ids(): IntArray = manager?.getAppWidgetIds(provider) ?: IntArray(0)

    fun status(): Map<String, Boolean> = mapOf(
        "isUsed" to ids().isNotEmpty(),
        "canAdd" to (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O &&
            manager?.isRequestPinAppWidgetSupported == true),
    )

    /** The phone asks the user. Nothing happens on a no. */
    fun add() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            manager?.requestPinAppWidget(provider, null, null)
        }
    }

    /** Replaces everything the widget may say. */
    fun replace(plan: String, now: Long = System.currentTimeMillis()) = synchronized(lock) {
        // The last one may have been removed a moment ago.
        if (ids().isEmpty()) return@synchronized clear()
        store(plan)
        draw(now)
    }

    /** Back to a widget without amounts. */
    fun clear() = synchronized(lock) {
        try {
            forget()
        } finally {
            // What others can see changes in any case.
            show(HIDDEN)
        }
    }

    /** Takes the file and the alarm away and leaves the home screen alone. */
    fun forget() = synchronized(lock) {
        alarms.cancel(alarm())
        val kept = listOf(file, temporary).filter { it.exists() && !it.delete() }
        if (kept.isNotEmpty()) throw IllegalStateException("Could not delete")
    }

    /** Shows what is right at [now], and comes again when the next day begins. */
    fun draw(now: Long = System.currentTimeMillis()) = synchronized(lock) {
        if (ids().isEmpty()) return@synchronized
        try {
            show(contentAt(now))
        } finally {
            arm(now)
        }
    }

    internal fun store(plan: String) {
        try {
            FileOutputStream(temporary).use { out ->
                out.write(JSONObject(plan).toString().toByteArray())
                out.flush()
                out.fd.sync()
            }
            if (!temporary.renameTo(file)) throw IllegalStateException("Could not store")
        } catch (e: Exception) {
            temporary.delete()
            // Amounts that are no longer right are worse than none.
            file.delete()
            throw e
        }
    }

    /** Null without a file. A damaged one counts as none. */
    private fun read(): JSONObject? = try {
        if (file.exists()) JSONObject(file.readText()) else null
    } catch (_: Exception) {
        null
    }

    internal fun contentAt(now: Long): Content {
        val plan = read() ?: return HIDDEN
        return try {
            val later = Content(line = plan.getString("later"), isLater = true)
            val today = dayOf(now)
            val days = plan.getJSONArray("days")
            val day = (0 until days.length()).map(days::getJSONObject)
                .firstOrNull { it.getString("day") == today } ?: return later
            Content(
                line = day.getString("line"),
                label = day.getString("label"),
                amount = day.getString("amount"),
                lit = day.getInt("lit").coerceIn(0, WHOLE),
                isOver = day.getBoolean("over"),
            )
        } catch (_: Exception) {
            HIDDEN
        }
    }

    /** The next time the widget has to say something else, if there is one. */
    internal fun nextChange(now: Long): Long? {
        val days = read()?.optJSONArray("days") ?: return null
        val last = lastOf(days) ?: return null
        // Days are written so that their order is that of their letters.
        return if (dayOf(now) <= last) nextMidnight(now) else null
    }

    private fun lastOf(days: JSONArray): String? =
        (0 until days.length()).mapNotNull { days.optJSONObject(it)?.optString("day") }.maxOrNull()

    private fun arm(now: Long) {
        val next = nextChange(now)
        if (next == null) {
            alarms.cancel(alarm())
        } else {
            // Needs no permission, and does not wake a phone that nobody looks
            // at. It then comes as soon as somebody does.
            alarms.setWindow(AlarmManager.RTC, next, WINDOW, alarm())
        }
    }

    private fun alarm(): PendingIntent = PendingIntent.getBroadcast(
        context, 0, Intent(context, HomeWidgetProvider::class.java).setAction(ACTION_NEXT_DAY), FLAGS,
    )

    private fun show(content: Content) {
        val manager = manager ?: return
        for (id in ids()) manager.updateAppWidget(id, viewsFor(content, manager.getAppWidgetOptions(id)))
    }

    private fun viewsFor(content: Content, options: Bundle?): RemoteViews {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            // Android picks the largest that fits, also while it is resized.
            return RemoteViews(
                mapOf(
                    SizeF(100f, 40f) to views(R.layout.widget_row, content),
                    SizeF(100f, TALL.toFloat()) to views(R.layout.widget_tall, content),
                    SizeF(WIDE.toFloat(), WIDE_HEIGHT.toFloat()) to views(R.layout.widget_wide, content),
                ),
            )
        }
        // These two are the size on a phone that is held upright. Without an
        // answer, the one that fits anywhere.
        val width = options?.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH) ?: 0
        val height = options?.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT) ?: 0
        return views(layoutFor(width, height), content)
    }

    internal fun views(layout: Int, content: Content): RemoteViews {
        val views = RemoteViews(context.packageName, layout)
        val amount = content.amount
        val hasAmount = amount != null
        fun visible(id: Int, isShown: Boolean) =
            views.setViewVisibility(id, if (isShown) View.VISIBLE else View.GONE)
        visible(R.id.widget_label, hasAmount)
        visible(R.id.widget_amount, hasAmount)
        visible(R.id.widget_name, !hasAmount)
        if (hasAmount) {
            views.setTextViewText(R.id.widget_label, content.label)
            views.setTextViewText(R.id.widget_amount, amount)
            views.setTextColor(
                R.id.widget_amount,
                context.getColor(if (content.isOver) R.color.widget_over else R.color.widget_amount),
            )
        } else {
            views.setTextViewText(
                R.id.widget_name,
                if (content.isLater) content.line else context.getString(R.string.widget_app),
            )
        }
        if (layout == R.layout.widget_wide) {
            views.setProgressBar(R.id.widget_bar, WHOLE, content.lit, false)
            visible(R.id.widget_bar, hasAmount && content.lit > 0)
        }
        val line = when {
            content.isLater -> ""
            // Only the wide one has room for it beside an amount.
            hasAmount -> if (layout == R.layout.widget_wide) content.line else ""
            else -> words.hidden
        }
        views.setTextViewText(R.id.widget_line, line)
        visible(R.id.widget_line, line.isNotEmpty())

        views.setContentDescription(R.id.widget_add, words.add)
        views.setOnClickPendingIntent(R.id.widget_add, AddExpense.pending(context, REQUEST_ADD))
        views.setOnClickPendingIntent(
            android.R.id.background,
            PendingIntent.getActivity(context, REQUEST_OPEN, openIntent(), FLAGS),
        )
        return views
    }

    /** The same as a tap on the icon of the app. */
    private fun openIntent() = Intent(context, MainActivity::class.java)
        .setAction(Intent.ACTION_MAIN)
        .addCategory(Intent.CATEGORY_LAUNCHER)
        .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_RESET_TASK_IF_NEEDED)

    internal companion object {
        const val ACTION_NEXT_DAY = "io.github.mvrk33.spendlight.WIDGET_NEXT_DAY"
        const val WHOLE = 1000
        const val FLAGS = PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
        private const val REQUEST_OPEN = 11
        private const val REQUEST_ADD = 12

        /** The shortest that Android 12 and later leave as it is. */
        private const val WINDOW = 10 * 60_000L
        private const val WIDE = 200
        private const val WIDE_HEIGHT = 80
        private const val TALL = 120

        val HIDDEN = Content(line = "")

        /** The provider and the open app can both be at work. */
        private val lock = Any()

        /** Told when the first widget was added or the last one removed. */
        @Volatile var onChanged: (() -> Unit)? = null

        fun layoutFor(width: Int, height: Int): Int = when {
            width >= WIDE && height >= WIDE_HEIGHT -> R.layout.widget_wide
            width < WIDE && height >= TALL -> R.layout.widget_tall
            else -> R.layout.widget_row
        }

        /** The date on the phone's clock, wherever it is now. */
        fun dayOf(moment: Long): String {
            val date = Calendar.getInstance().apply { timeInMillis = moment }
            return String.format(
                Locale.ROOT, "%04d-%02d-%02d",
                date.get(Calendar.YEAR), date.get(Calendar.MONTH) + 1, date.get(Calendar.DAY_OF_MONTH),
            )
        }

        fun nextMidnight(moment: Long): Long {
            val date = Calendar.getInstance().apply { timeInMillis = moment }
            return Calendar.getInstance().apply {
                clear()
                set(
                    date.get(Calendar.YEAR), date.get(Calendar.MONTH),
                    date.get(Calendar.DAY_OF_MONTH) + 1,
                )
            }.timeInMillis
        }
    }
}

/** Runs without starting the app itself. */
class HomeWidgetProvider : AppWidgetProvider() {
    override fun onReceive(context: Context, intent: Intent) {
        try {
            when (intent.action) {
                // Another day, a restart, an update, another time or zone, or
                // another language.
                HomeWidget.ACTION_NEXT_DAY,
                Intent.ACTION_BOOT_COMPLETED,
                Intent.ACTION_MY_PACKAGE_REPLACED,
                Intent.ACTION_TIMEZONE_CHANGED,
                Intent.ACTION_TIME_CHANGED,
                Intent.ACTION_LOCALE_CHANGED,
                -> HomeWidget(context.applicationContext).draw()
                else -> super.onReceive(context, intent)
            }
        } catch (_: Exception) {
            // "Spendlight stopped" would help nobody here. The next start of the
            // app writes everything again.
        }
    }

    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) =
        HomeWidget(context.applicationContext).draw()

    override fun onAppWidgetOptionsChanged(
        context: Context, manager: AppWidgetManager, id: Int, options: Bundle,
    ) = HomeWidget(context.applicationContext).draw()

    override fun onEnabled(context: Context) {
        HomeWidget.onChanged?.invoke()
    }

    /** The last one was removed, and nobody needs its amounts any more. */
    override fun onDisabled(context: Context) {
        try {
            HomeWidget(context.applicationContext).forget()
        } finally {
            HomeWidget.onChanged?.invoke()
        }
    }
}

/** What the app itself asks of the widget, and hears from outside. */
class HomeWidgetChannel(private val context: Context) {
    private val widget = HomeWidget(context)
    private var channel: MethodChannel? = null
    private val changed: () -> Unit = { channel?.invokeMethod("changed", null) }

    fun attach(messenger: BinaryMessenger) {
        HomeWidget.onChanged = changed
        channel = MethodChannel(messenger, "spendlight/home").apply {
            setMethodCallHandler { call, result ->
                try {
                    when (call.method) {
                        "status" -> result.success(widget.status())
                        "replace" -> {
                            widget.replace(call.arguments as String)
                            result.success(null)
                        }
                        "clear" -> {
                            widget.clear()
                            result.success(null)
                        }
                        "add" -> {
                            widget.add()
                            result.success(null)
                        }
                        "speak" -> {
                            AppWords(context).write(
                                add = call.argument<String>("add")!!,
                                hidden = call.argument<String>("hidden")!!,
                            )
                            result.success(null)
                        }
                        "takeAsked" -> result.success(AddExpense.take())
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
        if (HomeWidget.onChanged === changed) HomeWidget.onChanged = null
        channel?.setMethodCallHandler(null)
        channel = null
    }

    fun tellAsked() {
        if (AddExpense.isAsked) channel?.invokeMethod("asked", null)
    }
}
