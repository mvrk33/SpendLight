package io.github.mvrk33.spendlight

import android.app.PendingIntent
import android.content.Context
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.RectF
import android.graphics.Typeface
import android.os.Build
import android.text.Layout
import android.text.StaticLayout
import android.text.TextPaint
import android.util.TypedValue
import android.view.View
import android.widget.RemoteViews

/** How much room words take, in dp. */
internal data class LiveSize(val width: Float, val height: Float)

/**
 * How large the words on a card can be. Android cuts off whatever is too high, and
 * an amount that is cut would be another amount. The letters of the south of India
 * are higher and their words longer, so everything is measured.
 */
internal class LiveFit(
    private val fontScale: Float,
    private val measure: (text: String, size: Float, isBold: Boolean) -> LiveSize,
) {
    data class Folded(
        val sum: Float,
        val measure: Float,
        /** Of the line below the sum. */
        val line: Float,
        val hasMeasure: Boolean,
        val hasBar: Boolean,
    )

    /** The sum, one line below it, and then the bar across all of the width. */
    fun folded(face: LiveFace, width: Float, height: Float, isFramed: Boolean): Folded {
        val top = fontScale.coerceIn(0.85f, 1.5f)
        fun at(scale: Float, hasBar: Boolean, hasMeasure: Boolean = true): Folded {
            val words = (if (isFramed) 12.5f else 14f) * scale
            return Folded(
                sum = (if (isFramed) 20f else 24f) * scale,
                measure = words,
                // The name behind it may be cut, but not what is left.
                line = one(face.rest, words, false, width),
                hasMeasure = hasMeasure && face.measure.isNotEmpty(),
                hasBar = hasBar,
            )
        }
        fun fits(one: Folded): Boolean {
            val sum = measure(face.big, one.sum, true)
            val beside = if (one.hasMeasure) measure(face.measure, one.measure, false) else NOTHING
            val line = measure(face.line, one.line, false)
            val used = if (face.isPlain) 0f else sum.width + if (one.hasMeasure) GAP + beside.width else 0f
            return used * SPARE <= width &&
                maxOf(sum.height, beside.height) + line.height + (if (one.hasBar) BAR else 0f) <= height
        }
        if (face.done != null) {
            // Words that are a little smaller are better than no bar. Much smaller ones are not.
            for (step in 0..3) at(top * (1 - step * STEP), true).let { if (fits(it)) return it }
        }
        var scale = top
        while (scale >= LEAST) {
            at(scale, false).let { if (fits(it)) return it }
            scale -= STEP
        }
        // The amount alone, as large as it can be.
        scale = top
        while (scale > LEAST_ALONE) {
            at(scale, false, hasMeasure = false).let { if (fits(it)) return it }
            scale -= STEP
        }
        return at(LEAST_ALONE, false, hasMeasure = false)
    }

    data class Opened(
        val title: Float,
        val sum: Float,
        val measure: Float,
        val rest: Float,
        val row: Float,
        val hasPicture: Boolean,
        /** How many of the last expenses there is room for, besides the next cost. */
        val latest: Int,
        val hasNext: Boolean,
    )

    fun opened(face: LiveFace, width: Float, height: Float): Opened {
        val scale = fontScale.coerceIn(0.85f, 1.6f)
        val hasPicture = fontScale <= 1.4f
        val inside = width - 2 * SIDE
        val beside = if (hasPicture) inside - PICTURE - 10 else inside
        val sum = one(face.big, (if (face.isPlain) 20f else 30f) * minOf(scale, 1.3f), true,
            if (face.isPlain) Float.MAX_VALUE else beside)
        val words = one(face.measure, 14f * scale, false, beside)
        val rest = one(face.rest, 13f * scale, false, if (face.done == null) inside else inside * MOST_REST)
        val title = 13.5f * scale
        val row = 13.5f * scale
        val texts = measure(face.title, title, false).height + measure(face.big, sum, true).height +
            measure(face.measure, words, false).height
        val top = 2 * PADDING + maxOf(texts, if (hasPicture) PICTURE else 0f) +
            maxOf(measure(face.rest, rest, false).height, if (face.done == null) 0f else 5f)
        val all = face.latest + listOfNotNull(face.next)
        val high = maxOf(22f, all.maxOfOrNull { measure(it.name + it.amount, row, true).height } ?: 0f)
        val most = ((height - top - 2 * ROWS_PADDING) / high).toInt().coerceAtLeast(0)
        val hasNext = face.next != null && most > 0
        val latest = minOf(face.latest.size, most - if (hasNext) 1 else 0)
        return Opened(title, sum, words, rest, row, hasPicture, latest, hasNext)
    }

    /** Both buttons, side by side. */
    fun buttons(add: String, end: String, width: Float): Float {
        val size = 14f * fontScale.coerceIn(0.85f, 1.3f)
        val used = measure(add, size, true).width + measure(end, size, true).width
        // Their own edges, and what is around them.
        val room = width - 4 * 14 - 2 * 12 - 8
        return if (used * SPARE <= room) size else maxOf(9f, size * room / (used * SPARE))
    }

    private fun one(text: String, size: Float, isBold: Boolean, width: Float): Float {
        if (text.isEmpty()) return size
        val used = measure(text, size, isBold).width * SPARE
        return if (used <= width) size else size * width / used
    }

    companion object {
        const val SIDE = 16f
        private const val PADDING = 8f
        private const val ROWS_PADDING = 4f
        private const val PICTURE = 68f
        private const val GAP = 6f

        /** With the space above it. */
        private const val BAR = 7f
        private const val STEP = 0.05f
        private const val LEAST = 0.7f
        private const val LEAST_ALONE = 0.4f

        /** On the opened card the rest of the line is for the bar. */
        private const val MOST_REST = 0.62f

        /** Some phones have wider letters of their own. */
        private const val SPARE = 1.05f
        private val NOTHING = LiveSize(0f, 0f)
    }
}

/** What stands where on the card at this moment. */
internal data class LiveFace(
    val title: String,
    /** The sum, or without one the title. */
    val big: String,
    val measure: String,
    /** What is left, or that this is not known yet. */
    val rest: String,
    val done: Int?,
    val latest: List<LiveRow>,
    val next: LiveRow?,
    /** There is no amount to show. */
    val isPlain: Boolean,
    /** All of it for a screen reader, in words that belong together. */
    val spoken: String,
) {
    /** Below the sum. What is left comes first, because a long name is cut. */
    val line: String get() = if (rest.isEmpty()) title else "$rest · $title"

    companion object {
        fun of(note: LiveNote, isWaiting: Boolean): LiveFace {
            val text = note.textFor(isWaiting)
            // Hidden, or written by a version that did not know this card.
            if (note.sum.isEmpty()) {
                return LiveFace(
                    title = text, big = note.title, measure = "", rest = "", done = note.done,
                    latest = emptyList(), next = null, isPlain = true, spoken = "${note.title}. $text",
                )
            }
            // What is left is not known until the new ones are counted. That is said in
            // its place, where it is never cut, and a bar would only look right.
            val isLate = isWaiting && note.waiting.isNotEmpty()
            return LiveFace(
                title = note.title,
                big = note.sum,
                measure = note.measure,
                rest = if (isLate) note.waitingRest.ifEmpty { note.waiting } else note.rest,
                done = if (isLate) null else note.done,
                latest = note.latest,
                next = note.next,
                isPlain = false,
                spoken = listOf(note.title, text, if (isLate) "" else note.rest)
                    .filter { it.isNotEmpty() }.joinToString(". "),
            )
        }
    }
}

/** The pictures of one notification, none larger than it is drawn. */
internal class LivePictures(private val context: Context) {
    private val density = context.resources.displayMetrics.density

    /** Null for one that is not there. They are those of the app. */
    fun named(name: String, size: Float): Bitmap? {
        if (!NAME.matches(name)) return null
        return try {
            val whole = context.assets.open("flutter_assets/assets/icons3d/$name.webp")
                .use(BitmapFactory::decodeStream)
            val side = minOf((size * density).toInt(), whole.width)
            Bitmap.createScaledBitmap(whole, side, side, true)
        } catch (_: Exception) {
            null
        }
    }

    /** For Android 16: on a light tile of its colour. */
    fun tile(name: String, colour: Int): Bitmap = drawn(48f) { canvas, side, paint ->
        fun light(part: Int) = 255 - (255 - part) * 18 / 100
        canvas.drawColor(Color.rgb(light(Color.red(colour)), light(Color.green(colour)), light(Color.blue(colour))))
        put(canvas, paint, name, side, 0.74f)
    }

    /** For Android 16: on a white circle, which goes along the bar. */
    fun tracker(name: String, colour: Int): Bitmap = drawn(24f) { canvas, side, paint ->
        paint.color = colour
        canvas.drawCircle(side / 2, side / 2, side / 2, paint)
        paint.color = Color.WHITE
        canvas.drawCircle(side / 2, side / 2, side / 2 - 1.5f * density, paint)
        put(canvas, paint, name, side, 0.66f)
    }

    private fun drawn(size: Float, draw: (Canvas, Float, Paint) -> Unit): Bitmap {
        val side = (size * density).toInt().coerceAtLeast(1)
        val bitmap = Bitmap.createBitmap(side, side, Bitmap.Config.ARGB_8888)
        draw(Canvas(bitmap), side.toFloat(), Paint(Paint.ANTI_ALIAS_FLAG or Paint.FILTER_BITMAP_FLAG))
        return bitmap
    }

    private fun put(canvas: Canvas, paint: Paint, name: String, side: Float, part: Float) {
        val picture = named(name, side * part / density) ?: return
        val edge = side * (1 - part) / 2
        canvas.drawBitmap(picture, null, RectF(edge, edge, side - edge, side - edge), paint)
    }

    private companion object {
        val NAME = Regex("^[A-Za-z0-9-]+$")
    }
}

/**
 * The coloured card of what is kept in view, for all that Android 16 does not draw
 * itself. Up to Android 11 it fills the whole notification. From Android 12 on every
 * such card gets a frame in the colour of the phone, with the sign of the app and with
 * buttons that Android draws. Only calls, media and services may colour that.
 */
internal class LiveCard(private val context: Context, private val note: LiveNote, private val face: LiveFace) {
    private val configuration = context.resources.configuration
    private val density = context.resources.displayMetrics.density
    private val pictures = LivePictures(context)
    private val fit = LiveFit(configuration.fontScale, ::measured)

    /** On a wide screen notifications are not as wide, so this is the least. */
    private val screen = minOf(configuration.screenWidthDp, configuration.smallestScreenWidthDp, 400).toFloat()

    fun folded(): RemoteViews = RemoteViews(context.packageName, R.layout.live_folded).apply {
        val width = if (isFramed) screen - 144 - 62 else screen - 24 - 88
        val sizes = fit.folded(face, width, if (isFramed) 47f else 62f, isFramed)
        ground()
        picture(R.id.live_picture, note.picture, 44f)
        words(R.id.live_sum, face.big, sizes.sum)
        words(R.id.live_measure, if (sizes.hasMeasure) face.measure else "", sizes.measure)
        words(R.id.live_title, face.line, sizes.line)
        bar(sizes.hasBar)
        setContentDescription(R.id.live_card, face.spoken)
    }

    /** With buttons of its own unless Android draws them. */
    fun opened(add: PendingIntent, end: PendingIntent): RemoteViews =
        RemoteViews(context.packageName, R.layout.live_opened).apply {
            val width = if (isFramed) screen - 104 else screen - 24
            val sizes = fit.opened(face, width, if (isFramed) 228f else 252f - 52f)
            val deep = deep(note.shownColour)
            ground()
            picture(R.id.live_picture, if (sizes.hasPicture) note.picture else "", 68f)
            // Without an amount the name is what is large.
            words(R.id.live_title, if (face.isPlain) "" else face.title, sizes.title)
            words(R.id.live_sum, face.big, sizes.sum)
            words(R.id.live_measure, if (face.isPlain) face.title else face.measure, sizes.measure)
            bar(face.done != null)
            words(R.id.live_rest, face.rest, sizes.rest)
            setContentDescription(R.id.live_top, face.spoken)

            val rows = face.latest.take(sizes.latest) + listOfNotNull(face.next.takeIf { sizes.hasNext })
            // Android may put this into a card that is there already.
            removeAllViews(R.id.live_rows)
            for (row in rows) addView(R.id.live_rows, row(row, sizes.row))
            visible(R.id.live_rows, rows.isNotEmpty())
            setInt(R.id.live_rows, BACKGROUND, deep)

            visible(R.id.live_buttons, !isFramed)
            if (isFramed) return@apply
            setInt(R.id.live_buttons, BACKGROUND, deep)
            val size = fit.buttons(note.add, note.end, width)
            words(R.id.live_add, note.add, size)
            words(R.id.live_end, note.end, size)
            setOnClickPendingIntent(R.id.live_add, add)
            setOnClickPendingIntent(R.id.live_end, end)
        }

    private fun row(row: LiveRow, size: Float) =
        RemoteViews(context.packageName, R.layout.live_row).apply {
            picture(R.id.live_row_picture, row.picture, 18f)
            words(R.id.live_row_name, row.name, size)
            words(R.id.live_row_amount, row.amount, size)
        }

    private fun RemoteViews.ground() = setInt(R.id.live_ground, BACKGROUND, note.shownColour)

    private fun RemoteViews.bar(isShown: Boolean) {
        visible(R.id.live_bar, isShown)
        if (isShown) setProgressBar(R.id.live_bar, LiveNote.WHOLE, face.done ?: 0, false)
    }

    private fun RemoteViews.picture(id: Int, name: String, size: Float) {
        val bitmap = pictures.named(name, size)
        visible(id, bitmap != null)
        if (bitmap != null) setImageViewBitmap(id, bitmap)
    }

    private fun RemoteViews.words(id: Int, text: String, size: Float) {
        visible(id, text.isNotEmpty())
        setTextViewText(id, text)
        setTextViewTextSize(id, TypedValue.COMPLEX_UNIT_DIP, size)
    }

    private fun RemoteViews.visible(id: Int, isShown: Boolean) =
        setViewVisibility(id, if (isShown) View.VISIBLE else View.GONE)

    private fun measured(text: String, size: Float, isBold: Boolean): LiveSize {
        if (text.isEmpty()) return LiveSize(0f, 0f)
        val paint = TextPaint(Paint.ANTI_ALIAS_FLAG).apply {
            textSize = size * density
            typeface = if (isBold) Typeface.DEFAULT_BOLD else Typeface.DEFAULT
        }
        val width = Layout.getDesiredWidth(text, paint)
        val layout = StaticLayout.Builder.obtain(text, 0, text.length, paint, width.toInt() + 2)
            .setIncludePad(false)
            .apply {
                // As a text on the screen does it.
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) setUseLineSpacingFromFallbacks(true)
            }
            .build()
        return LiveSize(width / density, layout.height / density)
    }

    companion object {
        private const val BACKGROUND = "setBackgroundColor"

        /** Whether Android draws a frame around the card, and the buttons. */
        val isFramed = Build.VERSION.SDK_INT >= Build.VERSION_CODES.S

        /** Behind the last expenses. */
        fun deep(colour: Int): Int {
            fun part(shift: Int) = (colour shr shift and 0xFF) * 73 / 100 shl shift
            return 0xFF000000.toInt() or part(16) or part(8) or part(0)
        }
    }
}
