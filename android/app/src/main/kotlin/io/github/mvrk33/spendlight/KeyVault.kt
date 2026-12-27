package io.github.mvrk33.spendlight

import android.content.Context
import android.os.Handler
import android.os.Looper
import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyProperties
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileOutputStream
import java.security.KeyStore
import java.util.concurrent.Executors
import javax.crypto.Cipher
import javax.crypto.KeyGenerator
import javax.crypto.SecretKey
import javax.crypto.spec.GCMParameterSpec

/**
 * Keeps small secrets, such as the database key, encrypted by a key that lives
 * in Android Keystore.
 *
 * The rule that matters most: a new Keystore key is NEVER created while any
 * stored secret exists. Doing so would make every stored secret unreadable for
 * good, and a Keystore fault can be temporary. The app asks the user instead.
 */
class KeyVault(context: Context) {
    internal class VaultException(val code: String, message: String, cause: Throwable? = null) :
        Exception(message, cause)

    private val directory = File(context.noBackupFilesDir, "vault")
    private val worker = Executors.newSingleThreadExecutor()
    private val main = Handler(Looper.getMainLooper())

    fun attach(messenger: BinaryMessenger) {
        MethodChannel(messenger, CHANNEL).setMethodCallHandler { call, result ->
            worker.execute {
                try {
                    val value = handle(call)
                    main.post { result.success(value) }
                } catch (e: NoSuchMethodException) {
                    main.post { result.notImplemented() }
                } catch (e: VaultException) {
                    main.post { result.error(e.code, e.message, null) }
                } catch (e: Exception) {
                    // The class name only. Messages could carry private details.
                    main.post { result.error(UNAVAILABLE, e.javaClass.simpleName, null) }
                }
            }
        }
    }

    private fun handle(call: MethodCall): Any? = when (call.method) {
        "read" -> read(name(call))
        "create" -> write(name(call), value(call), overwrite = false)
        "put" -> write(name(call), value(call), overwrite = true)
        "delete" -> delete(name(call))
        "names" -> storedFiles().map { it.name.removeSuffix(SUFFIX) }
        "reset" -> reset()
        else -> throw NoSuchMethodException()
    }

    private fun name(call: MethodCall): String {
        val name = call.argument<String>("name") ?: ""
        if (!NAME.matches(name)) throw VaultException(INVALID, "Invalid name")
        return name
    }

    private fun value(call: MethodCall): ByteArray =
        call.argument<ByteArray>("value") ?: throw VaultException(INVALID, "Missing value")

    private fun fileFor(name: String) = File(directory, name + SUFFIX)

    private fun storedFiles(): List<File> =
        directory.listFiles { file -> file.name.endsWith(SUFFIX) }?.toList() ?: emptyList()

    internal fun read(name: String): ByteArray? {
        val file = fileFor(name)
        if (!file.exists()) return null
        val stored = file.readBytes()
        if (stored.size <= HEADER || stored[0] != VERSION) {
            throw VaultException(UNREADABLE, "Unknown format")
        }
        val key = withRetry { loadKey() }
            ?: throw VaultException(KEY_LOST, "The Keystore key is missing")
        try {
            return withRetry {
                val cipher = Cipher.getInstance(TRANSFORMATION)
                cipher.init(Cipher.DECRYPT_MODE, key, GCMParameterSpec(TAG_BITS, stored, 1, IV_BYTES))
                cipher.updateAAD(name.toByteArray())
                cipher.doFinal(stored, HEADER, stored.size - HEADER)
            }
        } catch (e: Exception) {
            throw VaultException(UNREADABLE, e.javaClass.simpleName, e)
        }
    }

    internal fun write(name: String, value: ByteArray, overwrite: Boolean): Any? {
        val file = fileFor(name)
        if (!overwrite && file.exists()) throw VaultException(EXISTS, "Already stored")
        if (!directory.isDirectory && !directory.mkdirs()) {
            throw VaultException(UNAVAILABLE, "No storage")
        }

        val key = withRetry { loadKey() } ?: run {
            if (storedFiles().isNotEmpty()) {
                throw VaultException(KEY_LOST, "Refusing to replace the Keystore key")
            }
            createKey()
        }
        val cipher = Cipher.getInstance(TRANSFORMATION)
        cipher.init(Cipher.ENCRYPT_MODE, key)
        cipher.updateAAD(name.toByteArray())
        val encrypted = cipher.doFinal(value)
        check(cipher.iv.size == IV_BYTES)

        // Written and flushed to disk before replacing, so a crash or power cut
        // leaves either the old secret or the new one, never half of one.
        val temporary = File(directory, "$name.tmp")
        FileOutputStream(temporary).use { out ->
            out.write(byteArrayOf(VERSION))
            out.write(cipher.iv)
            out.write(encrypted)
            out.flush()
            out.fd.sync()
        }
        if (!temporary.renameTo(file)) {
            temporary.delete()
            throw VaultException(UNAVAILABLE, "Could not store the secret")
        }
        return null
    }

    private fun delete(name: String): Any? {
        val file = fileFor(name)
        if (file.exists() && !file.delete()) throw VaultException(UNAVAILABLE, "Could not delete")
        return null
    }

    /** Only called after the user has chosen to erase everything. */
    internal fun reset(): Any? {
        directory.deleteRecursively()
        keyStore().deleteEntry(ALIAS)
        return null
    }

    private fun keyStore() = KeyStore.getInstance(PROVIDER).apply { load(null) }

    private fun loadKey(): SecretKey? = keyStore().getKey(ALIAS, null) as SecretKey?

    private fun createKey(): SecretKey {
        val generator = KeyGenerator.getInstance(KeyProperties.KEY_ALGORITHM_AES, PROVIDER)
        generator.init(
            KeyGenParameterSpec.Builder(
                ALIAS,
                KeyProperties.PURPOSE_ENCRYPT or KeyProperties.PURPOSE_DECRYPT,
            )
                .setBlockModes(KeyProperties.BLOCK_MODE_GCM)
                .setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE)
                .setKeySize(256)
                .build(),
        )
        return generator.generateKey()
    }

    /** Keystore calls can fail briefly on some phones, so try a few times. */
    private fun <T> withRetry(action: () -> T): T {
        var attempt = 0
        while (true) {
            try {
                return action()
            } catch (e: Exception) {
                if (++attempt >= ATTEMPTS) throw e
                Thread.sleep(50L * attempt)
            }
        }
    }

    internal companion object {
        const val CHANNEL = "spendlight/key_vault"
        const val PROVIDER = "AndroidKeyStore"
        const val ALIAS = "spendlight_vault_v1"
        const val TRANSFORMATION = "AES/GCM/NoPadding"
        const val SUFFIX = ".bin"
        const val VERSION: Byte = 1
        const val IV_BYTES = 12
        const val HEADER = 1 + IV_BYTES
        const val TAG_BITS = 128
        const val ATTEMPTS = 3

        const val INVALID = "invalid"
        const val EXISTS = "exists"
        const val KEY_LOST = "key_lost"
        const val UNREADABLE = "unreadable"
        const val UNAVAILABLE = "unavailable"

        val NAME = Regex("^[a-z0-9_-]{1,64}$")
    }
}
