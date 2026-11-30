# حلقة QA التفاعلية (محاكي أندرويد حقيقي)

هذا المجلد يحتوي **آلة الاختبار** نفسها، لا تقريرًا نظريًا: سيناريوهات تُنفَّذ فعليًا
بالضغط والكتابة والتمرير والرجوع على محاكي أندرويد، وناتجها (صور شاشة + شجرة الواجهة
+ logcat) يُودَع هنا ليكون مقروءًا برابط مباشر.

## القيود التقنية الحقيقية (مهمة)

| السؤال | الجواب |
|---|---|
| هل يستطيع ChatGPT مشاهدة المحاكي **مباشرة** والتحكم فيه لحظيًا؟ | **لا.** لا توجد أداة/موصل ChatGPT داخل Arena (تحقّقنا: `unsupported`)، وبيئة التنفيذ هنا بلا `adb` ولا محاكي ولا KVM ولا SDK، و`dl.google.com` محجوب. |
| هل يتحكم في التطبيق فعليًا إذًا؟ | **نعم، لكن بالسيناريو لا بالمقبض الحي.** المحاكي يعمل على GitHub Actions (KVM حقيقي)، ويُنفّذ خطوات مكتوبة: ضغط بالنص/الإحداثيات، كتابة، تمرير، رجوع، مفاتيح، تأكيدات. |
| كيف «يرى» النتيجة؟ | كل خطوة تُنتج صورة PNG + شجرة واجهة XML + مقطع logcat، وتُودَع في `qa/runs/<run_id>/` داخل مستودع **عام** ⇒ تُقرأ برابط `raw.githubusercontent.com`. |
| تثبيت/إعادة تثبيت APK بعد كل بناء؟ | نعم: `adb install -r -g` لنفس الـAPK المُسلَّم (يُسحب من تشغيل `build_apk` المحدَّد)، وتُفرَّغ بيانات التطبيق قبل كل تشغيل (`pm clear`) لضمان تكرار النتيجة. |
| logcat ونتائج الاختبارات؟ | نعم: `logcat/*.txt` (مقاطع per-step + `full.txt` + `crash_buffer.txt`)، و`summary.json` بحالة كل خطوة، و`results.md` جدول مقروء، وتعليقات CI (`::notice`/`::error`). |

**ما لا يُدعم بثقة:** كتابة نص عربي عبر `adb shell input text` (أندرويد لا يدعم Unicode
في هذه الأداة). الحل العملي: الاختبار بالنقر والقراءة من الشجرة، أو تركيب `ADBKeyboard`
لاحقًا إن احتجنا كتابة عربية.

## تشغيل سيناريو

**الطريقة المعتمدة** (لأن GitHub لا يسمح بـ`workflow_dispatch` لسير عمل غير موجود على
الفرع الافتراضي، ولا يجوز الدفع إلى `main`): عدّل ملف الطلب ثم ادفعه:

```json
// qa/trigger/request.json
{ "request_id": "r10-<anything-new>", "scenario": "smoke",
  "api_level": 34, "source_run": "<build_apk run id أو \"\" لآخر ناجح>",
  "network": "off", "screen": "native", "commit_evidence": true }
```

| المفتاح | القيم | المعنى |
|---|---|---|
| `request_id` | أي نص جديد | تغييره وحده يكفي لبدء تشغيل |
| `scenario` | اسم ملف في `qa/scenarios` | السيناريو المُنفَّذ |
| `source_run` | معرّف `build_apk` أو `""` | الـAPK الذي يُثبَّت |
| `network` | `off` (افتراضي) / `on` | `off` = عزل شبكة **متحقَّق** (ping) وإلا يتوقف التشغيل — يحمي Supabase من هويات اختبار |
| `screen` | `small` (720×1600) / `native` | دقة المحاكي (الدليل أخفّ في `small`) |
| `commit_evidence` | `true`/`false` | إيداع الدليل في `qa/runs/<run_id>/` |

**النتائج الفعلية والملاحظات:** `qa/findings.md` (مثال: مكوّن الإقلاع ليس `.MainActivity`، وجولة
الشرح تحجب التنقل حتى «تخطي»، ومع انقطاع الشبكة يبقى `auth:localOnly` بلا هوية جديدة).

```bash
git add qa/trigger/request.json && git commit -m "qa: request <id>" && git push
```

أي تغيير في `qa/trigger/**` يُشغّل `QA · Emulator scenario` تلقائيًا. إيداع الدليل
(`qa/runs/**`) لا يعيد التشغيل (مسار آخر).

ثم يُقرأ الدليل من:
```
https://github.com/ahmfalcon00868-maker/azkari-app/tree/arena/61463075-azkari-app/qa/runs/<run_id>
```
والصور مباشرة:
```
https://raw.githubusercontent.com/ahmfalcon00868-maker/azkari-app/arena/61463075-azkari-app/qa/runs/<run_id>/shots/<file>.png
```

## كتابة سيناريو جديد

أضف `qa/scenarios/<name>.json`:

```json
{
  "name": "azkar_open_card",
  "package": "com.flc.azkari",
  "activity": ".MainActivity",
  "continue_on_error": false,
  "steps": [
    { "action": "launch" },
    { "action": "sleep", "ms": 6000 },
    { "action": "assert_nodes", "min": 6 },
    { "action": "dump", "name": "home", "shot": true },
    { "action": "tap_text", "text": "الأذكار" },
    { "action": "sleep", "ms": 2000 },
    { "action": "tap_text", "text": "الصباح", "optional": true },
    { "action": "dump", "name": "azkar_list", "shot": true },
    { "action": "logcat_mark", "name": "azkar" }
  ]
}
```

الخطوات المتاحة: `launch` · `force_stop` · `sleep` · `wait_text` · `tap_text` · `tap_desc`
· `tap_xy` · `type` · `clear_text` · `key` · `back` · `swipe` · `scroll_up` · `scroll_down`
· `shot` · `dump` · `assert_text` · `assert_no_text` · `assert_nodes` · `assert_running`
· `logcat_mark`.

- `optional: true` ⇒ لا يُسقط التشغيل عند غياب العنصر (يُسجَّل «تخطّي»).
- `shot: true` على أي خطوة ⇒ صورة بعد تنفيذها.
- `dump: true` على أي خطوة ⇒ شجرة واجهة نصية بعد تنفيذها.

## دورة العمل

1. **المراجع (ChatGPT)** يقرأ `ui/*.xml` + `shots/*.png` + `logcat/*.txt` من تشغيل سابق،
   ويكتب: المشكلة، خطوات إعادة الإنتاج كسيناريو، والنتيجة المتوقعة.
2. **أنا** أضيف السيناريو، أشغّله، وأعيد الدليل.
3. **المراجع** يقرر: عيب مؤكد أم لا.
4. **أنا** أصلح في commit مستقل بوسم `qa-fix:`، أشغّل الاختبارات + بناء APK جديد، وأعيد السيناريو نفسه + سيناريوهات الوظائف المرتبطة (regression).
5. يتكرر حتى القبول.

## ضوابط ثابتة

- لا تفعيل مزامنة، ولا تغيير `SyncFlags`، ولا Supabase/RLS/Edge/PRO/الدفع.
- لا دمج إلى `main`، ولا نشر، ولا استبدال النسخة المنشورة.
- هذا المسار لا يبني APK ولا ينشر شيئًا؛ يثبّت APK موجودًا ويشغّل سيناريو فقط.
- إصلاحات QA تُفصَل في commits موسومة `qa-fix:` عن أي تغيير آخر.
