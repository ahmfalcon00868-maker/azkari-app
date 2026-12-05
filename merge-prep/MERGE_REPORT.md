# تقرير تجهيز الدمج النظيف — Azkari `05e4dae`

**التاريخ:** 2026-12-02
**الغرض:** نقل كود التطبيق المختبَر من فرع التطوير `arena/61463075-azkari-app` إلى فرع دمج نظيف مبنيّ على `main` — **بلا دمج وبلا نشر**.
**نمط التسليم المتفق عليه:** حزمة تجهيز جاهزة للتنفيذ (بلا PR) + نطاق QA = تقارير الإغلاق وملخصات الأدلة.

---

## 1. ملخص تنفيذي

| البند | القيمة |
|---|---|
| كود التطبيق المختبَر | `05e4dae602861dfeafd2ad77ceb627485ccbb936` |
| أساس الدمج | `main` = `de5fd51ef620e1c00b67cbbe1c9ca7515afd85cc` |
| علاقة الكود بالأساس | `05e4dae` **منحدر من** `main` (219 التزامًا) ⇒ لا تعارض بنيوي ممكن |
| فرق الأساس | 296 ملفًا: 283 جديد · 12 معدّل · 1 محذوف (+78,400/−1,180) |
| ما سيُنقل | **130** ملف كود/اختبارات/بناء/أدوات/وثائق (من `05e4dae`) + **45** ملف QA (4 تقارير · 41 دليلًا) + **7** ملفات حزمة `merge-prep` |
| ما سيُستبعد | **165** صفًا: 142 `qa/runs` · 15 `qa/scenarios` · 3 `tool/qa` · 3 `docs/backup` · 1 `qa/trigger` · 1 `qa_scenario.yml` |
| الحذف الوحيد | `test/widget_test.dart` (استُبدلت تغطيته باختبارات أوسع) |
| حجم فرع الدمج (مُقاس فعليًا) | **220 ملفًا** · **183** تغييرًا عن `main` · **16.4 MB** |
| الاختبارات على هذا الكود | **285 اختبارًا ناجحًا** + `analyze` بلا أخطاء + Release Guard (run `46708489470`) |
| الحرّاس | `kUpdatesEnabled=false` · `AZKARI_ALLOW_UPDATES` غير مفعّل · `SyncFlags.enabled=false` · `version.json` = `1.0.0/1` بلا تغيير |
| الخلفية/الدفع | **0** ملفات `supabase|backend|edge|rls` في الفرق — لا تغيير خلفي إطلاقًا |
| الدمج/النشر | **لم يحدث** — ولا Release ولا APK جديد |

### 1.1 حساب الأعداد (بلا تكرار لأي ملف)

| البند | العدد | ملاحظة |
|---|---|---|
| ملفات `main` قبل النقل | **51** | الأساس |
| ↳ يبقى كما هو | 38 | لا يتغيّر |
| ↳ يُعدَّل محتواه (M داخل الـ130) | 12 | `.github/workflows/build×1 · README · lib×5 · cloud_sync · notification · update · pubspec×2` |
| ↳ يُحذف | **−1** | `test/widget_test.dart` |
| + جديد من الـ130 (A) | **118** | 130 = 118 جديد + 12 معدّل |
| + جديد من الإضافات (QA) | **45** | 4 تقارير + 41 دليلًا |
| + جديد من حزمة `merge-prep` | **7** | تُنسخ داخل الفرع |
| **= ملفات فرع الدمج** | **220** | 51 − 1 + 118 + 45 + 7 = **220** |

**لماذا 130+45+7 = 182 وليس 220؟** لأن الـ**51** ملفًا القائمة على `main` (منها 12 معدَّلة) موجودة **أصلًا** في الفرع ولا تُحسب مرتين، والـ**7** ملفات QA (`qa/README.md` · `qa/findings.md` · 5 تقارير r10–r16) **داخل الـ130** بالفعل ولا تُضاف ثانيةً.

| مصطلح | تعريفه | الرقم |
|---|---|---|
| ملفات الفرع | كل ما سيوجد في `merge/…` | **220** |
| ملفات متأثرة عن `main` | منقول + مضاف + محذوف | 130 + 45 + 7 + 1 = **183** |
| ملفات QA في الفرع | 7 (داخل الـ130) + 45 (إضافات) | **52** |

---

## 2. القيود المطبَّقة على هذه الجلسة (شفافية)

1. **لا إنشاء فرع جديد من هذه الجلسة:** الجلسة مقيّدة بفرع واحد `arena/61463075-azkari-app` (لا إنشاء/تبديل/دفع لفرع آخر). لذلك سُلّمت **حزمة تنفيذ** بدل إنشاء الفرع مباشرة — كما اخترت.
2. **لا Pull Request:** لم يُفتح أي PR (لا Draft ولا غيره)، لأن أي PR يجب أن يكون من فرع، والفرع النظيف لم يُنشأ بعد.
3. **لا تشغيل اختبارات محليًا:** الساندبوكس بلا Flutter/Dart/Java. الدليل البديل المستخدم: **تطابق بايت-ببايت** مع الكود الذي شغّل عليه CI اختباراته، + تشغيل `release_guard.py` (Python) فعليًا.
4. **لا دمج ولا نشر ولا Release ولا APK جديد** — ولم يُعدّل `version.json`.

---

## 3. هوية الإصدار المرتبطة بالكود

| العنصر | القيمة |
|---|---|
| SHA الكود | `05e4dae602861dfeafd2ad77ceb627485ccbb936` |
| SHA-256 للـAPK المختبَر | `66ddd349af5e3ccbf7cab60e9d5a888cf0cdf14993e3d17c90d319ea907e7416` |
| شهادة التوقيع | `6656d6533ffc1fa5343cc223c7d8f30b402d9cae80dc76df7f21fcaffead7d3d` |
| حجم APK | 66,233,639 بايت · 285 اختبارًا |
| تشغيل البناء | `46714794768` SUCCESS على `f479dfb` (ملفات تطبيقه مطابقة لـ`05e4dae` بدليل `git diff` فارغ) |
| تشغيل الفحوصات | `46708489470` SUCCESS على `05e4dae` بالضبط (Analyze & Test) |

---

## 4. الفرق الكامل `main → 05e4dae`

| المجموعة | الملفات | القرار | السبب |
|---|---|---|---|
| `lib/` | 39 (12 معدّل + 27 جديد) | **INCLUDE** | كود التطبيق المختبَر |
| `test/` | 28 (27 جديد + 1 حذف) | **INCLUDE / DELETE** | اختبارات الوحدة والودجت لـF11/F12/F13 والمزامنة والمفضلة |
| `pubspec.yaml` · `pubspec.lock` | 2 | **INCLUDE** | تبعيات البناء — لازمة لتطابق الحزمة |
| `android_custom/` | 15 | **INCLUDE** | مصدر Kotlin/موارد الطبقة الأصلية (ودجت، قواعد نسخ احتياطي) |
| `.github/workflows/` | 4 | **INCLUDE** | CI: فحوصات، Release Guard، بناء (أرتيفاكت فقط)، QA يدوي |
| `tool/` | 14 | **INCLUDE** | سكربتات يستدعيها CI (`release_guard`, `analyze_summary`, `patch_android_gradle`, `qa/*`) |
| `README.md` | 1 | **INCLUDE** | وثيقة المشروع |
| `docs/` (بلا `backup/`) | 25 | **INCLUDE** | تصميم/تقارير: المزامنة، Supabase، حماية main، تجميد التحديثات |
| `docs/backup/` | 3 | **EXCLUDE** | نسخة SQL وملف TS خارجيان يحتملان مواد حسّاسة — لا يُنقلان لفرع الدمج |
| `qa/README.md` · `qa/findings.md` | 2 | **INCLUDE** | مرجع QA الأساسي |
| `qa/reports/` | 5 (+4 من رأس الفرع) | **INCLUDE** | تقارير الجولات: r10→r19 + تقرير الإغلاق النهائي |
| `qa/scenarios/` | 15 | **EXCLUDE** | خارج النطاق المتفق عليه (تقارير + ملخصات + لقطات). لا ضرورة تقنية: ملفات الأدلة لقطات ثابتة لا تُعاد توليدها أثناء الدمج |
| `tool/qa/` | 3 | **EXCLUDE** | أداة QA لا يستدعيها CI الخاص بالكود؛ ولا ضرورة تقنية لنقلها |
| `.github/workflows/qa_scenario.yml` | 1 | **EXCLUDE** | يستدعي `tool/qa/*.py` و`qa/trigger/**` غير المنقولين ⇒ سير عمل معطّل لو نُقل |
| `merge-prep/` | 7 (جديد) | **INCLUDE** | الحزمة نفسها (بيان + سكربت + تقرير) لتوثيق الدمج داخل الـPR |
| `qa/trigger/` | 1 | **EXCLUDE** | دفعه يُطلق تشغيل محاكي QA — يُستبعد لتجنّب أي تشغيل غير مقصود |
| `qa/runs/` | 142 | **EXCLUDE** | مخرجات خام لتشغيلات قديمة (XML/lofcat/prefs) |
| `qa/evidence-r18` · `r19` | 492 ملفًا | **41 منها فقط** | ملخصات + لقطات مرجعية؛ لا XML ولا logcat ولا prefs خام |
| **الإجمالي (بيان الفرق `main→05e4dae`)** | **296** | 130 · 165 · 1 | |

**ملفّ البيان التفصيلي سطرًا بسطر:** `merge-prep/files.tsv` (العمود `decision` + `reason`).
**قائمة الإضافات من رأس الفرع:** `merge-prep/extra-files.txt` (45 ملفًا).

---

## 5. الأدلة المنقولة (النطاق المختار: تقارير + ملخصات)

| الحزمة | ما نُقل |
|---|---|
| `qa/evidence-r18/r18a2-favorites` | `summary.json` · `results.md` · 3 لقطات (بعد النجمة، قائمة المفضلة، بعد إزالة وإعادة تشغيل) |
| `qa/evidence-r18/r18q-{morning,evening,sleep,wakeup}` | `summary.json` · `results.md` · لقطتان لكل حزمة (`zz_reader_done`, `zz_home_after_restart`) |
| `qa/evidence-r18/r18q-tasbih` | `summary.json` · `results.md` · `s2_after_taps` · `s3_tasbih_after_restart` |
| `qa/evidence-r19/r19a-remove-fail-closed` | `summary.json` · `results.md` · `a2_after_fail_tap` · `a3_after_control_tap` |
| `qa/evidence-r19/r19b-star-fail-closed` | `summary.json` · `results.md` · `b2_after_fail_star` · `b3_after_control_star` |
| `qa/evidence-r19/r19c-visual-snackbars` | `summary.json` · `results.md` · `c1` · `c3` (لقطتا الرسالة) |
| `qa/evidence-r19/r19d-reader-snackbar` | `summary.json` · `results.md` · `d1_reader_before` · `d2_snackbar_reader` |
| `qa/reports/` | 9 تقارير: 5 من `05e4dae` (r10–r16، ضمن الـ130) + 4 من `QA_SHA` (r17 · r18 · r19 · الإغلاق، ضمن الـ45) |

**الحجم:** الإضافات كاملة (4 تقارير + 41 دليلًا) = **6.49 MB**، منها 2.85 MB ملخّصا الصباح/المساء (يحويان آثار XML داخلية).
**المستبعد:** 451 ملف دليل خام + 15 سيناريو + 3 أدوات QA + `qa_scenario.yml` — تبقى كلها على فرع التطوير.

---

## 6. الحرّاس — مُتحقَّق منها آليًا (`merge-prep/verify.sh`)

| الحارس | الطريقة | النتيجة |
|---|---|---|
| `version.json` | `git show 05e4dae:version.json` vs `main` | **مطابق** (`1.0.0` / build `1`) — لا إعلان إصدار |
| `kUpdatesEnabled` | `lib/services/update_service.dart` | `= false` |
| `AZKARI_ALLOW_UPDATES` | `bool.fromEnvironment(..., defaultValue: false)` | غير مفعّل، وحارس البناء `tool/release_guard.py` يفشل لو فُعِّل |
| `SyncFlags.enabled` | `lib/services/sync/sync_engine.dart` | `static bool enabled = false;` — **بلا أي `fromEnvironment`** ⇒ لا يمكن تفعيلها من سطر البناء |
| Release Guard | `python3 tool/release_guard.py` | «Freeze guard OK: لا تحديثات ولا نشر بدون موافقة صريحة» |
| لا نشر في CI | فحص `build_apk.yml` | لا `gh release create` ولا `softprops/action-gh-release` — رفع أرتيفاكت فقط، ويعمل على `main`/`master` أو يدويًا |
| لا تشغيل QA تلقائي | `qa_scenario.yml` | يعمل على `qa/trigger/**` (مستبعد) أو يدويًا ⇒ لا محاكي تلقائي |

---

## 7. الخلفية · المزامنة · PRO · الدفع — فحص صريح

| البند | الحقيقة |
|---|---|
| ملفات `supabase/` · `backend/` · Edge Functions · RLS · migrations | **0 ملف** في الفرق ⇒ لا تغيير خلفي |
| تفعيل المزامنة | `SyncFlags.enabled=false` ثابتة؛ كل مُشغِّل يبدأ بـ`if (!SyncFlags.enabled) return;` |
| `lib/services/cloud_sync_service.dart` (242+/130−) | إعادة هيكلة: بناء عناوين من `projectUrl` + مساعدات `rest()/authHeaders` بدل تركيب النصوص؛ **لا مفاتيح جديدة ولا تغيير في المشروع** |
| `lib/services/sync/*` (9 ملفات جديدة) | طبقة مزامنة غير مفعّلة (موثّقة في `docs/sync_s*.md`) |
| `lib/screens/sha7nawy_payment_screen.dart` (177+/182− · 47+/52− بلا مسافات) | إعادة تنسيق + استخدام مساعدات العناوين + تعديل صفوف الدول + إزالة ثابت غير مستخدم `_kStreakRewardedKey` — **لا تكامل دفع جديد ولا تغيير في البوابة** |
| `lib/services/update_service.dart` | إضافة شرح التجميد فقط (السلوك كما هو: معطّل) |
| أسرار في فرع الدمج | **لا مفاتيح/JWT**: فحص `git grep` لـ`eyJ…`/`AKIA…`/`sk-…`/`BEGIN PRIVATE` = صفر؛ ذكر `service_role` في 4 وثائق **وصفي فقط** بلا قيمة مفتاح |

---

## 8. الاختبارات والتحليل

| المصدر | النتيجة |
|---|---|
| `release_guard.py` (محليًا، الآن) | **PASS** على الشجرة الحالية وعلى شجرة فرع الدمج المُجرَّبة |
| CI على `05e4dae` — run [`46708489470`](https://github.com/ahmfalcon00868-maker/azkari-app/actions/runs/46708489470) | **SUCCESS** — Analyze & Test: `flutter analyze` بلا أخطاء · **285 اختبارًا ناجحًا** · Release Guard |
| CI على رأس الوثائق — run `46708897900` | SUCCESS (نفس النتائج) |
| بناء APK — run [`46714794768`](https://github.com/ahmfalcon00868-maker/azkari-app/actions/runs/46714794768) | SUCCESS — ملفات تطبيق مبنية مطابقة لـ`05e4dae` |
| CI على رأس فرع التطوير `a52bc8b` (2026-12-02) — run [`46884519834`](https://github.com/ahmfalcon00868-maker/azkari-app/actions/runs/46884519834) | ✅ **SUCCESS**: Release guard ✔ · Analyze ✔ · Run tests ✔ · Report test count ✔ (كود التطبيق في هذا الرأس = `05e4dae` حرفيًا) |
| CI على `78413a4` — run `46884173277` | ✅ SUCCESS (نفس الخطوات) |
| `flutter analyze` / `flutter test` محليًا | **غير ممكن**: لا Flutter/Dart/Java في الساندبوكس — البديل: تطابق بايتي مثبت + CI التاريخي + CI الجديد على رأس الفرع |

**لماذا التطابق البايتي كافٍ:** فرع الدمج يُبنى بنسخ الملفات من `05e4dae` نفسها (`git checkout 05e4dae -- <paths>`)، والتحقق `git diff --stat 05e4dae HEAD -- lib test pubspec.yaml pubspec.lock android_custom .github tool` أعطى **0 سطر** في التجربة المعزولة.

---

## 9. تجربة تنفيذ فعلية في نسخة معزولة

الاختبار يُجرى في نسخة مؤقتة (`/tmp`) — **لا في مستودع الجلسة**، ولا دفع ولا PR.

| الفحص | النتيجة |
|---|---|
| إنشاء الفرع من `origin/main` بعد نجاح كل الفحوصات | ✔ |
| نقل 130 ملفًا (كود/اختبارات/بناء/أدوات/وثائق) | ✔ |
| نقل 45 ملف QA (4 تقارير + 41 دليلًا) | ✔ |
| نسخ حزمة `merge-prep` داخل الفرع (7 ملفات) | ✔ |
| الحذف الوحيد `test/widget_test.dart` | ✔ |
| عدد التغييرات عن `main` | **183** |
| عدد ملفات الفرع | **220** · الحجم **16.4 MB** |
| تطابق كود التطبيق مع `05e4dae` (`lib test pubspec* android_custom`) | **0 سطر فرق** ✔ |
| `qa/runs` · `qa/scenarios` · `tool/qa` · `qa/trigger` · `docs/backup` داخل الفرع | **0** ✔ |
| `version.json` | `1.0.0` / `1` ✔ |
| `release_guard.py` داخل الفرع | PASS ✔ |
| نظافة الشجرة قبل التنفيذ (بما فيها غير المتتبَّعة) | ✔ إلزامية — وإلا `die` قبل أي تبديل فرع |
| الفرق الوحيد عن `05e4dae` خارج كود التطبيق | حذف `tool/qa/` (3) و`qa_scenarios.yml` بحسب النطاق — صفر فروق في `lib · test · pubspec · android_custom` |

**أخطاء أُصلحت أثناء التجربة** (لهذا الاختبار قيمة): (أ) ملفات الحزمة تُحذف من القرص عند تبديل الفرع لأنها ليست في `main` ⇒ تُنسخ إلى مجلد مؤقت أولًا؛ (ب) نسخ `merge-prep` لم يكن يُفهرس ⇒ `git add`؛ (ج) `QA_SHA` كان يعتمد على `HEAD` ⇒ ثُبِّت صراحةً؛ (د) الفحوصات كانت بعد `switch` ⇒ نُقلت كلها قبله.

## 10. المخاطر والتحفّظات

| # | الخطر/التحفّظ | الأثر | المعالجة |
|---|---|---|---|
| 1 | لا يمكن تشغيل `analyze/test` محليًا | لا تحقق جديد قبل الدفع | الدليل: بايت-مطابقة + CI `46708489470`؛ بعد الدفع يعمل `ci_checks` تلقائيًا على الفرع |
| 2 | حجم الأدلة 6.49 MB (الفرع ~16.4 MB) | مستودع أثقل قليلًا | يمكن الاكتفاء بـ`qa/reports` وحدها لاحقًا |
| 3 | `qa_scenario.yml` منقول | لو أُضيف ملف `qa/trigger` لاحقًا سيعمل محاكي | `qa/trigger` مستبعد؛ التشغيل يبقى يدويًا فقط |
| 4 | `build_apk.yml` منقول | قد يبدو أنه سيبني APK | يعمل على `main`/`master` أو يدويًا فقط ⇒ دفع فرع الدمج **لا يبني APK** |
| 5 | حذف `test/widget_test.dart` | قد يبدو نقص تغطية | تغطيته استُبدلت باختبارات أوسع (`app_core_test.dart` وغيرها) — 285 اختبارًا ناجحًا |
| 6 | إعادة هيكلة شاشة الدفع/`cloud_sync_service` | لمس ملفات PRO/مزامنة موجودة | لا تغيير خلفي ولا مفاتيح ولا تفعيل مزامنة؛ التغيير داخل حدود الكود المختبَر |
| 7 | `docs/backup/` يحتوي SQL وTS خارجيين | مواد قد تكون حسّاسة | مستبعد من فرع الدمج، ويبقى على فرع التطوير |
| 8 | `docs/handoff_next_session.md` وثيقة داخلية | ضجيج توثيقي بسيط | يمكن استبعادها بسطر واحد إن رغبت |
| 9 | فرع الدمج لم يُدفع بعد | لا CI عليه | الخطوة التالية بعد موافقتك: `--apply --push` (CI تلقائي) ثم PR يدويًا/بأمر `--pr` |
| 10 | `QA_SHA` مُثبَّت على `6c42ce7` | لو أُضيفت أدلة جديدة لاحقًا فلن تُنقل تلقائيًا | مقصود: ثبات ومراجعة؛ يُحدَّث بالمتغيّر `QA_SHA` عند الحاجة |
| 12 | `qa_scenario.yml` غير منقول | لا يمكن تشغيل QA من فرع الدمج | يبقى على فرع التطوير؛ يُعاد إدخاله مع `tool/qa` و`qa/scenarios` عند الحاجة |
| 11 | الـPR المفتوح حاليًا `#14` (من فرع التطوير إلى `main`) **ليس Draft** | إمكان دمج بالخطأ | **لا تدمج**؛ هذا الـPR يخص فرع التطوير لا فرع الدمج، وإغلاقه/تحويله قرارك |

---

## 11. خطوات التنفيذ (جاهزة، بأمر واحد لكل مرحلة)

```bash
# 0) تحقّق آلي قبل أي شيء (لا يغيّر شيئًا)
bash merge-prep/verify.sh

# 1) معاينة (افتراضي، لا تغيير)
bash merge-prep/make_clean_branch.sh

# 2) إنشاء الفرع والالتزام
bash merge-prep/make_clean_branch.sh --apply

# 3) دفع الفرع (يُشغّل analyze + 285 اختبارًا + Release Guard تلقائيًا)
bash merge-prep/make_clean_branch.sh --apply --push

# 4) فتح Draft PR على main (يدويًا أو)
gh pr create --draft --base main --head merge/azkari-1.1.0-tested-05e4dae \
  --title "merge-prep: كود Azkari المختبَر 05e4dae (Draft — للمراجعة فقط)" \
  --body-file merge-prep/PR_BODY.md
```

> السكربت يتوقف فورًا (بلا أي تغيير) عند: عدم انحدار `05e4dae` من `main` · شجرة عمل متسخة · وجود الفرع مسبقًا · فشل Release Guard · تغيّر `version.json` · أي تفعيل للتحديثات أو المزامنة.

---

## 12. شروط ما بعد التنفيذ

1. **لا دمج** إلى `main` قبل موافقتك الصريحة المكتوبة.
2. **لا نشر** ولا Release ولا رفع APK — `kUpdatesEnabled=false` و`version.json` كما هو.
3. الـPR يبقى **Draft**؛ تحويله جاهزًا/دمجه قرارك وحدك.
4. أي تعارض أو حاجة لتغيير خارج النطاق (مثل تعديل `version.json` أو سياسة الفروع) ⇒ **توقّف وطلب موافقة**.
