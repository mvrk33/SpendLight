package io.github.mvrk33.spendlight

import android.app.LocaleManager
import android.content.Context
import android.os.Build
import android.os.LocaleList

/**
 * The language that was chosen for this app, or null when none was. The app then speaks English.
 *
 * Since version 13 Android has a setting for this itself, and that one counts.
 * Older versions get a small file. It has to be known while the database is
 * closed, and says nothing about the user's money.
 */
class AppLanguage(private val context: Context) {
    private val file = context.getSharedPreferences("language", Context.MODE_PRIVATE)

    fun read(): String? {
        val stored = file.getString(NAME, null)
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) return stored
        // Chosen before the phone was updated to version 13.
        if (stored != null) write(stored)
        val locales = context.getSystemService(LocaleManager::class.java).applicationLocales
        return if (locales.isEmpty) null else locales[0].language
    }

    fun write(language: String?) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            file.edit().clear().commit()
            context.getSystemService(LocaleManager::class.java).applicationLocales =
                LocaleList.forLanguageTags(language ?: "")
        } else if (!file.edit().putString(NAME, language).commit()) {
            throw IllegalStateException("Could not store the language")
        }
    }

    private companion object {
        const val NAME = "chosen"
    }
}

/**
 * The words that Android shows for the app while it is not running: on the plus
 * of the widget, in the menu of its icon and in the quick settings. The app hands
 * them over in its own language. Until then they are English, as in widget.xml,
 * and never follow the language of the phone.
 */
internal class AppWords(private val context: Context) {
    private val file = context.getSharedPreferences("words", Context.MODE_PRIVATE)

    val add: String get() = file.getString(ADD, null) ?: context.getString(R.string.add_expense)
    val hidden: String
        get() = file.getString(HIDDEN, null) ?: context.getString(R.string.widget_hidden)

    /** On a widget that is new, until the app has told what is left. */
    val open: String
        get() = file.getString(OPEN, null) ?: context.getString(R.string.widget_open)

    val undo: String get() = file.getString(UNDO, null) ?: context.getString(R.string.widget_undo)

    /** After something was added. [what] is empty while amounts are hidden. */
    fun added(what: String): String = if (what.isEmpty()) {
        file.getString(ADDED, null) ?: context.getString(R.string.widget_added)
    } else {
        (file.getString(ADDED_WHAT, null) ?: context.getString(R.string.widget_added_what))
            .replace(PLACE, what)
    }

    /** In place of the usual label, as long as something is not counted yet. */
    val waiting: String
        get() = file.getString(WAITING, null) ?: context.getString(R.string.widget_waiting)

    // For the smaller widgets, while they may show nothing else.

    fun titleOf(kind: CardKind): String =
        file.getString(TITLE + kind.key, null) ?: context.getString(TITLES.getValue(kind))

    val tapToSee: String get() = of("tapToSee", R.string.card_tap_to_see)
    val yes: String get() = of("yes", R.string.card_yes)
    val no: String get() = of("no", R.string.card_no)

    /** Below what was ticked off, until the app has saved it. */
    val waits: String get() = of("waits", R.string.card_waits)

    /** Below an amount, as long as something is not counted yet. */
    val uncounted: String get() = of("uncounted", R.string.card_uncounted)
    val other: String get() = of("other", R.string.card_other)
    val list: String get() = of("list", R.string.card_activity)

    private fun of(name: String, english: Int): String =
        file.getString(name, null) ?: context.getString(english)

    /** What is missing in [words] stays English. */
    fun write(words: Map<String, String>) {
        val known = words.filterKeys { it in KNOWN }
        if (known.all { (name, word) -> file.getString(name, null) == word }) return
        if (!file.edit().apply { known.forEach { (name, word) -> putString(name, word) } }.commit()) {
            throw IllegalStateException("Could not store the words")
        }
        AddExpense.offerShortcut(context)
        // The tile asks for its name each time it comes into sight.
        HomeWidget(context).draw()
        WidgetCards(context).draw()
    }

    /** Back to English. */
    fun clear() {
        file.edit().clear().commit()
    }

    private companion object {
        const val ADD = "add"
        const val HIDDEN = "hidden"
        const val OPEN = "open"
        const val UNDO = "undo"
        const val ADDED = "added"
        const val ADDED_WHAT = "addedWhat"
        const val WAITING = "waiting"
        const val TITLE = "title."
        val KNOWN = setOf(
            ADD, HIDDEN, OPEN, UNDO, ADDED, ADDED_WHAT, WAITING,
            "tapToSee", "yes", "no", "waits", "uncounted", "other", "list",
        ) + CardKind.entries.map { TITLE + it.key }

        /** English, whatever the phone speaks. */
        val TITLES = mapOf(
            CardKind.TODAY to R.string.card_title_today,
            CardKind.BILL to R.string.card_title_bill,
            CardKind.QUICK_ADD to R.string.add_expense,
            CardKind.GOALS to R.string.card_title_goals,
            CardKind.OCCASION to R.string.card_title_occasion,
            CardKind.WEEK to R.string.card_title_week,
            CardKind.FESTIVALS to R.string.card_title_festivals,
            CardKind.WHERE_IT_WENT to R.string.card_title_where,
            CardKind.SPLIT to R.string.card_title_split,
            CardKind.LOAN to R.string.card_title_loan,
            CardKind.SLIM to R.string.card_title_slim,
        )

        /** Where a name goes. The app hands it over in the same place. */
        const val PLACE = "{}"
    }
}
