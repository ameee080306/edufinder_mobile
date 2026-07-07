package com.example.edufinder_mobile

import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity: FlutterActivity() {
    private val CHANNEL = "com.example.edufinder/security"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "toggleScreenshotProtection" -> {
                    val enabled = call.argument<Boolean>("enabled") ?: false
                    activity.runOnUiThread {
                        if (enabled) {
                            activity.window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
                        } else {
                            activity.window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
                        }
                    }
                    result.success(true)
                }
                "isRooted" -> {
                    result.success(isRooted())
                }
                "isEmulator" -> {
                    result.success(isEmulator())
                }
                else -> {
                    result.notImplemented()
                }
            }
        }
    }

    private fun isRooted(): Boolean {
        val buildTags = android.os.Build.TAGS
        if (buildTags != null && buildTags.contains("test-keys")) {
            return true
        }
        try {
            if (File("/system/app/Superuser.apk").exists()) return true
        } catch (e: Exception) {}
        
        val paths = arrayOf(
            "/sbin/su", "/system/bin/su", "/system/xbin/su", 
            "/data/local/xbin/su", "/data/local/bin/su", 
            "/system/sd/xbin/su", "/system/bin/failsafe/su", 
            "/data/local/su"
        )
        for (path in paths) {
            try {
                if (File(path).exists()) return true
            } catch (e: Exception) {}
        }
        return false
    }

    private fun isEmulator(): Boolean {
        val model = android.os.Build.MODEL
        val hardware = android.os.Build.HARDWARE
        val brand = android.os.Build.BRAND
        val device = android.os.Build.DEVICE
        val product = android.os.Build.PRODUCT
        val manufacturer = android.os.Build.MANUFACTURER
        val fingerprint = android.os.Build.FINGERPRINT
        
        return (fingerprint.startsWith("generic")
                || fingerprint.startsWith("unknown")
                || model.contains("google_sdk")
                || model.contains("Emulator")
                || model.contains("Android SDK built for x86")
                || manufacturer.contains("Genymotion")
                || brand.startsWith("generic") && device.startsWith("generic")
                || "google_sdk" == product
                || hardware.contains("goldfish")
                || hardware.contains("ranchu"))
    }
}
