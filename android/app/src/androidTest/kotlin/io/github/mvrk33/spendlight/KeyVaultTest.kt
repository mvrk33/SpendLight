package io.github.mvrk33.spendlight

import android.security.keystore.KeyGenParameterSpec
import androidx.test.platform.app.InstrumentationRegistry
import java.io.File
import java.security.KeyStore
import javax.crypto.Cipher
import javax.crypto.KeyGenerator
import org.junit.After
import org.junit.Assert.assertArrayEquals
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Before
import org.junit.Test

class KeyVaultTest {
    private val context = InstrumentationRegistry.getInstrumentation().targetContext
    private val secret = ByteArray(32) { it.toByte() }
    private lateinit var vault: KeyVault

    @Before
    fun start() {
        // These tests erase the vault. Never let them near the real app.
        check(context.packageName.endsWith(".check")) { "Run with -PcheckApp=true" }
        vault = KeyVault(context)
        vault.reset()
    }

    @After
    fun finish() {
        vault.reset()
    }

    private fun keyStore() = KeyStore.getInstance("AndroidKeyStore").apply { load(null) }

    private fun fileFor(name: String) = File(File(context.noBackupFilesDir, "vault"), "$name.bin")

    /** The error code [action] fails with, or a message when it does not fail. */
    private fun codeOf(action: () -> Unit): String =
        try {
            action()
            "it did not fail"
        } catch (e: KeyVault.VaultException) {
            e.code
        }

    @Test
    fun aSecretSurvivesAndIsNotStoredInTheClear() {
        vault.write("dbkey_a", secret, overwrite = false)
        assertArrayEquals(secret, KeyVault(context).read("dbkey_a"))
        val stored = fileFor("dbkey_a").readBytes().toList()
        assertFalse(stored.windowed(8).any { it == secret.toList().take(8) })
    }

    @Test
    fun aMissingSecretIsNullRatherThanAnError() {
        assertNull(vault.read("dbkey_none"))
    }

    @Test
    fun aSecretIsNotReplacedByAccident() {
        vault.write("dbkey_a", secret, overwrite = false)
        assertEquals("exists", codeOf { vault.write("dbkey_a", ByteArray(32), overwrite = false) })
        assertArrayEquals(secret, vault.read("dbkey_a"))
    }

    @Test
    fun aLostKeystoreKeyIsReportedAndNeverReplaced() {
        vault.write("dbkey_a", secret, overwrite = false)
        val before = fileFor("dbkey_a").readBytes()
        keyStore().deleteEntry(KeyVault.aliasFor("dbkey_a"))

        assertEquals("key_lost", codeOf { vault.read("dbkey_a") })
        assertEquals("exists", codeOf { vault.write("dbkey_a", secret, overwrite = false) })
        assertFalse(keyStore().containsAlias(KeyVault.aliasFor("dbkey_a")))
        assertArrayEquals(before, fileFor("dbkey_a").readBytes())
    }

    @Test
    fun aLostKeyDoesNotStopANewSecret() {
        vault.write("dbkey_old", secret, overwrite = false)
        val before = fileFor("dbkey_old").readBytes()
        keyStore().deleteEntry(KeyVault.aliasFor("dbkey_old"))

        vault.write("dbkey_new", secret, overwrite = false)
        assertArrayEquals(secret, vault.read("dbkey_new"))
        assertEquals("key_lost", codeOf { vault.read("dbkey_old") })
        assertArrayEquals(before, fileFor("dbkey_old").readBytes())
    }

    @Test
    fun aSecretFromAnEarlyBuildCanStillBeRead() {
        val generator = KeyGenerator.getInstance("AES", "AndroidKeyStore")
        generator.init(
            KeyGenParameterSpec.Builder(KeyVault.SHARED_ALIAS, 3)
                .setBlockModes("GCM")
                .setEncryptionPaddings("NoPadding")
                .setKeySize(256)
                .build(),
        )
        val cipher = Cipher.getInstance("AES/GCM/NoPadding")
        cipher.init(Cipher.ENCRYPT_MODE, generator.generateKey())
        cipher.updateAAD("dbkey_a".toByteArray())
        val encrypted = cipher.doFinal(secret)
        fileFor("dbkey_a").apply { parentFile!!.mkdirs() }
            .writeBytes(byteArrayOf(1) + cipher.iv + encrypted)

        assertArrayEquals(secret, vault.read("dbkey_a"))
    }

    @Test
    fun aDamagedOrSwappedSecretIsRefused() {
        vault.write("dbkey_a", secret, overwrite = false)
        vault.write("dbkey_b", secret, overwrite = false)
        val bytes = fileFor("dbkey_a").readBytes()
        fileFor("dbkey_b").writeBytes(bytes)
        assertEquals("unreadable", codeOf { vault.read("dbkey_b") })

        bytes[bytes.size - 1] = (bytes.last().toInt() xor 1).toByte()
        fileFor("dbkey_a").writeBytes(bytes)
        assertEquals("unreadable", codeOf { vault.read("dbkey_a") })
    }
}
