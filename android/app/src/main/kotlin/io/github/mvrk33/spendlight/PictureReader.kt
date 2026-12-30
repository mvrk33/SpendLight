package io.github.mvrk33.spendlight

import ai.onnxruntime.OnnxTensor
import ai.onnxruntime.OrtEnvironment
import ai.onnxruntime.OrtSession
import android.content.Context
import android.graphics.Bitmap
import android.graphics.Rect
import java.nio.FloatBuffer
import kotlin.math.abs
import kotlin.math.ceil
import kotlin.math.max
import kotlin.math.min
import kotlin.math.roundToInt

/**
 * Reads the words in a picture, on the phone and without the internet.
 *
 * Two small models of PaddleOCR (PP-OCRv6 tiny, Apache 2.0) do it: one finds the
 * lines, the other reads them. A screenshot has straight lines, so patches of
 * touching pixels are enough to find them, and no library for pictures is needed.
 * It takes about a second, so never on the main thread.
 */
internal class PictureReader(context: Context) : AutoCloseable {
    private val environment = OrtEnvironment.getEnvironment()
    private val finder = session(context, "reader/lines.onnx")
    private val reader = session(context, "reader/words.onnx")

    /** The model brings its letters. The first place is for none, the last for a space. */
    private val letters: List<String> = reader.metadata.customMetadata
        .getValue("character").split('\n').let { listOf("") + it + " " }

    private fun session(context: Context, name: String): OrtSession {
        val model = context.assets.open(name).use { it.readBytes() }
        return OrtSession.SessionOptions().use { options ->
            options.setIntraOpNumThreads(min(4, Runtime.getRuntime().availableProcessors()))
            environment.createSession(model, options)
        }
    }

    /** The lines from top to bottom, and from left to right. */
    fun read(picture: Bitmap): List<String> =
        TextLines.inOrder(find(picture)).mapNotNull { words(picture, it) }

    private fun find(picture: Bitmap): List<Rect> {
        val (width, height) = TextLines.sizeFor(picture.width, picture.height)
        val scaled = Bitmap.createScaledBitmap(picture, width, height, true)
        val shape = longArrayOf(1, 3, height.toLong(), width.toLong())
        val chances = OnnxTensor.createTensor(environment, values(scaled, width), shape).use { input ->
            finder.run(mapOf("x" to input)).use { result ->
                (result[0] as OnnxTensor).floatBuffer.let { all -> FloatArray(all.remaining()).also(all::get) }
            }
        }
        if (scaled !== picture) scaled.recycle()
        return TextLines.boxes(chances, width, height).map { box ->
            Rect(
                (box.left * picture.width / width).toInt().coerceAtLeast(0),
                (box.top * picture.height / height).toInt().coerceAtLeast(0),
                ceil(box.right * picture.width / width).toInt().coerceAtMost(picture.width),
                ceil(box.bottom * picture.height / height).toInt().coerceAtMost(picture.height),
            )
        }.filter { it.width() > 0 && it.height() > 0 }
    }

    private fun words(picture: Bitmap, box: Rect): String? {
        val width = ceil(HEIGHT.toFloat() * box.width() / box.height()).toInt().coerceIn(1, WIDEST)
        val line = Bitmap.createBitmap(picture, box.left, box.top, box.width(), box.height())
        val scaled = Bitmap.createScaledBitmap(line, width, HEIGHT, true)
        // Short ones are filled up, as in what the model has learned from.
        val filled = max(width, SHORTEST)
        val shape = longArrayOf(1, 3, HEIGHT.toLong(), filled.toLong())
        val (scores, size) = OnnxTensor.createTensor(environment, values(scaled, filled), shape).use { input ->
            reader.run(mapOf("x" to input)).use { result ->
                val tensor = result[0] as OnnxTensor
                val all = tensor.floatBuffer
                FloatArray(all.remaining()).also(all::get) to tensor.info.shape[2].toInt()
            }
        }
        if (scaled !== line) scaled.recycle()
        if (line !== picture) line.recycle()
        return TextLines.text(scores, size, letters)
    }

    /** Blue, green and red one after the other, each from -1 to 1, and 0 beside the picture. */
    private fun values(picture: Bitmap, width: Int): FloatBuffer {
        val pixels = IntArray(picture.width * picture.height)
        picture.getPixels(pixels, 0, picture.width, 0, 0, picture.width, picture.height)
        val all = FloatArray(3 * width * picture.height)
        for (channel in 0..2) {
            val start = channel * width * picture.height
            for (y in 0 until picture.height) for (x in 0 until picture.width) {
                val value = pixels[y * picture.width + x] shr (8 * channel) and 0xFF
                all[start + y * width + x] = value / 127.5f - 1
            }
        }
        return FloatBuffer.wrap(all)
    }

    override fun close() {
        finder.close()
        reader.close()
    }

    private companion object {
        const val HEIGHT = 48
        const val SHORTEST = 320

        /** A line is never so long, but a picture of anything can be shared. */
        const val WIDEST = 3200
    }
}

/** What needs no phone: from the chances of the first model to lines, and from those of the second to words. */
internal object TextLines {
    data class Box(val left: Float, val top: Float, val right: Float, val bottom: Float)

    private const val SIDE = 736
    private const val LONGEST = 2400
    private const val CHANCE = 0.3f
    private const val SURE = 0.5f
    private const val MORE = 1.6f

    /** The model needs a multiple of 32, and letters of about the same size. */
    fun sizeFor(width: Int, height: Int): Pair<Int, Int> {
        val scale = min(SIDE.toFloat() / min(width, height), LONGEST.toFloat() / max(width, height))
        fun size(side: Int) = max(32, (side * scale / 32).roundToInt() * 32)
        return size(width) to size(height)
    }

    /** Patches of pixels that touch each other, a little larger than they are. */
    fun boxes(chances: FloatArray, width: Int, height: Int): List<Box> {
        // Each pixel also counts for the one to the right and below, so that letters touch.
        val isText = BooleanArray(width * height)
        for (y in 0 until height) for (x in 0 until width) {
            if (chances[y * width + x] <= CHANCE) continue
            for (dy in 0..1) for (dx in 0..1) {
                if (x + dx < width && y + dy < height) isText[(y + dy) * width + x + dx] = true
            }
        }
        val found = mutableListOf<Box>()
        val stack = IntArray(width * height)
        for (first in isText.indices) {
            if (!isText[first]) continue
            var size = 0
            stack[size++] = first
            isText[first] = false
            var left = width
            var right = -1
            var top = height
            var bottom = -1
            while (size > 0) {
                val at = stack[--size]
                val x = at % width
                val y = at / width
                left = min(left, x); right = max(right, x); top = min(top, y); bottom = max(bottom, y)
                for (ny in max(0, y - 1)..min(height - 1, y + 1)) {
                    for (nx in max(0, x - 1)..min(width - 1, x + 1)) {
                        val next = ny * width + nx
                        if (isText[next]) {
                            isText[next] = false
                            stack[size++] = next
                        }
                    }
                }
            }
            val w = right - left + 1
            val h = bottom - top + 1
            if (w < 4 || h < 4) continue
            var sum = 0f
            for (y in top..bottom) for (x in left..right) sum += chances[y * width + x]
            if (sum / (w * h) < SURE) continue
            // The model marks only the middle of the letters.
            val more = w * h * MORE / (2 * (w + h))
            found += Box(left - more, top - more, right + 1 + more, bottom + 1 + more)
        }
        return found
    }

    fun inOrder(boxes: List<Rect>): List<Rect> = order(boxes, Rect::top, Rect::left)

    /** What is almost as high as the one before it stands beside it. */
    fun <T> order(all: List<T>, top: (T) -> Int, left: (T) -> Int): List<T> {
        val sorted = all.sortedWith(compareBy(top, left)).toMutableList()
        for (i in 0 until sorted.size - 1) {
            var j = i
            while (j >= 0 && abs(top(sorted[j + 1]) - top(sorted[j])) < 10 &&
                left(sorted[j + 1]) < left(sorted[j])
            ) {
                sorted[j] = sorted[j + 1].also { sorted[j + 1] = sorted[j] }
                j--
            }
        }
        return sorted
    }

    /**
     * The best letter for each step. The same one twice in a row is one letter, and none
     * is between two that are the same. Null if it is not sure.
     */
    fun text(scores: FloatArray, size: Int, letters: List<String>): String? {
        val text = StringBuilder()
        var before = 0
        var sum = 0f
        var count = 0
        for (step in 0 until scores.size / size) {
            var best = 0
            for (i in 1 until size) if (scores[step * size + i] > scores[step * size + best]) best = i
            if (best != 0 && best != before) {
                text.append(letters.getOrElse(best) { "" })
                sum += scores[step * size + best]
                count++
            }
            before = best
        }
        return text.toString().trim().takeIf { it.isNotEmpty() && sum / count > SURE }
    }
}
