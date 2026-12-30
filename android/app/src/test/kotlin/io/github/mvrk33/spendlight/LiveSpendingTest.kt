package io.github.mvrk33.spendlight

import java.util.TimeZone
import org.json.JSONArray
import org.json.JSONObject
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test

/** What the live notification says and when it ends, as far as it needs no phone. */
class LiveSpendingTest {
    private val home = TimeZone.getDefault()

    @Before
    fun inIndia() = TimeZone.setDefault(TimeZone.getTimeZone("Asia/Kolkata"))

    @After
    fun backHome() = TimeZone.setDefault(home)

    private fun json(change: JSONObject.() -> Unit = {}) = JSONObject(
        """{"id":7,"until":"2027-04-12","title":"Goa trip, today",
          "text":"₹1,250 of ₹3,000 spent","short":"₹1,250","done":416,"lock":false,
          "channel":"Spending in view","add":"Add expense","end":"End"}""",
    ).apply(change)

    private val note = LiveNote.from(json())!!

    /** 2027-04-13 00:00 in India. */
    private val midnight = 1_807_554_600_000L

    @Test
    fun itSaysWhatTheAppPrepared() {
        assertEquals("Goa trip, today", note.title)
        assertEquals("₹1,250", note.short)
        assertEquals(416, note.done)
        assertFalse(note.isOnLockScreen)
        assertTrue(LiveNote.from(json { put("lock", true) })!!.isOnLockScreen)
    }

    @Test
    fun withoutALimitThereIsNoBar() {
        assertNull(LiveNote.from(json { put("done", JSONObject.NULL) })!!.done)
        assertNull(LiveNote.from(json { remove("done") })!!.done)
        assertEquals(1000, LiveNote.from(json { put("done", 4000) })!!.done)
        assertEquals(0, LiveNote.from(json { put("done", -3) })!!.done)
    }

    @Test
    fun anAmountIsNeverCutInTheCapsule() {
        assertEquals("₹12,500", LiveNote.from(json { put("short", "₹12,500") })!!.short)
        assertEquals("", LiveNote.from(json { put("short", "₹1,25,000") })!!.short)
    }

    @Test
    fun itSaysWhenSomethingFromTheWidgetIsNotCounted() {
        val shopping = LiveNote.from(json { put("waiting", "₹1,250 spent, without the new ones") })!!
        assertEquals("₹1,250 spent, without the new ones", shopping.textFor(isWaiting = true))
        assertEquals("₹1,250+", shopping.shortFor(isWaiting = true))
        assertEquals(shopping.text, shopping.textFor(isWaiting = false))
        assertEquals("₹1,250", shopping.shortFor(isWaiting = false))
        // No room for the plus.
        assertEquals("₹12,500", shopping.copy(short = "₹12,500").shortFor(isWaiting = true))
        // For a trip those do not count anyway.
        assertEquals(note.text, note.textFor(isWaiting = true))
        assertEquals(note.short, note.shortFor(isWaiting = true))
    }

    /** As the app writes it since there is a card. */
    private fun card(change: JSONObject.() -> Unit = {}) = json {
        put("waiting", "₹1,250 of ₹3,000 spent, without the new ones")
        put("sum", "₹1,250").put("measure", "of ₹3,000").put("rest", "₹1,750 left")
        put("waitingRest", "Without the new ones").put("limit", JSONObject.NULL)
        put("picture", "plane").put("colour", 0x0F7A55).put("overColour", 0xC23A12)
        put("latest", JSONArray().put(row("Taxi", "₹300")).put(row("Lunch", "₹950")))
        put("next", row("Next: Hotel", "₹4,000"))
        change()
    }.let { LiveNote.from(it)!! }

    private fun row(name: String, amount: String) =
        JSONObject().put("name", name).put("amount", amount).put("picture", "bus")

    @Test
    fun oneThatWasWrittenBeforeTheCardStillShowsAllItSaid() {
        assertEquals(LiveNote.BLUE, note.shownColour)
        assertEquals("wallet", note.picture)
        assertTrue(note.latest.isEmpty())
        val face = LiveFace.of(note, isWaiting = false)
        assertEquals("Goa trip, today", face.big)
        assertEquals("₹1,250 of ₹3,000 spent", face.title)
        assertEquals(416, face.done)
        assertTrue(face.isPlain)
    }

    @Test
    fun theCardSaysWhatIsLeft() {
        val face = LiveFace.of(card(), isWaiting = false)
        assertEquals("₹1,250", face.big)
        assertEquals("₹1,750 left · Goa trip, today", face.line)
        assertEquals("Goa trip, today. ₹1,250 of ₹3,000 spent. ₹1,750 left", face.spoken)
        assertEquals(0xFF0F7A55.toInt(), card().shownColour)
    }

    @Test
    fun itDoesNotSayWhatIsLeftBeforeAllIsCounted() {
        val face = LiveFace.of(card(), isWaiting = true)
        assertEquals("Without the new ones · Goa trip, today", face.line)
        // A bar without words would look right.
        assertNull(face.done)
        assertEquals("Goa trip, today. ₹1,250 of ₹3,000 spent, without the new ones", face.spoken)
        val words = LivePromoted.of(card(), face)
        // Android cuts what is too long, so the warning comes first in its line.
        assertEquals("₹1,250 of ₹3,000 spent", words.title)
        assertTrue(words.text.startsWith("Without the new ones · "))
        assertFalse(words.text.contains("left"))
        assertTrue(words.parts.isEmpty())
    }

    @Test
    fun hiddenAmountsAreNowhere() {
        val hidden = card {
            put("text", "Amounts are hidden").put("short", "").put("done", JSONObject.NULL)
            for (name in listOf("sum", "measure", "rest", "waiting", "waitingRest")) put(name, "")
            put("latest", JSONArray()).put("next", JSONObject.NULL)
        }
        val face = LiveFace.of(hidden, isWaiting = true)
        assertFalse("$face ${LivePromoted.of(hidden, face)}".contains("₹"))
        assertEquals("Goa trip, today", face.big)
        assertNull(face.done)
    }

    @Test
    fun androidSixteenGetsTheSameInItsOwnFrame() {
        val quiet = card { put("latest", JSONArray()) }
        val within = LivePromoted.of(quiet, LiveFace.of(quiet, false))
        assertEquals("₹1,250 of ₹3,000 spent", within.title)
        assertEquals("₹1,750 left · Goa trip, today · Next: Hotel ₹4,000", within.text)
        assertEquals(listOf(1000 to 0xFF0F7A55.toInt()), within.parts)

        // More than was planned: the bar says from where on.
        val over = card { put("latest", JSONArray()).put("limit", 857).put("done", 1000).put("rest", "over by ₹500") }
        assertEquals(0xFFC23A12.toInt(), over.shownColour)
        assertEquals(
            listOf(857 to 0xFF0F7A55.toInt(), 143 to 0xFFC23A12.toInt()),
            LivePromoted.of(over, LiveFace.of(over, false)).parts,
        )
        val free = card { put("latest", JSONArray()).put("done", JSONObject.NULL) }
        assertTrue(LivePromoted.of(free, LiveFace.of(free, false)).parts.isEmpty())
    }

    /** They are kept in the file for this, so they have to be seen. */
    @Test
    fun androidSixteenShowsTheLastExpensesInPlaceOfTheBar() {
        val words = LivePromoted.of(card(), LiveFace.of(card(), false))
        assertTrue(words.parts.isEmpty())
        assertEquals("${words.text}\nTaxi ₹300\nLunch ₹950", words.long)
        assertTrue(words.text.startsWith("₹1,750 left"))
    }

    @Test
    fun aDamagedOneCountsAsNone() {
        assertNull(LiveNote.from(JSONObject("{}")))
        assertNull(LiveNote.from(json { remove("title") }))
        assertNull(LiveNote.from(json { put("until", "soon") }))
    }

    @Test
    fun itEndsWithItsLastDay() {
        assertEquals(midnight, note.end())
        assertFalse(note.isOver(midnight - 1))
        assertTrue(note.isOver(midnight))
        // Further west the same day ends later.
        TimeZone.setDefault(TimeZone.getTimeZone("Europe/London"))
        assertFalse(note.isOver(midnight))
    }

    @Test
    fun oneThatWasSwipedAwayNeverComesBack() {
        fun step(now: Long = midnight - 1, isShown: Boolean, isSameSession: Boolean) =
            LiveStep.of(note, now, isShown, isSameSession)
        assertEquals(LiveStep.SHOW, step(isShown = true, isSameSession = true))
        assertEquals(LiveStep.END, step(isShown = false, isSameSession = true))
        // The phone has started again, or the app was updated.
        assertEquals(LiveStep.SHOW, step(isShown = false, isSameSession = false))
        assertEquals(LiveStep.END, step(midnight, isShown = true, isSameSession = true))
        assertEquals(LiveStep.END, step(midnight, isShown = false, isSameSession = false))
    }
}
