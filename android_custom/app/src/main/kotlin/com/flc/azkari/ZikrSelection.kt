package com.flc.azkari

import java.util.Random

/** ذكر واحد كما يرسله التطبيق إلى الخدمة. */
data class ZikrLine(
    val text: String,
    val source: String,
    val category: String
)

/**
 * اختيار عشوائي عادل للذكر العائم (Shuffle Bag) بلا تكرار مزعج.
 *
 * القواعد:
 * 1) كل ذكر يظهر مرة واحدة في كل دورة، فلا انحياز لعناصر أول القائمة.
 * 2) لا يتكرر النص نفسه مرتين متتاليتين — حتى عند حدود الدورات.
 * 3) تُوزَّع الدورة على التصنيفات بالتناوب، فلا تتراكم أذكار تصنيف واحد.
 *
 * منطق خالص (بلا أندرويد ولا وقت ولا واجهة) ⇒ يُختبر في JVM بنفس الملف المشحون.
 */
class ZikrBag(private val random: Random = Random()) {

    private val queue = ArrayList<Int>()
    private var lastText: String? = null
    private var lastCategory: String? = null

    /** عدد الأذكار التي عُرضت منذ بدء التشغيل. */
    var served: Int = 0
        private set

    /** عدد العناصر المتبقية في الدورة الحالية. */
    val pending: Int
        get() = queue.size

    fun clear() {
        queue.clear()
        lastText = null
        lastCategory = null
        served = 0
    }

    /** العنصر التالي، أو null للقائمة الفارغة. */
    fun next(items: List<ZikrLine>): ZikrLine? {
        val count = items.size
        if (count == 0) return null
        if (count == 1) {
            served++
            lastText = items[0].text
            lastCategory = items[0].category
            return items[0]
        }

        var guard = count * 2 + 4
        while (guard-- > 0) {
            if (queue.isEmpty()) refill(items)
            if (queue.isEmpty()) break
            val index = queue.removeAt(0)
            if (index < 0 || index >= count) continue
            val candidate = items[index]
            if (candidate.text == lastText) {
                // لا نُعيد نفس النص مرتين متتاليتين: نستبعده من هذه الدورة.
                continue
            }
            served++
            lastText = candidate.text
            lastCategory = candidate.category
            return candidate
        }

        // حالة شاذة (كل النصوص متطابقة أو لقطة تالفة): لا نترك المستخدم بلا ذكر.
        val fallback = items[random.nextInt(count)]
        served++
        lastText = fallback.text
        lastCategory = fallback.category
        return fallback
    }

    /** يبني دورة جديدة: خلط داخلي + توزيع دائري على التصنيفات. */
    private fun refill(items: List<ZikrLine>) {
        queue.clear()
        val byCategory = LinkedHashMap<String, MutableList<Int>>()
        for (index in items.indices) {
            val category = items[index].category.ifEmpty { "other" }
            byCategory.getOrPut(category) { ArrayList() }.add(index)
        }
        val categories = ArrayList(byCategory.keys)
        categories.shuffleWith(random)
        for (list in byCategory.values) list.shuffleWith(random)

        var remaining = items.size
        var rounds = 0
        while (remaining > 0 && rounds <= items.size) {
            var progressed = false
            for (category in categories) {
                val list = byCategory[category] ?: continue
                if (list.isEmpty()) continue
                queue.add(list.removeAt(0))
                remaining--
                progressed = true
                if (remaining == 0) break
            }
            if (!progressed) break
            rounds++
        }
        // لا يضيع أي ذكر مهما كانت الحالة.
        for (list in byCategory.values) {
            for (index in list) queue.add(index)
        }
    }

    /**
     * لقطة نصية للحالة (بلا تبعية على Android): العدد المعروض، وبصمة آخر نص
     * وآخر تصنيف (لتفادي التكرار بعد إعادة التشغيل)، وترتيب ما بقي في الدورة.
     */
    fun snapshot(): String =
        "$served|${lastText?.hashCode() ?: 0}|${lastCategory?.hashCode() ?: 0}|" +
            queue.joinToString(",")

    /** يستعيد لقطة سابقة فقط إن كانت متوافقة مع القائمة الحالية. */
    fun restore(snapshot: String?, items: List<ZikrLine>): Boolean {
        if (snapshot.isNullOrEmpty() || items.isEmpty()) return false
        val parts = snapshot.split('|')
        if (parts.size != 4) return false
        val savedServed = parts[0].toIntOrNull() ?: return false
        val lastHash = parts[1].toIntOrNull() ?: return false
        val categoryHash = parts[2].toIntOrNull() ?: return false
        val indices: List<Int> = if (parts[3].isEmpty()) {
            emptyList()
        } else {
            val parsed = ArrayList<Int>()
            for (chunk in parts[3].split(',')) {
                val value = chunk.toIntOrNull() ?: return false
                if (value < 0 || value >= items.size) return false
                parsed.add(value)
            }
            parsed
        }
        queue.clear()
        queue.addAll(indices)
        lastText = items.firstOrNull { it.text.hashCode() == lastHash }?.text
        lastCategory = items.firstOrNull { it.category.hashCode() == categoryHash }?.category
        served = if (savedServed < 0) 0 else savedServed
        return true
    }
}

private fun <T> MutableList<T>.shuffleWith(random: Random) {
    for (index in size - 1 downTo 1) {
        val other = random.nextInt(index + 1)
        val value = this[index]
        this[index] = this[other]
        this[other] = value
    }
}

/**
 * ترميز قائمة الأذكار في نص واحد يمرّ عبر Intent.
 *
 * سبب وجوده: `Serializable`/`Parcelable` عبر الحدود بين طرفَي القناة هشّة،
 * والنص الواحد لا يعتمد على تحميل أصناف ولا يمكن أن يفشل صامتًا.
 */
object ZikrItemsCodec {

    private const val RECORD = '\u001E'
    private const val FIELD = '\u001F'

    fun encode(items: List<Triple<String, String, String>>): String =
        items.filter { it.first.isNotBlank() }
            .joinToString(RECORD.toString()) { item ->
                listOf(
                    clean(item.first),
                    clean(item.second),
                    clean(item.third)
                ).joinToString(FIELD.toString())
            }

    fun decode(raw: String?): List<ZikrLine> {
        if (raw.isNullOrEmpty()) return emptyList()
        val result = ArrayList<ZikrLine>()
        for (record in raw.split(RECORD)) {
            if (record.isBlank()) continue
            val parts = record.split(FIELD)
            val text = parts.getOrNull(0)?.trim().orEmpty()
            if (text.isEmpty()) continue
            val category = parts.getOrNull(2)?.trim().orEmpty()
            result.add(
                ZikrLine(
                    text = text,
                    source = parts.getOrNull(1)?.trim().orEmpty(),
                    category = if (category.isEmpty()) "other" else category
                )
            )
        }
        return result
    }

    /** بصمة القائمة: تُستخدم لرفض لقطة اختيار قديمة بعد تغيّر قاعدة الأذكار. */
    fun signature(items: List<ZikrLine>): String =
        items.joinToString("|") { it.text }.hashCode().toString()

    private fun clean(value: String): String =
        value.replace(RECORD, ' ').replace(FIELD, ' ').replace('\n', ' ').trim()
}
