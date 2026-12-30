package io.github.mvrk33.spendlight

import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Paint
import android.graphics.Typeface
import androidx.test.platform.app.InstrumentationRegistry
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

/** With a receipt that is drawn here. All names and numbers are made up. */
class PictureReaderTest {
    private val context = InstrumentationRegistry.getInstrumentation().targetContext

    private fun receipt(ground: Int, ink: Int): Bitmap =
        Bitmap.createBitmap(1080, 1500, Bitmap.Config.ARGB_8888).also { picture ->
            val canvas = Canvas(picture)
            canvas.drawColor(ground)
            fun write(text: String, x: Float, y: Float, size: Float, isBold: Boolean = false) =
                canvas.drawText(text, x, y, Paint(Paint.ANTI_ALIAS_FLAG).apply {
                    color = ink
                    textSize = size
                    typeface = if (isBold) Typeface.DEFAULT_BOLD else Typeface.DEFAULT
                })
            write("Transaction Successful", 200f, 90f, 48f)
            write("07:10 pm on 27 Dec 2026", 200f, 150f, 36f)
            write("Paid to", 70f, 300f, 42f, true)
            write("SRI BALAJI STORES", 230f, 420f, 46f)
            write("₹1,840", 860f, 420f, 46f, true)
            write("abc1234567@examplebank", 230f, 490f, 40f)
            write("Debited from", 70f, 700f, 36f)
            write("₹1,840", 860f, 800f, 46f)
            write("UTR: 123456789012", 230f, 900f, 42f)
        }

    @Test
    fun readsDarkAndLightReceipts() = PictureReader(context).use { reader ->
        for ((ground, ink) in listOf(0xFF0A0A0A.toInt() to -1, -1 to 0xFF202020.toInt())) {
            val picture = receipt(ground, ink)
            val start = System.nanoTime()
            val lines = reader.read(picture)
            android.util.Log.i("PictureReader", "${(System.nanoTime() - start) / 1_000_000} ms: $lines")
            assertEquals(
                listOf(
                    "Transaction Successful", "07:10 pm on 27 Dec 2026", "Paid to", "SRI BALAJI STORES",
                    "₹1,840", "abc1234567@examplebank", "Debited from", "₹1,840", "UTR:123456789012",
                ),
                lines.map { it.replace("UTR: ", "UTR:") },
            )
        }
    }

    @Test
    fun findsNothingInAnEmptyPicture() = PictureReader(context).use { reader ->
        val empty = Bitmap.createBitmap(300, 200, Bitmap.Config.ARGB_8888)
        assertTrue(reader.read(empty).isEmpty())
    }
}
