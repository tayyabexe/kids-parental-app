package com.kidscartoon.hub.kids_cartoon_hub

import androidx.annotation.NonNull
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.kidscartoon.hub/native"

    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "getPlatformVersion" -> {
                    result.success("Android ${android.os.Build.VERSION.RELEASE} (API ${android.os.Build.VERSION.SDK_INT})")
                }
                "checkKioskCapabilities" -> {
                    // Hook for Phase 5 Level 2 LockTask check
                    result.success(mapOf(
                        "isDeviceOwner" to false,
                        "isLockTaskPermitted" to false
                    ))
                }
                else -> {
                    result.notImplemented()
                }
            }
        }
    }
}
