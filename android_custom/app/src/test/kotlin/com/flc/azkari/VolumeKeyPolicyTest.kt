package com.flc.azkari

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class VolumeKeyPolicyTest {

    private fun decide(
        capture: Boolean = true,
        volume: Boolean = true,
        action: Int = VolumeKeyPolicy.ACTION_DOWN,
        repeat: Int = 0,
        dir: Int = 1,
        now: Long = 10_000,
        lastDir: Int = 0,
        lastAt: Long = 0,
    ) = VolumeKeyPolicy.decide(capture, volume, action, repeat, dir, now, lastDir, lastAt)

    @Test
    fun `ضغطة واحدة تُحتسب وتُبتلع`() {
        val d = decide()
        assertTrue(d.count)
        assertTrue(d.swallow)
    }

    @Test
    fun `الاعتراض المعطّل يمرّر الحدث للنظام`() {
        val d = decide(capture = false)
        assertFalse(d.count)
        assertFalse(d.swallow)
    }

    @Test
    fun `الضغط المطوّل لا يحتسب أكثر من ضغطة`() {
        val first = decide(now = 1000, lastAt = 0)
        assertTrue(first.count)
        val repeated = decide(repeat = 3, now = 1400, lastDir = 1, lastAt = 1000)
        assertFalse(repeated.count)
        assertTrue(repeated.swallow)
    }

    @Test
    fun `الضغطتان السريعتان على نفس الزر تُحتسب واحدة`() {
        val second = decide(now = 1100, lastDir = 1, lastAt = 1000)
        assertFalse(second.count)
        assertTrue(second.swallow)
    }

    @Test
    fun `الضغط على الزر الآخر بعد الفاصل يُحتسب`() {
        val other = decide(dir = -1, now = 1100, lastDir = 1, lastAt = 1000)
        assertTrue(other.count)
    }

    @Test
    fun `الضغط بعد مرور الفاصل يُحتسب`() {
        val later = decide(now = 2000, lastDir = 1, lastAt = 1000)
        assertTrue(later.count)
    }

    @Test
    fun `رفع الإصبع لا يحتسب تسبيحة لكنه يُبتلع`() {
        val up = decide(action = 1)
        assertFalse(up.count)
        assertTrue(up.swallow)
    }

    @Test
    fun `زر غير زر الصوت لا يُلمس`() {
        val back = decide(volume = false)
        assertFalse(back.count)
        assertFalse(back.swallow)
    }

    @Test
    fun `الفاصل الأدنى ثابت 150 مللي ثانية`() {
        assertEquals(150L, VolumeKeyPolicy.MIN_PRESS_GAP_MS)
    }
}
