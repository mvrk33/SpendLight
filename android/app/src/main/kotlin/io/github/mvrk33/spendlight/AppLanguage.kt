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

    fun write(add: String, hidden: String) {
        if (add == this.add && hidden == this.hidden) return
        if (!file.edit().putString(ADD, add).putString(HIDDEN, hidden).commit()) {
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
    }
}
