package com.flc.azkari

/**
 * قرار احتساب ضغطة زر صوت واحدة.
 *
 * منطق خالص بلا أي اعتماد على Android، ليُختبر على JVM في CI
 * (tool/kotlin_tests) — العطل الأصلي لم يكن في هذا المنطق بل في أن النشاط
 * المخصّص لم يكن هو النشاط المُشغَّل أصلًا.
 */
object VolumeKeyPolicy {

    /** أقل فاصل بين ضغطتين منفصلتين على نفس الزر (مللي ثانية). */
    const val MIN_PRESS_GAP_MS = 150L

    const val ACTION_DOWN = 0

    /**
     * @param captureEnabled هل الاعتراض مفعّل الآن؟
     * @param isVolumeKey هل الزر هو رفع/خفض الصوت؟
     * @param action نوع الحدث (KeyEvent.action).
     * @param repeatCount عدد التكرار (الضغط المطوّل يولّد down متكررة).
     * @param direction +1 للرفع، -1 للخفض.
     * @param now الوقت الحالي بالمللي ثانية.
     * @param lastDirection اتجاه آخر ضغطة محسوبة.
     * @param lastEventAt وقت آخر ضغطة محسوبة.
     * @return [Decision.count] هل نحتسب تسبيحة؟ [Decision.swallow] هل نبتلع الحدث
     *         (فلا يتغيّر صوت الهاتف)؟
     */
    @JvmStatic
    fun decide(
        captureEnabled: Boolean,
        isVolumeKey: Boolean,
        action: Int,
        repeatCount: Int,
        direction: Int,
        now: Long,
        lastDirection: Int,
        lastEventAt: Long,
    ): Decision {
        if (!captureEnabled || !isVolumeKey) {
            return Decision(count = false, swallow = false)
        }
        val isFreshPress = action == ACTION_DOWN && repeatCount == 0
        val tooSoon = direction == lastDirection &&
            (now - lastEventAt) < MIN_PRESS_GAP_MS
        return Decision(count = isFreshPress && !tooSoon, swallow = true)
    }

    data class Decision(val count: Boolean, val swallow: Boolean)
}
