package io.github.mvrk33.spendlight

import android.content.ComponentName
import android.content.Context
import android.net.Uri
import android.os.Bundle
import android.os.Process
import androidx.test.platform.app.InstrumentationRegistry
import java.io.File
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test

/**
 * Runs in the separate check app. That Event Counter itself gets an answer has to
 * be tried with both apps on one phone.
 */
class EventCounterLinkOnPhoneTest {
    private val context: Context = InstrumentationRegistry.getInstrumentation().targetContext
    private val door = Uri.parse("content://${context.packageName}.link")
    private val file = LinkFile(context)
    private val stored = File(context.noBackupFilesDir, "event_counter.json")

    @Before
    @After
    fun forget() {
        check(context.packageName.endsWith(".check")) { "Run with -PcheckApp=true" }
        file.clear()
        LinkWish.take()
    }

    @Test
    fun nobodyElseGetsAnAnswer() {
        val wish = Bundle().apply { putString("what", "goal") }
        for (method in listOf("hello", "ask", "dates", "other")) {
            // Not even this app itself.
            val refused = runCatching { context.contentResolver.call(door, method, null, wish) }
            assertTrue(refused.exceptionOrNull() is SecurityException)
        }
        assertNull(LinkWish.take())
        assertFalse(EventCounter(context).isCaller(Process.myUid()))
        assertFalse(EventCounter(context).isCaller(Process.SYSTEM_UID))
    }

    @Test
    fun theDoorHasTheNameOfTheAppAndOffersNoData() {
        val info = context.packageManager.getProviderInfo(
            ComponentName(context, LinkProvider::class.java), 0,
        )
        assertEquals("${context.packageName}.link", info.authority)
        assertTrue(info.exported)
        assertFalse(info.grantUriPermissions)
        assertNull(context.contentResolver.query(door, null, null, null, null))
        assertEquals(0, context.contentResolver.delete(door, null, null))
    }

    @Test
    fun aWishIsToldOnce() {
        val asked = mapOf("what" to "expense", "name" to "Cake")
        assertTrue(LinkWish.ask(asked::get))
        assertFalse(LinkWish.ask(mapOf("what" to "erase")::get))
        assertTrue(LinkWish.isAsked)
        assertEquals(asked, LinkWish.take())
        assertNull(LinkWish.take())
    }

    @Test
    fun aDamagedFileSharesNothing() {
        assertNull(file.read())
        file.write("""{"version":1,"dates":[]}""")
        assertNotNull(file.read())
        stored.writeText("{")
        assertNull(file.read())
        assertTrue(runCatching { file.write("{") }.isFailure)
        file.clear()
        assertFalse(stored.exists())
    }
}
