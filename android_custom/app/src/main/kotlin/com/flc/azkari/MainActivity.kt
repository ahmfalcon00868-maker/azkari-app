package com.flc.azkari

import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.provider.Settings
import androidx.core.app.NotificationManagerCompat
import com.ryanheise.audioservice.AudioServiceActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * النشاط الرئيسي للتطبيق.
 *
 * ⚠️ لا تُغيِّر الوراثة: `AudioServiceActivity` لازمة لخدمة الصوت في الخلفية
 * (مشغّل القرآن والإشعار الصوتي).
 *
 * هنا أيضًا قناة الذكر العائم (`com.flc.azkari/overlay`): التحقق من الصلاحية،
 * طلبها، وتشغيل/إيقاف الخدمة الأمامية **من داخل التطبيق** بطلب المستخدم.
 */
class MainActivity : AudioServiceActivity() {

    private var overlayChannel: MethodChannel? = null
    private var crashChannel: MethodChannel? = null

    /**
     * هل النشاط ظاهر فعليًا (بين `onResume` و`onPause`)؟
     *
     * هذا هو حارس بدء الخدمة الأمامية: أندرويد 12+ يرفض `startForegroundService`
     * إذا لم يكن التطبيق في المقدمة، والرفض أثناء الإقلاع البارد قد ينتهي بإغلاق
     * التطبيق. لذلك لا نبدأ الخدمة إلا بعد ظهور النشاط وبضغط المستخدم.
     */
    @Volatile
    private var overlayResumed = false

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // تسجيل انهيارات أصلي: إن انهار التطبيق مستقبلًا يظهر السبب الحقيقي
        // (النوع + الرسالة + stack) في الإعدادات › التشخيص وفي logcat.
        CrashRecorder.install(this)
    }

    override fun onResume() {
        super.onResume()
        overlayResumed = true
    }

    override fun onPause() {
        overlayResumed = false
        super.onPause()
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val channel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            ZikrOverlayBridge.CHANNEL
        )
        overlayChannel = channel
        ZikrOverlayBridge.channel = channel

        // قناة تقارير الأعطال: تتيح نسخ الـ stack الكامل من داخل التطبيق.
        val crash = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            CrashRecorder.CHANNEL
        )
        crashChannel = crash
        crash.setMethodCallHandler { call, result ->
            when (call.method) {
                "last" -> result.success(CrashRecorder.lastCrash(this) ?: "")
                "summary" -> result.success(CrashRecorder.lastCrashSummary(this) ?: "")
                "clear" -> {
                    CrashRecorder.clear(this)
                    result.success(true)
                }
                else -> result.notImplemented()
            }
        }
        channel.setMethodCallHandler { call, result ->
            try {
                handleOverlayCall(call, result)
            } catch (t: Throwable) {
                result.error(
                    "OVERLAY_ERROR",
                    t.javaClass.simpleName + ": " + (t.message ?: ""),
                    null
                )
            }
        }
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        crashChannel?.setMethodCallHandler(null)
        crashChannel = null
        val existing = overlayChannel
        existing?.setMethodCallHandler(null)
        if (ZikrOverlayBridge.channel === existing) {
            ZikrOverlayBridge.channel = null
        }
        overlayChannel = null
        super.cleanUpFlutterEngine(flutterEngine)
    }

    private fun handleOverlayCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "isPermissionGranted" -> result.success(canDrawOverlays())
            "requestPermission" -> result.success(openOverlayPermissionSettings())
            "start", "showNow" -> {
                if (!canDrawOverlays()) {
                    result.success(false)
                    return
                }
                // الخدمة لا تبدأ إلا والنشاط ظاهر وبطلب صريح من المستخدم.
                if (!overlayResumed) {
                    ZikrOverlayBridge.emit(
                        ZikrOverlayService.STATE_START_FAILED,
                        "activity_not_resumed"
                    )
                    result.success(false)
                    return
                }
                val action = if (call.method == "showNow") {
                    ZikrOverlayService.ACTION_SHOW_NOW
                } else {
                    ZikrOverlayService.ACTION_START
                }
                val started = try {
                    startOverlayService(call, action)
                    true
                } catch (t: Throwable) {
                    // فشل البدء يُعرض في الإعدادات ولا يُسقط التطبيق.
                    ZikrOverlayBridge.emit(
                        ZikrOverlayService.STATE_START_FAILED,
                        t.javaClass.simpleName + ": " + (t.message ?: "")
                    )
                    false
                }
                result.success(started)
            }
            "configure" -> {
                if (!ZikrOverlayService.isRunning) {
                    result.success(false)
                    return
                }
                startOverlayService(call, ZikrOverlayService.ACTION_CONFIGURE)
                result.success(true)
            }
            "stop" -> {
                if (!ZikrOverlayService.isRunning) {
                    result.success(true)
                    return
                }
                // إيقاف لطيف: ACTION_STOP تُزيل النافذة والإشعار ثم stopSelf.
                // لو تعذّر إرساله (حالة نادرة) نُوقف الخدمة مباشرة.
                val stopIntent = Intent(this, ZikrOverlayService::class.java)
                    .setAction(ZikrOverlayService.ACTION_STOP)
                val stopped = try {
                    startService(stopIntent)
                    true
                } catch (_: Throwable) {
                    stopService(Intent(this, ZikrOverlayService::class.java))
                }
                result.success(stopped)
            }
            "isRunning" -> result.success(ZikrOverlayService.isRunning)
            "diagnostics" -> result.success(diagnostics())
            else -> result.notImplemented()
        }
    }

    private fun canDrawOverlays(): Boolean {
        if (Build.VERSION.SDK_INT < 23) return true
        return Settings.canDrawOverlays(this)
    }

    /**
     * يفتح شاشة صلاحية «الظهور فوق التطبيقات» للتطبيق تحديدًا.
     * يعود المستخدم للتطبيق ونعيد التحقق من الصلاحية عند `resumed`.
     */
    private fun openOverlayPermissionSettings(): Boolean {
        if (Build.VERSION.SDK_INT < 23) return true
        val intents = ArrayList<Intent>()
        intents.add(
            Intent(
                Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
                Uri.parse("package:$packageName")
            )
        )
        intents.add(Intent(Settings.ACTION_MANAGE_OVERLAY_PERMISSION))
        intents.add(Intent(Settings.ACTION_SETTINGS))
        for (intent in intents) {
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            try {
                startActivity(intent)
                return true
            } catch (_: Throwable) {
                // نجرّب البديل التالي بدل الانهيار.
            }
        }
        return false
    }

    private fun startOverlayService(call: MethodCall, action: String) {
        val intent = Intent(this, ZikrOverlayService::class.java)
        intent.action = action
        // قائمة الأذكار تُمرَّر نصًا واحدًا (ترميز ZikrItemsCodec) بدل Parcelable.
        val rawItems = call.argument<List<Any?>>("items")
        if (rawItems != null) {
            val encoded = ZikrItemsCodec.encode(
                rawItems.mapNotNull { entry ->
                    val map = entry as? Map<*, *> ?: return@mapNotNull null
                    Triple(
                        map["text"]?.toString().orEmpty(),
                        map["source"]?.toString().orEmpty(),
                        map["category"]?.toString().orEmpty()
                    )
                }
            )
            intent.putExtra(ZikrOverlayService.EXTRA_ITEMS, encoded)
        }
        call.argument<Int>("intervalMinutes")?.let { minutes ->
            intent.putExtra(ZikrOverlayService.EXTRA_INTERVAL, minutes)
        }
        call.argument<Boolean>("showNow")?.let { showNow ->
            intent.putExtra(ZikrOverlayService.EXTRA_SHOW_NOW, showNow)
        }
        call.argument<Map<String, String>>("texts")?.let { texts ->
            for ((key, value) in texts) {
                if (ZikrOverlayService.TEXT_KEYS.contains(key)) {
                    intent.putExtra(key, value)
                }
            }
        }
        if (Build.VERSION.SDK_INT >= 26) {
            startForegroundService(intent)
        } else {
            startService(intent)
        }
    }

    private fun diagnostics(): Map<String, Any?> {
        val notificationsEnabled = try {
            NotificationManagerCompat.from(this).areNotificationsEnabled()
        } catch (_: Throwable) {
            true
        }
        return mapOf(
            "sdk" to Build.VERSION.SDK_INT,
            "targetSdk" to applicationInfo.targetSdkVersion,
            "canDrawOverlays" to canDrawOverlays(),
            "running" to ZikrOverlayService.isRunning,
            "lastState" to ZikrOverlayBridge.lastState,
            "lastDetail" to ZikrOverlayBridge.lastDetail,
            "notificationsEnabled" to notificationsEnabled,
            "manufacturer" to Build.MANUFACTURER,
            "model" to Build.MODEL,
            "activityResumed" to overlayResumed,
            "lastCrash" to (CrashRecorder.lastCrashSummary(this) ?: "")
        ) + ZikrOverlayService.stats()
    }
}
