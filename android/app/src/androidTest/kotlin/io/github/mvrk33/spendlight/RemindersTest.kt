package io.github.mvrk33.spendlight

import android.app.NotificationManager
import android.content.Context
import androidx.test.platform.app.InstrumentationRegistry
import java.io.File
import java.util.Calendar
import java.util.Locale
import org.json.JSONArray
import org.json.JSONObject
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Before
import org.junit.Test

/** Runs in the separate check app. It never touches the real one. */
class RemindersTest {
    private val context: Context = InstrumentationRegistry.getInstrumentation().targetContext
    private val reminders = Reminders(context)
    private val file = File(context.noBackupFilesDir, "reminders.json")
    private val manager = context.getSystemService(NotificationManager::class.java)

    @Before
    fun start() {
        check(context.packageName.endsWith(".check"))
        if (android.os.Build.VERSION.SDK_INT >= 33) {
            InstrumentationRegistry.getInstrumentation().uiAutomation.grantRuntimePermission(
                context.packageName, android.Manifest.permission.POST_NOTIFICATIONS,
            )
        }
        reminders.clear()
    }

    @After fun end() = reminders.clear()

    private fun day(offset: Int): String {
        val date = Calendar.getInstance().apply { add(Calendar.DAY_OF_MONTH, offset) }
        return String.format(
            Locale.ROOT, "%04d-%02d-%02d",
            date.get(Calendar.YEAR), date.get(Calendar.MONTH) + 1, date.get(Calendar.DAY_OF_MONTH),
        )
    }

    private fun item(id: Int, day: Int, until: Int, title: String = "1 bill") = JSONObject()
        .put("id", id).put("day", day(day)).put("until", day(until)).put("minute", 0)
        .put("title", title).put("text", "Open").put("open", "bills/2027-01")

    private fun plan(vararg items: JSONObject) = JSONObject()
        .put("channel", "Bill reminders").put("hidden", "You have a reminder")
        .put("items", JSONArray(items.toList())).toString()

    /** Android puts a notification up a moment later. */
    private fun shown(): List<Int> {
        Thread.sleep(400)
        return manager.activeNotifications.filter { it.tag == Reminders.TAG }.map { it.id }.sorted()
    }

    private val tomorrow get() = System.currentTimeMillis() + 24 * 60 * 60_000L

    @Test
    fun comesOnceWhenItsDayIsThere() {
        reminders.replace(plan(item(11, 1, 2)))
        reminders.showDue()
        assertEquals(emptyList<Int>(), shown())
        reminders.showDue(tomorrow)
        assertEquals(listOf(11), shown())
        manager.cancelAll()
        reminders.showDue(tomorrow)
        assertEquals(emptyList<Int>(), shown())
    }

    @Test
    fun aPhoneThatWasOffShowsAllThatStillMatter() {
        val before = System.currentTimeMillis() - 3 * 24 * 60 * 60_000L
        reminders.replace(plan(item(11, -2, -1), item(12, -1, 0), item(13, 0, 3)), before)
        reminders.showDue()
        assertEquals(listOf(12, 13), shown())
    }

    @Test
    fun aLateOneSurvivesAnotherPlanUnlessItIsSettled() {
        val before = System.currentTimeMillis() - 24 * 60 * 60_000L
        reminders.replace(plan(item(12, 0, 1)), before)
        reminders.replace(plan(item(12, 0, 1), item(14, 5, 6)))
        reminders.showDue()
        assertEquals(listOf(12), shown())
        // Paid now, so it goes from the screen as well.
        reminders.replace(plan(item(14, 5, 6)))
        assertEquals(emptyList<Int>(), shown())
    }

    @Test
    fun oneThatHadPassedBeforeItWasPlannedStaysQuiet() {
        reminders.replace(plan(item(12, 0, 1)))
        reminders.showDue()
        assertEquals(emptyList<Int>(), shown())
    }

    @Test
    fun aLaterTimeOfDayBringsTodayBack() {
        reminders.replace(plan(item(12, 0, 1)))
        // Still quiet, because nothing changed.
        reminders.replace(plan(item(12, 0, 1), item(14, 5, 6)))
        reminders.showDue()
        assertEquals(emptyList<Int>(), shown())
        // Moved to the last minute of today.
        reminders.replace(plan(item(12, 0, 1).put("minute", 24 * 60 - 1)))
        val tonight = Reminders.momentOf(day(0), 24 * 60 - 1)
        reminders.showDue(tonight)
        assertEquals(listOf(12), shown())
        // Planned again without a change, it does not come twice.
        manager.cancelAll()
        reminders.replace(plan(item(12, 0, 1).put("minute", 24 * 60 - 1)), tonight)
        reminders.showDue(tonight + 1000)
        assertEquals(emptyList<Int>(), shown())
    }

    @Test
    fun movingTheTimeLaterAndBackRepeatsNothing() {
        val lastNight = Reminders.momentOf(day(-1), 0)
        val late = 24 * 60 - 1
        reminders.replace(plan(item(12, 0, 1)), lastNight)
        reminders.showDue()
        assertEquals(listOf(12), shown())
        manager.cancelAll()
        reminders.replace(plan(item(12, 0, 1).put("minute", late)))
        reminders.replace(plan(item(12, 0, 1)))
        reminders.showDue()
        assertEquals(emptyList<Int>(), shown())
    }

    @Test
    fun changedWordsTakeTheOldOnesAway() {
        reminders.replace(plan(item(11, 1, 2, "Rent")))
        reminders.showDue(tomorrow)
        assertEquals(listOf(11), shown())
        reminders.replace(plan(item(11, 1, 2, "1 bill")))
        assertEquals(emptyList<Int>(), shown())
        assertFalse(file.readText().contains("Rent"))
    }

    @Test
    fun aDamagedFileIsNoCrash() {
        file.writeText("{\"items\": [{]")
        reminders.showDue()
        file.writeText("{\"items\": [{\"id\": 1}], \"shown\": [1]}")
        reminders.showDue()
        reminders.replace(plan(item(11, 1, 2)))
        reminders.showDue(tomorrow)
        assertEquals(listOf(11), shown())
    }

    @Test
    fun clearingLeavesNothing() {
        reminders.replace(plan(item(11, 1, 2)))
        reminders.showDue(tomorrow)
        reminders.clear()
        assertFalse(file.exists())
        assertEquals(emptyList<Int>(), shown())
        reminders.showDue(tomorrow)
        assertEquals(emptyList<Int>(), shown())
    }

    @Test
    fun whatWasHalfWrittenGoesAsWell() {
        val half = File(file.path + ".tmp")
        half.writeText(plan(item(11, 1, 2)))
        reminders.clear()
        assertFalse(half.exists())
    }

    @Test
    fun aFullPhoneDoesNotStopTheNextOnes() {
        reminders.replace(plan(item(11, 1, 5), item(12, 2, 5)))
        val inTheWay = File(file.path + ".tmp")
        inTheWay.mkdir()
        try {
            runCatching { reminders.showDue(tomorrow) }
        } finally {
            inTheWay.delete()
        }
        val next = android.app.PendingIntent.getBroadcast(
            context, Reminders.REQUEST_SHOW,
            android.content.Intent(context, ReminderReceiver::class.java)
                .setAction(Reminders.ACTION_SHOW),
            android.app.PendingIntent.FLAG_IMMUTABLE or android.app.PendingIntent.FLAG_NO_CREATE,
        )
        assertEquals(listOf(11), shown())
        org.junit.Assert.assertNotNull(next)
    }
}
