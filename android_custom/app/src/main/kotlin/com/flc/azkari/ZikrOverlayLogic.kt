package com.flc.azkari

/**
 * منطق خالص لنافذة الذكر العائم — بلا أي تبعية على أندرويد، فتُختبر في JVM
 * بنفس الملف المشحون في الـ APK.
 *
 * كل الأرقام هنا هي المصدر الوحيد للحقيقة في الخدمة والاختبارات معًا.
 */
object ZikrOverlayLogic {

    /** أقل مدة بين ذكرين (دقائق) كما في إعدادات التطبيق. */
    const val MIN_INTERVAL_MINUTES = 5

    /** أطول مدة بين ذكرين (دقائق). */
    const val MAX_INTERVAL_MINUTES = 60

    /** مدة بقاء النافذة قبل الاختفاء التلقائي. */
    const val AUTO_HIDE_MS = 9000L

    /** مدة حركة الظهور. */
    const val ENTER_MS = 260L

    /** مدة حركة الاختفاء. */
    const val EXIT_MS = 200L

    /** أقل مسافة سحب لأعلى (dp) تُعدّ إيماءة إغلاق. */
    const val SWIPE_DISMISS_DP = 64f

    /** مدة حركة تغيير الذكر داخل النافذة (لم تبقَ مستخدمة في التفاعل الجديد). */
    const val TEXT_SWAP_MS = 140L

    /**
     * شفافية البداية عند الظهور: مرئية من أول لحظة.
     * (البدء من 0 ثم انتظار انتهاء الحركة يترك النافذة غير مرئية إذا لم تُسلَّم
     * إطارات VSYNC — وهو سبب عدم ظهور الذكر والتطبيق في الخلفية.)
     */
    const val ENTER_START_ALPHA = 0.72f

    /** تأمين بعد حركة الظهور: نفرض الحالة النهائية حتى لو تعطّلت الحركة. */
    const val ENTER_FALLBACK_MS = ENTER_MS + 90L

    /** تأمين بعد حركة الاختفاء: نزيل النافذة حتى لو تعطّلت الحركة. */
    const val EXIT_FALLBACK_MS = EXIT_MS + 90L

    /** حدود المدة المسموحة، بلا رمي استثناء على القيم الشاذة. */
    fun clampIntervalMinutes(value: Int): Int = when {
        value < MIN_INTERVAL_MINUTES -> MIN_INTERVAL_MINUTES
        value > MAX_INTERVAL_MINUTES -> MAX_INTERVAL_MINUTES
        else -> value
    }

    /** المدة الفعلية بين ذكرين بالمللي ثانية. */
    fun intervalMillis(value: Int): Long = clampIntervalMinutes(value) * 60_000L

    /**
     * الذكر التالي في الدوران: لا يخرج عن النطاق أبدًا حتى لو كان العدد صفرًا،
     * ولا يعيد الذكر نفسه مرتين متتاليتين عند وجود أكثر من ذكر.
     */
    fun nextIndex(current: Int, size: Int): Int {
        if (size <= 1) return 0
        val safe = if (current < 0 || current >= size) 0 else current
        return (safe + 1) % size
    }

    /** أول ذكر عند بدء التشغيل (بداية القائمة، بلا عشوائية غير قابلة للاختبار). */
    fun firstIndex(size: Int): Int = 0

    /** هل تُغلق النافذة بالسحب؟ يشترط مسافة كافية فلا تُغلق بلمسة خفيفة. */
    fun shouldDismissBySwipe(deltaYDp: Float): Boolean = deltaYDp <= -SWIPE_DISMISS_DP

    /** شفافية النافذة أثناء السحب لأعلى (تتلاشى تدريجيًا بلا قفز). */
    fun dragAlpha(deltaYDp: Float, startAlpha: Float): Float {
        if (deltaYDp >= 0f) return startAlpha
        val faded = startAlpha + deltaYDp / 220f
        return when {
            faded < 0.2f -> 0.2f
            faded > 1f -> 1f
            else -> faded
        }
    }

    /** إزاحة النافذة أثناء السحب: مقاومة لطيفة حتى لا تُسحب خارج الشاشة. */
    fun dragOffsetPx(deltaY: Float): Float = if (deltaY < 0f) deltaY * 0.55f else deltaY * 0.25f

    /** اسم الحالة في التشخيص (بلا نصوص واجهة). */
    fun stateName(permissionGranted: Boolean, running: Boolean): String = when {
        !permissionGranted -> "permission_missing"
        running -> "running"
        else -> "stopped"
    }
}
