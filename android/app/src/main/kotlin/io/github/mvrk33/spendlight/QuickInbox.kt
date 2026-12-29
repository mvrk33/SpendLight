package io.github.mvrk33.spendlight

import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyProperties
import java.io.File
import java.io.FileOutputStream
import java.security.KeyStore
import javax.crypto.AEADBadTagException
import javax.crypto.Cipher
import javax.crypto.KeyGenerator
import javax.crypto.SecretKey
import javax.crypto.spec.GCMParameterSpec

/** Encrypts what waits in the inbox. Tests bring a key of their own. */
internal interface Sealer {
    /** The key to write with. It may be made for this. */
    fun keyToSeal(): SecretKey

    /** Null when it is gone for good. Throws when the phone only refuses now. */
    fun keyToOpen(): SecretKey?
}

/**
 * New expenses from the home screen, until the app can take them.
 *
 * The database is closed while the app is, so each one waits in a file of its
 * own, encrypted with a key of Android Keystore that is for nothing else. Nothing
 * is ever read from it but by the open app.
 *
 * Each has an ID that also becomes the ID of the expense. One that is taken gets
 * another ending first, so that Undo cannot reach it any more, and its file only
 * goes once it is saved. If the phone stops the app in between, it comes again
 * with the same ID, and the app knows it already. So each counts exactly once.
 */
internal class QuickInbox(private val directory: File, private val sealer: Sealer) {
    /** Without a [json], it can never be read again. */
    data class Entry(val id: String, val json: String?)

    fun add(id: String, json: String) = synchronized(lock) {
        require(ID.matches(id)) { "Invalid ID" }
        // Tapped twice, and the first one is being saved.
        if (File(directory, id + TAKEN).exists()) return@synchronized
        if (!directory.isDirectory && !directory.mkdirs()) throw IllegalStateException("No storage")
        val cipher = Cipher.getInstance(TRANSFORMATION)
        cipher.init(Cipher.ENCRYPT_MODE, sealer.keyToSeal())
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
            if (!temporary.renameTo(File(directory, id + WAITING))) {
                throw IllegalStateException("Could not store")
            }
        } finally {
            temporary.delete()
        }
    }

    /** Whether it was still there. One that was taken is an expense by now. */
    fun undo(id: String): Boolean = synchronized(lock) {
        ID.matches(id) && File(directory, id + WAITING).delete()
    }

    /** Whether the app has not saved all of them. */
    fun isWaiting(): Boolean = synchronized(lock) { files().isNotEmpty() }

    /** All of them, the oldest first. They stay until [done]. */
    fun take(): List<Entry> = synchronized(lock) {
        val taken = files().map { file ->
            if (file.name.endsWith(TAKEN)) return@map file
            val renamed = File(directory, file.name.removeSuffix(WAITING) + TAKEN)
            if (!file.renameTo(renamed)) throw IllegalStateException("Could not take")
            renamed
        }
        if (taken.isEmpty()) return@synchronized emptyList()
        val key = sealer.keyToOpen()
        taken.sortedBy { it.lastModified() }.map { file ->
            val id = file.name.removeSuffix(TAKEN)
            Entry(id, if (key == null) null else open(id, file.readBytes(), key))
        }
    }

    fun done(ids: List<String>) = synchronized(lock) {
        for (id in ids) {
            if (!ID.matches(id)) continue
            val file = File(directory, id + TAKEN)
            if (file.exists() && !file.delete()) throw IllegalStateException("Could not delete")
        }
    }

    fun clear() = synchronized(lock) {
        if (directory.exists() && !directory.deleteRecursively()) {
            throw IllegalStateException("Could not delete")
        }
    }

    private fun files(): List<File> = directory.listFiles { file ->
        file.name.endsWith(WAITING) || file.name.endsWith(TAKEN)
    }?.toList() ?: emptyList()

    private fun open(id: String, stored: ByteArray, key: SecretKey): String? {
        if (stored.size <= IV_BYTES) return null
        val cipher = Cipher.getInstance(TRANSFORMATION)
        cipher.init(Cipher.DECRYPT_MODE, key, GCMParameterSpec(TAG_BITS, stored, 0, IV_BYTES))
        cipher.updateAAD(id.toByteArray())
        return try {
            String(cipher.doFinal(stored, IV_BYTES, stored.size - IV_BYTES))
        } catch (_: AEADBadTagException) {
            null
        }
    }

    internal companion object {
        const val WAITING = ".new"
        const val TAKEN = ".taken"
        private const val TRANSFORMATION = "AES/GCM/NoPadding"
        private const val IV_BYTES = 12
        private const val TAG_BITS = 128
        private val ID = Regex("^[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}$")

        /** The widget, the small sheet and the open app can all be at work. */
        private val lock = Any()
    }
}

/** The key on a real phone. Erasing everything removes it with the others. */
internal class KeystoreSealer : Sealer {
    private fun store() = KeyStore.getInstance(KeyVault.PROVIDER).apply { load(null) }

    override fun keyToOpen(): SecretKey? = store().getKey(ALIAS, null) as SecretKey?

    override fun keyToSeal(): SecretKey = keyToOpen() ?: KeyGenerator
        .getInstance(KeyProperties.KEY_ALGORITHM_AES, KeyVault.PROVIDER).apply {
            init(
                KeyGenParameterSpec.Builder(
                    ALIAS, KeyProperties.PURPOSE_ENCRYPT or KeyProperties.PURPOSE_DECRYPT,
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
