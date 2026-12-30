package io.github.mvrk33.spendlight

import android.app.Activity
import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.BroadcastReceiver
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.os.SystemClock
import java.io.File
import java.io.FileOutputStream
import org.json.JSONObject

/**
 * The smaller widgets on the home screen, beside [HomeWidget]. They follow the
 * same rules: the database is closed while the app is locked, so what each one
 * says on each of the coming days is kept in one small file outside it. That file
 * is only there while one of them is on the home screen and the user wants amounts
 * there, and it holds only what those that are there need.
 */
class WidgetCards(private val context: Context) {
    /** What a widget shows now. */
    internal sealed interface Shown {
        data class Today(val card: Card) : Shown

        /** Not allowed: dots, and no names. */
        object Hidden : Shown

        /** Nothing true can be said any more, or yet. */
        data class Later(val words: String) : Shown
    }

    private val file = File(context.noBackupFilesDir, "widget_cards.json")

    /** Left behind when the phone stops the app in the middle of writing. */
    private val temporary = File(file.path + ".tmp")
    private val manager: AppWidgetManager? = AppWidgetManager.getInstance(context)
    private val alarms = context.getSystemService(AlarmManager::class.java)
    private val words = AppWords(context)
    private val state = context.getSharedPreferences("widget_cards", Context.MODE_PRIVATE)

    private fun providerOf(kind: CardKind) =
        ComponentName(context, PROVIDERS.getValue(kind))

    private fun ids(kind: CardKind): IntArray = manager?.getAppWidgetIds(providerOf(kind)) ?: IntArray(0)

    private fun used(): List<CardKind> = CardKind.entries.filter { ids(it).isNotEmpty() }

    /** Empty for whichever comes next. */
    private fun occasionOf(id: Int): String = state.getString(OCCASION + id, null) ?: ""

    fun status(): Map<String, Any> = mapOf(
        "kinds" to used().map(CardKind::key),
        "occasions" to ids(CardKind.OCCASION).associateWith(::occasionOf),
    )

    /** The phone asks the user. Nothing happens on a no. */
    fun add(key: String, occasion: String?) {
        val kind = CardKind.of(key) ?: return
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        wished = occasion?.let { it to SystemClock.elapsedRealtime() }
        manager?.requestPinAppWidget(providerOf(kind), null, null)
    }

    fun choose(id: Int, occasion: String?) {
        state.edit().putString(OCCASION + id, occasion ?: "").commit()
        // What the new one says is told by the app right after this.
        draw()
    }

    /** A widget that Android has just made. It can be for an occasion that was chosen before. */
    internal fun begin(ids: IntArray) {
        val new = ids.filterNot { state.contains(OCCASION + it) }
        if (new.isEmpty()) return
        val occasion = wished?.takeIf { SystemClock.elapsedRealtime() - it.second < WISH_LASTS }?.first
        wished = null
        state.edit().apply { new.forEach { putString(OCCASION + it, occasion ?: "") } }.commit()
        HomeWidget.onChanged?.invoke()
    }

    /** Replaces everything they may say. */
    fun replace(plan: String, now: Long = System.currentTimeMillis()) = synchronized(lock) {
        // The last one may have been removed a moment ago.
        if (used().none { it.needsFile }) return@synchronized forget()
        store(JSONObject(plan))
        setHidden(false)
        draw(now)
    }

    /** Back to dots, without names. */
    fun clear() = synchronized(lock) {
        try {
            remove()
        } finally {
            setHidden(true)
            draw()
        }
    }

    /** Some were removed, and nobody needs any more what they showed. */
    internal fun drop(ids: IntArray = IntArray(0)) = synchronized(lock) {
        state.edit().apply { ids.forEach { remove(OCCASION + it) } }.commit()
        if (used().none { it.needsFile }) return@synchronized forget()
        val plan = read() ?: return@synchronized
        CardPlan.without(plan, keys())?.let(::store)
    }

    /** One that is added again later starts anew. */
    private fun forget() {
        remove()
        setHidden(false)
        draw()
    }

    private fun remove() {
        alarms.cancel(alarm(NEXT_DAY))
        val kept = listOf(file, temporary).filter { it.exists() && !it.delete() }
        if (kept.isNotEmpty()) throw IllegalStateException("Could not delete")
    }

    private fun setHidden(isHidden: Boolean) {
        if (state.getBoolean(HIDDEN, false) != isHidden) state.edit().putBoolean(HIDDEN, isHidden).commit()
    }

    private fun keys(): Set<String> = used().flatMap { kind ->
        if (kind == CardKind.OCCASION) ids(kind).map { CardPlan.keyOf(kind, occasionOf(it)) }
        else listOf(kind.key)
    }.toSet()

    private fun store(plan: JSONObject) {
        try {
            FileOutputStream(temporary).use { out ->
                out.write(plan.toString().toByteArray())
                out.flush()
                out.fd.sync()
            }
            if (!temporary.renameTo(file)) throw IllegalStateException("Could not store")
        } catch (e: Exception) {
            temporary.delete()
            // Amounts that are no longer right are worse than none.
            file.delete()
            throw e
        }
    }

    /** Null without a file. A damaged one counts as none. */
    private fun read(): JSONObject? = try {
        if (file.exists()) JSONObject(file.readText()) else null
    } catch (_: Exception) {
        null
    }

    /** Whether amounts and names may be seen. */
    internal val showsAmounts: Boolean get() = file.exists()

    internal fun shownAt(kind: CardKind, occasion: String, now: Long): Shown {
        val plan = read()
            ?: return if (state.getBoolean(HIDDEN, false)) Shown.Hidden else Shown.Later(words.open)
        val card = CardPlan.cardOn(plan, CardPlan.keyOf(kind, occasion), HomeWidget.dayOf(now))
            ?: return Shown.Later(plan.optString("later").ifEmpty { words.open })
        return Shown.Today(Card.from(card))
    }

    /** See [CardPlan.ticksWithoutEffect]. */
    internal fun ticksWithoutEffect(kind: CardKind): Set<String> =
        read()?.let { CardPlan.ticksWithoutEffect(it, kind) } ?: emptySet()

    /** What was tapped, or null when it is not offered any more. */
    internal fun tapped(id: String, now: Long): JSONObject? = synchronized(lock) {
        read()?.let { CardPlan.tapOn(it, HomeWidget.dayOf(now), id) }
    }

    /** Shows what is right at [now], and comes again when the next day begins. */
    fun draw(now: Long = System.currentTimeMillis()) = synchronized(lock) {
        drawEach(used().associateWith(::ids), now)
    }

    /** Only these, when it is about nothing else. */
    internal fun draw(kind: CardKind, ids: IntArray) = synchronized(lock) {
        drawEach(mapOf(kind to ids), System.currentTimeMillis())
    }

    private fun drawEach(widgets: Map<CardKind, IntArray>, now: Long) {
        val manager = manager ?: return
        if (widgets.values.all { it.isEmpty() }) return
        try {
            val views = CardViews(context)
            for ((kind, ids) in widgets) {
                for (id in ids) {
                    val shown = if (kind.needsFile) shownAt(kind, occasionOf(id), now) else Shown.Hidden
                    manager.updateAppWidget(id, views.viewsFor(kind, id, shown, manager.getAppWidgetOptions(id)))
                }
            }
        } finally {
            val plan = read()
            if (plan != null && CardPlan.changesAfter(plan, HomeWidget.dayOf(now))) {
                // Needs no permission, and does not wake a phone that nobody looks at.
                alarms.setWindow(AlarmManager.RTC, HomeWidget.nextMidnight(now), WINDOW, alarm(NEXT_DAY))
            } else {
                alarms.cancel(alarm(NEXT_DAY))
            }
        }
    }

    /** Takes the question away again, also if the app is stopped before. */
    internal fun drawLater() {
        alarms.setWindow(AlarmManager.RTC, System.currentTimeMillis() + Asking.LASTS, WINDOW, alarm(LATER))
        Handler(Looper.getMainLooper()).postDelayed({
            try {
                draw()
            } catch (_: Exception) {
                // The alarm comes as well.
            }
        }, Asking.LASTS + 100)
    }

    /** By way of the provider of [HomeWidget], which draws these as well. */
    private fun alarm(request: Int): PendingIntent = PendingIntent.getBroadcast(
        context, request,
        Intent(context, HomeWidgetProvider::class.java).setAction(HomeWidget.ACTION_NEXT_DAY),
        HomeWidget.FLAGS,
    )

    internal companion object {
        private const val HIDDEN = "hidden"
        private const val OCCASION = "occasion_"
        private const val NEXT_DAY = 2
        private const val LATER = 3
        private const val WINDOW = 10 * 60_000L

        /** How long the phone may take to ask the user. */
        private const val WISH_LASTS = 120_000L

        /** The occasion for a widget that is about to be added. */
        @Volatile private var wished: Pair<String, Long>? = null

        val asking = Asking(SystemClock::elapsedRealtime)

        /** The providers and the open app can both be at work. */
        private val lock = Any()

        private val PROVIDERS = mapOf<CardKind, Class<out CardProvider>>(
            CardKind.TODAY to TodayCard::class.java,
            CardKind.BILL to BillCard::class.java,
            CardKind.QUICK_ADD to QuickAddCard::class.java,
            CardKind.GOALS to GoalsCard::class.java,
            CardKind.OCCASION to OccasionCard::class.java,
            CardKind.WEEK to WeekCard::class.java,
            CardKind.FESTIVALS to FestivalsCard::class.java,
            CardKind.WHERE_IT_WENT to WhereItWentCard::class.java,
            CardKind.SPLIT to SplitCard::class.java,
            CardKind.LOAN to LoanCard::class.java,
            CardKind.SLIM to SlimCard::class.java,
        )
    }
}

/** Runs without starting the app itself. */
abstract class CardProvider(private val kind: CardKind) : AppWidgetProvider() {
    private fun cards(context: Context) = WidgetCards(context.applicationContext)

    override fun onReceive(context: Context, intent: Intent) {
        try {
            super.onReceive(context, intent)
        } catch (_: Exception) {
            // "Spendlight stopped" would help nobody here. The next start of the
            // app writes everything again.
        }
    }

    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        val cards = cards(context)
        if (kind == CardKind.OCCASION) cards.begin(ids)
        cards.draw(kind, ids)
    }

    override fun onAppWidgetOptionsChanged(
        context: Context, manager: AppWidgetManager, id: Int, options: Bundle,
    ) = cards(context).draw(kind, intArrayOf(id))

    /** Android asks for the first drawing by itself, with [onUpdate]. */
    override fun onEnabled(context: Context) {
        HomeWidget.onChanged?.invoke()
    }

    override fun onDeleted(context: Context, ids: IntArray) {
        try {
            cards(context).drop(ids)
        } finally {
            if (kind == CardKind.OCCASION) HomeWidget.onChanged?.invoke()
        }
    }

    override fun onDisabled(context: Context) {
        try {
            cards(context).drop()
        } finally {
            HomeWidget.onChanged?.invoke()
        }
    }
}

class TodayCard : CardProvider(CardKind.TODAY)
class BillCard : CardProvider(CardKind.BILL)
class QuickAddCard : CardProvider(CardKind.QUICK_ADD)
class GoalsCard : CardProvider(CardKind.GOALS)
class OccasionCard : CardProvider(CardKind.OCCASION)
class WeekCard : CardProvider(CardKind.WEEK)
class FestivalsCard : CardProvider(CardKind.FESTIVALS)
class WhereItWentCard : CardProvider(CardKind.WHERE_IT_WENT)
class SplitCard : CardProvider(CardKind.SPLIT)
class LoanCard : CardProvider(CardKind.LOAN)
class SlimCard : CardProvider(CardKind.SLIM)

/**
 * Android opens this when a widget for an occasion is added, and when it is held
 * to change it. The names are in the encrypted database, so the page to choose is
 * in the app, after its PIN. Until then the widget shows the next one.
 */
class OccasionCardActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val none = AppWidgetManager.INVALID_APPWIDGET_ID
        val id = intent.getIntExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, none)
        if (id != none) {
            setResult(RESULT_OK, Intent().putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, id))
            // Android leaves the first drawing to the one that asks.
            try {
                WidgetCards(applicationContext).apply {
                    begin(intArrayOf(id))
                    draw(CardKind.OCCASION, intArrayOf(id))
                }
            } catch (_: Exception) {
                // It is drawn again when the app has told what it may say.
            }
            AddExpense.askCard(CardKind.OCCASION.key, CHOOSE + id)
            startActivity(AddExpense.appIntent(this))
        }
        finish()
    }

    private companion object {
        /** The same as `chooseFor` in the app. */
        const val CHOOSE = "choose:"
    }
}

/**
 * "Paid" or "Got it" on a widget. The first tap only asks, and nothing is noted
 * without a "Yes" to that. No other app can send either.
 */
class CardTapReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val app = context.applicationContext
        val id = intent.getStringExtra(EXTRA) ?: return
        val quick = QuickAdd(app)
        val cards = WidgetCards(app)
        try {
            when (intent.action) {
                ACTION_ASK -> ask(cards, quick, id)
                ACTION_YES -> answer(cards, quick, id)
                ACTION_NO -> {
                    WidgetCards.asking.stop()
                    quick.redraw()
                }
            }
        } catch (_: Exception) {
            // Nothing was noted, and the widget does not say so either.
            quick.redraw()
        }
    }

    private fun answer(cards: WidgetCards, quick: QuickAdd, id: String) {
        val asking = WidgetCards.asking
        if (!asking.isAsked(id)) return ask(cards, quick, id)
        // The second half of a double tap.
        if (!asking.mayAnswer(id)) return
        asking.stop()
        val now = System.currentTimeMillis()
        val tap = cards.tapped(id, now)
        if (tap == null || !quick.tick(CardPlan.entryOf(tap, now))) quick.redraw()
    }

    private fun ask(cards: WidgetCards, quick: QuickAdd, id: String) {
        // With a lock that is new since it was drawn, the next tap opens the app.
        if (quick.mayAdd()) {
            WidgetCards.asking.ask(id)
            cards.drawLater()
        }
        quick.redraw()
    }

    internal companion object {
        const val ACTION_ASK = "io.github.mvrk33.spendlight.CARD_ASK"
        const val ACTION_YES = "io.github.mvrk33.spendlight.CARD_YES"
        const val ACTION_NO = "io.github.mvrk33.spendlight.CARD_NO"
        private const val EXTRA = "about"

        fun pending(context: Context, request: Int, action: String, id: String): PendingIntent =
            PendingIntent.getBroadcast(
                context, request,
                Intent(context, CardTapReceiver::class.java).setAction(action).putExtra(EXTRA, id),
                HomeWidget.FLAGS,
            )
    }
}
