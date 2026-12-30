package io.github.mvrk33.spendlight

import java.io.File
import java.util.TimeZone
import java.util.UUID
import javax.crypto.SecretKey
import javax.crypto.spec.SecretKeySpec
import org.json.JSONObject
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Rule
import org.junit.Test
import org.junit.rules.TemporaryFolder

/** What the smaller widgets say on each day, and that a tap counts once. */
class CardPlanTest {
    @get:Rule val folder = TemporaryFolder()

    private val bill = "11111111-1111-4111-8111-111111111111"
    private val ravi = "22222222-2222-4222-8222-222222222222"

    private fun plan() = JSONObject(
        """{
          "later": "Open Spendlight",
          "cards": {
            "today": [
              {"from": "2027-04-30", "until": "2027-04-30", "card": {"title": "Today", "big": "₹816", "counts": true}},
              {"from": "2027-05-01", "until": "2027-05-02", "card": {"title": "Today", "big": "₹900"}}
            ],
            "bill": [
              {"from": "2027-04-28", "until": "2027-05-05", "card": {
                "title": "Next bill", "big": "Rent", "line": "₹18,000, Wed, 5 May",
                "tap": {"id": "$bill", "kind": "paid", "about": "rent", "amount": 1800000, "label": "Paid", "asks": "Is it paid?"}
              }}
            ],
            "split": [
              {"from": "2027-04-28", "until": "2027-04-30", "card": {
                "title": "Ravi", "big": "₹500",
                "tap": {"id": "$ravi", "kind": "gotBack", "about": "ravi", "amount": 50000, "label": "Got it", "asks": "Did you get it?"}
              }}
            ],
            "occasion:": [{"from": "2027-04-28", "until": "2027-05-20", "card": {"title": "Diwali", "big": "35 days", "unit": true}}],
            "occasion:goa": [{"from": "2027-04-28", "until": "2027-05-20", "card": {"title": "Goa"}}]
          }
        }""",
    )

    private fun keysOf(json: JSONObject) = json.keys().asSequence().toSet()

    private fun big(key: String, day: String) = CardPlan.cardOn(plan(), key, day)?.getString("big")

    @Test
    fun eachDayHasItsOwn() {
        assertNull(big("today", "2027-04-29"))
        assertEquals("₹816", big("today", "2027-04-30"))
        // Also across the end of a month.
        assertEquals("₹900", big("today", "2027-05-01"))
        assertEquals("₹900", big("today", "2027-05-02"))
        // After the last one nothing false stays.
        assertNull(big("today", "2027-05-03"))
        assertNull(big("loan", "2027-04-30"))
        assertNull(CardPlan.cardOn(JSONObject("{}"), "today", "2027-04-30"))
    }

    @Test
    fun theDayIsThatOfThePhoneWhereverItIs() {
        val before = TimeZone.getDefault()
        try {
            // 20:00 in London is the next day in India.
            val moment = 1_808_870_400_000L + 20 * 3_600_000L
            TimeZone.setDefault(TimeZone.getTimeZone("Europe/London"))
            val there = HomeWidget.dayOf(moment)
            TimeZone.setDefault(TimeZone.getTimeZone("Asia/Kolkata"))
            val here = HomeWidget.dayOf(moment)
            assertTrue(there < here)
            assertTrue(HomeWidget.nextMidnight(moment) > moment)
            assertEquals(here, HomeWidget.dayOf(HomeWidget.nextMidnight(moment) - 1))
        } finally {
            TimeZone.setDefault(before)
        }
    }

    @Test
    fun itComesAgainAtMidnightOnlyWhileThereIsSomethingToChange() {
        assertTrue(CardPlan.changesAfter(plan(), "2027-04-28"))
        // The last day is taken away the night after it.
        assertTrue(CardPlan.changesAfter(plan(), "2027-05-20"))
        assertFalse(CardPlan.changesAfter(plan(), "2027-05-21"))
        assertFalse(CardPlan.changesAfter(JSONObject("{}"), "2027-04-28"))
    }

    @Test
    fun onlyWhatIsOfferedOnThatDayCanBeTicked() {
        assertEquals("rent", CardPlan.tapOn(plan(), "2027-05-01", bill)!!.getString("about"))
        assertNotNull(CardPlan.tapOn(plan(), "2027-04-30", ravi))
        assertNull(CardPlan.tapOn(plan(), "2027-05-01", ravi))
        assertNull(CardPlan.tapOn(plan(), "2027-05-01", "something old"))
    }

    @Test
    fun whatHasToBeAskedInTheAppIsNotTakenFromTheWidget() {
        val plan = plan()
        val tap = plan.getJSONObject("cards").getJSONArray("bill").getJSONObject(0)
            .getJSONObject("card").getJSONObject("tap")
        tap.put("inApp", true)
        assertNull(CardPlan.tapOn(plan, "2027-05-01", bill))
    }

    @Test
    fun aTickOnlyMattersWhereItChangesSomething() {
        fun without(kind: CardKind) = CardPlan.ticksWithoutEffect(plan(), kind)
        assertEquals(setOf(bill), without(CardKind.TODAY))
        assertEquals(setOf(bill), without(CardKind.SLIM))
        assertEquals(setOf(ravi), without(CardKind.WHERE_IT_WENT))
        assertEquals(setOf(bill, ravi), without(CardKind.WEEK))
        val loan = Card.from(JSONObject("""{"title": "Loan", "waitsFor": "$bill"}"""))
        assertEquals(bill, loan.waitsFor)
        assertNull(Card.from(JSONObject("{}")).waitsFor)
    }

    @Test
    fun whatNobodyNeedsAnyMoreIsTakenOut() {
        val left = CardPlan.without(plan(), setOf("bill", "occasion:goa"))!!.getJSONObject("cards")
        assertEquals(setOf("bill", "occasion:goa"), keysOf(left))
        assertNull(CardPlan.without(plan(), keysOf(plan().getJSONObject("cards"))))
    }

    @Test
    fun anOccasionHasAKeyForItself() {
        assertEquals("occasion:", CardPlan.keyOf(CardKind.OCCASION, ""))
        assertEquals("occasion:goa", CardPlan.keyOf(CardKind.OCCASION, "goa"))
        assertEquals("loan", CardPlan.keyOf(CardKind.LOAN, ""))
        assertEquals(CardKind.WHERE_IT_WENT, CardKind.of("whereItWent"))
        assertNull(CardKind.of("something new"))
    }

    @Test
    fun theWordsComeAsTheAppHasWrittenThem() {
        val card = Card.from(CardPlan.cardOn(plan(), "bill", "2027-04-30")!!)
        assertEquals("Next bill, Rent, ₹18,000, Wed, 5 May", card.spoken())
        assertNull(card.bar)
        assertTrue(Card.from(CardPlan.cardOn(plan(), "today", "2027-04-30")!!).counts)
        assertTrue(Card.from(CardPlan.cardOn(plan(), "occasion:", "2027-05-20")!!).hasUnit)
    }

    @Test
    fun aListWithoutRoomSaysItsFirstLine() {
        val goals = Card.from(
            JSONObject(
                """{"title": "Goals", "foot": "Set aside ₹4,000", "rows": [
                  {"name": "Goa trip", "icon": "plane", "end": "₹18,000 of ₹25,000", "bar": 720},
                  {"name": "Phone", "icon": "phone", "end": "₹8,700 of ₹30,000", "bar": 290}]}""",
            ),
        )
        val short = goals.inShort()
        assertEquals(listOf("Goa trip", "₹18,000 of ₹25,000", "plane"), listOf(short.big, short.line, short.icon))
        assertEquals(720, short.bar)
        // A screen reader still gets all of them.
        assertTrue("Phone" in goals.spoken())
        assertEquals(short, short.inShort())
    }

    // What a tap does

    private object TestSealer : Sealer {
        private val key = SecretKeySpec(ByteArray(32) { 7 }, "AES")
        override fun newest() = 1
        override fun key(number: Int): SecretKey = key
        override fun create(number: Int): SecretKey = key
    }

    private fun inbox(start: String = "first") =
        QuickInbox(File(folder.root, "inbox"), TestSealer, start = start, pause = {})

    @Test
    fun whatIsTickedOffCountsOnceHoweverOftenItIsTapped() {
        val inbox = inbox()
        assertFalse(inbox.has(bill))
        repeat(3) { turn ->
            val tap = CardPlan.tapOn(plan(), "2027-04-30", bill)!!
            inbox.add(bill, CardPlan.entryOf(tap, now = 1_000L + turn).toString())
        }
        assertTrue(inbox.has(bill))
        val entry = JSONObject(inbox.take().single().json!!)
        assertEquals("paid", entry.getString("kind"))
        assertEquals("rent", entry.getString("about"))
        assertEquals(1_800_000L, entry.getLong("amount"))
        // The first tap is when it was paid.
        assertEquals(1_000L, entry.getLong("at"))
        assertEquals(HomeWidget.dayOf(1_000L), entry.getString("day"))
        // It is still said to wait while the app saves it, and no longer after that.
        assertTrue(inbox.has(bill))
        inbox.done(listOf(bill))
        assertFalse(inbox.has(bill))
    }

    @Test
    fun undoTakesItAwayAndItCanBeTappedAgain() {
        val inbox = inbox()
        inbox.add(ravi, "{}")
        assertFalse(inbox.undo(ravi))
        assertFalse(inbox.has(ravi))
        assertEquals(emptyList<QuickInbox.Entry>(), inbox.take())
        inbox.add(ravi, "{}")
        assertTrue(inbox.has(ravi))
        // Undone after the app has taken it: the app takes it back.
        inbox.take()
        assertTrue(inbox.undo(ravi))
        assertFalse(inbox.has(ravi))
        assertEquals(listOf(ravi), inbox.undone())
    }

    @Test
    fun theLatestAnswerHoldsForWhatIsTickedOff() {
        val inbox = inbox()
        fun yes(at: Long) = inbox.add(bill, """{"at": $at}""", isAgain = true)
        yes(1)
        inbox.take()
        inbox.undo(bill)
        // An expense that was undone stays undone, however late its tap arrives.
        inbox.add(bill, "{}")
        assertFalse(inbox.has(bill))
        yes(2)
        assertTrue(inbox.has(bill))
        assertEquals(emptyList<String>(), inbox.undone())
        assertEquals(2L, JSONObject(inbox.take().single().json!!).getLong("at"))
        // Undone twice, the second time without anything there.
        inbox.undo(bill)
        inbox.done(listOf(bill))
        inbox.undo(bill)
        yes(3)
        assertEquals(3L, JSONObject(inbox.take().single().json!!).getLong("at"))
        // Without Undo in between it stays one and the same.
        yes(4)
        assertEquals(3L, JSONObject(inbox.take().single().json!!).getLong("at"))
    }

    @Test
    fun aBillThatWaitsDoesNotChangeWhatIsLeft() {
        val inbox = inbox()
        inbox.add(bill, "{}")
        val bills = CardPlan.ticksWithoutEffect(plan(), CardKind.TODAY)
        assertFalse(inbox.isWaiting(except = bills))
        assertTrue(inbox.isWaiting())
        inbox.add(UUID.randomUUID().toString(), "{}")
        assertTrue(inbox.isWaiting(except = bills))
    }

    @Test
    fun nothingIsNotedWithoutAnAnswer() {
        var now = 10_000L
        val asking = Asking { now }
        assertFalse(asking.mayAnswer(bill))
        asking.ask(bill)
        assertTrue(asking.isAsked(bill))
        assertFalse(asking.isAsked(ravi))
        // The second half of a double tap is where "Yes" is now.
        now += 200
        assertFalse(asking.mayAnswer(bill))
        now += 1_000
        assertTrue(asking.mayAnswer(bill))
        // An old question on the home screen asks again.
        now += Asking.LASTS
        assertFalse(asking.isAsked(bill))
        assertFalse(asking.mayAnswer(bill))
        asking.ask(bill)
        asking.stop()
        now += 1_000
        assertFalse(asking.mayAnswer(bill))
    }

    // Where there is room for what

    private fun layoutOf(kind: CardKind, card: Card, width: Int, height: Int, hasButtons: Boolean = false) =
        CardViews.bestFit(CardViews.fitsFor(kind, card, hasButtons), width, height)

    @Test
    fun theLayoutFollowsTheSize() {
        val card = Card(title = "Today", big = "₹816")
        fun layout(width: Int, height: Int) = layoutOf(CardKind.TODAY, card, width, height).layout
        assertEquals(R.layout.card_row, layout(150, 50))
        assertEquals(R.layout.card_small, layout(150, 110))
        assertEquals(R.layout.card_large, layout(170, 180))
        // Smaller than anything, or a phone that does not say.
        assertEquals(R.layout.card_row, layout(0, 0))
    }

    /** What Android 12 and later show, see findBestFitLayout in RemoteViews. */
    private fun shownIn(drawn: Map<CardViews.Room, CardViews.Fit>, width: Float, height: Float): CardViews.Fit {
        fun squared(value: Float) = value * value
        return drawn.entries
            .filter { (room, _) -> room.width <= width + 1 && room.height <= height + 1 }
            .minByOrNull { (room, _) -> squared(room.width - width) + squared(room.height - height) }!!.value
    }

    @Test
    fun androidShowsWhatIsRightForThePlace() {
        val week = Card(title = "This week", week = List(7) { Card.Day("M", 1, false) })
        val hidden = Card(title = "Goals", big = CardViews.DOTS)
        val bill = Card(title = "Next bill", big = "Internet")
        val wide = listOf(250f to 180f, 340f to 180f, 380f to 200f, 380f to 220f, 350f to 190f)
        for ((width, height) in wide) {
            // Told how large it is, and on a home screen that says nothing.
            for (rooms in listOf(listOf(CardViews.Room(width, height), CardViews.Room(700f, 90f)), emptyList())) {
                fun shown(kind: CardKind, card: Card, hasButtons: Boolean = false) =
                    shownIn(CardViews.drawnFor(CardViews.fitsFor(kind, card, hasButtons), rooms), width, height)
                assertEquals(R.layout.card_week, shown(CardKind.WEEK, week).layout)
                assertEquals(R.layout.card_large, shown(CardKind.GOALS, hidden).layout)
                assertEquals(R.layout.card_large, shown(CardKind.BILL, bill, hasButtons = true).layout)
            }
        }
        for (rooms in listOf(listOf(CardViews.Room(160f, 115f)), listOf(CardViews.Room(0f, 0f)))) {
            val fits = CardViews.fitsFor(CardKind.TODAY, bill, hasButtons = false)
            assertEquals(R.layout.card_small, shownIn(CardViews.drawnFor(fits, rooms), 160f, 115f).layout)
        }
        val many = List(40) { CardViews.Room(100f + it, 100f) }
        for (rooms in listOf(many, emptyList())) {
            val fits = CardViews.fitsFor(CardKind.BILL, bill, hasButtons = true)
            assertEquals(16, CardViews.drawnFor(fits, rooms).size)
        }
    }

    @Test
    fun aListHasAsManyLinesAsThereIsRoomFor() {
        val row = Card.Row("Goa", "plane", "", "₹1", 1, false, null)
        val card = Card(title = "Goals", rows = List(4) { row })
        fun rows(width: Int, height: Int) = layoutOf(CardKind.GOALS, card, width, height).rows
        assertEquals(1, rows(250, 110))
        assertEquals(2, rows(250, 130))
        assertEquals(4, rows(250, 300))
        assertEquals(0, rows(150, 300))
        // Without lines it says so like a small one.
        assertEquals(0, layoutOf(CardKind.GOALS, Card(title = "Goals"), 250, 200).rows)
    }

    @Test
    fun aWeekWithoutBarsIsNoWeek() {
        val hidden = Card(title = "This week", big = CardViews.DOTS)
        assertEquals(R.layout.card_large, layoutOf(CardKind.WEEK, hidden, 170, 180).layout)
        val week = hidden.copy(week = List(7) { Card.Day("M", 1, false) })
        assertEquals(R.layout.card_week, layoutOf(CardKind.WEEK, week, 170, 180).layout)
    }
}
