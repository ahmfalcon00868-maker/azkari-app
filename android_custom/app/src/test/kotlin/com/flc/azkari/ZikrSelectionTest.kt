package com.flc.azkari

import java.util.Random
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Assert.assertNotEquals
import org.junit.Assert.assertTrue
import org.junit.Test

/**
 * حراسة الاختيار العشوائي للذكر العائم: لا تكرار متتالٍ، كل الأذكار تُعرض في
 * الدورة، والتوزيع يشمل كل التصنيفات (لا انحياز لبداية القائمة)، مع حفظ
 * الحالة عبر إعادة تشغيل الخدمة.
 */
class ZikrSelectionTest {

    private fun item(text: String, category: String) =
        ZikrLine(text = text, source = "مصدر $category", category = category)

    private fun sample(): List<ZikrLine> = listOf(
        item("أ", "quran"),
        item("ب", "quran"),
        item("ج", "quran"),
        item("د", "tasbih"),
        item("ه", "tasbih"),
        item("و", "tasbih"),
        item("ز", "salawat"),
        item("ح", "salawat"),
        item("ط", "salawat")
    )

    @Test
    fun `empty list returns null`() {
        assertNull(ZikrBag(Random(1)).next(emptyList()))
    }

    @Test
    fun `single item list keeps working`() {
        val bag = ZikrBag(Random(1))
        val only = listOf(item("فقط", "tasbih"))
        assertEquals("فقط", bag.next(only)?.text)
        assertEquals("فقط", bag.next(only)?.text)
        assertEquals(2, bag.served)
    }

    @Test
    fun `a full cycle shows every zikr exactly once`() {
        val bag = ZikrBag(Random(7))
        val items = sample()
        val firstCycle = (0 until items.size).map { bag.next(items)?.text }
        assertEquals(items.size, firstCycle.filterNotNull().toSet().size)
        assertFalse(firstCycle.contains(null))
    }

    @Test
    fun `no zikr is shown twice in a row across cycles`() {
        val bag = ZikrBag(Random(11))
        val items = sample()
        var previous: String? = null
        repeat(items.size * 4) {
            val next = bag.next(items)?.text
            assertNotNull(next)
            assertNotEquals(previous, next)
            previous = next
        }
    }

    @Test
    fun `selection is spread over categories instead of list order`() {
        val bag = ZikrBag(Random(3))
        val items = sample()
        val firstThree = (0 until 3).mapNotNull { bag.next(items)?.category }
        assertEquals(3, firstThree.toSet().size)
    }

    @Test
    fun `same seed produces the same order`() {
        val items = sample()
        val a = ZikrBag(Random(42))
        val b = ZikrBag(Random(42))
        repeat(6) {
            assertEquals(a.next(items)?.text, b.next(items)?.text)
        }
    }

    @Test
    fun `served counter grows and pending drains`() {
        val bag = ZikrBag(Random(5))
        val items = sample()
        assertEquals(0, bag.served)
        bag.next(items)
        assertEquals(1, bag.served)
        assertEquals(items.size - 1, bag.pending)
    }

    @Test
    fun `snapshot and restore keep avoiding the last shown text`() {
        val items = sample()
        val bag = ZikrBag(Random(9))
        val shown = bag.next(items)?.text
        val snapshot = bag.snapshot()

        val restored = ZikrBag(Random(1))
        assertTrue(restored.restore(snapshot, items))
        val next = restored.next(items)?.text
        assertNotNull(next)
        assertNotEquals(shown, next)
    }

    @Test
    fun `invalid snapshots are rejected instead of crashing`() {
        val items = sample()
        val bag = ZikrBag(Random(1))
        assertFalse(bag.restore(null, items))
        assertFalse(bag.restore("", items))
        assertFalse(bag.restore("1|2|3", items))
        assertFalse(bag.restore("1|2|3|999", items))
        assertFalse(bag.restore("x|2|3|", items))
        assertFalse(ZikrBag(Random(1)).restore("0|0|0|", emptyList()))
    }

    @Test
    fun `restore keeps the remaining order of the cycle`() {
        val items = sample()
        val bag = ZikrBag(Random(13))
        repeat(4) { bag.next(items) }
        val snapshot = bag.snapshot()

        val restored = ZikrBag(Random(99))
        assertTrue(restored.restore(snapshot, items))
        assertEquals(4, restored.served)
        assertEquals(items.size - 4, restored.pending)
    }

    @Test
    fun `codec round trips text source and category`() {
        val original = listOf(
            Triple("سُبْحَانَ اللَّهِ", "متفق عليه", "tasbih"),
            Triple("رَبِّ زِدْنِي عِلْمًا", "القرآن الكريم — طه: 114", "quran")
        )
        val encoded = ZikrItemsCodec.encode(original)
        val decoded = ZikrItemsCodec.decode(encoded)
        assertEquals(2, decoded.size)
        assertEquals("سُبْحَانَ اللَّهِ", decoded[0].text)
        assertEquals("متفق عليه", decoded[0].source)
        assertEquals("tasbih", decoded[0].category)
        assertEquals("quran", decoded[1].category)
    }

    @Test
    fun `codec ignores blanks and sanitizes separators`() {
        val decoded = ZikrItemsCodec.decode(
            ZikrItemsCodec.encode(listOf(Triple("  ", "x", "y"), Triple("نص", "س", "c")))
        )
        assertEquals(1, decoded.size)
        assertEquals("نص", decoded[0].text)

        val dirty = ZikrItemsCodec.decode("نص\u001Eثانٍ")
        assertEquals(2, dirty.size)
        assertTrue(ZikrItemsCodec.decode(null).isEmpty())
        assertTrue(ZikrItemsCodec.decode("").isEmpty())
    }

    @Test
    fun `signature changes when the database changes`() {
        val a = listOf(item("أ", "x"), item("ب", "x"))
        val b = listOf(item("أ", "x"), item("ج", "x"))
        assertNotEquals(ZikrItemsCodec.signature(a), ZikrItemsCodec.signature(b))
    }
}
