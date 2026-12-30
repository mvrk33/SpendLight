package io.github.mvrk33.spendlight

import org.json.JSONObject
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

/** What two apps may say to each other, as far as it needs no phone. */
class EventCounterLinkTest {
    private val real = setOf(EventCounter.SIGNER)
    private val debug = setOf("d".repeat(64))
    private val other = setOf("a".repeat(64))

    @Test
    fun onlyTheRealAppIsLetIn() {
        assertTrue(EventCounter.isTrusted(real, own = other))
        // Two builds from the same computer.
        assertTrue(EventCounter.isTrusted(debug, own = debug))
        assertFalse(EventCounter.isTrusted(debug, own = other))
        // Not there, or nobody can say who signed it.
        assertFalse(EventCounter.isTrusted(emptySet(), own = emptySet()))
        // Somebody who added the right one to their own.
        assertFalse(EventCounter.isTrusted(real + other, own = debug))
        assertFalse(EventCounter.isTrusted(debug + other, own = debug))
    }

    @Test
    fun aCertificateIsWrittenLikeInTheContract() {
        assertEquals(
            "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad",
            EventCounter.sha256("abc".toByteArray()),
        )
        assertEquals(64, EventCounter.SIGNER.length)
    }

    private fun checked(vararg texts: Pair<String, String>) =
        LinkWish.checked(mapOf(*texts)::get)

    @Test
    fun aWishKeepsOnlyWhatIsKnown() {
        assertEquals(
            mapOf("what" to "goal", "name" to "Gift", "day" to "2027-05-01"),
            checked("what" to "goal", "name" to " Gift ", "day" to "2027-05-01", "amount" to "5"),
        )
        assertEquals(mapOf("what" to "expense"), checked("what" to "expense", "name" to " \n "))
        assertNull(checked("what" to "erase", "name" to "x"))
        assertNull(checked("name" to "x"))
    }

    @Test
    fun textsAreCutAndCleaned() {
        assertEquals("ab c", LinkWish.clean("\u0000 a\nb c\u007f\u0085 ", 80))
        assertEquals("", LinkWish.clean(null, 80))
        val long = "n".repeat(500)
        val wish = checked("what" to "occasion", "name" to long, "eventId" to long)!!
        assertEquals(80, wish["name"]!!.length)
        assertEquals(100, wish["eventId"]!!.length)
        // Half of an emoji is not a letter.
        assertEquals("n".repeat(79), LinkWish.clean("n".repeat(79) + "\uD83C\uDF82", 80))
        // Letters of India keep the sign that joins them.
        assertEquals("क\u094D\u200Dष", LinkWish.clean("क\u094D\u200Dष", 80))
    }

    @Test
    fun aBillGoesOnWithItsNextDay() {
        val shared = JSONObject(
            """{"dates":[
              {"id":"bill:a","day":"2027-04-12","amount":"₹1"},
              {"id":"bill:a","day":"2027-06-12","amount":"₹3"},
              {"id":"bill:a","day":"2027-05-12","amount":"₹2"},
              {"id":"bill:b","day":"2027-05-01"}]}""",
        )
        fun told(today: String): List<String> {
            val dates = JSONObject(LinkFile.stillToCome(shared, today)).getJSONArray("dates")
            return (0 until dates.length()).map(dates::getJSONObject)
                .map { it.getString("id") + " " + it.getString("day") }
        }
        // On the day itself it is still to come.
        assertEquals(listOf("bill:a 2027-04-12", "bill:b 2027-05-01"), told("2027-04-12"))
        assertEquals(listOf("bill:b 2027-05-01", "bill:a 2027-05-12"), told("2027-04-13"))
        assertEquals(listOf("bill:a 2027-06-12"), told("2027-05-13"))
        assertEquals(emptyList<String>(), told("2027-06-13"))
    }

    @Test
    fun daysThatHavePassedAreLeftOut() {
        val shared = JSONObject(
            """{"version":1,"amounts":true,"dates":[
              {"id":"bill:a","kind":"bill","name":"Rent","day":"2027-04-11","amount":"₹1"},
              {"id":"bill:b","kind":"bill","name":"Power","day":"2027-04-12"},
              {"id":"goal:c","kind":"goal","name":"Trip","day":"2028-01-01"}, 7],
              "budgets":[{"id":"occasion:d","eventId":"e","name":"Goa"}],
              "goals":[{"id":"goal:c","eventId":"f","name":"Trip"}],"secret":1}""",
        )
        val told = JSONObject(LinkFile.stillToCome(shared, "2027-04-12"))
        assertEquals(1, told.getInt("version"))
        assertEquals(setOf("version", "dates", "budgets", "goals"), told.keys().asSequence().toSet())
        val dates = told.getJSONArray("dates")
        val ids = (0 until dates.length()).map { dates.getJSONObject(it).getString("id") }
        assertEquals(listOf("bill:b", "goal:c"), ids)
        assertEquals("e", told.getJSONArray("budgets").getJSONObject(0).getString("eventId"))
        assertEquals("f", told.getJSONArray("goals").getJSONObject(0).getString("eventId"))
        assertEquals(
            0, JSONObject(LinkFile.stillToCome(JSONObject("{}"), "2027-04-12"))
                .getJSONArray("dates").length(),
        )
    }
}
