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

    private class TestSealer(var key: SecretKey? = SecretKeySpec(ByteArray(32) { 7 }, "AES")) : Sealer {
        override fun keyToSeal() = key!!
        override fun keyToOpen() = key
    }

    private val sealer = TestSealer()
    private val directory by lazy { File(folder.root, "inbox") }
    private val inbox by lazy { QuickInbox(directory, sealer) }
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
        assertEquals(id, QuickInbox(directory, sealer).take().single().id)
        inbox.done(listOf(id))
        assertFalse(inbox.isWaiting())
        assertEquals(emptyList<QuickInbox.Entry>(), inbox.take())
    }

    @Test
    fun undoReachesOnlyWhatWasNotTaken() {
        val (first, second) = List(2) { newId() }
        inbox.add(first, chai)
        assertTrue(inbox.undo(first))
        assertFalse(inbox.undo(first))
        inbox.add(second, chai)
        inbox.take()
        assertFalse(inbox.undo(second))
        assertTrue(inbox.isWaiting())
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
        val found = inbox.take().associate { it.id to it.json }
        assertEquals(mapOf(good to chai, damaged to null), found)
    }

    @Test
    fun oneCannotBePassedOffAsAnother() {
        val (id, other) = List(2) { newId() }
        inbox.add(id, chai)
        File(directory, id + QuickInbox.WAITING).renameTo(File(directory, other + QuickInbox.WAITING))
        assertNull(inbox.take().single().json)
    }

    @Test
    fun withoutItsKeyNothingIsReadAndNothingIsHidden() {
        inbox.add(newId(), chai)
        sealer.key = null
        assertNull(inbox.take().single().json)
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
        val entry = QuickAdd.entryFrom(usual, now)
        assertEquals(setOf("id", "amount", "note", "category", "day", "at"), entry.keys().asSequence().toSet())
        assertEquals(2000L, entry.getLong("amount"))
        assertEquals(HomeWidget.dayOf(now), entry.getString("day"))
        assertNotEquals(entry.getString("id"), QuickAdd.entryFrom(usual, now).getString("id"))
    }
}
