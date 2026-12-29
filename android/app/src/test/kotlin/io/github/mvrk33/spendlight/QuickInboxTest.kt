package io.github.mvrk33.spendlight

import java.io.File
import java.util.UUID
import javax.crypto.SecretKey
import javax.crypto.spec.SecretKeySpec
import org.json.JSONObject
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Rule
import org.junit.Test
import org.junit.rules.TemporaryFolder

/** What waits for the app: it is encrypted, and each one counts once. */
class QuickInboxTest {
    @get:Rule val folder = TemporaryFolder()

    private class TestSealer : Sealer {
        val keys = mutableMapOf<Int, SecretKey>()

        /** How often the phone gives no key before it does. */
        var refusals = 0

        private fun <T> unlessRefused(answer: () -> T): T? =
            if (refusals > 0) null.also { refusals-- } else answer()

        override fun newest() = keys.keys.maxOrNull() ?: 0
        override fun key(number: Int) = unlessRefused { keys[number] }
        override fun create(number: Int): SecretKey {
            check(number !in keys) { "A key was replaced" }
            return SecretKeySpec(ByteArray(32) { (7 * number).toByte() }, "AES").also { keys[number] = it }
        }
    }

    private val sealer = TestSealer()
    private val directory by lazy { File(folder.root, "inbox") }
    private fun startOfTheApp(name: String) = QuickInbox(directory, sealer, start = name, pause = {})
    private val inbox by lazy { startOfTheApp("first") }
    private fun newId() = UUID.randomUUID().toString()
    private val chai = """{"amount":2000,"note":"Chai"}"""

    @Test
    fun whatIsAddedComesOutAsItWas() {
        assertFalse(inbox.isWaiting())
        assertEquals(emptyList<QuickInbox.Entry>(), inbox.take())
        val id = newId()
        inbox.add(id, chai)
        assertTrue(inbox.isWaiting())
        assertEquals(listOf(QuickInbox.Entry(id, chai)), inbox.take())
    }

    @Test
    fun nothingOfItCanBeReadInTheFile() {
        val ids = List(2) { newId() }
        ids.forEach { inbox.add(it, chai) }
        val stored = directory.listFiles()!!.map { it.readBytes() }
        for (bytes in stored) {
            val text = String(bytes, Charsets.ISO_8859_1)
            assertFalse("Chai" in text || "2000" in text || "amount" in text)
        }
        // Two of the same do not look the same.
        assertNotEquals(stored[0].toList(), stored[1].toList())
    }

    @Test
    fun itStaysUntilTheAppHasSavedIt() {
        val id = newId()
        inbox.add(id, chai)
        inbox.take()
        // The phone stopped the app. It comes again with the same ID.
        assertEquals(id, startOfTheApp("second").take().single().id)
        inbox.done(listOf(id))
        assertFalse(inbox.isWaiting())
        assertEquals(emptyList<QuickInbox.Entry>(), inbox.take())
    }

    @Test
    fun undoBeforeTheAppHasItLeavesNothingBehind() {
        val id = newId()
        inbox.add(id, chai)
        assertFalse(inbox.undo(id))
        assertFalse(inbox.isWaiting())
        assertEquals(emptyList<QuickInbox.Entry>(), inbox.take())
        assertEquals(emptyList<String>(), inbox.undone())
    }

    @Test
    fun undoAlsoHoldsOnceTheAppHasIt() {
        val (saving, saved) = List(2) { newId() }
        inbox.add(saving, chai)
        inbox.add(saved, chai)
        inbox.take()
        inbox.done(listOf(saved))
        for (id in listOf(saving, saved)) assertTrue(inbox.undo(id))
        assertEquals(setOf(saving, saved), inbox.undone().toSet())
        assertFalse(inbox.isWaiting())
        // The phone stopped the app before it could take them back.
        val next = startOfTheApp("second")
        assertEquals(emptyList<QuickInbox.Entry>(), next.take())
        assertEquals(setOf(saving, saved), next.undone().toSet())
        // Nor does a tap that was still on its way bring one back.
        next.add(saved, chai)
        assertFalse(next.isWaiting())
        next.forgetUndone(listOf(saving, saved))
        assertEquals(0, directory.listFiles()!!.size)
    }

    @Test
    fun aSecondTapOnSaveAddsNothing() {
        val id = newId()
        inbox.add(id, chai)
        inbox.add(id, chai)
        assertEquals(1, inbox.take().size)
        inbox.add(id, chai)
        assertEquals(1, inbox.take().size)
    }

    @Test
    fun oneThatIsLostDoesNotStopTheOthers() {
        val (good, damaged) = List(2) { newId() }
        inbox.add(good, chai)
        inbox.add(damaged, chai)
        File(directory, damaged + QuickInbox.WAITING).writeBytes(ByteArray(40))
        assertEquals(listOf(good), inbox.take().map { it.id })
        val found = startOfTheApp("second").take().associate { it.id to it.json }
        assertEquals(mapOf(good to chai, damaged to null), found)
    }

    @Test
    fun oneCannotBePassedOffAsAnother() {
        val (id, other) = List(2) { newId() }
        inbox.add(id, chai)
        File(directory, id + QuickInbox.WAITING).renameTo(File(directory, other + QuickInbox.WAITING))
        assertEquals(emptyList<QuickInbox.Entry>(), inbox.take())
        assertNull(startOfTheApp("second").take().single().json)
    }

    @Test
    fun aKeyThatIsMissingForAMomentLosesNothing() {
        val id = newId()
        inbox.add(id, chai)
        // Once, which a second try gets over.
        sealer.refusals = 1
        assertEquals(chai, inbox.take().single().json)
        // As long as the app runs. It says nothing about a loss.
        sealer.refusals = 100
        repeat(3) { assertEquals(emptyList<QuickInbox.Entry>(), inbox.take()) }
        assertTrue(inbox.isWaiting())
        sealer.refusals = 0
        assertEquals(chai, startOfTheApp("second").take().single().json)
    }

    @Test
    fun aKeyThatStaysAwayIsSaidInALaterStart() {
        val id = newId()
        inbox.add(id, chai)
        sealer.keys.clear()
        assertEquals(emptyList<QuickInbox.Entry>(), inbox.take())
        val next = startOfTheApp("second")
        assertEquals(listOf(QuickInbox.Entry(id, null)), next.take())
        next.done(listOf(id))
        assertEquals(0, directory.listFiles()!!.size)
    }

    @Test
    fun anotherKeyNeverTakesThePlaceOfTheOldOne() {
        val (old, new) = List(2) { newId() }
        inbox.add(old, chai)
        // All tries of the first key, and none of the new one.
        sealer.refusals = 3
        inbox.add(new, chai)
        assertEquals(setOf(1, 2), sealer.keys.keys)
        assertEquals(setOf(old, new), inbox.take().filter { it.json == chai }.map { it.id }.toSet())
    }

    @Test
    fun twoTapsOnOneDrawingAreOneExpense() {
        val usual = JSONObject("{\"amount\":2000,\"note\":\"Chai\",\"category\":\"builtin-fun\"}")
        val drawn = newId()
        // The second one arrives long after the first.
        for (now in listOf(1_000L, 9_000L)) {
            val entry = QuickAdd.entryFrom(usual, now, drawn)
            inbox.add(entry.getString("id"), entry.toString())
        }
        assertEquals(1, inbox.take().size)
    }

    @Test
    fun aFingerThatSlipsIsNoSecondTap() {
        var now = 50L
        val taps = Taps { now }
        assertFalse(taps.isSlip("chai"))
        now += 300
        assertTrue(taps.isSlip("chai"))
        // Another one is meant.
        assertFalse(taps.isSlip("auto"))
        now += Taps.SLIP
        assertFalse(taps.isSlip("auto"))
    }

    @Test
    fun noNameLeadsOutOfItsFolder() {
        for (id in listOf("../lock", "", "x", newId() + "/..")) {
            assertTrue(runCatching { inbox.add(id, chai) }.isFailure)
            assertFalse(inbox.undo(id))
        }
    }

    @Test
    fun erasingTakesAll() {
        inbox.add(newId(), chai)
        inbox.take()
        inbox.add(newId(), chai)
        inbox.clear()
        assertFalse(directory.exists())
        inbox.clear()
    }

    @Test
    fun aLockComesFirstUnlessTheUserSaidOtherwise() {
        assertTrue(QuickAdd.mayAdd(isAllowedWithoutPin = false, hasLock = false))
        assertFalse(QuickAdd.mayAdd(isAllowedWithoutPin = false, hasLock = true))
        assertTrue(QuickAdd.mayAdd(isAllowedWithoutPin = true, hasLock = true))
    }

    @Test
    fun aUsualOneIsCopiedWithADayAndAnIdOfItsOwn() {
        val usual = JSONObject(
            """{"key":"n:chai","label":"Chai","text":"₹20","note":"Chai","amount":2000,
              "category":"builtin-eatingOut","icon":"cup"}""",
        )
        val now = 1_807_500_000_000L
        val entry = QuickAdd.entryFrom(usual, now, id = null)
        assertEquals(setOf("id", "amount", "note", "category", "day", "at"), entry.keys().asSequence().toSet())
        assertEquals(2000L, entry.getLong("amount"))
        assertEquals(HomeWidget.dayOf(now), entry.getString("day"))
        assertNotEquals(entry.getString("id"), QuickAdd.entryFrom(usual, now, id = null).getString("id"))
    }
}
