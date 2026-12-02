package com.daad.athar

import android.app.NotificationManager
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Android 14 turns full-screen alarms off unless the user allows them;
        // without it a call-style alarm shows only as a notification.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "athar/alarms").setMethodCallHandler { call, result ->
            when (call.method) {
                "canRingFullScreen" -> result.success(
                    if (Build.VERSION.SDK_INT >= 34) {
                        getSystemService(NotificationManager::class.java).canUseFullScreenIntent()
                    } else {
                        true
                    }
                )
                "openFullScreenSettings" -> {
                    if (Build.VERSION.SDK_INT >= 34) {
                        startActivity(
                            Intent(Settings.ACTION_MANAGE_APP_USE_FULL_SCREEN_INTENT, Uri.parse("package:$packageName"))
                        )
                    }
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }
}
