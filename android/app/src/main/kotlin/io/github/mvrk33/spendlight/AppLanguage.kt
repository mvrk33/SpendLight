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
    }

    /** Back to English. */
    fun clear() {
        file.edit().clear().commit()
    }

    private companion object {
        const val ADD = "add"
        const val HIDDEN = "hidden"
        const val UNDO = "undo"
        const val ADDED = "added"
        const val ADDED_WHAT = "addedWhat"
        const val WAITING = "waiting"
        val KNOWN = setOf(ADD, HIDDEN, UNDO, ADDED, ADDED_WHAT, WAITING)

        /** Where a name goes. The app hands it over in the same place. */
        const val PLACE = "{}"
    }
}
