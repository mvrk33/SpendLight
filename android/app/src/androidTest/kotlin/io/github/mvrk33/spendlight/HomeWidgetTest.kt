package io.github.mvrk33.spendlight

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProviderInfo
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.view.View
import android.widget.FrameLayout
import android.widget.TextView
import androidx.test.platform.app.InstrumentationRegistry
import java.io.File
import java.util.Calendar
import org.json.JSONArray
import org.json.JSONObject
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Assume.assumeTrue
import org.junit.Before
import org.junit.Test

/**
 * Runs in the separate check app. Whether a widget looks right on a real home
 * screen has to be looked at by hand, because no test can put one there.
 */
class HomeWidgetTest {
    private val instrumentation = InstrumentationRegistry.getInstrumentation()
    private val context: Context = instrumentation.targetContext
    private val widget = HomeWidget(context)
    private val file = File(context.noBackupFilesDir, "home_widget.json")

    @Before
    fun start() {
        check(context.packageName.endsWith(".check")) { "Run with -PcheckApp=true" }
        widget.forget()
        AddExpense.take()
        AppWords(context).clear()
    }

    @After
    fun end() {
        widget.forget()
        AddExpense.take()
        AppWords(context).clear()
    }

    private fun noon(offset: Int): Long = Calendar.getInstance().apply {
        set(Calendar.HOUR_OF_DAY, 12)
        set(Calendar.MINUTE, 0)
        add(Calendar.DAY_OF_MONTH, offset)
    }.timeInMillis

    private fun day(offset: Int, amount: String, isOver: Boolean = false) = JSONObject()
        .put("day", HomeWidget.dayOf(noon(offset))).put("label", "Left to spend")
        .put("amount", amount).put("line", "₹500 a day").put("lit", 400).put("over", isOver)

    private fun plan(vararg days: JSONObject) =
        JSONObject().put("later", "Open Spendlight").put("days", JSONArray(days.toList())).toString()

    @Test
    fun showsNoAmountWithoutAFile() {
        assertEquals(HomeWidget.HIDDEN, widget.contentAt(noon(0)))
        assertNull(widget.nextChange(noon(0)))
    }

    @Test
    fun saysWhatBelongsToTheDay() {
        widget.store(plan(day(0, "₹900"), day(1, "₹901")))
        assertEquals("₹900", widget.contentAt(noon(0)).amount)
        assertEquals("₹901", widget.contentAt(noon(1)).amount)
        assertEquals(400, widget.contentAt(noon(1)).lit)
    }

    @Test
    fun anAmountIsNeverShownOnAnotherDay() {
        widget.store(plan(day(0, "₹900"), day(1, "₹901")))
        // The month is over, or the clock was set back.
        for (offset in listOf(2, 40, -1)) {
            val content = widget.contentAt(noon(offset))
            assertNull(content.amount)
            assertTrue(content.isLater)
            assertEquals("Open Spendlight", content.line)
        }
    }

    @Test
    fun comesBackAtMidnightUntilTheMonthIsOver() {
        widget.store(plan(day(0, "₹900"), day(1, "₹901")))
        val next = widget.nextChange(noon(0))!!
        assertEquals(HomeWidget.dayOf(noon(1)), HomeWidget.dayOf(next))
        assertEquals(HomeWidget.dayOf(noon(0)), HomeWidget.dayOf(next - 1))
        // Once more after the last day, to take its amount away.
        assertEquals(HomeWidget.dayOf(noon(2)), HomeWidget.dayOf(widget.nextChange(noon(1))!!))
        assertNull(widget.nextChange(noon(2)))
    }

    @Test
    fun aDamagedFileShowsNoAmountAndIsNoCrash() {
        for (text in listOf("", "{", "{\"days\": [1]}", "{\"later\": \"x\", \"days\": [{}]}")) {
            file.writeText(text)
            assertNull(widget.contentAt(noon(0)).amount)
            widget.nextChange(noon(0))
            widget.draw()
        }
    }

    @Test
    fun nothingIsKeptWithoutAWidget() {
        assumeTrue(widget.status()["isUsed"] == false)
        widget.replace(plan(day(0, "₹900")))
        assertFalse(file.exists())
        widget.store(plan(day(0, "₹900")))
        widget.clear()
        assertFalse(file.exists())
    }

    @Test
    fun removingTheLastOneTakesTheFileAndTellsTheApp() {
        val before = HomeWidget.onChanged
        var told = 0
        HomeWidget.onChanged = { told++ }
        try {
            widget.store(plan(day(0, "₹900")))
            HomeWidgetProvider().onDisabled(context)
        } finally {
            HomeWidget.onChanged = before
        }
        assertFalse(file.exists())
        assertEquals(1, told)
    }

    @Test
    fun whatWasHalfWrittenGoesAsWell() {
        val half = File(file.path + ".tmp")
        half.writeText(plan(day(0, "₹900")))
        widget.forget()
        assertFalse(half.exists())
    }

    @Test
    fun staysOffTheLockScreenAndIsLookedAtAFewTimesADay() {
        val info = AppWidgetManager.getInstance(context).installedProviders
            .single { it.provider == ComponentName(context, HomeWidgetProvider::class.java) }
        val category = info.widgetCategory
        assertTrue(category and AppWidgetProviderInfo.WIDGET_CATEGORY_HOME_SCREEN != 0)
        assertEquals(0, category and AppWidgetProviderInfo.WIDGET_CATEGORY_KEYGUARD)
        // Named since Android 16.
        assertTrue(category and 8 != 0)
        assertTrue(info.updatePeriodMillis > 0)
    }

    @Test
    fun aFullPhoneLeavesNoOldAmountsBehind() {
        widget.store(plan(day(0, "₹900")))
        val inTheWay = File(file.path + ".tmp")
        // Not empty, or it would simply be deleted.
        File(inTheWay, "x").apply { parentFile!!.mkdir() }.writeText("x")
        try {
            assertTrue(runCatching { widget.store(plan(day(0, "₹100"))) }.isFailure)
        } finally {
            inTheWay.deleteRecursively()
        }
        assertNull(widget.contentAt(noon(0)).amount)
    }

    @Test
    fun everySizeCanBeDrawnAndHidesWhatItShould() {
        val amount = HomeWidget.Content("₹500 a day", "Left to spend", "₹900", 400)
        val later = HomeWidget.Content("Open Spendlight", isLater = true)
        for (layout in listOf(
            R.layout.widget_row, R.layout.widget_tall, R.layout.widget_wide, R.layout.widget_big,
        )) {
            for (content in listOf(amount, later, HomeWidget.HIDDEN)) {
                instrumentation.runOnMainSync {
                    val view = widget.views(layout, content).apply(context, FrameLayout(context))
                    fun shown(id: Int) = view.findViewById<TextView>(id)
                        .takeIf { it.visibility == View.VISIBLE }?.text?.toString()
                    assertEquals(content.amount, shown(R.id.widget_amount))
                    assertTrue(view.findViewById<View>(R.id.widget_add).hasOnClickListeners())
                    assertEquals(
                        when (content) {
                            amount -> null
                            later -> "Open Spendlight"
                            else -> "Spendlight"
                        },
                        shown(R.id.widget_name),
                    )
                }
            }
        }
    }

    @Test
    fun theUsualOnesAreThereAndMakeWayForWhatWasAdded() {
        val usual = listOf(
            HomeWidget.Usual("a", "Chai", "₹20", "cup"),
            HomeWidget.Usual("b", "Auto", "₹60", "no/such"),
        )
        val content = HomeWidget.Content("", "Left to spend", "₹900", usual = usual)
        val added = content.copy(added = "Chai ₹20 added", addedId = "x")
        for ((shown, isRoomy) in listOf(content to false, added to false, added to true)) {
            instrumentation.runOnMainSync {
                val view = widget.views(R.layout.widget_usual, shown, isRoomy)
                    .apply(context, FrameLayout(context))
                fun isShown(id: Int) = view.findViewById<View>(id).visibility == View.VISIBLE
                val isAdded = shown.added != null
                assertEquals(isAdded, isShown(R.id.widget_added))
                assertEquals(!isAdded || isRoomy, isShown(R.id.widget_usuals))
                assertTrue(isShown(R.id.widget_usual_2))
                assertFalse(isShown(R.id.widget_usual_3))
                assertFalse(isShown(R.id.widget_picture_2))
                assertTrue(view.findViewById<View>(R.id.widget_usual_1).hasOnClickListeners())
                if (isAdded) assertTrue(view.findViewById<View>(R.id.widget_undo).hasOnClickListeners())
            }
        }
        assertEquals(R.layout.widget_usual, HomeWidget.layoutFor(300, 150, hasUsual = true))
        assertEquals(R.layout.widget_usual_big, HomeWidget.layoutFor(300, 180, hasUsual = true))
        assertEquals(R.layout.widget_big, HomeWidget.layoutFor(300, 180))
        assertEquals(R.layout.widget_wide, HomeWidget.layoutFor(300, 90, hasUsual = true))
    }

    @Test
    fun oneUsualThingAloneIsARow() {
        val content = HomeWidget.Content(
            "₹500 a day", "Left to spend", "₹900", 400,
            usual = listOf(HomeWidget.Usual("a", "Chai", "₹20", "cup")),
        )
        instrumentation.runOnMainSync {
            val view = widget.views(R.layout.widget_usual_big, content).apply(context, FrameLayout(context))
            fun isShown(id: Int) = view.findViewById<View>(id).visibility == View.VISIBLE
            assertTrue(isShown(R.id.widget_single))
            assertFalse(isShown(R.id.widget_usuals))
            assertTrue(view.findViewById<View>(R.id.widget_single).hasOnClickListeners())
            // There is room for these again.
            assertTrue(isShown(R.id.widget_bar) && isShown(R.id.widget_line))
        }
    }

    @Test
    fun aLockTurnsAddingOffAtOnce() {
        val quick = QuickAdd(context)
        val lock = File(File(context.noBackupFilesDir, "vault"), "lock.bin")
        val hadLock = lock.exists()
        assumeTrue(!hadLock)
        try {
            quick.forbid()
            assertFalse(quick.mayAdd())
            quick.allow("{\"withoutPin\":false}")
            assertTrue(quick.mayAdd())
            lock.parentFile!!.mkdirs()
            lock.writeText("x")
            assertFalse(quick.mayAdd())
            assertFalse(quick.add(JSONObject().put("id", java.util.UUID.randomUUID().toString()), ""))
            assertFalse(quick.inbox.isWaiting())
            quick.allow("{\"withoutPin\":true}")
            assertTrue(quick.mayAdd())
        } finally {
            lock.delete()
            quick.erase()
        }
    }

    @Test
    fun whatWaitsIsSealedWithAKeyOfThePhone() {
        val inbox = QuickAdd(context).inbox
        val id = java.util.UUID.randomUUID().toString()
        try {
            inbox.add(id, "{\"note\":\"Chai\"}")
            assertEquals("{\"note\":\"Chai\"}", inbox.take().single { it.id == id }.json)
        } finally {
            inbox.clear()
        }
    }

    @Test
    fun noOtherAppCanAddOrUndo() {
        val manager = context.packageManager
        assertFalse(manager.getActivityInfo(ComponentName(context, QuickAddActivity::class.java), 0).exported)
        assertFalse(manager.getReceiverInfo(ComponentName(context, QuickAddReceiver::class.java), 0).exported)
        assertFalse(manager.getReceiverInfo(ComponentName(context, LiveReceiver::class.java), 0).exported)
    }

    @Test
    fun itsOwnWordsAreThoseOfTheApp() {
        fun words(): Pair<String?, String?> {
            var found: Pair<String?, String?> = null to null
            instrumentation.runOnMainSync {
                val view = widget.views(R.layout.widget_wide, HomeWidget.HIDDEN)
                    .apply(context, FrameLayout(context))
                found = view.findViewById<TextView>(R.id.widget_line).text?.toString() to
                    view.findViewById<View>(R.id.widget_add).contentDescription?.toString()
            }
            return found
        }
        // Whatever the phone speaks, because there are no other files of words.
        assertEquals("Amounts are hidden" to "Add expense", words())
        AppWords(context).write(mapOf("add" to "खर्च जोड़ें", "hidden" to "रकम छिपी है"))
        assertEquals("रकम छिपी है" to "खर्च जोड़ें", words())
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N_MR1) {
            val shortcuts = context.getSystemService(android.content.pm.ShortcutManager::class.java)
            assertEquals("खर्च जोड़ें", shortcuts.dynamicShortcuts.single().shortLabel.toString())
        }
    }

    @Test
    fun theLayoutFitsTheSize() {
        assertEquals(R.layout.widget_row, HomeWidget.layoutFor(0, 0))
        assertEquals(R.layout.widget_row, HomeWidget.layoutFor(130, 70))
        assertEquals(R.layout.widget_tall, HomeWidget.layoutFor(130, 160))
        assertEquals(R.layout.widget_wide, HomeWidget.layoutFor(300, 90))
        assertEquals(R.layout.widget_row, HomeWidget.layoutFor(300, 60))
    }

    @Test
    fun aWishIsFollowedOnce() {
        assertNull(AddExpense.take())
        AddExpense.ask()
        assertTrue(AddExpense.isAsked)
        assertEquals(AddExpense.ADD, AddExpense.take())
        assertNull(AddExpense.take())
        AddExpense.ask(AddExpense.ADD_LIVE)
        assertEquals(AddExpense.ADD_LIVE, AddExpense.take())
        AddExpense.ask("something else")
        assertEquals(AddExpense.ADD, AddExpense.take())
    }

    @Test
    fun noOtherAppCanAskForThePage() {
        val manager = context.packageManager
        val page = manager.getActivityInfo(ComponentName(context, AddExpenseActivity::class.java), 0)
        assertFalse(page.exported)
        val receiver = manager.getReceiverInfo(ComponentName(context, HomeWidgetProvider::class.java), 0)
        assertFalse(receiver.exported)
        // Android's own quick settings have to reach the tile, and nobody else.
        val tile = manager.getServiceInfo(
            ComponentName(context, AddExpenseTile::class.java), PackageManager.GET_META_DATA,
        )
        assertEquals("android.permission.BIND_QUICK_SETTINGS_TILE", tile.permission)
        // The wish names its own activity and carries nothing with it.
        val intent = AddExpense.intent(context)
        assertEquals(AddExpenseActivity::class.java.name, intent.component?.className)
        assertNull(intent.extras)
        assertNull(intent.data)
    }

    /** Or a tap on the icon while a file picker is open starts a second copy. */
    @Test
    fun addingStartsTheAppAsItsIconDoes() {
        val icon = context.packageManager.getLaunchIntentForPackage(context.packageName)!!
            .setPackage(null)
        assertTrue(AddExpense.appIntent(context).filterEquals(icon))
    }

    @Test
    fun theIconOffersToAdd() {
        assumeTrue(Build.VERSION.SDK_INT >= Build.VERSION_CODES.N_MR1)
        AddExpense.offerShortcut(context)
        val shortcuts = context.getSystemService(android.content.pm.ShortcutManager::class.java)
        val add = shortcuts.dynamicShortcuts.single()
        assertEquals("Add expense", add.shortLabel.toString())
        assertEquals(Intent.ACTION_VIEW, add.intent?.action)
        assertNotNull(add.intent?.component)
    }
}
