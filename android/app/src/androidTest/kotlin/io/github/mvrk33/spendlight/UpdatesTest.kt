package io.github.mvrk33.spendlight

import android.content.Context
import android.content.Intent
import android.content.pm.PackageInstaller
import android.os.Build
import android.system.Os
import androidx.test.platform.app.InstrumentationRegistry
import java.io.File
import java.security.MessageDigest
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Assume.assumeTrue
import org.junit.Before
import org.junit.Test

/**
 * Runs in the separate check app. An update that is accepted needs a second,
 * higher version with the same key, so that is tried by hand.
 */
class UpdatesTest {
    private val instrumentation = InstrumentationRegistry.getInstrumentation()
    private val context: Context = instrumentation.targetContext
    private val updates = Updates(context)
    private val ownApk = File(context.applicationInfo.sourceDir)

    @Before
    fun start() {
        check(context.packageName.endsWith(".check")) { "Run with -PcheckApp=true" }
        end()
        updates.info()
    }

    @After
    fun end() {
        updates.clean(all = true)
        updates.deleteFiles()
    }

    private fun inFolder(name: String, content: File): String =
        content.copyTo(File(updates.folder, name)).path

    private fun sessions() = context.packageManager.packageInstaller.mySessions

    private fun hashOf(file: File) = MessageDigest.getInstance("SHA-256")
        .digest(file.readBytes()).joinToString("") { "%02x".format(it) }

    @Test
    fun saysWhatTheAppNeedsToKnow() {
        val info = updates.info()
        assertEquals(context.packageName, info["package"])
        assertEquals(Build.SUPPORTED_ABIS.toList(), info["abis"])
        assertTrue(info["versionCode"] as Long > 0)
        assertEquals(false, info["isForPlay"])
        val folder = File(info["folder"] as String)
        assertTrue(folder.isDirectory)
        assertTrue(folder.startsWith(context.noBackupFilesDir.canonicalFile))
    }

    @Test
    fun aFileOutsideTheFolderIsNotRead() {
        assertEquals("unreadable", updates.check(ownApk.path))
        assertEquals("unreadable", updates.check(updates.folder.path))

        val outside = File(context.noBackupFilesDir, "outside.apk")
        val link = File(updates.folder, "link.apk")
        try {
            ownApk.copyTo(outside, overwrite = true)
            assertEquals("unreadable", updates.check("${updates.folder}/../outside.apk"))
            Os.symlink(outside.path, link.path)
            assertEquals("unreadable", updates.check(link.path))
        } finally {
            link.delete()
            outside.delete()
        }
    }

    @Test
    fun aMissingOrBrokenFileIsUnreadable() {
        assertEquals("unreadable", updates.check("${updates.folder}/none.apk"))
        val broken = File(updates.folder, "broken.apk").apply { writeText("not an app") }
        assertEquals("unreadable", updates.check(broken.path))
    }

    @Test
    fun theSameVersionIsNotNewer() {
        assertEquals("notNewer", updates.check(inFolder("own.apk", ownApk)))
    }

    @Test
    fun anOldFileForAnotherKindOfPhoneIsNotNewer() {
        assertFalse(Updates.isNewer(new = 2002, own = 1003))
        assertFalse(Updates.isNewer(new = 2003, own = 1003))
        assertTrue(Updates.isNewer(new = 2004, own = 1003))
        assertTrue(Updates.isNewer(new = 2004, own = 2003))
        assertFalse(Updates.isNewer(new = 1005, own = 2004))
        // Built without a file for each kind.
        assertTrue(Updates.isNewer(new = 4, own = 3))
    }

    @Test
    fun anotherAppIsRefused() {
        val tests = File(instrumentation.context.applicationInfo.sourceDir)
        assertEquals("otherApp", updates.check(inFolder("other.apk", tests)))
    }

    @Test
    fun installChecksAgainAndOpensNoSession() {
        val path = inFolder("own.apk", ownApk)
        var opened = false
        assertEquals("notNewer", updates.install(path, hashOf(ownApk)) { opened = true })
        assertEquals("unreadable", updates.install(ownApk.path, hashOf(ownApk)) { opened = true })
        assertFalse(opened)
        assertEquals(0, sessions().size)
    }

    // The app's own file does not get past the checks, so these begin after them.

    @Test
    fun aWrongHashLeavesNoSessionBehind() {
        val file = File(inFolder("own.apk", ownApk))
        assertNull(updates.stage(file, "0".repeat(64)))
        assertEquals(0, sessions().size)
    }

    @Test
    fun theRightHashLeavesOneSessionThatCanBeCleaned() {
        val file = File(inFolder("own.apk", ownApk))
        assertNotNull(updates.stage(file, hashOf(file)))
        // The one before goes when the next one starts.
        val session = updates.stage(file, hashOf(file).uppercase())
        assertEquals(listOf(session), sessions().map { it.sessionId })
        updates.clean(all = false)
        assertEquals(0, sessions().size)
    }

    @Test
    fun onlyAPageOfAndroidMayAsk() {
        assertFalse(updates.isFromSystem(Intent(context, MainActivity::class.java)))
        assertFalse(updates.isFromSystem(Intent("no.such.page")))
        // The name of this question before Android 10 was another one.
        assumeTrue(Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q)
        assertTrue(updates.isFromSystem(Intent("android.content.pm.action.CONFIRM_INSTALL")))
    }

    @Test
    fun aFinishedUpdateRemovesItsFile() {
        inFolder("own.apk", ownApk)
        val done = Intent(context, UpdateReceiver::class.java)
            .putExtra(PackageInstaller.EXTRA_SESSION_ID, 1)
            .putExtra(PackageInstaller.EXTRA_STATUS, PackageInstaller.STATUS_SUCCESS)
        UpdateReceiver().onReceive(context, done)
        assertFalse(updates.folder.exists())
    }

    @Test
    fun everyAnswerOfAndroidHasACode() {
        val codes = (1..8).map(Updates::codeOf)
        assertEquals(
            listOf(
                "blocked", "blocked", "cancelled", "invalid", "conflict", "storage",
                "incompatible", "blocked",
            ),
            codes,
        )
    }
}
