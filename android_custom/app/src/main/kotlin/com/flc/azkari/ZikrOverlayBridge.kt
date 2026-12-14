package com.flc.azkari

import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.MethodChannel

/**
 * جسر حالة الذكر العائم بين الخدمة الأصلية وطبقة Dart.
 *
 * يحفظ آخر حالة/خطأ (ليقرأهما التشخيص حتى لو لم يكن المستمع جاهزًا) ويُرسل
 * الحدث إلى Dart على الخيط الرئيسي. لا يفشل أبدًا بصمت: آخر خطأ يبقى محفوظًا.
 */
object ZikrOverlayBridge {

    /** نفس اسم القناة في `ZikrOverlayService.channelName` على جهة Dart. */
    const val CHANNEL = "com.flc.azkari/overlay"

    private val mainHandler = Handler(Looper.getMainLooper())

    @Volatile
    var channel: MethodChannel? = null

    @Volatile
    var lastState: String = "idle"

    @Volatile
    var lastDetail: String? = null

    fun emit(state: String, detail: String?) {
        lastState = state
        lastDetail = detail
        mainHandler.post {
            val target = channel ?: return@post
            try {
                target.invokeMethod(
                    "state",
                    mapOf("state" to state, "detail" to detail)
                )
            } catch (_: Throwable) {
                // القناة قد تُفصل عند إعادة إنشاء المحرّك؛ الحالة محفوظة أعلاه.
            }
        }
    }
}
