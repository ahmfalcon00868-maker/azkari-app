package com.flc.azkari

import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.Context
import android.os.Build
import android.util.Log
import androidx.core.app.NotificationCompat
import java.io.File
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

/**
 * مسجّل انهيارات أصلي (Native Crash Recorder).
 *
 * لماذا: انهيار بدء التشغيل على أندرويد 16 يظهر للمستخدم كتنبيه «تم إغلاق
 * التطبيق» بلا أي تفصيل. بدل التخمين، نلتقط هنا **أول FATAL EXCEPTION** كاملًا
 * (النوع + الرسالة + الـ stack trace + سبب الجذر `Caused by`) ونحفظه في:
 *
 * 1. ملف `filesDir/last_crash.txt` (يبقى بعد إعادة التشغيل).
 * 2. تفضيلات `azkari_crash_state` (يُقرأ سريعًا في `diagnostics`).
 * 3. Logcat بوسم `AzkariCrash` (يُقرأ بأمر واحد: `adb logcat -s AzkariCrash`).
 *
 * ثم نُعيد الرمي للمعالج السابق حتى يبقى سلوك النظام كما هو (نافذة الإغلاق)،
 * فلا نُخفي الانهيار ولا نُغيّر سلوك أندرويد — نُضيف تسجيلًا فقط.
 */
object CrashRecorder {

    /** قناة Flutter لقراءة/نسخ/مسح تقرير العطل من داخل التطبيق. */
    const val CHANNEL = "com.flc.azkari/crash"

    private const val TAG = "AzkariCrash"
    private const val PREFS = "azkari_crash_state"
    private const val KEY_LAST = "lastCrash"
    private const val KEY_WHEN = "lastCrashAt"
    private const val FILE_NAME = "last_crash.txt"
    private const val MAX_CHARS = 8000
    private const val NOTIFICATION_ID = 7332
    private const val CHANNEL_ID = "azkari_crash_reports"

    @Volatile
    private var installed = false

    /** يُثبَّت مرة واحدة في `MainActivity.onCreate` — لا يرمي أبدًا. */
    fun install(context: Context) {
        if (installed) return
        installed = true
        val app = context.applicationContext
        val previous = Thread.getDefaultUncaughtExceptionHandler()
        Thread.setDefaultUncaughtExceptionHandler { thread, error ->
            try {
                record(app, thread, error)
            } catch (_: Throwable) {
                // فشل التسجيل لا يجوز أن يمنع سلوك النظام الطبيعي.
            }
            if (previous != null) {
                previous.uncaughtException(thread, error)
            } else {
                android.os.Process.killProcess(android.os.Process.myPid())
                kotlin.system.exitProcess(10)
            }
        }
    }

    private fun record(app: Context, thread: Thread, error: Throwable) {
        val builder = StringBuilder()
        val now = SimpleDateFormat("yyyy-MM-dd HH:mm:ss", Locale.US).format(Date())
        builder.append("time: ").append(now).append('\n')
        builder.append("thread: ").append(thread.name).append('\n')
        builder.append("device: ").append(Build.MANUFACTURER).append(' ')
            .append(Build.MODEL).append(" sdk=").append(Build.VERSION.SDK_INT).append('\n')
        builder.append("exception: ").append(error.javaClass.name)
            .append(": ").append(error.message ?: "").append('\n')
        builder.append("stack:\n")

        // stack trace كامل — وهو ما يحدّد الملف والسطر بدقة.
        val buffer = java.io.StringWriter()
        error.printStackTrace(java.io.PrintWriter(buffer))
        builder.append(buffer.toString())

        // سبب الجذر (Caused by) جزء من printStackTrace أعلاه، نُبرزه أيضًا.
        var cause: Throwable? = error.cause
        var depth = 0
        while (cause != null && depth < 4) {
            builder.append("caused_by[").append(depth).append("]: ")
                .append(cause.javaClass.name).append(": ")
                .append(cause.message ?: "").append('\n')
            cause = cause.cause
            depth++
        }

        var text = builder.toString()
        if (text.length > MAX_CHARS) text = text.substring(0, MAX_CHARS) + "\n...(truncated)"

        Log.e(TAG, text)

        // إشعار يبقى بعد موت العملية: يقرأه المستخدم حتى لو لم يفتح التطبيق،
        // فيصل إلينا سبب الانهيار الحقيقي بدل «تم إغلاق التطبيق» فقط.
        try {
            notifyCrash(app, error, text)
        } catch (_: Throwable) {
        }
        try {
            File(app.filesDir, FILE_NAME).writeText(text)
        } catch (_: Throwable) {
        }
        try {
            app.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit()
                .putString(KEY_LAST, text)
                .putLong(KEY_WHEN, System.currentTimeMillis())
                .commit()
        } catch (_: Throwable) {
        }
    }

    private fun notifyCrash(app: Context, error: Throwable, full: String) {
        val manager = app.getSystemService(Context.NOTIFICATION_SERVICE) as? NotificationManager
            ?: return
        if (Build.VERSION.SDK_INT >= 26) {
            val channel = NotificationChannel(
                CHANNEL_ID,
                "تقارير الأعطال",
                NotificationManager.IMPORTANCE_HIGH
            )
            channel.description = "يظهر مرة واحدة عند انهيار التطبيق ليساعد على إصلاحه"
            manager.createNotificationChannel(channel)
        }
        val head = describe(error)
        val stackLines = full.split('\n')
            .filter { it.startsWith("at ") }
            .take(6)
            .joinToString("\n")
        val notification = NotificationCompat.Builder(app, CHANNEL_ID)
            .setContentTitle("تقرير عطل أذكاري")
            .setContentText(head.take(120))
            .setStyle(
                NotificationCompat.BigTextStyle().bigText(
                    head + "\n" + stackLines + "\n\n" +
                        "التفاصيل الكاملة داخل التطبيق: الإعدادات › التشخيص."
                )
            )
            .setSmallIcon(android.R.drawable.stat_notify_error)
            .setAutoCancel(true)
            .setPriority(NotificationCompat.PRIORITY_HIGH)
            .build()
        manager.notify(NOTIFICATION_ID, notification)
    }

    /** آخر انهيار محفوظ (للعرض في إعدادات التشخيص). */
    fun lastCrash(context: Context): String? {
        val store = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        val stored = store.getString(KEY_LAST, null)
        if (!stored.isNullOrEmpty()) return stored
        return try {
            val file = File(context.filesDir, FILE_NAME)
            if (file.exists()) file.readText() else null
        } catch (_: Throwable) {
            null
        }
    }

    /**
     * سطر مختصر للعرض داخل التطبيق: النوع والرسالة، ثم `Caused by` (وهو السبب
     * الحقيقي في أخطاء المستقبلات: `Unable to start receiver` لا يحمل السبب في
     * رسالته)، ثم أول إطار من كود التطبيق مع اسم الملف ورقم السطر.
     */
    fun lastCrashSummary(context: Context): String? {
        val full = lastCrash(context) ?: return null
        val lines = full.split('\n')
        val exception = lines.firstOrNull { it.startsWith("exception: ") }
        val causes = lines.filter { it.startsWith("caused_by[") }
        var appFrame: String? = null
        var anyFrame: String? = null
        val stackStart = lines.indexOf("stack:")
        if (stackStart >= 0) {
            for (i in stackStart + 1 until lines.size) {
                val line = lines[i].trim()
                if (!line.startsWith("at ")) continue
                if (anyFrame == null) anyFrame = line
                if (line.contains("com.flc.azkari")) {
                    appFrame = line
                    break
                }
            }
        }
        val head = (exception ?: lines.firstOrNull() ?: "").removePrefix("exception: ")
        val builder = StringBuilder(head)
        causes.take(2).forEach { cause ->
            builder.append(" ← ").append(cause.substringAfter("]: "))
        }
        val frame = (appFrame ?: anyFrame)?.removePrefix("at ")
        if (frame != null) builder.append(" @ ").append(frame)
        return builder.toString()
    }

    /** وصف مختصر لسلسلة الاستثناءات (النوع + الرسالة) مع أسبابها. */
    private fun describe(error: Throwable): String {
        val builder = StringBuilder(error.javaClass.simpleName + ": " + (error.message ?: ""))
        var cause: Throwable? = error.cause
        var depth = 0
        while (cause != null && depth < 2) {
            builder.append(" ← ").append(cause.javaClass.simpleName)
                .append(": ").append(cause.message ?: "")
            cause = cause.cause
            depth++
        }
        return builder.toString()
    }

    fun clear(context: Context) {
        try {
            context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit().clear().commit()
        } catch (_: Throwable) {
        }
        try {
            File(context.filesDir, FILE_NAME).delete()
        } catch (_: Throwable) {
        }
    }
}
