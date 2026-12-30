package io.github.mvrk33.spendlight

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

/** How the words of the card share its room, with letters of a known size. */
class LiveCardTest {
    private val taxi = LiveRow("Taxi", "₹300", "bus")

    private fun face(
        sum: String = "₹1,250", measure: String = "of ₹3,000", rest: String = "₹1,750 left",
        done: Int? = 416, latest: List<LiveRow> = listOf(taxi, taxi, taxi), next: LiveRow? = taxi,
    ) = LiveFace("Goa trip, today", sum, measure, rest, done, latest, next, isPlain = false, spoken = "")

    /** [height] is that of a line, for letters of size 1. */
    private fun sizes(height: Float) = { text: String, size: Float, isBold: Boolean ->
        LiveSize(text.length * size * (if (isBold) 0.6f else 0.53f), if (text.isEmpty()) 0f else size * height)
    }

    private fun fit(fontScale: Float = 1f, height: Float = 1.18f) = LiveFit(fontScale, sizes(height))

    @Test
    fun atTheUsualSizeAllOfItIsOnTheFoldedCard() {
        for (isFramed in listOf(false, true)) {
            val found = fit().folded(face(), if (isFramed) 154f else 248f, if (isFramed) 47f else 62f, isFramed)
            assertTrue(found.hasBar)
            assertTrue(found.hasMeasure)
        }
    }

    @Test
    fun nothingIsHigherOrWiderThanTheCard() {
        for (scale in listOf(0.85f, 1f, 1.3f, 1.5f, 2f)) for (height in listOf(1.18f, 1.45f, 1.7f)) {
            for (sum in listOf("₹0", "₹1,250", "₹12,34,56,789.50")) for (isFramed in listOf(false, true)) {
                val face = face(sum = sum, measure = "of ₹23,45,67,890")
                val width = if (isFramed) 154f else 248f
                val room = if (isFramed) 47f else 62f
                val found = fit(scale, height).folded(face, width, room, isFramed)
                val measure = sizes(height)
                val first = measure(sum, found.sum, true)
                val beside = if (found.hasMeasure) measure(face.measure, found.measure, false).width + 6 else 0f
                assertTrue("$sum $scale $height", first.width + beside <= width)
                assertTrue(measure(face.rest, found.line, false).width <= width)
                val bar = if (found.hasBar) 7f else 0f
                assertTrue(first.height + measure("a", found.line, false).height + bar <= room)
            }
        }
    }

    @Test
    fun largerWordsTakeThePlaceOfTheBar() {
        val found = fit(1.5f).folded(face(), 154f, 47f, isFramed = true)
        assertFalse(found.hasBar)
        assertTrue(found.line > 12.5f)
    }

    @Test
    fun wordsThatAreALittleLargerKeepTheBar() {
        for (scale in listOf(1f, 1.1f, 1.15f)) for (width in listOf(154f, 205f)) {
            val found = fit(scale).folded(face(), width, 47f, isFramed = true)
            assertTrue("$scale $width", found.hasBar && found.hasMeasure)
            // Larger than the words of any other notification.
            assertTrue("$scale $width ${found.sum}", found.sum >= 17.9f)
        }
        assertEquals(20f, fit().folded(face(), 154f, 47f, isFramed = true).sum, 0.01f)
    }

    /** Without its end, "without the new ones" can say the opposite. */
    @Test
    fun thatSomethingIsNotCountedIsNeverCut() {
        for (warning in listOf("Without the new ones", "പുതിയ ചെലവുകൾ കൂടാതെ, പുതിയ ചെലവുകൾ കൂടാതെ")) {
            val late = face(rest = warning, done = null)
            for (scale in listOf(1f, 1.3f, 2f)) for (height in listOf(1.18f, 1.6f)) {
                val folded = fit(scale, height).folded(late, 154f, 47f, isFramed = true)
                assertFalse(folded.hasBar)
                assertTrue(late.line.startsWith(warning))
                assertTrue(sizes(height)(warning, folded.line, false).width <= 154)
                val opened = fit(scale, height).opened(late, 256f, 228f)
                assertTrue(sizes(height)(warning, opened.rest, false).width <= 256 - 32)
            }
        }
        assertEquals(12.5f, fit().folded(face(rest = "Without the new ones", done = null), 154f, 47f, true).line, 0.01f)
    }

    @Test
    fun aLongNameIsCutAndNotTiny() {
        val plain = LiveFace.of(
            LiveNote(
                1, "2027-04-12", "The wedding of my cousin in Thiruvananthapuram, today",
                "Amounts are hidden", "", null, false, "", "", "",
            ),
            isWaiting = false,
        )
        assertEquals(20f, fit().folded(plain, 154f, 47f, true).sum, 0.01f)
        assertEquals(20f, fit().opened(plain, 256f, 228f).sum, 0.01f)
    }

    @Test
    fun withoutABudgetThereIsNoBar() {
        assertFalse(fit().folded(face(done = null, rest = ""), 248f, 62f, false).hasBar)
    }

    @Test
    fun theOpenedCardNamesAsManyAsItHasRoomFor() {
        for (height in listOf(200f, 228f)) {
            val usual = fit().opened(face(), 256f, height)
            assertEquals(3, usual.latest)
            assertTrue(usual.hasNext && usual.hasPicture)
        }
        val large = fit(1.6f, 1.6f).opened(face(), 256f, 200f)
        assertTrue(large.latest < 3)
        assertFalse(large.hasPicture)
        assertEquals(0, fit().opened(face(latest = emptyList(), next = null), 256f, 200f).latest)
    }

    @Test
    fun aLargeSumOnTheOpenedCardIsSmallerAndNotCut() {
        val sum = "₹12,34,56,789.50"
        val found = fit(2f).opened(face(sum = sum), 256f, 228f)
        assertTrue(sizes(1.18f)(sum, found.sum, true).width <= 256 - 32)
    }

    @Test
    fun bothButtonsKeepTheirWords() {
        val size = fit(1.3f).buttons("ചെലവ് ചേർക്കുക", "അവസാനിപ്പിക്കുക", 336f)
        val used = sizes(1.7f)("ചെലവ് ചേർക്കുകഅവസാനിപ്പിക്കുക", size, true).width
        assertTrue(used <= 336 - 88)
        assertEquals(14f, fit().buttons("Add expense", "End", 336f), 0.01f)
    }

    @Test
    fun theLowerPartIsDarker() {
        assertEquals(0xFF000000.toInt(), LiveCard.deep(0xFF000000.toInt()))
        assertEquals(0xFFBABABA.toInt(), LiveCard.deep(0xFFFFFFFF.toInt()))
        assertEquals(0xFF0A593E.toInt(), LiveCard.deep(0xFF0F7A55.toInt()))
    }
}
