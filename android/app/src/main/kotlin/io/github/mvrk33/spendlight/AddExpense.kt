package io.github.mvrk33.spendlight

import android.app.Activity
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.pm.ShortcutInfo
import android.content.pm.ShortcutManager
import android.graphics.drawable.Icon
import android.os.Build
import android.os.Bundle
import android.os.SystemClock
import android.service.quicksettings.Tile
import android.service.quicksettings.TileService

/**
 * The wish to add an expense, from the widget, the icon of the app or the quick
 * settings, until the app has taken it.
 *
 * [MainActivity] has to be open to every app, because the home screen starts it.
 * So the wish is not part of what it is started with, where any app could put
 * it. It is only kept in here, and only [AddExpenseActivity] sets it, which no
 * other app can start. The app asks for the PIN first in any case.
 */
internal object AddExpense {
    /** Longer than the slowest start. A wish that is older was never followed. */
    private const val LASTS = 60_000L
    private const val SHORTCUT = "add_expense"

    /** An ordinary expense. */
    const val ADD = "add"

    /** One for what the live notification keeps in view, and only its page. */
    const val ADD_LIVE = "addLive"
    const val OPEN_LIVE = "openLive"

    /** A usual one that was tapped on the widget and waits for the PIN. */
    const val ADD_USUAL = "addUsual"

    /** In the small sheet, or in the app where the PIN comes first. */
    const val QUICK = "quick"

    /** The page of a smaller widget, see [askCard]. */
    const val OPEN_CARD = "openCard"

    /** Which widget that is, and the ID of what it is about. */
    const val CARD = "card"
    const val ABOUT = "about"

    /** The built-in category that was tapped, for [QUICK]. */
    const val CATEGORY = "category"

    private var askedAt: Long? = null
    private var what = ADD
    private var card: Map<String, String?>? = null

    val isAsked: Boolean
        get() = askedAt?.let { SystemClock.elapsedRealtime() - it < LASTS } ?: false

    /** Whatever is not known counts as an ordinary expense. */
    fun ask(what: String? = ADD) {
        this.what = if (what == ADD_LIVE || what == OPEN_LIVE || what == ADD_USUAL) what else ADD
        askedAt = SystemClock.elapsedRealtime()
    }

    /** Only the kind of a widget and an ID: the app looks up everything else after the PIN. */
    fun askCard(kind: String?, about: String?) {
        card = mapOf("kind" to kind, "about" to about)
        what = OPEN_CARD
        askedAt = SystemClock.elapsedRealtime()
    }

    /** Goes with [OPEN_CARD], after that was taken. */
    fun takeCard(): Map<String, String?>? = card.also { card = null }

    /** What was asked for, only once. Null when nothing was. */
    fun take(): String? = (if (isAsked) what else null).also { askedAt = null }

    /** Says only [what], in its action, and never about which occasion. */
    fun intent(context: Context, what: String = ADD): Intent = Intent(context, AddExpenseActivity::class.java)
        .setAction(if (what == ADD) Intent.ACTION_VIEW else what)
        .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)

    /**
     * Starts the app the same way as its icon does. Android compares the two: if
     * they differed, a tap on the icon while a file picker is open would start the
     * app a second time on top of it.
     */
    fun appIntent(context: Context): Intent = Intent(context, MainActivity::class.java)
        .setAction(Intent.ACTION_MAIN)
        .addCategory(Intent.CATEGORY_LAUNCHER)
        // Closes a file picker that is on top, instead of starting the app a
        // second time.
        .addFlags(
            Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP or
                Intent.FLAG_ACTIVITY_SINGLE_TOP,
        )

    fun pending(context: Context, request: Int, what: String = ADD): PendingIntent =
        PendingIntent.getActivity(context, request, intent(context, what), HomeWidget.FLAGS)

    /**
     * For a long press on the icon. Made by the app and not in a file, because
     * the copy for checks has another name. Done at each start, and again when the
     * app speaks another language.
     */
    fun offerShortcut(context: Context) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.N_MR1) return
        try {
            val name = AppWords(context).add
            context.getSystemService(ShortcutManager::class.java)?.dynamicShortcuts = listOf(
                ShortcutInfo.Builder(context, SHORTCUT)
                    .setShortLabel(name)
                    .setLongLabel(name)
                    .setIcon(Icon.createWithResource(context, R.drawable.ic_shortcut_add))
                    .setIntent(intent(context))
                    .build(),
            )
        } catch (_: Exception) {
            // Some phones have no such menu. It is no reason not to start.
        }
    }
}

/** Shows nothing. It remembers the wish and hands over to the app, or to the sheet. */
class AddExpenseActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val quick = QuickAdd(applicationContext)
        val category = intent.getStringExtra(AddExpense.CATEGORY)
        when {
            intent.action == AddExpense.QUICK && quick.mayAdd() -> {
                startActivity(
                    Intent(this, QuickAddActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        .putExtra(AddExpense.CATEGORY, category),
                )
                return finish()
            }
            intent.action == AddExpense.QUICK && category != null ->
                AddExpense.askCard(CardKind.QUICK_ADD.key, category)
            intent.action == AddExpense.OPEN_CARD ->
                AddExpense.askCard(
                    intent.getStringExtra(AddExpense.CARD), intent.getStringExtra(AddExpense.ABOUT),
                )
            intent.action == AddExpense.ADD_USUAL -> {
                val key = intent.getStringExtra(QuickAddReceiver.EXTRA) ?: ""
                // After a slip the app only opens. It has the first one, or still
                // waits for the PIN with it.
                if (!QuickAdd.taps.isSlip(key)) {
                    val isThere = quick.hold(key, intent.getStringExtra(QuickAddReceiver.EXTRA_ID))
                    AddExpense.ask(if (isThere) AddExpense.ADD_USUAL else AddExpense.ADD)
                }
            }
            else -> AddExpense.ask(intent.action)
        }
        startActivity(AddExpense.appIntent(this))
        finish()
    }
}

/** The tile in the quick settings. */
class AddExpenseTile : TileService() {
    override fun onStartListening() {
        // It has no on and off. Without this some phones show it as switched off
        // for good.
        qsTile?.apply {
            state = Tile.STATE_INACTIVE
            label = AppWords(this@AddExpenseTile).add
            updateTile()
        }
    }

    override fun onClick() {
        // The phone's own lock comes before that of the app.
        if (isLocked) unlockAndRun(::open) else open()
    }

    @Suppress("DEPRECATION", "StartActivityAndCollapseDeprecated")
    private fun open() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            startActivityAndCollapse(AddExpense.pending(this, REQUEST))
        } else {
            startActivityAndCollapse(AddExpense.intent(this))
        }
    }

    private companion object {
        const val REQUEST = 21
    }
}
