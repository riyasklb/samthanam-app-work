package com.lejit.nervazhi

import android.os.Build
import android.os.Bundle
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity

/**
 * Keeps the dispute out of the list of recent apps. People can still take
 * their own screenshots.
 */
class MainActivity : FlutterActivity() {
    private val canHideInRecents = Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            setRecentsScreenshotEnabled(false)
        }
    }

    // Before Android 13 the only way is to block all pictures of the window,
    // so it is done just while the person is leaving.
    override fun onPause() {
        if (!canHideInRecents) window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
        super.onPause()
    }

    override fun onResume() {
        super.onResume()
        if (!canHideInRecents) window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
    }
}
