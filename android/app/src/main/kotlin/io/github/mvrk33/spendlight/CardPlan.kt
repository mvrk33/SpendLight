package io.github.mvrk33.spendlight

import org.json.JSONArray
import org.json.JSONObject

/**
 * The smaller widgets. The app and the files know them by their [key], so those
 * stay the same for good. [ground] is what they stand on where they show no list,
 * and [icon] is on them while they may show nothing else.
 */
enum class CardKind(
    val key: String, val icon: String, val ground: Int,
    val shape: Shape = Shape.SMALL, val row: Int = 0, val rowHeight: Int = 0,
) {
    TODAY("today", "wallet", R.drawable.card_green),
    BILL("bill", "calendar", R.drawable.card_orange),
    QUICK_ADD("quickAdd", "bag", R.drawable.card_blue, Shape.QUICK),
    GOALS("goals", "flag", R.drawable.card_green, Shape.LIST, R.layout.card_row_goal, 34),
    OCCASION("occasion", "fireworks", R.drawable.card_red),
    WEEK("week", "bars", R.drawable.card_navy, Shape.WEEK),
    FESTIVALS("festivals", "fireworks", R.drawable.card_blue, Shape.LIST, R.layout.card_row_date, 36),
    WHERE_IT_WENT("whereItWent", "bars", R.drawable.card_navy, Shape.LIST, R.layout.card_row_where, 27),
    SPLIT("split", "split", R.drawable.card_teal),
    LOAN("loan", "bank", R.drawable.card_brown),
    SLIM("slim", "wallet", R.drawable.card_blue, Shape.SLIM),
    ;

    enum class Shape { SMALL, LIST, WEEK, QUICK, SLIM }

    /** Whether it needs the file with amounts at all. */
    val needsFile: Boolean get() = this != QUICK_ADD

    companion object {
        fun of(key: String?): CardKind? = entries.firstOrNull { it.key == key }
    }
}

/**
 * Reads what the open app has worked out: for each widget the days from one to
 * another, and what it says on them. Nothing here needs a phone.
 */
internal object CardPlan {
    /** The same as `cardKey` in the app. [occasion] is empty for the next one. */
    fun keyOf(kind: CardKind, occasion: String): String =
        if (kind == CardKind.OCCASION) "${kind.key}:$occasion" else kind.key

    private fun spans(plan: JSONObject, key: String): List<JSONObject> {
        val all = plan.optJSONObject("cards")?.optJSONArray(key) ?: return emptyList()
        return (0 until all.length()).mapNotNull(all::optJSONObject)
    }

    /** Null when nothing true can be said on that [day]. */
    fun cardOn(plan: JSONObject, key: String, day: String): JSONObject? =
        // Days are written so that their order is that of their letters.
        spans(plan, key).firstOrNull { it.optString("from") <= day && day <= it.optString("until") }
            ?.optJSONObject("card")

    /** Whether any widget has to say something else once [day] is over. */
    fun changesAfter(plan: JSONObject, day: String): Boolean {
        val cards = plan.optJSONObject("cards") ?: return false
        return cards.keys().asSequence().any { key ->
            spans(plan, key).any { it.optString("until") >= day }
        }
    }

    /** What can be ticked off, by its [id], as long as a widget offers it on that [day]. */
    fun tapOn(plan: JSONObject, day: String, id: String): JSONObject? {
        val cards = plan.optJSONObject("cards") ?: return null
        return cards.keys().asSequence()
            .mapNotNull { cardOn(plan, it, day)?.optJSONObject("tap") }
            .firstOrNull { it.optString("id") == id && !it.optBoolean("inApp") }
    }

    /**
     * The IDs of what can be ticked off and changes nothing on a widget of this
     * [kind]. A bill counts in what is left before it is paid, but where the money
     * went only once it is. The week has no bills, and what somebody gives back is no
     * spending.
     */
    fun ticksWithoutEffect(plan: JSONObject, kind: CardKind): Set<String> = when (kind) {
        CardKind.WHERE_IT_WENT -> ticks(plan) { it != PAID }
        CardKind.WEEK -> ticks(plan) { true }
        else -> ticks(plan) { it == PAID }
    }

    private const val PAID = "paid"

    private fun ticks(plan: JSONObject, isMeant: (String) -> Boolean): Set<String> {
        val cards = plan.optJSONObject("cards") ?: return emptySet()
        return cards.keys().asSequence().flatMap { spans(plan, it) }
            .mapNotNull { it.optJSONObject("card")?.optJSONObject("tap") }
            .filter { isMeant(it.optString("kind")) }.map { it.optString("id") }.toSet()
    }

    /** Only what the widgets with these [keys] need, or null when that is everything. */
    fun without(plan: JSONObject, keys: Set<String>): JSONObject? {
        val cards = plan.optJSONObject("cards") ?: return null
        val gone = cards.keys().asSequence().filter { it !in keys }.toList()
        if (gone.isEmpty()) return null
        gone.forEach(cards::remove)
        return plan
    }

    /**
     * What goes into the inbox. The ID is that of the tap, and it is the same
     * however often it is tapped, so it can only be there once.
     */
    fun entryOf(tap: JSONObject, now: Long): JSONObject = JSONObject()
        .put("id", tap.getString("id"))
        .put("kind", tap.getString("kind"))
        .put("about", tap.getString("about"))
        .put("amount", tap.getLong("amount"))
        .put("day", HomeWidget.dayOf(now))
        .put("at", now)
}

/** One day of a widget, ready to be drawn. */
internal data class Card(
    val title: String = "",
    val big: String = "",
    val line: String = "",
    val foot: String = "",
    val bar: Int? = null,
    val icon: String = "",
    val isOver: Boolean = false,
    val hasUnit: Boolean = false,
    /** Whether what waits in the inbox will change it. */
    val counts: Boolean = false,
    /** The ID of a tap on another widget that will change it as well. */
    val waitsFor: String? = null,
    val rows: List<Row> = emptyList(),
    val week: List<Day> = emptyList(),
    val said: String = "",
    val tap: JSONObject? = null,
    val about: String? = null,
) {
    data class Row(
        val name: String, val icon: String, val detail: String, val end: String,
        val bar: Int, val isWish: Boolean, val about: String?,
    )

    data class Day(val name: String, val height: Int, val isToday: Boolean)

    /** Where there is no room for a list, its first line stands for it. */
    fun inShort(): Card {
        val first = rows.firstOrNull() ?: return this
        return copy(
            big = first.name,
            line = listOf(first.detail, first.end).filter(String::isNotEmpty).joinToString(", "),
            bar = first.bar.takeIf { it >= 0 },
            icon = first.icon,
            rows = emptyList(),
        )
    }

    /** For a screen reader, which would otherwise read parts that are cut out here. */
    fun spoken(): String = said.ifEmpty {
        (listOf(title, big, line, foot) +
            rows.flatMap { listOf(it.name, it.detail, it.end) })
            .filter(String::isNotEmpty).joinToString(", ")
    }

    companion object {
        fun from(json: JSONObject): Card = Card(
            title = json.optString("title"),
            big = json.optString("big"),
            line = json.optString("line"),
            foot = json.optString("foot"),
            bar = if (json.has("bar")) json.optInt("bar") else null,
            icon = json.optString("icon"),
            isOver = json.optBoolean("over"),
            hasUnit = json.optBoolean("unit"),
            counts = json.optBoolean("counts"),
            waitsFor = json.optString("waitsFor").ifEmpty { null },
            rows = all(json.optJSONArray("rows")).map {
                Row(
                    name = it.optString("name"),
                    icon = it.optString("icon"),
                    detail = it.optString("detail"),
                    end = it.optString("end"),
                    bar = it.optInt("bar", -1),
                    isWish = it.optBoolean("wish"),
                    about = it.optString("about").ifEmpty { null },
                )
            },
            week = all(json.optJSONArray("week")).map {
                Day(it.optString("name"), it.optInt("height"), it.optBoolean("today"))
            },
            said = json.optString("said"),
            tap = json.optJSONObject("tap"),
            about = json.optString("about").ifEmpty { null },
        )

        private fun all(array: JSONArray?): List<JSONObject> =
            if (array == null) emptyList() else (0 until array.length()).mapNotNull(array::optJSONObject)
    }
}

/**
 * The question before anything is ticked off. It is only kept in memory, and only
 * for a moment: an old "Yes" that still stands on the home screen asks again. The
 * second half of a double tap is no answer.
 */
internal class Asking(private val clock: () -> Long) {
    private var id: String? = null
    private var at = 0L

    @Synchronized
    fun ask(id: String) {
        this.id = id
        at = clock()
    }

    @Synchronized
    fun stop() {
        id = null
    }

    @Synchronized
    fun isAsked(id: String): Boolean = this.id == id && clock() - at < LASTS

    @Synchronized
    fun mayAnswer(id: String): Boolean = isAsked(id) && clock() - at >= SLIP

    companion object {
        const val LASTS = 12_000L
        const val SLIP = 600L
    }
}
