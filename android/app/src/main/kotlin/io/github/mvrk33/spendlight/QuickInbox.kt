package io.github.mvrk33.spendlight

import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyProperties
import java.io.File
import java.io.FileOutputStream
import java.security.GeneralSecurityException
import java.security.KeyStore
import java.util.UUID
import javax.crypto.Cipher
import javax.crypto.KeyGenerator
import javax.crypto.SecretKey
import javax.crypto.spec.GCMParameterSpec

/**
 * The keys of the inbox, by number. One that does not come out is never replaced:
 * new expenses get the next number, and the old key is asked for again. Tests
 * bring keys of their own.
 */
internal interface Sealer {
    /** The highest number that was ever made and is still known, or 0. */
    fun newest(): Int

    /** Null when it is not there. Both that and an error can be temporary. */
    fun key(number: Int): SecretKey?

    fun create(number: Int): SecretKey
}

/**
 * New expenses from the home screen, until the app can take them.
 *
 * The database is closed while the app is, so each one waits in a file of its
 * own, encrypted with a key of Android Keystore that is for nothing else. Nothing
 * is ever read from it but by the open app.
 *
 * Each has an ID that also becomes the ID of the expense. One that is taken gets
 * another ending first, and its file only goes once it is saved. If the phone
 * stops the app in between, it comes again with the same ID, and the app knows it
 * already. So each counts exactly once.
 *
 * One that is undone after it was taken leaves its ID behind, with nothing else,
 * until the app has taken the expense back.
 *
 * [start] tells one start of the app from another.
 */
internal class QuickInbox(
    private val directory: File,
    private val sealer: Sealer,
    private val start: String = THIS_START,
    private val pause: (Long) -> Unit = Thread::sleep,
) {
    /** Without a [json], it could not be read in two starts of the app. */
    data class Entry(val id: String, val json: String?)

    private class Stored(val file: File, val id: String, val key: Int, val isTaken: Boolean)

    /**
     * With [isAgain] the ID can come again after it was undone, and then the latest
     * answer holds. That is so for what is ticked off, but not for an expense, which
     * gets a new ID each time.
     */
    fun add(id: String, json: String, isAgain: Boolean = false) = synchronized(lock) {
        require(ID.matches(id)) { "Invalid ID" }
        val there = stored()
        val old = there.filter { it.id == id }
        val wasUndone = undoneFile(id).exists()
        // Tapped twice, or undone already.
        if (wasUndone && !isAgain || old.isNotEmpty() && !wasUndone) return@synchronized
        if (!directory.isDirectory && !directory.mkdirs()) throw IllegalStateException("No storage")
        val (number, key) = keyToSeal(there)
        val cipher = Cipher.getInstance(TRANSFORMATION)
        cipher.init(Cipher.ENCRYPT_MODE, key)
        // It cannot be passed off as another one.
        cipher.updateAAD(id.toByteArray())
        val sealed = cipher.doFinal(json.toByteArray())
        check(cipher.iv.size == IV_BYTES)
        val temporary = File(directory, "$id.tmp")
        try {
            FileOutputStream(temporary).use { out ->
                out.write(cipher.iv)
                out.write(sealed)
                out.flush()
                out.fd.sync()
            }
            val file = File(directory, nameOf(id, number) + WAITING)
            if (!temporary.renameTo(file)) throw IllegalStateException("Could not store")
            if (wasUndone) {
                // If the app has saved the old one, it knows the new one by its ID.
                for (one in old) if (one.file != file) remove(one.file)
                remove(failedFile(id))
                remove(undoneFile(id))
            }
        } finally {
            temporary.delete()
        }
    }

    /**
     * It holds in any case. One that the app has taken may be an expense by now,
     * and then the app has to take it back, see [undone]. Whether that is so.
     */
    fun undo(id: String): Boolean = synchronized(lock) {
        if (!ID.matches(id)) return@synchronized false
        val one = stored().firstOrNull { it.id == id }
        if (one != null && !one.isTaken && one.file.delete()) {
            failedFile(id).delete()
            return@synchronized false
        }
        if (!directory.isDirectory && !directory.mkdirs()) throw IllegalStateException("No storage")
        undoneFile(id).writeText("")
        true
    }

    /** IDs of expenses that the app has to take back. They stay until [forgetUndone]. */
    fun undone(): List<String> = synchronized(lock) {
        directory.listFiles().orEmpty().map { it.name }.filter { it.endsWith(UNDONE) }
            .map { it.removeSuffix(UNDONE) }
    }

    fun forgetUndone(ids: List<String>) = synchronized(lock) {
        // Also a file that the app had no time to delete, or it would come back.
        done(ids)
        for (id in ids) if (ID.matches(id)) remove(undoneFile(id))
    }

    /** Whether the app has not saved all of them. Those in [except] do not matter. */
    fun isWaiting(except: Set<String> = emptySet()): Boolean = synchronized(lock) {
        val undone = undone()
        stored().any { it.id !in undone && it.id !in except }
    }

    /** Whether the one with this [id] waits, or is just being saved. */
    fun has(id: String): Boolean = synchronized(lock) {
        stored().any { it.id == id } && !undoneFile(id).exists()
    }

    /**
     * All that can be read, the oldest first. They stay until [done]. One that
     * cannot be read stays as well, and only comes, without its text, when it
     * fails again in a later start of the app.
     */
    fun take(): List<Entry> = synchronized(lock) {
        val undone = undone()
        val taken = stored().filter { it.id !in undone }.map { one ->
            if (one.isTaken) return@map one
            val renamed = File(directory, nameOf(one.id, one.key) + TAKEN)
            if (!one.file.renameTo(renamed)) throw IllegalStateException("Could not take")
            Stored(renamed, one.id, one.key, isTaken = true)
        }
        val keys = taken.map { it.key }.distinct().associateWith(::keyToOpen)
        taken.sortedBy { it.file.lastModified() }.mapNotNull { one ->
            val json = keys[one.key]?.let { open(one.id, one.file.readBytes(), it) }
            when {
                json != null -> {
                    failedFile(one.id).delete()
                    Entry(one.id, json)
                }
                hasFailedBefore(one.id) -> Entry(one.id, null)
                else -> null
            }
        }
    }

    fun done(ids: List<String>) = synchronized(lock) {
        for (one in stored()) if (one.isTaken && one.id in ids) remove(one.file)
        for (id in ids) if (ID.matches(id)) remove(failedFile(id))
    }

    fun clear() = synchronized(lock) {
        if (directory.exists() && !directory.deleteRecursively()) {
            throw IllegalStateException("Could not delete")
        }
    }

    /** Notes the first start in which it failed. */
    private fun hasFailedBefore(id: String): Boolean {
        val file = failedFile(id)
        if (file.exists()) return file.readText() != start
        file.writeText(start)
        return false
    }

    private fun keyToSeal(there: List<Stored>): Pair<Int, SecretKey> {
        val newest = maxOf(there.maxOfOrNull { it.key } ?: 0, withRetry { sealer.newest() } ?: 0)
        if (newest > 0) keyToOpen(newest)?.let { return newest to it }
        val next = newest + 1
        return next to (withRetry { sealer.create(next) } ?: throw IllegalStateException("No key"))
    }

    private fun keyToOpen(number: Int): SecretKey? = withRetry { sealer.key(number) }

    /**
     * Keystore calls can fail briefly on some phones, so try a few times. An error
     * is the same as no key: only a later start can tell.
     */
    private fun <T : Any> withRetry(action: () -> T?): T? {
        for (attempt in 1..ATTEMPTS) {
            try {
                action()?.let { return it }
            } catch (_: Exception) {
                // Tried again.
            }
            if (attempt < ATTEMPTS) pause(50L * attempt)
        }
        return null
    }

    private fun remove(file: File) {
        if (file.exists() && !file.delete()) throw IllegalStateException("Could not delete")
    }

    private fun undoneFile(id: String) = File(directory, id + UNDONE)
    private fun failedFile(id: String) = File(directory, id + FAILED)

    private fun stored(): List<Stored> = directory.listFiles().orEmpty().mapNotNull { file ->
        STORED.matchEntire(file.name)?.destructured?.let { (id, number, ending) ->
            Stored(file, id, number.toIntOrNull() ?: 1, isTaken = ending == TAKEN)
        }
    }

    private fun open(id: String, stored: ByteArray, key: SecretKey): String? {
        if (stored.size <= IV_BYTES) return null
        return try {
            val cipher = Cipher.getInstance(TRANSFORMATION)
            cipher.init(Cipher.DECRYPT_MODE, key, GCMParameterSpec(TAG_BITS, stored, 0, IV_BYTES))
            cipher.updateAAD(id.toByteArray())
            String(cipher.doFinal(stored, IV_BYTES, stored.size - IV_BYTES))
        } catch (_: GeneralSecurityException) {
            null
        }
    }

    internal companion object {
        const val WAITING = ".new"
        const val TAKEN = ".taken"
        private const val UNDONE = ".undone"
        private const val FAILED = ".failed"
        private const val TRANSFORMATION = "AES/GCM/NoPadding"
        private const val IV_BYTES = 12
        private const val TAG_BITS = 128
        private const val ATTEMPTS = 3
        private const val UUID_FORM = "[0-9a-f]{8}(?:-[0-9a-f]{4}){3}-[0-9a-f]{12}"
        private val ID = Regex(UUID_FORM)

        /** The first key has no number in the name. */
        private val STORED = Regex("($UUID_FORM)(?:~([0-9]{1,6}))?(\\.new|\\.taken)")
        private val THIS_START = UUID.randomUUID().toString()

        private fun nameOf(id: String, key: Int) = if (key == 1) id else "$id~$key"

        /** The widget, the small sheet and the open app can all be at work. */
        private val lock = Any()
    }
}

/** The keys on a real phone. Erasing everything removes them with the others. */
internal class KeystoreSealer : Sealer {
    private fun store() = KeyStore.getInstance(KeyVault.PROVIDER).apply { load(null) }

    private fun aliasOf(number: Int) = if (number == 1) ALIAS else "${ALIAS}_$number"

    override fun newest(): Int = store().aliases().toList().maxOfOrNull { alias ->
        when {
            alias == ALIAS -> 1
            alias.startsWith("${ALIAS}_") -> alias.removePrefix("${ALIAS}_").toIntOrNull() ?: 0
            else -> 0
        }
    } ?: 0

    override fun key(number: Int): SecretKey? = store().getKey(aliasOf(number), null) as SecretKey?

    override fun create(number: Int): SecretKey = KeyGenerator
        .getInstance(KeyProperties.KEY_ALGORITHM_AES, KeyVault.PROVIDER).apply {
            init(
                KeyGenParameterSpec.Builder(
                    aliasOf(number), KeyProperties.PURPOSE_ENCRYPT or KeyProperties.PURPOSE_DECRYPT,
                )
                    .setBlockModes(KeyProperties.BLOCK_MODE_GCM)
                    .setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE)
                    .setKeySize(256)
                    .build(),
            )
        }.generateKey()

    private companion object {
        const val ALIAS = KeyVault.ALIAS_PREFIX + "inbox"
    }
}
