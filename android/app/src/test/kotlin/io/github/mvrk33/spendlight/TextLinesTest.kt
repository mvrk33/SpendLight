package io.github.mvrk33.spendlight

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class TextLinesTest {
    @Test
    fun `the size is a multiple of 32, and never too large`() {
        assertEquals(736 to 1632, TextLines.sizeFor(1080, 2400))
        assertEquals(736 to 864, TextLines.sizeFor(1220, 1458))
        // A long picture, such as a whole page.
        val (width, height) = TextLines.sizeFor(1080, 12000)
        assertEquals(2400, height)
        assertEquals(0, width % 32)
        assertTrue(width >= 32)
    }

    @Test
    fun `patches become boxes, and small or faint ones do not`() {
        val chances = FloatArray(100 * 60)
        fun fill(x: IntRange, y: IntRange, chance: Float) {
            for (b in y) for (a in x) chances[b * 100 + a] = chance
        }
        fill(10..49, 10..19, 0.9f)
        fill(60..61, 10..11, 0.9f)
        fill(60..89, 40..49, 0.4f)
        val box = TextLines.boxes(chances, 100, 60).single()
        assertTrue(box.left < 10 && box.right > 50 && box.top < 10 && box.bottom > 20)
    }

    @Test
    fun `what is beside each other is read from the left`() {
        val all = listOf(4 to 90, 0 to 200, 60 to 0, 6 to 10)
        assertEquals(
            listOf(6 to 10, 4 to 90, 0 to 200, 60 to 0),
            TextLines.order(all, { it.first }, { it.second }),
        )
    }

    @Test
    fun `letters that go on are one, and two need a gap`() {
        val letters = listOf("", "a", "b", " ")
        fun scores(vararg best: Int) = FloatArray(best.size * 4).also { all ->
            best.forEachIndexed { step, i -> all[step * 4 + i] = 0.9f }
        }
        assertEquals("ab", TextLines.text(scores(1, 1, 0, 2, 2), 4, letters))
        assertEquals("aa b", TextLines.text(scores(1, 0, 1, 3, 2), 4, letters))
        assertNull(TextLines.text(scores(0, 0), 4, letters))
    }
}
