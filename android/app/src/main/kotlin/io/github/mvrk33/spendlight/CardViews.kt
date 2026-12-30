package io.github.mvrk33.spendlight

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.Context
import android.os.Build
import android.os.Bundle
import android.text.SpannableString
import android.text.Spanned
import android.text.style.RelativeSizeSpan
import android.util.SizeF
import android.view.View
import android.widget.RemoteViews
import androidx.annotation.RequiresApi
import org.json.JSONObject

/** Draws the smaller widgets, each in the layout that has room where it is. */
internal class CardViews(private val context: Context) {
    private val words = AppWords(context)
    private val quick = QuickAdd(context)
    private val density = context.resources.displayMetrics.density
    private val mayAdd by lazy { quick.mayAdd() }
    private val waiting = mutableMapOf<CardKind, Boolean>()

    /** Whether something waits that will change a widget of this [kind]. */
    private fun isWaiting(kind: CardKind): Boolean = waiting.getOrPut(kind) {
        quick.inbox.isWaiting(except = WidgetCards(context).ticksWithoutEffect(kind))
    }

    /** A place on the home screen, in dp. */
    internal data class Room(val width: Float, val height: Float)

    /** One way to draw it, from this size on. [rows] is for a list. */
    internal data class Fit(val width: Int, val height: Int, val layout: Int, val rows: Int = 0)

    fun viewsFor(kind: CardKind, id: Int, shown: WidgetCards.Shown, options: Bundle?): RemoteViews {
        val card = cardOf(kind, shown)
        val fits = fitsFor(kind, card, hasButtons = buttonsOf(card) != Buttons.NONE)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            // Android takes the one that is nearest in size, which is not the one that
            // shows the most. So it only gets those that are right for each place.
            return RemoteViews(
                drawnFor(fits, roomsOf(options)).entries.associate { (room, fit) ->
                    SizeF(room.width, room.height) to views(kind, id, card, fit)
                },
            )
        }
        // The size on a phone that is held upright.
        val width = options?.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH) ?: 0
        val height = options?.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT) ?: 0
        return views(kind, id, card, bestFit(fits, width, height))
    }

    /** Every size in which the widget is shown, such as upright and on its side. */
    @RequiresApi(Build.VERSION_CODES.S)
    private fun roomsOf(options: Bundle?): List<Room> {
        fun of(name: String) = (options?.getInt(name) ?: 0).toFloat()
        @Suppress("DEPRECATION")
        val sizes = options?.getParcelableArrayList<SizeF>(AppWidgetManager.OPTION_APPWIDGET_SIZES)
        return sizes.orEmpty().map { Room(it.width, it.height) }.ifEmpty {
            listOf(
                Room(of(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH), of(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT)),
                Room(of(AppWidgetManager.OPTION_APPWIDGET_MAX_WIDTH), of(AppWidgetManager.OPTION_APPWIDGET_MIN_HEIGHT)),
            )
        }
    }

    /** With what the widget says instead of an amount, and what is not counted yet. */
    internal fun cardOf(kind: CardKind, shown: WidgetCards.Shown): Card = when (shown) {
        is WidgetCards.Shown.Hidden -> Card(
            title = words.titleOf(kind),
            icon = kind.icon,
            big = DOTS,
            foot = words.tapToSee,
            said = "${words.titleOf(kind)}, ${words.tapToSee}",
        )
        is WidgetCards.Shown.Later -> Card(title = words.titleOf(kind), icon = kind.icon, line = shown.words)
        is WidgetCards.Shown.Today -> shown.card.let { card ->
            val isBehind = card.counts && isWaiting(kind) || card.waitsFor?.let(quick.inbox::has) == true
            if (!isBehind) card
            else when (kind.shape) {
                CardKind.Shape.SLIM -> card.copy(title = words.waiting)
                CardKind.Shape.WEEK -> card.copy(title = words.uncounted, said = "")
                else -> card.copy(foot = words.uncounted)
            }
        }
    }

    private enum class Buttons { NONE, TICK, ASK, UNDO }

    private fun buttonsOf(card: Card): Buttons {
        val tap = card.tap ?: return Buttons.NONE
        val id = tap.optString("id")
        return when {
            quick.inbox.has(id) -> Buttons.UNDO
            WidgetCards.asking.isAsked(id) && !tap.optBoolean("inApp") -> Buttons.ASK
            else -> Buttons.TICK
        }
    }

    internal fun views(kind: CardKind, id: Int, card: Card, fit: Fit): RemoteViews {
        val views = RemoteViews(context.packageName, fit.layout)
        when (fit.layout) {
            R.layout.card_quick -> drawQuick(views, id, fit)
            R.layout.card_slim -> drawSlim(views, id, card, fit)
            R.layout.card_list, R.layout.card_list_plain -> drawList(views, kind, id, card, fit)
            else -> drawSmall(views, kind, id, if (fit.layout == R.layout.card_week) card else card.inShort(), fit)
        }
        if (fit.layout != R.layout.card_quick) {
            val isSmall = fit.layout == R.layout.card_small || fit.layout == R.layout.card_large
            // It replaces everything on it that cannot be pressed.
            views.setContentDescription(
                android.R.id.background, (if (isSmall) card.copy(line = lineOf(card)) else card).spoken(),
            )
        }
        views.setOnClickPendingIntent(android.R.id.background, open(kind, id, OPEN, card.about))
        return views
    }

    private fun RemoteViews.show(view: Int, isShown: Boolean) =
        setViewVisibility(view, if (isShown) View.VISIBLE else View.GONE)

    /** A line that is empty takes no room. */
    private fun RemoteViews.write(view: Int, text: CharSequence) {
        setTextViewText(view, text)
        show(view, text.isNotEmpty())
    }

    /** The same pictures as in the app, which go when there is none. */
    private fun RemoteViews.picture(view: Int, icon: String, isShown: Boolean = true) {
        val picture = if (icon.isEmpty() || !isShown) null else HomeWidget.pictureOf(context, icon)
        show(view, picture != null)
        if (picture != null) setImageViewBitmap(view, picture)
    }

    /** The question or that it waits comes in place of the usual line. */
    private fun lineOf(card: Card): String = when (buttonsOf(card)) {
        Buttons.ASK -> card.tap!!.optString("asks")
        Buttons.UNDO -> words.waits
        else -> card.line
    }

    private fun drawBig(views: RemoteViews, card: Card) {
        views.write(R.id.card_big, if (card.hasUnit) withSmallWords(card.big) else card.big)
        views.setTextColor(
            R.id.card_big, context.getColor(if (card.isOver) R.color.widget_over else R.color.card_ink),
        )
    }

    private fun drawSmall(views: RemoteViews, kind: CardKind, id: Int, card: Card, fit: Fit) {
        views.setInt(android.R.id.background, "setBackgroundResource", kind.ground)
        views.write(R.id.card_title, card.title)
        // Beside the words it needs room of its own.
        views.picture(
            R.id.card_picture, card.icon, isShown = fit.layout != R.layout.card_row || fit.width >= PICTURED,
        )
        drawBig(views, card)
        if (fit.layout == R.layout.card_week) {
            views.removeAllViews(R.id.card_days)
            for (day in card.week) views.addView(R.id.card_days, dayOf(day))
            return
        }
        if (fit.layout == R.layout.card_row) {
            // The words come first where there is no amount.
            views.write(R.id.card_line, card.line.ifEmpty { card.foot })
            views.show(R.id.card_line, fit.height >= LINED || card.big.isEmpty())
            return
        }
        val buttons = buttonsOf(card)
        views.write(R.id.card_line, lineOf(card))
        // Where it is too low for something to press, a tap opens the app.
        val hasButtons = buttons != Buttons.NONE && fit.height >= PRESSED
        views.write(R.id.card_foot, if (hasButtons) "" else card.foot)
        views.show(R.id.card_bar, card.bar != null)
        card.bar?.let { views.setProgressBar(R.id.card_bar, HomeWidget.WHOLE, it, false) }
        views.show(R.id.card_buttons, hasButtons)
        if (hasButtons) drawButtons(views, kind, id, card, buttons)
    }

    private fun drawButtons(views: RemoteViews, kind: CardKind, id: Int, card: Card, buttons: Buttons) {
        val tap: JSONObject = card.tap ?: return
        val tapId = tap.getString("id")
        views.show(R.id.card_button, buttons == Buttons.TICK)
        views.show(R.id.card_undo, buttons == Buttons.UNDO)
        views.show(R.id.card_no, buttons == Buttons.ASK)
        views.show(R.id.card_yes, buttons == Buttons.ASK)
        val label = tap.optString("label")
        views.setTextViewText(R.id.card_button, "✓ $label")
        // What it is about is not beside it for somebody who cannot see it.
        val what = "${card.title} ${card.big}"
        views.setContentDescription(R.id.card_button, "$label, $what")
        views.setContentDescription(R.id.card_undo, "${words.undo}, $what")
        val question = "${tap.optString("asks")} $what"
        views.setContentDescription(R.id.card_no, "${words.no}, $question")
        views.setContentDescription(R.id.card_yes, "${words.yes}, $question")
        views.setTextViewText(R.id.card_undo, words.undo)
        views.setTextViewText(R.id.card_no, words.no)
        views.setTextViewText(R.id.card_yes, words.yes)
        views.setOnClickPendingIntent(
            R.id.card_button,
            // Without permission the PIN comes first, in the app, on the page where it can be done.
            // The same page asks what only the user knows about a balance check.
            if (mayAdd && !tap.optBoolean("inApp")) CardTapReceiver.pending(context, requestOf(id, TICK), CardTapReceiver.ACTION_ASK, tapId)
            else open(kind, id, TICK, card.about),
        )
        views.setOnClickPendingIntent(
            R.id.card_yes, CardTapReceiver.pending(context, requestOf(id, YES), CardTapReceiver.ACTION_YES, tapId),
        )
        views.setOnClickPendingIntent(
            R.id.card_no, CardTapReceiver.pending(context, requestOf(id, NO), CardTapReceiver.ACTION_NO, tapId),
        )
        views.setOnClickPendingIntent(
            R.id.card_undo,
            QuickAddReceiver.pending(context, requestOf(id, UNDO), QuickAddReceiver.ACTION_UNDO, tapId),
        )
    }

    private fun dayOf(day: Card.Day) = RemoteViews(context.packageName, R.layout.card_week_day).apply {
        val bar = if (day.isToday) R.id.day_bar_now else R.id.day_bar
        show(R.id.day_bar, !day.isToday)
        show(R.id.day_bar_now, day.isToday)
        // A day without anything keeps its place.
        setProgressBar(bar, HomeWidget.WHOLE, day.height.coerceIn(LEAST, HomeWidget.WHOLE), false)
        setTextViewText(R.id.day_name, day.name)
    }

    private fun drawList(views: RemoteViews, kind: CardKind, id: Int, card: Card, fit: Fit) {
        if (fit.layout == R.layout.card_list) {
            views.setInt(android.R.id.background, "setBackgroundResource", kind.ground)
        }
        views.write(R.id.card_title, card.title)
        views.write(R.id.card_line, card.line)
        views.write(R.id.card_foot, card.foot)
        views.removeAllViews(R.id.card_rows)
        card.rows.take(fit.rows).forEachIndexed { index, row ->
            views.addView(R.id.card_rows, rowOf(kind, id, index, row))
        }
    }

    private fun rowOf(kind: CardKind, id: Int, index: Int, row: Card.Row) =
        RemoteViews(context.packageName, kind.row).apply {
            picture(R.id.row_picture, row.icon)
            setTextViewText(R.id.row_name, row.name)
            when (kind) {
                CardKind.GOALS -> {
                    setTextViewText(R.id.row_end, row.end)
                    setProgressBar(R.id.row_bar, HomeWidget.WHOLE, row.bar.coerceAtLeast(0), false)
                }
                CardKind.FESTIVALS -> {
                    write(R.id.row_detail, row.detail)
                    setTextViewText(R.id.row_end, row.end)
                    setTextViewText(R.id.row_wish, row.end)
                    show(R.id.row_end, !row.isWish)
                    show(R.id.row_wish, row.isWish)
                }
                else -> {
                    setTextViewText(R.id.row_end, row.end)
                    BARS.forEachIndexed { place, bar ->
                        show(bar, place == index % BARS.size)
                        if (place == index % BARS.size) {
                            setProgressBar(bar, HomeWidget.WHOLE, row.bar.coerceAtLeast(0), false)
                        }
                    }
                }
            }
            // The whole widget opens one page, and a row its own where it has one.
            row.about?.let { setOnClickPendingIntent(R.id.row, open(kind, id, ROW + index, it)) }
        }

    private fun drawSlim(views: RemoteViews, id: Int, card: Card, fit: Fit) {
        val just = QuickAdd.justAdded
        val isWide = fit.width >= WIDE
        views.write(
            R.id.card_title,
            if (just == null) card.title else words.added(if (WidgetCards(context).showsAmounts) just.said else ""),
        )
        drawBig(views, if (card.big.isEmpty()) card.copy(big = card.line) else card)
        views.picture(R.id.card_picture, card.icon, isShown = isWide)
        views.show(R.id.slim_list, isWide)
        views.setContentDescription(R.id.slim_list, words.list)
        views.setOnClickPendingIntent(R.id.slim_list, open(CardKind.SLIM, id, LIST, "list"))
        if (just == null) {
            views.setImageViewResource(R.id.slim_add, R.drawable.ic_add)
            views.setContentDescription(R.id.slim_add, words.add)
            views.setOnClickPendingIntent(
                R.id.slim_add, AddExpense.pending(context, requestOf(id, ADD), AddExpense.QUICK),
            )
        } else {
            views.setImageViewResource(R.id.slim_add, R.drawable.ic_undo)
            views.setContentDescription(R.id.slim_add, words.undo)
            views.setOnClickPendingIntent(R.id.slim_add, undo(id, just.id))
        }
    }

    private fun undo(id: Int, added: String) =
        QuickAddReceiver.pending(context, requestOf(id, UNDO), QuickAddReceiver.ACTION_UNDO, added)

    private fun drawQuick(views: RemoteViews, id: Int, fit: Fit) {
        val just = QuickAdd.justAdded
        val tiles = quick.tiles()
        views.show(R.id.quick_tiles, just == null && tiles.isNotEmpty())
        views.show(R.id.quick_added, just != null || tiles.isEmpty())
        if (just != null) {
            views.setTextViewText(
                R.id.quick_text, words.added(if (WidgetCards(context).showsAmounts) just.said else ""),
            )
            views.setTextViewText(R.id.quick_undo, words.undo)
            views.setOnClickPendingIntent(R.id.quick_undo, undo(id, just.id))
        } else if (tiles.isEmpty()) {
            // The app has not said yet what is used most.
            views.setTextViewText(R.id.quick_text, words.open)
        }
        views.show(R.id.quick_undo, just != null)
        val hasNames = fit.height >= NAMED
        // With more room the tiles stay tiles, and do not become towers.
        val edge = 8 * density
        val above = (6 + (fit.height - 100).coerceAtLeast(0) / 2) * density
        views.setViewPadding(
            android.R.id.background, edge.toInt(), above.toInt(), edge.toInt(), above.toInt(),
        )
        TILES.forEachIndexed { index, tile ->
            val one = tiles.getOrNull(index)
            views.show(tile.root, one != null && (index < 2 || fit.width >= WIDE))
            if (one == null) return@forEachIndexed
            views.setImageViewBitmap(tile.picture, HomeWidget.pictureOf(context, one.icon))
            views.setTextViewText(tile.name, one.label)
            views.show(tile.name, hasNames)
            views.setContentDescription(tile.root, "${words.add}: ${one.label}")
            views.setOnClickPendingIntent(
                tile.root,
                PendingIntent.getActivity(
                    context, requestOf(id, ROW + index),
                    AddExpense.intent(context, AddExpense.QUICK).putExtra(AddExpense.CATEGORY, one.key),
                    HomeWidget.FLAGS,
                ),
            )
        }
        views.setTextViewText(R.id.quick_other_name, words.other)
        views.show(R.id.quick_other_name, hasNames)
        views.setContentDescription(R.id.quick_other, words.add)
        views.setOnClickPendingIntent(
            R.id.quick_other, AddExpense.pending(context, requestOf(id, ADD), AddExpense.QUICK),
        )
    }

    /** Opens the page for it in the app, after the PIN. */
    private fun open(kind: CardKind, id: Int, slot: Int, about: String?): PendingIntent =
        PendingIntent.getActivity(
            context, requestOf(id, slot),
            AddExpense.intent(context, AddExpense.OPEN_CARD)
                .putExtra(AddExpense.CARD, kind.key).putExtra(AddExpense.ABOUT, about),
            HomeWidget.FLAGS,
        )

    internal companion object {
        /** For what is seen by everybody in place of an amount. */
        const val DOTS = "• • • •"

        private const val WIDE = 200
        private const val PICTURED = 140

        /** From this height on there is room for all lines, for a button, and for larger ones. */
        private const val ROOMY = 106
        private const val PRESSED = 120
        private const val LARGE = 158
        private const val LINED = 62
        private const val NAMED = 74

        /** The height of the name, the last line and the edges of a list. */
        private const val AROUND = 58

        /** A bar that is lower than this cannot be seen. */
        private const val LEAST = 90

        // What a tap is on. Each widget has numbers of its own for it.
        private const val OPEN = 0
        private const val TICK = 1
        private const val YES = 2
        private const val NO = 3
        private const val UNDO = 4
        private const val ADD = 5
        private const val LIST = 6
        private const val ROW = 8
        private const val SLOTS = 16

        private fun requestOf(id: Int, slot: Int) = id * SLOTS + slot

        private val BARS = listOf(R.id.row_bar_1, R.id.row_bar_2, R.id.row_bar_3, R.id.row_bar_4)

        private class Tile(val root: Int, val picture: Int, val name: Int)

        private val TILES = listOf(
            Tile(R.id.quick_1, R.id.quick_1_picture, R.id.quick_1_name),
            Tile(R.id.quick_2, R.id.quick_2_picture, R.id.quick_2_name),
            Tile(R.id.quick_3, R.id.quick_3_picture, R.id.quick_3_name),
            Tile(R.id.quick_4, R.id.quick_4_picture, R.id.quick_4_name),
        )

        /** Every way to draw it, the smallest first. */
        fun fitsFor(kind: CardKind, card: Card, hasButtons: Boolean): List<Fit> {
            val row = listOf(100, PICTURED).flatMap { width ->
                listOf(Fit(width, 40, R.layout.card_row), Fit(width, LINED, R.layout.card_row))
            }
            val small = listOf(Fit(100, ROOMY, R.layout.card_small)) +
                (if (hasButtons) listOf(Fit(100, PRESSED, R.layout.card_small)) else emptyList()) +
                Fit(100, LARGE, R.layout.card_large)
            return when (kind.shape) {
                CardKind.Shape.SMALL -> row + small
                CardKind.Shape.WEEK ->
                    row + if (card.week.isEmpty()) small else listOf(Fit(100, ROOMY, R.layout.card_week))
                CardKind.Shape.SLIM -> listOf(Fit(100, 40, R.layout.card_slim), Fit(WIDE, 40, R.layout.card_slim))
                CardKind.Shape.QUICK -> listOf(
                    Fit(100, 40, R.layout.card_quick), Fit(100, NAMED, R.layout.card_quick),
                    Fit(WIDE, 40, R.layout.card_quick), Fit(WIDE, NAMED, R.layout.card_quick),
                    Fit(WIDE, 130, R.layout.card_quick), Fit(WIDE, 180, R.layout.card_quick),
                )
                // Without lines of its own it says as much as a small one.
                CardKind.Shape.LIST -> row + small + (1..card.rows.size.coerceAtMost(4)).map { count ->
                    Fit(
                        WIDE, maxOf(ROOMY, AROUND + count * kind.rowHeight),
                        if (kind == CardKind.WHERE_IT_WENT) R.layout.card_list_plain else R.layout.card_list,
                        rows = count,
                    )
                }.associateBy { it.height }.values
            }
        }

        /** Android takes no more than this. */
        private const val MOST = 16

        /** For a home screen that does not say how large the widget is there. */
        private val USUAL = listOf(100f, 180f, 260f, 340f).flatMap { width ->
            listOf(40f, 110f, 130f, 180f).map { Room(width, it) }
        }

        /** What to draw in each of these [rooms]. */
        fun drawnFor(fits: List<Fit>, rooms: List<Room>): Map<Room, Fit> =
            rooms.filter { it.width > 0 && it.height > 0 }.distinct().take(MOST).ifEmpty { USUAL }
                .associateWith { bestFit(fits, it.width.toInt(), it.height.toInt()) }

        /** The largest that has room, or the smallest of all. */
        fun bestFit(fits: List<Fit>, width: Int, height: Int): Fit =
            fits.filter { it.width <= width && it.height <= height }.maxByOrNull { it.width * it.height }
                ?: fits.first()

        /** "35 days" with a large 35. Without a number it stays large as a whole. */
        fun withSmallWords(text: String): CharSequence {
            if (text.none(Char::isDigit)) return text
            return SpannableString(text).apply {
                for (match in WORDS.findAll(text)) {
                    setSpan(
                        RelativeSizeSpan(SMALLER), match.range.first, match.range.last + 1,
                        Spanned.SPAN_EXCLUSIVE_EXCLUSIVE,
                    )
                }
            }
        }

        private val WORDS = Regex("[^0-9]+")
        private const val SMALLER = 0.5f
    }
}
