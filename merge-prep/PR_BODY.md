## merge-prep — كود Azkari المختبَر `05e4dae` (Draft للمراجعة فقط)

> **هذا PR لا يُدمج ولا يُنشر.** فُتح (أو سيُفتح) بحالة **Draft** لمراجعة محتوى الدمج فقط.

### ما في هذا الفرع

- كود التطبيق المختبَر المأخوذ **حرفيًا** من `05e4dae602861dfeafd2ad77ceb627485ccbb936`:
  `lib/` (39) · `test/` (27 + حذف `test/widget_test.dart`) · `pubspec.yaml`/`pubspec.lock` ·
  `android_custom/` (15) · `.github/workflows/` (3) · `tool/` (11) · `README.md` · `docs/` (25).
- توثيق QA (النطاق المتفق عليه): `qa/reports/` (9 تقارير) · `qa/README.md` · `qa/findings.md` ·
  ملخصات أدلة مرجعية: 41 ملفًا من 10 حزم (`summary.json` + `results.md` + 2–3 لقطات لكل حزمة).

### ما استُبعد

| المستبعد | العدد | السبب |
|---|---|---|
| `qa/runs/**` | 142 ملفًا | مخرجات خام لتشغيلات قديمة |
| أدلة خام (`ui/`, `logcat/`, `prefs/`, `shell/`) | 451 ملفًا | تُستبدل بالملخصات واللقطات المرجعية، وتبقى على فرع التطوير |
| `qa/trigger/**` | 1 | دفعه يُطلق تشغيل محاكي QA |
| `qa/scenarios/**` · `tool/qa/**` | 15 · 3 | خارج نطاق QA المتفق عليه (تقارير + ملخصات + لقطات) |
| `.github/workflows/qa_scenario.yml` | 1 | يعتمد على `tool/qa` و`qa/trigger` غير المنقولين ⇒ سير عمل معطّل |
| `docs/backup/**` | 3 | نسخة SQL وملف TS خارجيان قد يحملان مواد حسّاسة |

### الحرّاس (متحقَّق آليًا)

- `version.json` **مطابق لـ`main`** (`1.0.0` / build `1`) — لا إعلان إصدار.
- `kUpdatesEnabled = false` · `AZKARI_ALLOW_UPDATES` غير مفعّل في البناء · Release Guard ناجح.
- `SyncFlags.enabled = false` (ثابتة بلا `dart-define`) — **لا مزامنة**.
- لا ملفات `supabase`/`edge`/`rls`/`backend` في الفرق — **لا تغيير خلفي**.

### الاختبارات

| المصدر | النتيجة |
|---|---|
| CI على `05e4dae` — run `46708489470` | ✅ `flutter analyze` بلا أخطاء · **285 اختبارًا ناجحًا** · Release Guard |
| بناء APK — run `46714794768` | ✅ APK موقّع (artifact فقط، بلا نشر) |
| CI على هذا الـPR | يُشغَّل تلقائيًا عند فتحه (`ci_checks.yml` + `release_guard.yml`) |

### ليس في هذا الـPR

دمج · نشر · Release · APK جديد · تعديل `version.json` · تفعيل تحديثات أو مزامنة · أي تغيير في Supabase/RLS/Edge/PRO/الدفع.

**الأعداد (بلا تكرار):** ملفات `main` = 51 − حذف 1 + جديد من الـ130 (118) + إضافات QA (45) + حزمة `merge-prep` (7)
⇒ **220 ملفًا في الفرع** · **183 ملفًا متأثرًا** عن `main`.

> ملاحظة: الـ**130** تتضمّن **7** ملفات QA (`qa/README.md` · `qa/findings.md` · 5 تقارير) فلا تُحسب مرتين؛ ومجموع ملفات QA في الفرع = **52** (7 + 45).

**المرجع الكامل:** `merge-prep/MERGE_REPORT.md` + `merge-prep/files.tsv` + `merge-prep/extra-files.txt`.
