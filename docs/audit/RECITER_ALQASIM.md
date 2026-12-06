# تقرير مستقل — عبد المحسن القاسم (`ar.abdulmuhsinalqasim`)

**الخلاصة: لا يوجد مصدر موثوق ⇒ القارئ يبقى ظاهرًا بوسم «غير متاح مؤقتًا»، ولم يُستبدل صوته بأي قارئ آخر.**

## 1) المصادر التي فُحصت فعليًا

| المصدر | ما جُرِّب | النتيجة |
|---|---|---|
| quran.com (الواجهة العامة v4) | `resources/recitations?language=ar` · `resources/recitations` · `resources/chapter_reciters?language=ar` · `resources/chapter_reciters` | **200** لكن القائمة تحتوي **12 إصدارًا فقط** على مستوى الآية، و**0** على مستوى السورة. مطابقات «القاسم / Qasim» في `reciter_name` و`translated_name` (عربي وإنجليزي): **لا شيء** |
| EveryAyah | 8 إملاءات للمجلد × آية `001001` (و3 آيات للمجلد الأصلي) | **404 في كل المحاولات** |
| cdn.islamic.network | `…/128/ar.abdulmuhsinalqasim/{1,262,3705}.mp3` | **403 ×3** (بينما `ar.alafasy` على نفس المسار = 200، أي أن المصدر يعمل وهذه الإصدارة غير متاحة) |
| verses.quran.com | `AbdulMuhsinAlQasim/{1,262,3705}.mp3` | **404 ×3** |

**أسماء الإصدارات المتاحة فعليًا على quran.com (للدليل):**
`AbdulBaset AbdulSamad (مرتل/مجود) · Abdur-Rahman as-Sudais · Abu Bakr al-Shatri · Hani ar-Rifai · Mahmoud Khalil Al-Husary · Mishari Rashid al-`Afasy · Mohamed Siddiq al-Minshawi (×2) · Mohamed al-Tablawi · Sa`ud ash-Shuraym`

> أي: **عبد المحسن القاسم غير موجود أصلًا في كتالوج quran.com الصوتي**، فشرط «اعتماد quran.com CDN بديلًا» غير قابل للتحقق لهذا القارئ.

## 2) الإملاءات الثمانية التي جُرِّبت على EveryAyah
`Abdul_Muhsin_Al_Qasim_192kbps` (المستخدم حاليًا) · `Abdul_Muhsin_Al_Qasim_128kbps` · `Abdul_Muhsin_Al_Qasim_64kbps` · `Abdul_Muhsin_AlQasim_128kbps` · `AbdulMuhsinAlQasim_128kbps` · `AbdulMuhsinAlQasim_192kbps` · `Abdul_Muhsin_Qasim_128kbps` · `Abdul_Muhsin_Al-Qasim_128kbps` — **كلها 404**.

## 3) ما تحقق من شروطك

| الشرط | الحالة |
|---|---|
| 1. نسبة التسجيل للقارئ الصحيح | غير قابل للتحقق — لا تسجيل موجود |
| 2. توفر آيات متنوعة (بدايات/وسط/نهايات) | لا شيء متاح |
| 3. HTTP + صحة الملف + إمكانية التشغيل | لا ملفات لفحصها |
| 4. اتساق الترتيب وعدم النقص | لا بيانات |
| 6. تركه ظاهرًا كـ«غير متاح مؤقتًا» بلا استبدال | **مُنفَّذ** ✔ |

## 4) ما تغيّر في التطبيق من أجله
- `temporarilyUnavailable: true` في `kReciters` (مع تعليق يشرح سبب الفحص).
- قائمة القراء: شارة برتقالية «غير متاح مؤقتًا» + منع الاختيار + رسالة: «لن نستبدل صوته بقارئ آخر».
- حارس تشغيل: إن كان محدَّدًا سابقًا فلا «تحميل لا ينتهي»، بل رسالة واضحة.
- اختبار آلي يمنع الانحدار: `test/reciter_availability_test.dart`.

## 5) كيف يُفعَّل لاحقًا
عند توفّر تسجيل موثوق ومكتمل على مستوى الآية: ضع اسم المجلد/الرابط في `QuranReciter`، أزل `temporarilyUnavailable`، وأعِد ملف CI للتحقق (`Audit · Quran audio URLs` / `Audit · Fallback reciters`) قبل الدمج.
