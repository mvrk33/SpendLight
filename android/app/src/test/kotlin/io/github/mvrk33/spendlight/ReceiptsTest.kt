package io.github.mvrk33.spendlight

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Test

class ReceiptsTest {
    private val answer = mapOf(
        "id" to "a", "title" to "₹240, Green Cafe", "body" to "Unlock Spendlight", "saved" to "Added",
        "known" to "It was there",
    )

    @Test
    fun `it says what really became of a receipt`() {
        assertEquals("Unlock Spendlight", saidOf(answer, null)["body"])
        assertEquals("Unlock Spendlight", saidOf(answer, QuickAdd.Outcome.WAITS)["body"])
        assertEquals("Added", saidOf(answer, QuickAdd.Outcome.SAVED)["body"])
        assertEquals("a", saidOf(answer, QuickAdd.Outcome.SAVED)["id"])
    }

    @Test
    fun `one that was there before has no Undo`() {
        val said = saidOf(answer, QuickAdd.Outcome.KNOWN)
        assertEquals("It was there", said["body"])
        assertFalse("id" in said)
    }

    @Test
    fun `what became of it is never cut off`() {
        assertEquals("₹240, Green Cafe: Added", inTwoLines("₹240, Green Cafe", "Added"))
        val sentence = "This is money you received, so it was not added."
        assertEquals("₹900: $sentence", inTwoLines("₹900", sentence))
        assertEquals(sentence, inTwoLines("₹900, A shop with quite a long name", sentence))
        assertEquals("Could not read", inTwoLines("Could not read", ""))
    }
}
