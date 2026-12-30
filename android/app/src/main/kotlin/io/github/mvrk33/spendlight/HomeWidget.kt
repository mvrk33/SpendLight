package io.github.mvrk33.spendlight

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.BitmapFactory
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
import java.util.UUID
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
        /** Expenses that are added with one tap. */
        val usual: List<Usual> = emptyList(),
        /** Said for a moment, with Undo. */
        val added: String? = null,
        val addedId: String = "",
    )

    data class Usual(val key: String, val label: String, val text: String, val icon: String)

    private val file = File(context.noBackupFilesDir, "home_widget.json")

    /** Left behind when the phone stops the app in the middle of writing. */
    private val temporary = File(file.path + ".tmp")
    private val manager: AppWidgetManager? = AppWidgetManager.getInstance(context)
    private val alarms = context.getSystemService(AlarmManager::class.java)
    private val provider = ComponentName(context, HomeWidgetProvider::class.java)
    private val words = AppWords(context)
    private val state = context.getSharedPreferences("home_widget", Context.MODE_PRIVATE)

    private fun ids(): IntArray = manager?.getAppWidgetIds(provider) ?: IntArray(0)

    fun status(): Map<String, Any> = mapOf(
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
        setNew(false)
        draw(now)
    }

    /** Back to a widget without amounts. */
    fun clear() = synchronized(lock) {
        try {
            forget()
        } finally {
            if (ids().isNotEmpty()) setNew(false)
            // What others can see changes in any case.
            show(withNew(HIDDEN))
        }
    }

    /** The first one is there, and the app has not said yet what it may show. */
    fun setNew(isNew: Boolean) {
        if (state.getBoolean(NEW, false) != isNew) state.edit().putBoolean(NEW, isNew).commit()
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
            show(withNew(contentAt(now)))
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
        val plan = read() ?: return if (state.getBoolean(NEW, false)) {
            Content(line = words.open, isLater = true)
        } else {
            HIDDEN
        }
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
                usual = usual(plan).map {
                    Usual(
                        it.getString("key"), it.getString("label"),
                        it.getString("text"), it.optString("icon"),
                    )
                },
            )
        } catch (_: Exception) {
            HIDDEN
        }
    }

    private fun usual(plan: JSONObject): List<JSONObject> {
        val all = plan.optJSONArray("usual") ?: return emptyList()
        return (0 until all.length()).map(all::getJSONObject).take(MOST_USUAL)
    }

    /** The one that was tapped, or null when it is not offered any more. */
    internal fun usual(key: String): JSONObject? = synchronized(lock) {
        try {
            read()?.let(::usual)?.firstOrNull { it.getString("key") == key }
        } catch (_: Exception) {
            null
        }
    }

    /** With what was added a moment ago, or waits to be counted. */
    private fun withNew(content: Content): Content {
        val quick = QuickAdd(context)
        val hasAmount = content.amount != null
        val just = QuickAdd.justAdded
        return content.copy(
            label = if (hasAmount && !content.isOver && quick.isWaiting()) words.waiting else content.label,
            // Without amounts it does not say what it was either.
            added = just?.let { words.added(if (hasAmount) it.said else "") },
            addedId = just?.id ?: "",
        )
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

    /** Takes away what was just added, also if the app is stopped before. */
    fun drawLater(now: Long = System.currentTimeMillis()) =
        alarms.setWindow(AlarmManager.RTC, now + QuickAdd.SHOWN_FOR, WINDOW, alarm(REQUEST_LATER))

    private fun alarm(request: Int = 0): PendingIntent = PendingIntent.getBroadcast(
        context, request, Intent(context, HomeWidgetProvider::class.java).setAction(ACTION_NEXT_DAY), FLAGS,
    )

    private fun show(content: Content) {
        val manager = manager ?: return
        for (id in ids()) manager.updateAppWidget(id, viewsFor(content, manager.getAppWidgetOptions(id)))
    }

    private fun viewsFor(content: Content, options: Bundle?): RemoteViews {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            // Android picks the largest that fits, also while it is resized.
            val sizes = mutableMapOf(
                SizeF(100f, 40f) to views(R.layout.widget_row, content),
                SizeF(100f, TALL.toFloat()) to views(R.layout.widget_tall, content),
                SizeF(WIDE.toFloat(), WIDE_HEIGHT.toFloat()) to views(R.layout.widget_wide, content),
            )
            fun atHeight(height: Int, layout: Int, isRoomy: Boolean = false) {
                sizes[SizeF(WIDE.toFloat(), height.toFloat())] = views(layout, content, isRoomy)
            }
            if (content.usual.isEmpty()) {
                atHeight(BIG, R.layout.widget_big)
                atHeight(BIG_ROOMY, R.layout.widget_big, isRoomy = true)
            } else {
                atHeight(TILED, R.layout.widget_usual)
                atHeight(TILED_BIG, R.layout.widget_usual_big)
                atHeight(ROOMY, R.layout.widget_usual_big, isRoomy = true)
            }
            return RemoteViews(sizes)
        }
        // These two are the size on a phone that is held upright. Without an
        // answer, the one that fits anywhere.
        val width = options?.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH) ?: 0
        val height = options?.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT) ?: 0
        return views(
            layoutFor(width, height, hasUsual = content.usual.isNotEmpty()), content,
            isRoomy = height >= if (content.usual.isEmpty()) BIG_ROOMY else ROOMY,
        )
    }

    /** With [isRoomy], what was just added stands below everything else. */
    internal fun views(layout: Int, content: Content, isRoomy: Boolean = false): RemoteViews {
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
        val hasLine = layout == R.layout.widget_wide || layout == R.layout.widget_big ||
            layout == R.layout.widget_usual_big
        if (hasLine) {
            views.setProgressBar(R.id.widget_bar, WHOLE, content.lit, false)
            visible(R.id.widget_bar, hasAmount && content.lit > 0)
        }
        val line = when {
            content.isLater -> ""
            // Not everywhere is room for it beside an amount.
            hasAmount -> if (hasLine) content.line else ""
            else -> words.hidden
        }
        views.setTextViewText(R.id.widget_line, line)
        visible(R.id.widget_line, line.isNotEmpty())

        val added = content.added
        val undo = if (added == null) null else {
            QuickAddReceiver.pending(context, REQUEST_UNDO, QuickAddReceiver.ACTION_UNDO, content.addedId)
        }
        views.setContentDescription(R.id.widget_add, words.add)
        views.setImageViewResource(R.id.widget_add, R.drawable.ic_add)
        views.setOnClickPendingIntent(
            R.id.widget_add, AddExpense.pending(context, REQUEST_ADD, AddExpense.QUICK),
        )
        val hasTiles = layout == R.layout.widget_usual || layout == R.layout.widget_usual_big
        // Where Undo has a place of its own, the plus stays a plus.
        val hasPlaceForAdded = hasTiles || layout == R.layout.widget_big && isRoomy
        if (layout == R.layout.widget_big) visible(R.id.widget_added, added != null && isRoomy)
        if (undo != null && hasPlaceForAdded) {
            views.setTextViewText(R.id.widget_added_text, added)
            views.setTextViewText(R.id.widget_undo, words.undo)
            views.setOnClickPendingIntent(R.id.widget_undo, undo)
        }
        if (hasTiles) {
            val isShown = added == null || isRoomy
            val single = content.usual.singleOrNull()
            visible(R.id.widget_added, added != null)
            visible(R.id.widget_usuals, isShown && single == null)
            visible(R.id.widget_single, isShown && single != null)
            val mayAdd = QuickAdd(context).mayAdd()
            if (single != null) drawUsual(views, SINGLE, single, 0, mayAdd)
            else TILES.forEachIndexed { index, tile ->
                val usual = content.usual.getOrNull(index)
                visible(tile.root, usual != null)
                if (usual != null) drawUsual(views, tile, usual, index, mayAdd)
            }
        } else if (undo != null && !hasPlaceForAdded) {
            // No room for more: what was added takes a line, and Undo the plus.
            if (layout == R.layout.widget_row && hasAmount) {
                views.setTextViewText(R.id.widget_label, added)
            } else {
                views.setTextViewText(R.id.widget_line, added)
                visible(R.id.widget_line, true)
            }
            views.setContentDescription(R.id.widget_add, words.undo)
            views.setImageViewResource(R.id.widget_add, R.drawable.ic_undo)
            views.setOnClickPendingIntent(R.id.widget_add, undo)
        }
        views.setOnClickPendingIntent(
            android.R.id.background,
            PendingIntent.getActivity(context, REQUEST_OPEN, openIntent(), FLAGS),
        )
        return views
    }

    private fun drawUsual(views: RemoteViews, tile: Tile, usual: Usual, index: Int, mayAdd: Boolean) {
        views.setTextViewText(tile.name, usual.label)
        views.setTextViewText(tile.amount, usual.text)
        views.setContentDescription(tile.root, "${words.add}: ${usual.label} ${usual.text}")
        val picture = pictureOf(context, usual.icon)
        views.setViewVisibility(tile.picture, if (picture == null) View.GONE else View.VISIBLE)
        if (picture != null) views.setImageViewBitmap(tile.picture, picture)
        // Another one each time it is drawn, see QuickAdd.entryFrom.
        val id = UUID.randomUUID().toString()
        views.setOnClickPendingIntent(
            tile.root,
            if (mayAdd) {
                QuickAddReceiver.pending(
                    context, REQUEST_USUAL + index, QuickAddReceiver.ACTION_USUAL, usual.key, id,
                )
            } else {
                // The PIN comes first, in the app.
                PendingIntent.getActivity(
                    context, REQUEST_USUAL + index,
                    AddExpense.intent(context, AddExpense.ADD_USUAL)
                        .putExtra(QuickAddReceiver.EXTRA, usual.key)
                        .putExtra(QuickAddReceiver.EXTRA_ID, id),
                    FLAGS,
                )
            },
        )
    }

    /** The same as a tap on the icon of the app. */
    private fun openIntent() = Intent(context, MainActivity::class.java)
        .setAction(Intent.ACTION_MAIN)
        .addCategory(Intent.CATEGORY_LAUNCHER)
        .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_RESET_TASK_IF_NEEDED)

    internal companion object {
        private const val NEW = "new"
        const val ACTION_NEXT_DAY = "io.github.mvrk33.spendlight.WIDGET_NEXT_DAY"
        const val WHOLE = 1000
        const val FLAGS = PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
        private const val REQUEST_OPEN = 11
        private const val REQUEST_ADD = 12
        private const val REQUEST_UNDO = 13
        private const val REQUEST_USUAL = 14
        private const val REQUEST_LATER = 1
        private const val MOST_USUAL = 3
        private const val PICTURE = 96
        private val pictures = java.util.concurrent.ConcurrentHashMap<String, Bitmap>()

        /** The same pictures as in the app. */
        fun pictureOf(context: Context, icon: String): Bitmap? = pictures.getOrPut(icon) {
            if (!Regex("^[A-Za-z0-9]+$").matches(icon)) return null
            try {
                val whole = context.assets.open("flutter_assets/assets/icons3d/$icon.webp")
                    .use(BitmapFactory::decodeStream)
                // Every picture is sent to the home screen, which takes only so much.
                Bitmap.createScaledBitmap(whole, PICTURE, PICTURE, true)
            } catch (_: Exception) {
                return null
            }
        }

        private class Tile(val root: Int, val picture: Int, val name: Int, val amount: Int)

        /** One alone is a row. As a tile it would be mostly empty. */
        private val SINGLE = Tile(
            R.id.widget_single, R.id.widget_picture_single, R.id.widget_name_single, R.id.widget_amount_single,
        )

        private val TILES = listOf(
            Tile(R.id.widget_usual_1, R.id.widget_picture_1, R.id.widget_usual_name_1, R.id.widget_usual_amount_1),
            Tile(R.id.widget_usual_2, R.id.widget_picture_2, R.id.widget_usual_name_2, R.id.widget_usual_amount_2),
            Tile(R.id.widget_usual_3, R.id.widget_picture_3, R.id.widget_usual_name_3, R.id.widget_usual_amount_3),
        )

        /** The shortest that Android 12 and later leave as it is. */
        private const val WINDOW = 10 * 60_000L
        private const val WIDE = 200
        private const val WIDE_HEIGHT = 80
        private const val TALL = 120

        /** High enough for a larger amount. */
        private const val BIG = 128

        /** And for Undo below it. */
        private const val BIG_ROOMY = 178

        /** For the usual ones, for them with a larger amount, and with Undo below. */
        private const val TILED = 140
        private const val TILED_BIG = 178
        private const val ROOMY = 232

        val HIDDEN = Content(line = "")

        /** The provider and the open app can both be at work. */
        private val lock = Any()

        /** Told when the first widget was added or the last one removed. */
        @Volatile var onChanged: (() -> Unit)? = null

        fun layoutFor(width: Int, height: Int, hasUsual: Boolean = false): Int = when {
            hasUsual && width >= WIDE && height >= TILED_BIG -> R.layout.widget_usual_big
            hasUsual && width >= WIDE && height >= TILED -> R.layout.widget_usual
            !hasUsual && width >= WIDE && height >= BIG -> R.layout.widget_big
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
                -> try {
                    HomeWidget(context.applicationContext).draw()
                } finally {
                    WidgetCards(context.applicationContext).draw()
                }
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
        HomeWidget(context.applicationContext).apply {
            setNew(true)
            draw()
        }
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
    private val cards = WidgetCards(context)
    private var channel: MethodChannel? = null
    private val changed: () -> Unit = { onMain { channel?.invokeMethod("changed", null) } }

    fun attach(messenger: BinaryMessenger) {
        HomeWidget.onChanged = changed
        channel = MethodChannel(messenger, "spendlight/home").apply {
            setMethodCallHandler { call, result ->
                try {
                    when (call.method) {
                        "status" -> result.success(widget.status() + cards.status())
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
                            @Suppress("UNCHECKED_CAST")
                            AppWords(context).write(call.arguments as Map<String, String>)
                            result.success(null)
                        }
                        "takeAsked" -> result.success(AddExpense.take())
                        "takeCard" -> result.success(AddExpense.takeCard())
                        "replaceCards" -> {
                            cards.replace(call.arguments as String)
                            result.success(null)
                        }
                        "clearCards" -> {
                            cards.clear()
                            result.success(null)
                        }
                        "addCard" -> {
                            cards.add(call.argument<String>("kind")!!, call.argument<String>("occasion"))
                            result.success(null)
                        }
                        "chooseOccasion" -> {
                            cards.choose(call.argument<Int>("widget")!!, call.argument<String>("occasion"))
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
        if (HomeWidget.onChanged === changed) HomeWidget.onChanged = null
        channel?.setMethodCallHandler(null)
        channel = null
    }

    fun tellAsked() {
        if (AddExpense.isAsked) channel?.invokeMethod("asked", null)
    }
}
