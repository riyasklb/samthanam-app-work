package com.lejit.samadhanam

import android.os.Build
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "samadhanam/privacy")
            .setMethodCallHandler { call, result ->
                if (call.method == "hideInSwitcher") {
                    hideInSwitcher(call.arguments as? Boolean ?: true)
                    result.success(null)
                } else {
                    result.notImplemented()
                }
            }
    }

    /** Android takes the picture for the app switcher before Flutter can cover the screen. */
    private fun hideInSwitcher(hide: Boolean) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            setRecentsScreenshotEnabled(!hide)
        } else if (hide) {
            window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
        } else {
            window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
        }
    }
}
