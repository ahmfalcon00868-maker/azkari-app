package com.flc.azkari

import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build

import es.antonborri.home_widget.HomeWidgetLaunchIntent

/**
 * إنشاء PendingIntent لفتح التطبيق من ويدجت الشاشة الرئيسية — بديل صحيح عن
 * `HomeWidgetLaunchIntent.getActivity` في `home_widget 0.6.0`.
 *
 * ⚠️ العلّة (مُثبتة بـ Stack Trace على أندرويد 16 / API 36):
 * المكتبة، منذ أندرويد 14 (SDK 34)، تُنشئ `ActivityOptions` وتضبط فيه
 * `pendingIntentBackgroundActivityStartMode = MODE_BACKGROUND_ACTIVITY_START_ALLOWED`
 * ثم تُمرّره إلى `PendingIntent.getActivity(...)`. النظام يرفض ذلك لأن هذا الخيار
 * خاص بـ **إرسال** الـ PendingIntent لا بإنشائه:
 *
 * ```
 * java.lang.RuntimeException: Unable to start receiver com.flc.azkari.AyahWidgetProvider:
 *   java.lang.IllegalArgumentException: pendingIntentBackgroundActivityStartMode
 *   must not be set when creating a PendingIntent
 *     at android.app.PendingIntent.getActivityAsUser(PendingIntent.java:579)
 *     at android.app.PendingIntent.getActivity(PendingIntent.java:560)
 *     at a2.c(...)                                  // HomeWidgetLaunchIntent.getActivity
 *     at com.flc.azkari.AyahWidgetProvider.render(...)
 *     at com.flc.azkari.AyahWidgetProvider.onUpdate(...)
 *     at android.appwidget.AppWidgetProvider.onReceive(AppWidgetProvider.java:71)
 * ```
 *
 * فيموت التطبيق كله عند كل تحديث للويدجت (أو عند تركيبه) على أندرويد 14+.
 *
 * الحل: نبني الـ PendingIntent بأنفسنا بلا `ActivityOptions` إطلاقًا، مع الإبقاء
 * على **نفس** `action` و`data` اللذين يتعرّف عليهما home_widget في Dart
 * (`initiallyLaunchedFromHomeWidget` / `widgetClicked`)، وإضافة `FLAG_IMMUTABLE`.
 * النقر على الويدجت يحدث من مشغّل (Launcher) في المقدمة، فلا حاجة لخيار BAL.
 */
internal object WidgetLaunchIntents {

    /** نفس معرّف الإجراء الذي تتوقعه مكتبة home_widget في Dart. */
    private const val REQUEST_OPEN_AZCAR = 4101

    /**
     * @param uri مسار داخلي مثل `azkari://azkar` أو `azkari://tasbih`.
     */
    fun openApp(context: Context, uri: String, requestCode: Int = REQUEST_OPEN_AZCAR): PendingIntent {
        val intent = Intent(context, MainActivity::class.java).apply {
            action = HomeWidgetLaunchIntent.HOME_WIDGET_LAUNCH_ACTION
            data = Uri.parse(uri)
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
        }
        var pendingFlags = PendingIntent.FLAG_UPDATE_CURRENT
        if (Build.VERSION.SDK_INT >= 23) {
            pendingFlags = pendingFlags or PendingIntent.FLAG_IMMUTABLE
        }
        return PendingIntent.getActivity(context, requestCode, intent, pendingFlags)
    }
}
