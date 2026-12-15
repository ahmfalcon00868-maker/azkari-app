package com.flc.azkari

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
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
 * خدمة الذكر العائم: المسؤولة وحدها عن الجدولة والنافذة والإخفاء.
 *
 * لا تعتمد على أي مؤقّت في Dart ولا على بقاء شاشة Flutter مفتوحة:
 * كل شيء هنا (Handler على الخيط الرئيسي) داخل خدمة أمامية تبقى حيّة بعد
 * مغادرة التطبيق، ولا تتأثر بإزالة التطبيق من شاشة التطبيقات الأخيرة
 * (`android:stopWithTask="false"` + `onTaskRemoved` لا توقف الخدمة).
 *
 * إصلاحات جذرية هنا:
 * 1) المكتبة القديمة كانت تُشغّل خدمتها من الخلفية بـ startService ⇒ ممنوع على
 *    أندرويد 8+؛ هذه الخدمة تُشغَّل من واجهة التطبيق بضغط المستخدم فقط.
 * 2) النافذة القديمة كانت تبدأ بشفافية صفر ثم تعتمد على انتهاء الحركة لإظهارها؛
 *    عندما لا تُسلَّم إطارات VSYNC (التطبيق في الخلفية) تبقى النافذة غير مرئية
 *    أبدًا. الآن: النافذة مرئية من أول لحظة (شفافية 0.72 ← 1) مع تأمين يفرض
 *    الحالة النهائية بعد مدة الحركة، فلا يمكن أن تبقى مخفية.
 * 3) الضغط على البطاقة يُخفيها فقط (لا يغيّر النص ولا يوقف الخدمة).
 */
class ZikrOverlayService : Service() {

    private val handler = Handler(Looper.getMainLooper())
    private var windowManager: WindowManager? = null
    private var cardView: View? = null
    private var textView: TextView? = null
    private var sourceView: TextView? = null
    private var brandView: TextView? = null

    private var items: List<ZikrLine> = emptyList()
    private var bag: ZikrBag = ZikrBag()
    private var intervalMinutes: Int = ZikrOverlayLogic.MAX_INTERVAL_MINUTES
    private var texts: Map<String, String> = emptyMap()
    private var permissionMissingReported = false
    private var stopped = false
    private var prefs: SharedPreferences? = null

    private val autoHideTask = Runnable { hideOverlay(animate = true) }
    private val nextShowTask = Runnable { if (!stopped) showOverlay() }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onCreate() {
        super.onCreate()
        windowManager = getSystemService(Context.WINDOW_SERVICE) as? WindowManager
        prefs = getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        setRunningState(true)
        aliveSince = System.currentTimeMillis()
        recordEvent("created")
        ZikrOverlayBridge.emit(STATE_RUNNING, null)
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        // أي بدء عبر startForegroundService يُلزمنا بـ startForeground فورًا.
        if (!ensureForeground()) {
            // فشل البدء (نوع الخدمة/الصلاحية/الإشعار): نُنهي الخدمة قبل انقضاء
            // مهلة النظام، وإلا رمى النظام RemoteServiceException وقتل التطبيق
            // كله — وهذا كان يُظهر «تم إغلاق التطبيق» بدل رسالة واضحة.
            // السبب الحقيقي يصل إلى Dart كـ start_failed مع نص الاستثناء.
            stopEverything("failed")
            stopSelf(startId)
            return START_NOT_STICKY
        }

        val action = intent?.action
        if (action == ACTION_STOP) {
            recordEvent("stop_action")
            stopEverything()
            return START_NOT_STICKY
        }
        if (intent != null) applyConfig(intent)

        when (action) {
            ACTION_SHOW_NOW -> {
                recordEvent("show_now")
                showOverlay()
                scheduleNextShow()
            }
            ACTION_CONFIGURE -> {
                recordEvent("configure")
                scheduleNextShow()
            }
            ACTION_START -> {
                // إعادة تشغيل الميزة بعد فتح التطبيق لا تُظهر ذكرًا مفاجئًا؛
                // الظهور الفوري يكون بطلب المستخدم.
                val showImmediately = intent?.getBooleanExtra(EXTRA_SHOW_NOW, true) ?: true
                recordEvent(if (showImmediately) "start_show" else "start")
                if (showImmediately) showOverlay()
                scheduleNextShow()
            }
            else -> {
                if (items.isEmpty()) {
                    stopEverything()
                } else {
                    recordEvent("restart")
                    scheduleNextShow()
                }
            }
        }
        return START_NOT_STICKY
    }

    /**
     * إزالة التطبيق من «التطبيقات الأخيرة» لا تُوقف الميزة.
     * لا نُنهي الخدمة هنا إطلاقًا، ونعيد ضبط المؤقّت احتياطًا.
     */
    override fun onTaskRemoved(rootIntent: Intent?) {
        recordEvent("task_removed")
        // لا نُعيد ضبط المؤقّت هنا: إعادة الضبط كانت ستؤجّل ذكرًا اقترب موعده
        // إلى مدة كاملة جديدة بعد إزالة التطبيق من التطبيقات الأخيرة.
        super.onTaskRemoved(rootIntent)
    }

    // ─── الإعداد والحالة ────────────────────────────────────────

    private fun applyConfig(intent: Intent) {
        val decoded = ZikrItemsCodec.decode(intent.getStringExtra(EXTRA_ITEMS))
        if (decoded.isNotEmpty()) {
            val signature = ZikrItemsCodec.signature(decoded)
            if (decoded.size != items.size || signature != currentSignature) {
                items = decoded
                currentSignature = signature
                bag = ZikrBag()
                restoreSelection(signature)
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

    private var currentSignature: String = ""

    private fun restoreSelection(signature: String) {
        val store = prefs ?: return
        if (store.getString(KEY_SIGNATURE, null) != signature) return
        val restored = bag.restore(store.getString(KEY_BAG, null), items)
        if (restored) recordEvent("selection_restored")
    }

    private fun persistSelection() {
        val store = prefs ?: return
        try {
            store.edit()
                .putString(KEY_SIGNATURE, currentSignature)
                .putString(KEY_BAG, bag.snapshot())
                .apply()
        } catch (_: Throwable) {
            // فشل حفظ الاختيار لا يجوز أن يمنع العرض.
        }
    }

    private fun label(key: String, fallback: String): String {
        val value = texts[key]
        return if (value.isNullOrEmpty()) fallback else value
    }

    // ─── الخدمة الأمامية والإشعار ───────────────────────────────

    /**
     * يُحوّل الخدمة إلى خدمة أمامية بردًا وسلامًا.
     *
     * **الترتيب مقصود**: انظر تعليق `onStartCommand` — أي استثناء يتسلل من هنا
     * (أو عدم استدعاء `startForeground` في المهلة) يُسقط عملية التطبيق بأكملها
     * على أندرويد 12+، لا الخدمة فقط. لذا:
     *  - بناء الإشعار داخل try (قد يرمي على إصدارات/أجهزة مختلفة).
     *  - الفشل يُبلَّغ عنه نصًّا إلى Dart (`start_failed`) ثم تُنهى الخدمة فورًا.
     *
     * @return true إذا أصبحت الخدمة أمامية فعلًا.
     */
    private fun ensureForeground(): Boolean {
        val notification = try {
            ensureChannel()
            buildNotification(permissionGranted())
        } catch (t: Throwable) {
            ZikrOverlayBridge.emit(
                STATE_START_FAILED,
                "notification " + t.javaClass.simpleName + ": " + (t.message ?: "")
            )
            recordEvent("notification_failed")
            return false
        }
        return try {
            if (Build.VERSION.SDK_INT >= 34) {
                startForeground(
                    NOTIFICATION_ID,
                    notification,
                    ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE
                )
            } else {
                startForeground(NOTIFICATION_ID, notification)
            }
            true
        } catch (t: Throwable) {
            ZikrOverlayBridge.emit(
                STATE_START_FAILED,
                "startForeground " + t.javaClass.simpleName + ": " + (t.message ?: "")
            )
            recordEvent("foreground_failed")
            false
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

    private fun showOverlay() {
        if (stopped) return
        if (items.isEmpty()) {
            ZikrOverlayBridge.emit(STATE_EMPTY, null)
            recordEvent("empty")
            return
        }
        if (!permissionGranted()) {
            if (!permissionMissingReported) {
                permissionMissingReported = true
                ZikrOverlayBridge.emit(STATE_PERMISSION_MISSING, null)
                recordEvent("permission_missing")
                refreshNotification()
            }
            return
        }
        permissionMissingReported = false

        val item = bag.next(items) ?: return
        persistSelection()

        val existing = cardView
        if (existing != null) {
            // نافذة قائمة بالفعل: نُبقيها ظاهرة ونحدّث نصها فقط (حالة نادرة).
            bindItem(item)
            normalize(existing)
            restartAutoHide()
            ZikrOverlayBridge.emit(STATE_SHOWN, item.text)
            recordEvent("shown_again")
            return
        }

        val manager = windowManager ?: return
        val view = buildCard()
        bindItem(item)
        // مرئية من أول لحظة: لا نبدأ بشفافية صفر.
        view.alpha = ZikrOverlayLogic.ENTER_START_ALPHA
        view.translationY = -dp(14f).toFloat()
        view.scaleX = 0.99f
        view.scaleY = 0.99f
        try {
            manager.addView(view, buildParams())
        } catch (t: Throwable) {
            ZikrOverlayBridge.emit(
                STATE_WINDOW_FAILED,
                t.javaClass.simpleName + ": " + (t.message ?: "")
            )
            recordEvent("window_failed")
            return
        }

        cardView = view
        showsCount++
        lastShowAt = System.currentTimeMillis()
        animateIn(view)
        ZikrOverlayBridge.emit(STATE_SHOWN, item.text)
        recordEvent("shown")
        restartAutoHide()
    }

    private fun bindItem(item: ZikrLine) {
        textView?.text = item.text
        sourceView?.text = item.source.ifEmpty { "" }
        sourceView?.visibility = if (item.source.isEmpty()) View.GONE else View.VISIBLE
        brandView?.text = label(TEXT_BRAND, "أذكاري • واذكر ربك إذا نسيت")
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
        card.setPadding(dp(13f), dp(10f), dp(9f), dp(10f))
        card.background = cardBackground()
        card.elevation = dp(8f).toFloat()
        card.isClickable = true

        val iconRes = resources.getIdentifier("ic_launcher", "mipmap", packageName)
        if (iconRes != 0) {
            val icon = ImageView(this)
            icon.setImageResource(iconRes)
            icon.background = iconBackground()
            icon.clipToOutline = true
            val iconLp = LinearLayout.LayoutParams(dp(32f), dp(32f))
            iconLp.marginEnd = dp(9f)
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
        brand.textSize = 10f
        brand.typeface = Typeface.create("sans-serif-medium", Typeface.BOLD)
        brand.maxLines = 1
        brand.textDirection = View.TEXT_DIRECTION_RTL
        brand.layoutDirection = View.LAYOUT_DIRECTION_RTL
        brandView = brand
        column.addView(brand)

        val zikrText = TextView(this)
        zikrText.setTextColor(Color.WHITE)
        zikrText.textSize = 15.5f
        zikrText.typeface = Typeface.create("sans-serif-medium", Typeface.BOLD)
        zikrText.maxLines = 3
        zikrText.ellipsize = TextUtils.TruncateAt.END
        zikrText.setLineSpacing(dp(2f).toFloat(), 1f)
        zikrText.setPadding(0, dp(2f), 0, 0)
        zikrText.textDirection = View.TEXT_DIRECTION_RTL
        zikrText.layoutDirection = View.LAYOUT_DIRECTION_RTL
        textView = zikrText
        column.addView(zikrText)

        // سطر المصدر/التخريج: تمييز صريح بين القرآن والحديث.
        val source = TextView(this)
        source.setTextColor(Color.parseColor("#8FB8D8"))
        source.textSize = 9.5f
        source.maxLines = 1
        source.ellipsize = TextUtils.TruncateAt.END
        source.textDirection = View.TEXT_DIRECTION_RTL
        source.layoutDirection = View.LAYOUT_DIRECTION_RTL
        sourceView = source
        column.addView(source)
        card.addView(column)

        val close = ImageView(this)
        close.setImageDrawable(closeDrawable())
        close.contentDescription = label(TEXT_CLOSE, "إخفاء الذكر")
        val closeLp = LinearLayout.LayoutParams(dp(28f), dp(28f))
        closeLp.marginStart = dp(6f)
        close.layoutParams = closeLp
        close.setPadding(dp(7f), dp(7f), dp(7f), dp(7f))
        close.setOnClickListener {
            recordEvent("close_button")
            hideOverlay(animate = true)
        }
        card.addView(close)

        // الضغط على البطاقة كلها: إخفاء فوري ناعم — لا تغيير للنص ولا إيقاف للخدمة.
        card.setOnClickListener {
            recordEvent("tap_hide")
            hideOverlay(animate = true)
        }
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

    /**
     * حركة الظهور: لا تعتمد على انتهاء الرسوم المتحركة للحفاظ على الرؤية.
     * الشفافية تبدأ 0.72 (مرئية) وتُفرض الحالة النهائية بعد مدة الحركة + هامش.
     */
    private fun animateIn(view: View) {
        try {
            view.animate()
                .alpha(1f)
                .translationY(0f)
                .scaleX(1f)
                .scaleY(1f)
                .setDuration(ZikrOverlayLogic.ENTER_MS)
                .setInterpolator(DecelerateInterpolator())
                .start()
        } catch (_: Throwable) {
            normalize(view)
        }
        handler.postDelayed({
            if (cardView === view) normalize(view)
        }, ZikrOverlayLogic.ENTER_FALLBACK_MS)
    }

    /** يفرض الحالة النهائية المرئية بلا اعتماد على مكالمات الحركة. */
    private fun normalize(view: View) {
        view.animate().cancel()
        view.alpha = 1f
        view.translationY = 0f
        view.scaleX = 1f
        view.scaleY = 1f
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
        try {
            view.animate()
                .alpha(0f)
                .translationY(-dp(10f).toFloat())
                .setDuration(ZikrOverlayLogic.EXIT_MS)
                .setInterpolator(DecelerateInterpolator())
                .withEndAction { removeNow(view) }
                .start()
        } catch (_: Throwable) {
            removeNow(view)
            return
        }
        // تأمين: إن لم تُسلَّم إطارات الحركة تُزال النافذة رغم ذلك.
        handler.postDelayed({
            if (cardView === view) removeNow(view)
        }, ZikrOverlayLogic.EXIT_FALLBACK_MS)
    }

    private fun removeNow(view: View) {
        if (cardView !== view) return
        try {
            windowManager?.removeView(view)
        } catch (_: Throwable) {
            // سباق إزالة مزدوج.
        }
        cardView = null
        textView = null
        sourceView = null
        brandView = null
        ZikrOverlayBridge.emit(STATE_HIDDEN, null)
        recordEvent("hidden")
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
                            recordEvent("swipe_hide")
                            hideOverlay(animate = true)
                        } else {
                            view.animate()
                                .translationY(0f)
                                .alpha(1f)
                                .setDuration(150L)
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
        sourceView = null
        brandView = null
        setRunningState(false)
        recordEvent("stopped:" + reason)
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
            recordEvent("destroyed")
            ZikrOverlayBridge.emit(STATE_STOPPED, "destroyed")
        }
        super.onDestroy()
    }

    private fun recordEvent(event: String) {
        lastEvent = event
        eventLog.add(0, event)
        while (eventLog.size > LOG_SIZE) eventLog.removeAt(eventLog.size - 1)
    }

    companion object {
        const val ACTION_START = "com.flc.azkari.overlay.START"
        const val ACTION_STOP = "com.flc.azkari.overlay.STOP"
        const val ACTION_SHOW_NOW = "com.flc.azkari.overlay.SHOW_NOW"
        const val ACTION_CONFIGURE = "com.flc.azkari.overlay.CONFIGURE"

        /** قائمة الأذكار مشفّرة نصًا واحدًا عبر [ZikrItemsCodec]. */
        const val EXTRA_ITEMS = "items"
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
        private const val PREFS_NAME = "azkari_zikr_overlay_state"
        private const val KEY_BAG = "bagState"
        private const val KEY_SIGNATURE = "itemsSignature"
        private const val LOG_SIZE = 8

        @Volatile
        private var runningState: Boolean = false

        @Volatile
        private var showsCount: Int = 0

        @Volatile
        private var lastShowAt: Long = 0L

        @Volatile
        private var aliveSince: Long = 0L

        @Volatile
        private var lastEvent: String = "none"

        private val eventLog = ArrayList<String>()

        /** هل الخدمة تعمل الآن؟ */
        val isRunning: Boolean
            get() = runningState

        internal fun setRunningState(value: Boolean) {
            runningState = value
        }

        /** أرقام التشخيص المعروضة في الإعدادات — مرجع المستخدم عند أي عطل. */
        fun stats(): Map<String, Any?> {
            val snapshot = HashMap<String, Any?>()
            snapshot["shows"] = showsCount
            snapshot["lastShowAt"] = lastShowAt
            snapshot["aliveSince"] = aliveSince
            snapshot["lastEvent"] = lastEvent
            snapshot["events"] = synchronized(eventLog) { ArrayList(eventLog) }
            return snapshot
        }

        internal fun resetStats() {
            showsCount = 0
            lastShowAt = 0L
            aliveSince = 0L
            lastEvent = "none"
            synchronized(eventLog) { eventLog.clear() }
        }
    }
}
