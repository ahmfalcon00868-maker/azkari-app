package com.flc.azkari

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.graphics.Color
import android.graphics.PixelFormat
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.provider.Settings
import android.text.TextUtils
import android.util.TypedValue
import android.view.Gravity
import android.view.MotionEvent
import android.view.View
import android.view.WindowManager
import android.view.animation.DecelerateInterpolator
import android.widget.FrameLayout
import android.widget.ImageView
import android.widget.LinearLayout
import android.widget.TextView
import androidx.core.app.NotificationCompat

/**
 * خدمة الذكر العائم: الخدمة الأمامية الوحيدة المسؤولة عن نافذة الذكر.
 *
 * سبب جذري أُصلح هنا (بديل flutter_overlay_window 0.4.5):
 * 1) المكتبة القديمة كانت تُشغّل خدمتها بـ `Context.startService()` من مؤقّت
 *    داخل التطبيق وهو في الخلفية ⇒ `IllegalStateException` على أندرويد 8+
 *    (قيود الخدمات الخلفية) ⇒ لا نافذة إطلاقًا وبلا أي أثر (الخطأ كان مبتلعًا).
 * 2) حتى مع `startForegroundService`، أندرويد 12+ يرفض بدء خدمة أمامية من
 *    الخلفية، وأندرويد 15+ يشترط لمن يحمل SYSTEM_ALERT_WINDOW أن تكون هناك
 *    نافذة ظاهرة قبل بدء الخدمة (حلقة مغلقة). لذلك تُشغَّل الخدمة **من واجهة
 *    التطبيق** بطلب المستخدم، ثم تبقى حيّة وتضيف النافذة بنفسها.
 * 3) النافذة تُضاف مباشرة بـ TYPE_APPLICATION_OVERLAY بصلاحية
 *    SYSTEM_ALERT_WINDOW — بلا وسيط ولا محرّك Flutter ثانٍ.
 *
 * لا إقلاع تلقائي: START_NOT_STICKY ولا مستقبِل BOOT_COMPLETED. التشغيل فقط
 * بطلب صريح من المستخدم داخل التطبيق أو من إشعاره.
 */
class ZikrOverlayService : Service() {

    private val handler = Handler(Looper.getMainLooper())
    private var windowManager: WindowManager? = null
    private var cardView: View? = null
    private var textView: TextView? = null
    private var brandView: TextView? = null

    private var zikrs: List<String> = emptyList()
    private var index: Int = -1
    private var intervalMinutes: Int = ZikrOverlayLogic.MAX_INTERVAL_MINUTES
    private var texts: Map<String, String> = emptyMap()
    private var permissionMissingReported = false
    private var stopped = false

    private val autoHideTask = Runnable { hideOverlay(animate = true) }
    private val nextShowTask = Runnable {
        if (!stopped) showOverlay(scheduleAutoHide = true)
    }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onCreate() {
        super.onCreate()
        windowManager = getSystemService(Context.WINDOW_SERVICE) as? WindowManager
        setRunningState(true)
        ZikrOverlayBridge.emit(STATE_RUNNING, null)
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        // أي بدء عبر startForegroundService يُلزمنا بـ startForeground خلال 5 ثوانٍ.
        ensureForeground()

        val action = intent?.action
        if (action == ACTION_STOP) {
            stopEverything()
            return START_NOT_STICKY
        }
        if (intent != null) applyConfig(intent)

        when (action) {
            ACTION_SHOW_NOW -> {
                showOverlay(scheduleAutoHide = true)
                scheduleNextShow()
            }
            ACTION_CONFIGURE -> scheduleNextShow()
            ACTION_START -> {
                // عند إعادة تشغيل الميزة تلقائيًا بعد فتح التطبيق لا نُظهر ذكرًا
                // فورًا؛ الظهور الفوري يكون بطلب المستخدم فقط.
                val showImmediately = intent?.getBooleanExtra(EXTRA_SHOW_NOW, true) ?: true
                if (showImmediately) {
                    showOverlay(scheduleAutoHide = true)
                }
                scheduleNextShow()
            }
            else -> {
                // بدء بلا Intent (نادر) أو إعادة إنشاء: لا نُظهر شيئًا تلقائيًا.
                if (zikrs.isEmpty()) {
                    stopEverything()
                } else {
                    scheduleNextShow()
                }
            }
        }
        return START_NOT_STICKY
    }

    // ─── الإعداد ────────────────────────────────────────────────

    private fun applyConfig(intent: Intent) {
        val list = intent.getStringArrayListExtra(EXTRA_ZIKRS)
        if (list != null) {
            val cleaned = ArrayList<String>()
            for (item in list) {
                val trimmed = item.trim()
                if (trimmed.isNotEmpty()) cleaned.add(trimmed)
            }
            if (cleaned.isNotEmpty()) {
                zikrs = cleaned
                if (index >= zikrs.size) index = -1
            }
        }
        intervalMinutes = ZikrOverlayLogic.clampIntervalMinutes(
            intent.getIntExtra(EXTRA_INTERVAL, ZikrOverlayLogic.MAX_INTERVAL_MINUTES)
        )
        val map = HashMap<String, String>()
        for (key in TEXT_KEYS) {
            val value = intent.getStringExtra(key)
            if (!value.isNullOrEmpty()) map[key] = value
        }
        if (map.isNotEmpty()) texts = map
    }

    private fun label(key: String, fallback: String): String {
        val value = texts[key]
        return if (value.isNullOrEmpty()) fallback else value
    }

    // ─── الخدمة الأمامية والإشعار ───────────────────────────────

    private fun ensureForeground() {
        ensureChannel()
        val notification = buildNotification(permissionGranted())
        try {
            if (Build.VERSION.SDK_INT >= 34) {
                startForeground(
                    NOTIFICATION_ID,
                    notification,
                    ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE
                )
            } else {
                startForeground(NOTIFICATION_ID, notification)
            }
        } catch (t: Throwable) {
            // ForegroundServiceStartNotAllowedException / SecurityException على 12+:
            // لا انهيار — نُبلّغ التطبيق ليُرشد المستخدم.
            ZikrOverlayBridge.emit(
                STATE_START_FAILED,
                t.javaClass.simpleName + ": " + (t.message ?: "")
            )
            stopEverything("failed")
        }
    }

    private fun ensureChannel() {
        if (Build.VERSION.SDK_INT < 26) return
        val manager = getSystemService(Context.NOTIFICATION_SERVICE) as? NotificationManager ?: return
        if (manager.getNotificationChannel(CHANNEL_ID) != null) return
        val channel = NotificationChannel(
            CHANNEL_ID,
            label(TEXT_CHANNEL_NAME, "الذكر العائم"),
            NotificationManager.IMPORTANCE_LOW
        )
        channel.description = label(TEXT_CHANNEL_DESC, "إشعار ثابت ما دام الذكر العائم مفعّلًا")
        channel.setShowBadge(false)
        channel.enableVibration(false)
        channel.setSound(null, null)
        channel.lockscreenVisibility = Notification.VISIBILITY_SECRET
        manager.createNotificationChannel(channel)
    }

    private fun buildNotification(withPermission: Boolean): Notification {
        val title = label(
            TEXT_NOTIF_TITLE,
            if (withPermission) "الذكر العائم يعمل" else "الذكر العائم يحتاج صلاحية"
        )
        val body = label(
            TEXT_NOTIF_BODY,
            if (withPermission) {
                "يظهر الذكر فوق التطبيقات حسب المدة المختارة"
            } else {
                "افتح أذكاري وامنح «الظهور فوق التطبيقات»"
            }
        )
        val builder = NotificationCompat.Builder(this, CHANNEL_ID)
            .setContentTitle(title)
            .setContentText(body)
            .setSmallIcon(smallIconRes())
            .setOngoing(true)
            .setShowWhen(false)
            .setOnlyAlertOnce(true)
            .setPriority(NotificationCompat.PRIORITY_LOW)
            .setCategory(NotificationCompat.CATEGORY_SERVICE)
            .setContentIntent(openAppIntent())

        val stopIntent = Intent(this, ZikrOverlayService::class.java).setAction(ACTION_STOP)
        val stopPending = PendingIntent.getService(
            this,
            REQUEST_STOP,
            stopIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        builder.addAction(0, label(TEXT_NOTIF_STOP, "إيقاف الذكر العائم"), stopPending)
        return builder.build()
    }

    private fun refreshNotification() {
        val manager = getSystemService(Context.NOTIFICATION_SERVICE) as? NotificationManager ?: return
        try {
            manager.notify(NOTIFICATION_ID, buildNotification(permissionGranted()))
        } catch (_: Throwable) {
            // فشل تحديث الإشعار لا يُسقط الميزة.
        }
    }

    private fun openAppIntent(): PendingIntent {
        val intent = Intent(this, MainActivity::class.java)
        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP)
        return PendingIntent.getActivity(
            this,
            REQUEST_OPEN,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
    }

    private fun smallIconRes(): Int {
        val byName = resources.getIdentifier("ic_notification", "drawable", packageName)
        return if (byName != 0) byName else android.R.drawable.ic_dialog_info
    }

    private fun permissionGranted(): Boolean {
        if (Build.VERSION.SDK_INT < 23) return true
        return Settings.canDrawOverlays(this)
    }

    // ─── النافذة ────────────────────────────────────────────────

    private fun showOverlay(scheduleAutoHide: Boolean) {
        if (zikrs.isEmpty()) {
            ZikrOverlayBridge.emit(STATE_EMPTY, null)
            return
        }
        if (!permissionGranted()) {
            if (!permissionMissingReported) {
                permissionMissingReported = true
                ZikrOverlayBridge.emit(STATE_PERMISSION_MISSING, null)
                refreshNotification()
            }
            return
        }
        permissionMissingReported = false

        val existing = cardView
        if (existing != null) {
            advanceZikr(animateText = true)
            if (scheduleAutoHide) restartAutoHide()
            return
        }

        val manager = windowManager ?: return
        val view = buildCard()
        try {
            manager.addView(view, buildParams())
        } catch (t: Throwable) {
            // BadTokenException / SecurityException: لا انهيار، بل تشخيص ظاهر.
            ZikrOverlayBridge.emit(
                STATE_WINDOW_FAILED,
                t.javaClass.simpleName + ": " + (t.message ?: "")
            )
            return
        }

        cardView = view
        if (index < 0) index = ZikrOverlayLogic.firstIndex(zikrs.size)
        bindText()
        animateIn(view)
        ZikrOverlayBridge.emit(STATE_SHOWN, zikrs.getOrNull(index))
        if (scheduleAutoHide) restartAutoHide()
    }

    private fun buildParams(): WindowManager.LayoutParams {
        val type = if (Build.VERSION.SDK_INT >= 26) {
            WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
        } else {
            @Suppress("DEPRECATION")
            WindowManager.LayoutParams.TYPE_PHONE
        }
        val params = WindowManager.LayoutParams(
            WindowManager.LayoutParams.MATCH_PARENT,
            WindowManager.LayoutParams.WRAP_CONTENT,
            type,
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
                WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN or
                WindowManager.LayoutParams.FLAG_HARDWARE_ACCELERATED,
            PixelFormat.TRANSLUCENT
        )
        params.gravity = Gravity.TOP or Gravity.CENTER_HORIZONTAL
        params.y = statusBarHeight() + dp(6f)
        params.setTitle("AzkariZikrOverlay")
        return params
    }

    private fun buildCard(): View {
        val outer = FrameLayout(this)
        outer.layoutDirection = View.LAYOUT_DIRECTION_RTL
        val horizontal = dp(12f)
        outer.setPadding(horizontal, 0, horizontal, 0)

        val card = LinearLayout(this)
        card.orientation = LinearLayout.HORIZONTAL
        card.gravity = Gravity.CENTER_VERTICAL
        card.layoutDirection = View.LAYOUT_DIRECTION_RTL
        card.setPadding(dp(14f), dp(11f), dp(10f), dp(11f))
        card.background = cardBackground()
        card.elevation = dp(8f).toFloat()
        card.isClickable = true

        val iconRes = resources.getIdentifier("ic_launcher", "mipmap", packageName)
        if (iconRes != 0) {
            val icon = ImageView(this)
            icon.setImageResource(iconRes)
            icon.background = iconBackground()
            icon.clipToOutline = true
            val iconLp = LinearLayout.LayoutParams(dp(34f), dp(34f))
            iconLp.marginEnd = dp(10f)
            icon.layoutParams = iconLp
            card.addView(icon)
        }

        val column = LinearLayout(this)
        column.orientation = LinearLayout.VERTICAL
        column.layoutDirection = View.LAYOUT_DIRECTION_RTL
        column.layoutParams = LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1f)

        val brand = TextView(this)
        brand.text = label(TEXT_BRAND, "أذكاري • واذكر ربك إذا نسيت")
        brand.setTextColor(Color.parseColor("#BAE6FD"))
        brand.textSize = 10.5f
        brand.typeface = Typeface.create("sans-serif-medium", Typeface.BOLD)
        brand.maxLines = 1
        brand.textDirection = View.TEXT_DIRECTION_RTL
        brand.layoutDirection = View.LAYOUT_DIRECTION_RTL
        brandView = brand
        column.addView(brand)

        val zikrText = TextView(this)
        zikrText.text = zikrs.getOrNull(index) ?: zikrs.firstOrNull().orEmpty()
        zikrText.setTextColor(Color.WHITE)
        zikrText.textSize = 16f
        zikrText.typeface = Typeface.create("sans-serif-medium", Typeface.BOLD)
        zikrText.maxLines = 3
        zikrText.ellipsize = TextUtils.TruncateAt.END
        zikrText.setLineSpacing(dp(3f).toFloat(), 1f)
        zikrText.setPadding(0, dp(3f), 0, 0)
        zikrText.textDirection = View.TEXT_DIRECTION_RTL
        zikrText.layoutDirection = View.LAYOUT_DIRECTION_RTL
        textView = zikrText
        column.addView(zikrText)
        card.addView(column)

        val close = ImageView(this)
        close.setImageDrawable(closeDrawable())
        close.contentDescription = label(TEXT_CLOSE, "إخفاء الذكر")
        val closeLp = LinearLayout.LayoutParams(dp(30f), dp(30f))
        closeLp.marginStart = dp(6f)
        close.layoutParams = closeLp
        close.setPadding(dp(8f), dp(8f), dp(8f), dp(8f))
        close.setOnClickListener {
            hideOverlay(animate = true)
        }
        card.addView(close)

        card.setOnClickListener { advanceZikr(animateText = true) }
        attachSwipeToDismiss(card)

        outer.addView(
            card,
            FrameLayout.LayoutParams(
                FrameLayout.LayoutParams.MATCH_PARENT,
                FrameLayout.LayoutParams.WRAP_CONTENT
            )
        )
        return outer
    }

    private fun cardBackground(): GradientDrawable {
        val drawable = GradientDrawable(
            GradientDrawable.Orientation.TR_BL,
            intArrayOf(
                Color.parseColor("#0A192F"),
                Color.parseColor("#0D47A1"),
                Color.parseColor("#0288D1")
            )
        )
        drawable.cornerRadius = dp(22f).toFloat()
        drawable.setStroke(dp(1.4f).coerceAtLeast(1), Color.parseColor("#8C38BDF8"))
        return drawable
    }

    private fun iconBackground(): GradientDrawable {
        val drawable = GradientDrawable()
        drawable.shape = GradientDrawable.RECTANGLE
        drawable.cornerRadius = dp(10f).toFloat()
        drawable.setColor(Color.parseColor("#1A38BDF8"))
        return drawable
    }

    private fun closeDrawable(): GradientDrawable {
        val drawable = GradientDrawable()
        drawable.shape = GradientDrawable.OVAL
        drawable.setColor(Color.parseColor("#2E38BDF8"))
        return drawable
    }

    private fun bindText() {
        textView?.text = zikrs.getOrNull(index) ?: ""
        brandView?.text = label(TEXT_BRAND, "أذكاري • واذكر ربك إذا نسيت")
    }

    private fun advanceZikr(animateText: Boolean) {
        if (zikrs.isEmpty()) return
        index = ZikrOverlayLogic.nextIndex(index, zikrs.size)
        val view = textView
        if (view == null || !animateText) {
            bindText()
            return
        }
        view.animate()
            .alpha(0.25f)
            .setDuration(ZikrOverlayLogic.TEXT_SWAP_MS)
            .withEndAction {
                bindText()
                view.animate().alpha(1f).setDuration(ZikrOverlayLogic.TEXT_SWAP_MS).start()
                ZikrOverlayBridge.emit(STATE_SHOWN, zikrs.getOrNull(index))
            }
            .start()
        restartAutoHide()
    }

    private fun animateIn(view: View) {
        view.alpha = 0f
        view.translationY = -dp(18f).toFloat()
        view.scaleX = 0.98f
        view.scaleY = 0.98f
        view.animate()
            .alpha(1f)
            .translationY(0f)
            .scaleX(1f)
            .scaleY(1f)
            .setDuration(ZikrOverlayLogic.ENTER_MS)
            .setInterpolator(DecelerateInterpolator())
            .start()
    }

    private fun hideOverlay(animate: Boolean) {
        handler.removeCallbacks(autoHideTask)
        val view = cardView
        if (view == null) {
            scheduleNextShow()
            return
        }
        if (!animate) {
            removeNow(view)
            return
        }
        view.animate()
            .alpha(0f)
            .translationY(-dp(14f).toFloat())
            .setDuration(ZikrOverlayLogic.EXIT_MS)
            .setInterpolator(DecelerateInterpolator())
            .withEndAction { removeNow(view) }
            .start()
    }

    private fun removeNow(view: View) {
        if (cardView !== view) return
        try {
            windowManager?.removeView(view)
        } catch (_: Throwable) {
            // سباق إزالة مزدوج: لا شيء لفعله.
        }
        cardView = null
        textView = null
        brandView = null
        ZikrOverlayBridge.emit(STATE_HIDDEN, null)
        scheduleNextShow()
    }

    private fun restartAutoHide() {
        handler.removeCallbacks(autoHideTask)
        handler.postDelayed(autoHideTask, ZikrOverlayLogic.AUTO_HIDE_MS)
    }

    private fun scheduleNextShow() {
        handler.removeCallbacks(nextShowTask)
        if (stopped) return
        handler.postDelayed(nextShowTask, ZikrOverlayLogic.intervalMillis(intervalMinutes))
    }

    private fun attachSwipeToDismiss(view: View) {
        var downY = 0f
        var dragging = false
        view.setOnTouchListener { _, event ->
            when (event.actionMasked) {
                MotionEvent.ACTION_DOWN -> {
                    downY = event.rawY
                    dragging = false
                    false
                }
                MotionEvent.ACTION_MOVE -> {
                    val delta = event.rawY - downY
                    if (delta < -dp(6f)) {
                        dragging = true
                        view.translationY = ZikrOverlayLogic.dragOffsetPx(delta)
                        view.alpha = ZikrOverlayLogic.dragAlpha(delta / density(), 1f)
                    }
                    dragging
                }
                MotionEvent.ACTION_UP, MotionEvent.ACTION_CANCEL -> {
                    if (!dragging) {
                        false
                    } else {
                        val delta = event.rawY - downY
                        if (ZikrOverlayLogic.shouldDismissBySwipe(delta / density())) {
                            hideOverlay(animate = true)
                        } else {
                            view.animate()
                                .translationY(0f)
                                .alpha(1f)
                                .setDuration(160L)
                                .start()
                        }
                        true
                    }
                }
                else -> false
            }
        }
    }

    private fun density(): Float {
        val value = resources.displayMetrics.density
        return if (value <= 0f) 1f else value
    }

    private fun statusBarHeight(): Int {
        val id = resources.getIdentifier("status_bar_height", "dimen", "android")
        val value = if (id > 0) resources.getDimensionPixelSize(id) else dp(24f)
        return if (value <= 0) dp(24f) else value
    }

    private fun dp(value: Float): Int =
        TypedValue.applyDimension(TypedValue.COMPLEX_UNIT_DIP, value, resources.displayMetrics).toInt()

    // ─── الإيقاف ────────────────────────────────────────────────

    private fun stopEverything(reason: String = "user") {
        if (stopped) return
        stopped = true
        handler.removeCallbacksAndMessages(null)
        val view = cardView
        if (view != null) {
            try {
                windowManager?.removeView(view)
            } catch (_: Throwable) {
            }
        }
        cardView = null
        textView = null
        brandView = null
        setRunningState(false)
        ZikrOverlayBridge.emit(STATE_STOPPED, reason)
        try {
            if (Build.VERSION.SDK_INT >= 24) {
                stopForeground(STOP_FOREGROUND_REMOVE)
            } else {
                @Suppress("DEPRECATION")
                stopForeground(true)
            }
        } catch (_: Throwable) {
        }
        stopSelf()
    }

    override fun onDestroy() {
        handler.removeCallbacksAndMessages(null)
        val view = cardView
        if (view != null) {
            try {
                windowManager?.removeView(view)
            } catch (_: Throwable) {
            }
        }
        cardView = null
        setRunningState(false)
        if (!stopped) {
            // النظام أنهى الخدمة (مثلاً من إعدادات النظام): نُبلّغ التطبيق.
            ZikrOverlayBridge.emit(STATE_STOPPED, "destroyed")
        }
        super.onDestroy()
    }

    companion object {
        const val ACTION_START = "com.flc.azkari.overlay.START"
        const val ACTION_STOP = "com.flc.azkari.overlay.STOP"
        const val ACTION_SHOW_NOW = "com.flc.azkari.overlay.SHOW_NOW"
        const val ACTION_CONFIGURE = "com.flc.azkari.overlay.CONFIGURE"

        const val EXTRA_ZIKRS = "zikrs"
        const val EXTRA_INTERVAL = "intervalMinutes"
        const val EXTRA_SHOW_NOW = "showNow"
        const val TEXT_BRAND = "brand"
        const val TEXT_CHANNEL_NAME = "channelName"
        const val TEXT_CHANNEL_DESC = "channelDesc"
        const val TEXT_NOTIF_TITLE = "notifTitle"
        const val TEXT_NOTIF_BODY = "notifBody"
        const val TEXT_NOTIF_STOP = "notifStop"
        const val TEXT_CLOSE = "close"

        const val STATE_RUNNING = "running"
        const val STATE_SHOWN = "shown"
        const val STATE_HIDDEN = "hidden"
        const val STATE_STOPPED = "stopped"
        const val STATE_PERMISSION_MISSING = "permission_missing"
        const val STATE_WINDOW_FAILED = "window_failed"
        const val STATE_START_FAILED = "start_failed"
        const val STATE_EMPTY = "empty"

        val TEXT_KEYS = arrayOf(
            TEXT_BRAND,
            TEXT_CHANNEL_NAME,
            TEXT_CHANNEL_DESC,
            TEXT_NOTIF_TITLE,
            TEXT_NOTIF_BODY,
            TEXT_NOTIF_STOP,
            TEXT_CLOSE
        )

        private const val CHANNEL_ID = "azkari_zikr_overlay_v2"
        private const val NOTIFICATION_ID = 7331
        private const val REQUEST_OPEN = 20
        private const val REQUEST_STOP = 21

        @Volatile
        private var runningState: Boolean = false

        /** هل الخدمة تعمل الآن؟ (تُقرأ من MainActivity) */
        val isRunning: Boolean
            get() = runningState

        internal fun setRunningState(value: Boolean) {
            runningState = value
        }
    }
}
