package io.github.mvrk33.spendlight

import java.util.TimeZone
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
