package io.github.mvrk33.spendlight

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        KeyVault(applicationContext).attach(flutterEngine.dartExecutor.binaryMessenger)
    }
}
