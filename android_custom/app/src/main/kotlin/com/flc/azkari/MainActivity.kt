package com.flc.azkari

import android.content.Context
import android.util.Log
import android.view.KeyEvent
import com.ryanheise.audioservice.AudioServiceActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * النشاط الرئيسي للتطبيق.
 *
 * ⚠️ سبب جذري سابق (أُصلح هنا): كان سكربت البناء يضع في المانيفست
 * `com.ryanheise.audioservice.AudioServiceActivity` بدلًا من هذا النشاط، فلم يكن
 * `configureFlutterEngine` هنا يُنفَّذ أصلًا، وبالتالي لم تُسجَّل قناة
 * `com.flc.azkari/volume` ولم يُستدعَ `dispatchKeyEvent` — فبقيت أزرار الصوت
 * تغيّر صوت الهاتف. الحل: نورث من AudioServiceActivity (لازم لمشغل الصوت في
 * الخلفية) ونشير إليه صريحًا في المانيفست.
 */
class MainActivity : AudioServiceActivity() {

    private var captureVolume: Boolean = false
    private var channel: MethodChannel? = null
    private var pressedCount: Int = 0
    private var lastVolumeEventAt: Long = 0L
    private var lastVolumeDirection: Int = 0

    private fun prefs() = getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // استعادة الحالة بعد إعادة إنشاء النشاط (تدوير الشاشة/العودة من الخلفية).
        captureVolume = prefs().getBoolean(KEY_CAPTURE, false)
        channel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            CHANNEL_NAME
        ).also { ch ->
            ch.setMethodCallHandler { call, result ->
                when (call.method) {
                    "setCapture" -> {
                        val enabled = call.arguments as? Boolean ?: false
                        captureVolume = enabled
                        prefs().edit().putBoolean(KEY_CAPTURE, enabled).apply()
                        Log.i(TAG, "setCapture=$enabled")
                        result.success(enabled)
                    }
                    "isCapturing" -> result.success(captureVolume)
                    "diagnostics" -> result.success(
                        mapOf(
                            "capturing" to captureVolume,
                            "presses" to pressedCount,
                            "lastEventAt" to lastVolumeEventAt,
                            "activity" to javaClass.name,
                        )
                    )
                    else -> result.notImplemented()
                }
            }
        }
        Log.i(TAG, "volume channel ready · capture=$captureVolume")
    }

    override fun dispatchKeyEvent(event: KeyEvent): Boolean {
        val isVolume = event.keyCode == KeyEvent.KEYCODE_VOLUME_UP ||
            event.keyCode == KeyEvent.KEYCODE_VOLUME_DOWN
        val direction = if (event.keyCode == KeyEvent.KEYCODE_VOLUME_UP) 1 else -1
        val now = System.currentTimeMillis()
        val decision = VolumeKeyPolicy.decide(
            captureEnabled = captureVolume,
            isVolumeKey = isVolume,
            action = event.action,
            repeatCount = event.repeatCount,
            direction = direction,
            now = now,
            lastDirection = lastVolumeDirection,
            lastEventAt = lastVolumeEventAt,
        )
        if (!decision.swallow) {
            return super.dispatchKeyEvent(event)
        }
        if (decision.count) {
            pressedCount += 1
            lastVolumeEventAt = now
            lastVolumeDirection = direction
            channel?.invokeMethod("volumeKey", direction)
            Log.i(TAG, "volumeKey direction=$direction presses=$pressedCount")
        }
        return true
    }

    /** احتياط إضافي: بعض الأجهزة تمرّر المفتاح عبر onKeyDown قبل dispatchKeyEvent. */
    override fun onKeyDown(keyCode: Int, event: KeyEvent): Boolean {
        if (captureVolume &&
            (keyCode == KeyEvent.KEYCODE_VOLUME_UP || keyCode == KeyEvent.KEYCODE_VOLUME_DOWN)
        ) {
            return true
        }
        return super.onKeyDown(keyCode, event)
    }

    override fun onKeyUp(keyCode: Int, event: KeyEvent): Boolean {
        if (captureVolume &&
            (keyCode == KeyEvent.KEYCODE_VOLUME_UP || keyCode == KeyEvent.KEYCODE_VOLUME_DOWN)
        ) {
            return true
        }
        return super.onKeyUp(keyCode, event)
    }

    private companion object {
        const val CHANNEL_NAME = "com.flc.azkari/volume"
        const val PREFS_NAME = "azkari_native"
        const val KEY_CAPTURE = "volume_capture_enabled"
        const val TAG = "AzkariVolume"
    }
}
