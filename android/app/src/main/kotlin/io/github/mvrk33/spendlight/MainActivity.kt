package io.github.mvrk33.spendlight

import android.Manifest
import android.content.ActivityNotFoundException
import android.content.Intent
import android.content.res.Configuration
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.SystemClock
import android.provider.Settings
import android.telephony.TelephonyManager
import android.view.WindowManager
import androidx.activity.result.contract.ActivityResultContracts
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.util.TimeZone

// The fingerprint prompt needs a FragmentActivity.
class MainActivity : FlutterFragmentActivity() {
    private var device: MethodChannel? = null
    private var reminders: MethodChannel? = null

    /** What the tapped reminder wants to open, until the app has taken it. */
    private var tapped: String? = null
    private var asked: MethodChannel.Result? = null
    private val permission =
        registerForActivityResult(ActivityResultContracts.RequestPermission()) {
            asked?.success(null)
            asked = null
        }
    private val updates = UpdatesChannel(this)
    private val home by lazy { HomeWidgetChannel(applicationContext) }
    private val link by lazy { LinkChannel(applicationContext) }
    private val quick by lazy { QuickAddChannel(applicationContext) }
    private val live by lazy { LiveChannel(applicationContext) }

    /** The app starts where it wants to, whatever another app asks for. */
    override fun getInitialRoute() = "/"

    override fun getCachedEngineId(): String? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        // An activity keeps the intent it was started with. Coming back from the
        // list of recent apps is not another tap on the reminder.
        val isOld = intent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY != 0
        if (savedInstanceState == null && !isOld) takeTap(intent)
        // Never what Android kept from a process that has ended. Flutter's own view
        // would be put back by a number that is counted anew in each process: after
        // the small sheet of the widget it was another one, and the page stayed
        // blank for good. Nothing else is in there that the app needs.
        super.onCreate(null)
        if (isSecondCopy) {
            finish()
            return
        }
        AddExpense.offerShortcut(this)
        // Keeps amounts out of the app switcher. Older versions can only do
        // that by blocking screenshots as well.
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            setRecentsScreenshotEnabled(false)
        } else {
            window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
        }
    }

    /**
     * Whether the icon has started the app on top of itself. Android does so when
     * the app was first opened in another way, such as by a reminder, and a file
     * picker is on top now. Closing this one leads back to the picker.
     */
    private val isSecondCopy: Boolean
        get() = !isTaskRoot && intent.action == Intent.ACTION_MAIN &&
            intent.hasCategory(Intent.CATEGORY_LAUNCHER)

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        if (takeTap(intent)) reminders?.invokeMethod("tapped", null)
        home.tellAsked()
    }

    /**
     * Event Counter starts the app as its icon does, which often only brings it
     * to the front, without a new intent.
     */
    override fun onResume() {
        super.onResume()
        link.tellAsked()
    }

    /** With both apps side by side, this one is never paused. */
    override fun onTopResumedActivityChanged(isTopResumedActivity: Boolean) {
        super.onTopResumedActivityChanged(isTopResumedActivity)
        if (isTopResumedActivity) link.tellAsked()
    }

    private fun takeTap(intent: Intent): Boolean {
        if (intent.action != Reminders.ACTION_OPEN) return false
        tapped = intent.getStringExtra(Reminders.EXTRA_OPEN)
        setIntent(Intent(Intent.ACTION_MAIN))
        return true
    }

    private fun attachReminders(messenger: BinaryMessenger) {
        val service = Reminders(applicationContext)
        reminders = MethodChannel(messenger, "spendlight/reminders").apply {
            setMethodCallHandler { call, result ->
                try {
                    when (call.method) {
                        "status" -> result.success(service.status())
                        "ask" ->
                            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU &&
                                asked == null
                            ) {
                                asked = result
                                permission.launch(Manifest.permission.POST_NOTIFICATIONS)
                            } else {
                                result.success(null)
                            }
                        "replace" -> {
                            service.replace(call.arguments as String)
                            result.success(null)
                        }
                        "clear" -> {
                            service.clear()
                            result.success(null)
                        }
                        "test" -> {
                            service.test(
                                call.argument<String>("title")!!,
                                call.argument<String>("text")!!,
                                call.argument<String>("channel")!!,
                            )
                            result.success(null)
                        }
                        "openSettings" -> {
                            startActivity(service.settingsIntent(ofApp = call.arguments == true))
                            result.success(null)
                        }
                        "takeTap" -> {
                            result.success(tapped)
                            tapped = null
                        }
                        else -> result.notImplemented()
                    }
                } catch (e: Exception) {
                    // The class name only. Messages could carry private details.
                    result.error("failed", e.javaClass.simpleName, null)
                }
            }
        }
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        home.detach()
        link.detach()
        live.detach()
        quick.detach()
        super.cleanUpFlutterEngine(flutterEngine)
    }

    private fun openPage(url: String): Boolean {
        if (!url.startsWith("https://")) return false
        return try {
            startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(url)))
            true
        } catch (e: ActivityNotFoundException) {
            false
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Android can still get here while that one closes. It must not take what
        // the phone reports away from the one that is used.
        if (isSecondCopy) return
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        KeyVault(applicationContext).attach(messenger)
        attachReminders(messenger)
        updates.attach(messenger)
        home.attach(messenger)
        link.attach(messenger)
        live.attach(messenger)
        quick.attach(messenger)
        device = MethodChannel(messenger, "spendlight/device").apply {
            setMethodCallHandler { call, result ->
                when (call.method) {
                    // Counts while the phone sleeps, and no setting changes it.
                    "clock" -> result.success(
                        mapOf(
                            "elapsed" to SystemClock.elapsedRealtime(),
                            "boot" to Settings.Global.getInt(
                                contentResolver, Settings.Global.BOOT_COUNT, 0,
                            ).toString(),
                        ),
                    )
                    // Neither needs a permission. The network says where the
                    // phone is, the SIM where it is from.
                    "place" -> {
                        val phone = getSystemService(TelephonyManager::class.java)
                        val country = phone?.networkCountryIso?.ifEmpty { null }
                            ?: phone?.simCountryIso?.ifEmpty { null }
                        result.success(
                            mapOf("timeZone" to TimeZone.getDefault().id, "country" to country),
                        )
                    }
                    "language", "setLanguage" ->
                        try {
                            val language = AppLanguage(applicationContext)
                            if (call.method == "language") {
                                result.success(language.read())
                            } else {
                                language.write(call.arguments as String?)
                                result.success(null)
                            }
                        } catch (e: Exception) {
                            result.error("failed", e.javaClass.simpleName, null)
                        }
                    "openPage" -> result.success(openPage(call.arguments as String))
                    "isSplit" -> result.success(isInMultiWindowMode)
                    else -> result.notImplemented()
                }
            }
        }
    }

    // Android 7 only knows this one.
    @Deprecated("Replaced in Android 8")
    @Suppress("DEPRECATION")
    override fun onMultiWindowModeChanged(isInMultiWindowMode: Boolean) {
        super.onMultiWindowModeChanged(isInMultiWindowMode)
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) {
            device?.invokeMethod("split", isInMultiWindowMode)
        }
    }

    override fun onMultiWindowModeChanged(isInMultiWindowMode: Boolean, newConfig: Configuration) {
        super.onMultiWindowModeChanged(isInMultiWindowMode, newConfig)
        device?.invokeMethod("split", isInMultiWindowMode)
    }
}
