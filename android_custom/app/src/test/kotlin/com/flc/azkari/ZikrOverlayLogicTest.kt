package com.flc.azkari

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

/**
 * اختبارات منطق الذكر العائم (JVM، بلا جهاز): نفس الملف المشحون في الـ APK.
 *
 * تحرس الأرقام التي تُشعر بها النافذة (المدة، الحركة، الإيماءة) والحدود
 * التي تمنع الأعطال (فهرس خارج النطاق، قيمة مدة شاذة).
 */
class ZikrOverlayLogicTest {

    @Test
    fun `interval is clamped without throwing`() {
        assertEquals(5, ZikrOverlayLogic.clampIntervalMinutes(0))
        assertEquals(5, ZikrOverlayLogic.clampIntervalMinutes(-120))
        assertEquals(30, ZikrOverlayLogic.clampIntervalMinutes(30))
        assertEquals(60, ZikrOverlayLogic.clampIntervalMinutes(60))
        assertEquals(60, ZikrOverlayLogic.clampIntervalMinutes(5000))
    }

    @Test
    fun `interval millis matches minutes`() {
        assertEquals(5 * 60_000L, ZikrOverlayLogic.intervalMillis(5))
        assertEquals(60 * 60_000L, ZikrOverlayLogic.intervalMillis(999))
    }

    @Test
    fun `auto hide and animation durations are short and stable`() {
        assertEquals(9000L, ZikrOverlayLogic.AUTO_HIDE_MS)
        assertTrue(ZikrOverlayLogic.ENTER_MS in 150L..350L)
        assertTrue(ZikrOverlayLogic.EXIT_MS in 120L..300L)
        assertTrue(ZikrOverlayLogic.EXIT_MS <= ZikrOverlayLogic.ENTER_MS)
        assertTrue(ZikrOverlayLogic.TEXT_SWAP_MS in 80L..200L)
    }

    @Test
    fun `next index cycles and never returns the same zikr twice`() {
        assertEquals(1, ZikrOverlayLogic.nextIndex(0, 5))
        assertEquals(4, ZikrOverlayLogic.nextIndex(3, 5))
        assertEquals(0, ZikrOverlayLogic.nextIndex(4, 5))
    }

    @Test
    fun `next index is safe for out of range and empty lists`() {
        // الفهرس السالب يُعامَل كبداية (0) ثم يتقدّم خطوة واحدة.
        assertEquals(1, ZikrOverlayLogic.nextIndex(-3, 5))
        assertEquals(1, ZikrOverlayLogic.nextIndex(99, 5))
        assertEquals(0, ZikrOverlayLogic.nextIndex(0, 1))
        assertEquals(0, ZikrOverlayLogic.nextIndex(0, 0))
    }

    @Test
    fun `first index starts at the beginning`() {
        assertEquals(0, ZikrOverlayLogic.firstIndex(7))
        assertEquals(0, ZikrOverlayLogic.firstIndex(0))
    }

    @Test
    fun `swipe dismiss needs a clear upward gesture`() {
        assertFalse(ZikrOverlayLogic.shouldDismissBySwipe(0f))
        assertFalse(ZikrOverlayLogic.shouldDismissBySwipe(-10f))
        assertFalse(ZikrOverlayLogic.shouldDismissBySwipe(-63f))
        assertTrue(ZikrOverlayLogic.shouldDismissBySwipe(-64f))
        assertTrue(ZikrOverlayLogic.shouldDismissBySwipe(-200f))
    }

    @Test
    fun `drag fades smoothly and stays visible`() {
        assertEquals(1.0, ZikrOverlayLogic.dragAlpha(0f, 1f).toDouble(), 0.0001)
        assertEquals(1.0, ZikrOverlayLogic.dragAlpha(50f, 1f).toDouble(), 0.0001)
        val midway = ZikrOverlayLogic.dragAlpha(-110f, 1f)
        assertTrue(midway in 0.2f..1f)
        assertEquals(0.2, ZikrOverlayLogic.dragAlpha(-1000f, 1f).toDouble(), 0.0001)
    }

    @Test
    fun `drag offset resists leaving the screen`() {
        assertEquals(-55.0, ZikrOverlayLogic.dragOffsetPx(-100f).toDouble(), 0.0001)
        assertTrue(ZikrOverlayLogic.dragOffsetPx(-100f) > -100f)
    }

    @Test
    fun `state name reflects permission and running flags`() {
        assertEquals("permission_missing", ZikrOverlayLogic.stateName(false, true))
        assertEquals("running", ZikrOverlayLogic.stateName(true, true))
        assertEquals("stopped", ZikrOverlayLogic.stateName(true, false))
    }
}
