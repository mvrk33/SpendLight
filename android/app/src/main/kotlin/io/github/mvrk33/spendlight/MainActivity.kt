package io.github.mvrk33.spendlight

import android.content.res.Configuration
import android.os.Build
import android.os.Bundle
import android.os.SystemClock
import android.provider.Settings
import android.telephony.TelephonyManager
import android.view.WindowManager
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.TimeZone

// The fingerprint prompt needs a FragmentActivity.
class MainActivity : FlutterFragmentActivity() {
    private var device: MethodChannel? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // Keeps amounts out of the app switcher. Older versions can only do
        // that by blocking screenshots as well.
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            setRecentsScreenshotEnabled(false)
        } else {
            window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        KeyVault(applicationContext).attach(messenger)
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
                    "isSplit" -> result.success(isInMultiWindowMode)
                    else -> result.notImplemented()
                }
            }
        }
    }

    override fun onMultiWindowModeChanged(isInMultiWindowMode: Boolean, newConfig: Configuration) {
        super.onMultiWindowModeChanged(isInMultiWindowMode, newConfig)
        device?.invokeMethod("split", isInMultiWindowMode)
    }
}
