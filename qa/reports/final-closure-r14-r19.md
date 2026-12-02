# تقرير الإغلاق النهائي — R14 → R19

**تاريخ الإغلاق:** 2026-12-02
**الفرع:** `arena/61463075-azkari-app` (نشط، لم يُدمج ولم يُنشر منه شيء)
**الجهاز المرجعي للاختبار:** محاكي Android 14 (API 34) على KVM — 720×1600 @ 320dpi — شبكة معزولة (`ping` يفشل قبل التثبيت).

---

## 1. هوية الإصدار النهائية

| العنصر | القيمة |
|---|---|
| **SHA كود التطبيق (النهائي)** | `05e4dae602861dfeafd2ad77ceb627485ccbb936` |
| رأس الفرع | `cd43ea5a40396af7c207aef3bd29a9be14954386` (التزام هذا التقرير) ثم التزام **تصحيح البيانات الوثائقية** بعده (انظر §9) — الاثنان وثائقيان فقط، والرأس الفعلي يُقرأ بـ `git rev-parse origin/arena/61463075-azkari-app` |
| **SHA-256 لملف APK المختبَر** | `66ddd349af5e3ccbf7cab60e9d5a888cf0cdf14993e3d17c90d319ea907e7416` |
| **SHA-256 لشهادة التوقيع** | `6656d6533ffc1fa5343cc223c7d8f30b402d9cae80dc76df7f21fcaffead7d3d` |
| حجم APK | 66,233,639 بايت |
| اختبارات الوحدة وقت البناء | 285 |
| تشغيل البناء | [`46714794768`](https://github.com/ahmfalcon00868-maker/azkari-app/actions/runs/46714794768) — **SUCCESS**، رأس البناء `f479dfb8c321f276c6d892eb132e590c45a282cd` |
| اسم الأثر | `Azkari-1.1.0-2-sha256-66ddd349…-cert-6656d653…-tests-285-apk-bytes-66233639` (32,899,566 بايت) + `azkari-debug-symbols-sha256-66ddd349…` (4,054,927 بايت) |
| حالة الأثر | **غير منتهي الصلاحية** (`expired=false`) — تم التحقق وقت إعداد التقرير |
| نوع البناء | internal-test / release موقّع — **لم يُنشر ولم يُرفع لأي متجر** |

**مطابقة الكود الذي بُني منه الـAPK:** رأس البناء `f479dfb` يحوي التزامات وثائقية بعد `05e4dae`، وقد تحقّقنا أن **ملفات التطبيق متطابقة**:
`git diff 05e4dae f479dfb -- lib test pubspec.yaml pubspec.lock android .github` = **فارغ**.

**لا حاجة لبناء APK جديد:** كود التطبيق لم يتغيّر منذ `05e4dae` (انظر §6)، وكل ما بعده أدوات QA/سيناريوهات/أدلة/وثائق.

---

## 2. مسار الجولات R14 → R19

| الجولة | SHA الكود | أهم الالتزامات | تحقّق CI | الاختبارات | الحصيلة |
|---|---|---|---|---|---|
| **R14** | `de259cc` (رأس الجولة) | `e9cfed8` (F13) · `eba883d` (F12) · `5175bcd`+`fcc1e10` (F11) · `8e62185`+`b9a3fab`+`2e1dc28` (اختبارات) | [`46629396670`](https://github.com/ahmfalcon00868-maker/azkari-app/actions/runs/46629396670) SUCCESS · [`46629017933`](https://github.com/ahmfalcon00868-maker/azkari-app/actions/runs/46629017933) SUCCESS | 250 | تنفيذ F11/F12/F13 + حرّاس ربط |
| **R15** | `1b1ce971c013959b4a63d4911fd51e44502b81ff` | `161147b` (فصل F13) · `1b1ce97` (حفظ المفضلة الفوري) | [`46660264486`](https://github.com/ahmfalcon00868-maker/azkari-app/actions/runs/46660264486) SUCCESS | 270 | فصل العلم عن المواظبة + حفظ فوري بانتظار الكتابة |
| **R16** | `93539f197c9932d4d5210531228243d98c37eb97` | `63e40e7` (معالجة فشل الحفظ + الفئة بلا عادة) · `93539f1` (تصحيح حرّاس) | [`46704805061`](https://github.com/ahmfalcon00868-maker/azkari-app/actions/runs/46704805061) SUCCESS | 279 | فشل الحفظ لا يغيّر البيانات + الفئة بلا عادة لا تمسّ `tasksDate` |
| **R17** | `05e4dae602861dfeafd2ad77ceb627485ccbb936` | `05e4dae` (رسالة فشل نجمة القارئ + أدلة سلامة الحفظ المؤجّل) | [`46708489470`](https://github.com/ahmfalcon00868-maker/azkari-app/actions/runs/46708489470) SUCCESS · [`46708897900`](https://github.com/ahmfalcon00868-maker/azkari-app/actions/runs/46708897900) SUCCESS (رأس الوثائق) | **285** | **هذا هو كود الـAPK المُختبَر** |
| **R18** | نفس `05e4dae` | بناء APK + QA جهاز (28 تشغيلًا: سيناريوهات + معايرة لمس) | بناء [`46714794768`](https://github.com/ahmfalcon00868-maker/azkari-app/actions/runs/46714794768) SUCCESS | 285 | 6 سيناريوهات جهاز PASS + بندان BLOCKED (أُغلقا في R19) |
| **R19** | نفس `05e4dae` (أدوات QA فقط) | `f662b22` (فعل `shell` + بصمات `azkarState`) · `fcb15aa` (إصلاح تمرير الأمر) | — (لا بناء) | 285 (بلا تغيير) | إغلاق BLOCKED الحالتين: **PASS** لفشل الحفظ المُحقن |

التقارير المفصّلة: `qa/reports/r14-…md` · `r15-…md` · `r16-…md` · `r17-…md` · `r18-apk-device-qa.md` · `r19-f11-failed-save-device.md`.

> خلفية سابقة (R12/R13) استُشهد بها في R14: تشغيلا الجهاز [`46523904673`](https://github.com/ahmfalcon00868-maker/azkari-app/actions/runs/46523904673) (76/76) و[`46525022874`](https://github.com/ahmfalcon00868-maker/azkari-app/actions/runs/46525022874) (39/39) على كود أقدم.

---

## 3. سيناريوهات الجهاز — كلها PASS (بنفس APK `66ddd349…`)

قاعدة الرابط: `https://github.com/ahmfalcon00868-maker/azkari-app/blob/ae0a7bf/`

| # | السيناريو | ما يثبته | التشغيل | الخطوات | الأدلة |
|---|---|---|---|---|---|
| 1 | `r18a2-favorites-add-remove-f12` | إضافة مفضلة من القارئ + `content-desc` قبل/بعد (F12) + بقاء بعد إعادة التشغيل + إزالة من شاشة المفضلة + بقاء الذكر في التخزين | [`46717935961`](https://github.com/ahmfalcon00868-maker/azkari-app/actions/runs/46717935961) | 92/92 | [UI](https://github.com/ahmfalcon00868-maker/azkari-app/blob/ae0a7bf/qa/evidence-r18/r18a2-favorites/ui/) · [لقطات](https://github.com/ahmfalcon00868-maker/azkari-app/blob/ae0a7bf/qa/evidence-r18/r18a2-favorites/shots/) · [تفضيلات](https://github.com/ahmfalcon00868-maker/azkari-app/blob/ae0a7bf/qa/evidence-r18/r18a2-favorites/prefs/) |
| 2 | `r18q-habits-sleep` | إكمال أذكار النوم (11 ضغطة) + `taskSleepDone=true` + بقاء بعد إعادة التشغيل | [`46738754398`](https://github.com/ahmfalcon00868-maker/azkari-app/actions/runs/46738754398) | 163/163 | [الحزمة](https://github.com/ahmfalcon00868-maker/azkari-app/tree/ae0a7bf/qa/evidence-r18/r18q-sleep) |
| 3 | `r18q-habits-morning` | إكمال الصباح (29 عنصرًا/183 ضغطة) + «تم 29 من 29» + العلم + 5 ضغطات زائدة بلا أثر | [`46740224597`](https://github.com/ahmfalcon00868-maker/azkari-app/actions/runs/46740224597) | 1366/1366 | [الحزمة](https://github.com/ahmfalcon00868-maker/azkari-app/tree/ae0a7bf/qa/evidence-r18/r18q-morning) |
| 4 | `r18q-habits-evening` | إكمال المساء (30/184) + «تم 30 من 30» + العلم + ضغطات زائدة بلا أثر | [`46743482752`](https://github.com/ahmfalcon00868-maker/azkari-app/actions/runs/46743482752) | 1378/1378 | [الحزمة](https://github.com/ahmfalcon00868-maker/azkari-app/tree/ae0a7bf/qa/evidence-r18/r18q-evening) |
| 5 | `r18q-wakeup-nohabit` | فئة **بلا عادة**: إكمال «أذكار الاستيقاظ» 3/3 **بلا أي تغيير** في `tasksDate` أو أعلام العادات | [`46746608721`](https://github.com/ahmfalcon00868-maker/azkari-app/actions/runs/46746608721) | 116/116 | [الحزمة](https://github.com/ahmfalcon00868-maker/azkari-app/tree/ae0a7bf/qa/evidence-r18/r18q-wakeup) |
| 6 | `r18q-tasbih-persist` | عدّاد السبحة 0→5 ثم إعادة تشغيل قسرية: «5 / 33» و`tasbihCount=5` | [`46747792758`](https://github.com/ahmfalcon00868-maker/azkari-app/actions/runs/46747792758) | 52/52 | [الحزمة](https://github.com/ahmfalcon00868-maker/azkari-app/tree/ae0a7bf/qa/evidence-r18/r18q-tasbih) |
| 7 | `r19a-f11-remove-fail-closed` | **إزالة من المفضلة مع فشل كتابة فعلي**: رسالة «تعذّر حفظ التغيير — بقيت الذكر مفضلة…» + بقاء الذكر + صفر كتابة + ضبط موجب بعد رفع الحقن | [`46782418565`](https://github.com/ahmfalcon00868-maker/azkari-app/actions/runs/46782418565) | 82/82 | [الحزمة](https://github.com/ahmfalcon00868-maker/azkari-app/tree/ae0a7bf/qa/evidence-r19/r19a-remove-fail-closed) |
| 8 | `r19b-f11-star-fail-closed` | **نجمة القارئ مع فشل كتابة فعلي**: رسالة عربية + ارتداد النجمة + صفر كتابة + ضبط موجب + استمرارية بعد إعادة التشغيل | [`46783060677`](https://github.com/ahmfalcon00868-maker/azkari-app/actions/runs/46783060677) | 87/87 | [الحزمة](https://github.com/ahmfalcon00868-maker/azkari-app/tree/ae0a7bf/qa/evidence-r19/r19b-star-fail-closed) |
| 9 | `r19d-reader-snackbar-clean` | تأكيد نظيف في تشغيل واحد: `assert_text` للرسالة **ثم** لقطة تُظهرها، مع بقاء المحفوظ كما هو | [`46784434768`](https://github.com/ahmfalcon00868-maker/azkari-app/actions/runs/46784434768) | 47/47 | [الحزمة](https://github.com/ahmfalcon00868-maker/azkari-app/tree/ae0a7bf/qa/evidence-r19/r19d-reader-snackbar) |

**إثبات فشل الحفظ في R19 (الخلاصة الفنية):** التطبيق يعمل بمستخدم `u0_a192` وهو **مالك** مجلد `shared_prefs` الذي حُوِّل إلى `dr-xr-xr-x` (555) ⇒ أي كتابة ذرّية تفشل. الدليل: (أ) `id` = `uid=0(root)` للحقن، (ب) الملف بقي مقروءًا `-rw-rw----`، (ج) فرع الفشل داخل التطبيق اشتغل (الرسالة + التراجع)، (د) **بصمة SHA-256 للملف كله متطابقة قبل/بعد** ⇒ صفر كتابة، (هـ) بعد استعادة الصلاحية **نفس الضغطة** كتبت بنجاح (`favorites 9→8`). التفصيل الكامل في `qa/reports/r19-f11-failed-save-device.md`.

---

## 4. التشغيلات الفاشلة — وكيف صُحّحت (لا يوجد عطل تطبيق مُثبت)

| التشغيل | الجولة | سبب الفشل | التصنيف | الإجراء |
|---|---|---|---|---|
| `46628146213` | R14 | `SemanticsTester` غير متاح في `flutter_test` | خطأ اختبار | أُصلح ثم نجح |
| `46628407492` | R14 | نافذة أحرف ثابتة في اختبار ربط | خطأ اختبار | تحقّق ترتيبي (`indexOf`) |
| `46659876942` | R15 | توقّع خاطئ في حارس الربط بعد استبدال الدالة | خطأ اختبار | صُحّح → `46660264486` SUCCESS |
| `46704393034` | R16 | توقّعان في حارس الربط (`prefs.setString(` / `item.favorite = false;`) | خطأ اختبار | صُحّح في `93539f1` → `46704805061` SUCCESS |
| `46716742617` | R18 | `assert_text 'لا توجد أذكار مفضلة بعد'` — **افتراض سيناريو خاطئ**: التطبيق يبدأ بـ **9 مفضلات مسبقة**، فلا قائمة فارغة | خطأ سيناريو | صُحّح إلى `r18a2` → `46717935961` **PASS 92/92** (والـFAIL مذكور صراحةً في تقرير R18) |
| `46719275985` | R18 | `tap_tab` من داخل القارئ طابق عنوان «أذ…» المقطوع | خطأ سيناريو | إضافة `back` قبل التبويب |
| `46721533982` · `46722331828` · `46727543037` | R18 | ضغطات عدّاد على بطاقات مقصوصة/تحت زر «إضافة ذكر» | خطأ سيناريو/معايرة | استكشاف تخطيط + استبعاد المقصوص + تمرير بطيء حتمي |
| `46730617574` | R18 | سيناريو مولَّد بـ0 ضغطات (فقدان تفريغ التخطيط) | خطأ توليد | أُلغي، حُفظ التخطيط في `qa/layouts/*.json` |
| `46733099717` · `46737544789` · `46729355928` | R18 | `tap_tab المهام اليومية` بعد إكمال الفئة كان يخرج للتطبيق | خطأ سيناريو | إزالة الانتقال، والاعتماد على التفضيلات + إعادة التشغيل |
| `46781212248` | R19 | `adb shell sh -c` فُكِّك (تمرير الأمر كوسائط) ⇒ لا حقن | خطأ أداة QA | تمرير الأمر كسلسلة واحدة (`fcb15aa`) |
| `46781791280` | R19 | مرجع بصمة `after_control` غير موجود | خطأ سيناريو | إضافة `prefs_snapshot after_control` |
| `46783810945` | R19 | `assert_text` للرسالة فشل رغم أن **اللقطة تُظهرها** (تأخّر شجرة الإتاحة) | قيد أداة قياس | أُعيد بترتيب «نص ثم لقطة» في `46784434768` → **PASS 47/47** |

معايرة اللمس في R18 (`46720438229`, `46723310499`, `46725111292`, `46728490568`, `46730695518`, `46734419562`) كانت **استكشافية** لحساب مواضع العدّاد ولا تُحتسب دليلًا سلوكيًا.

---

## 5. الأدلة المحفوظة

لأن `qa_scenario.yml` يُبقي آخر 3 تشغيلات فقط في `qa/runs/`، نُسخت حزم الأدلة إلى مسارات دائمة داخل المستودع:

```
qa/evidence-r18/  r18a2-favorites · r18q-sleep · r18q-morning · r18q-evening · r18q-wakeup · r18q-tasbih   (174 ملفًا)
qa/evidence-r19/  r19a-remove-fail-closed · r19b-star-fail-closed · r19c-visual-snackbars · r19d-reader-snackbar   (318 ملفًا)
qa/layouts/       reader-layout-46730695518.json · reader-layout-46734419562.json
qa/reports/       r14 … r19 + هذا التقرير
```

كل حزمة تحتوي: `ui/*.xml` (شجرة الواجهة) · `shots/*.png` (لقطات) · `prefs/*_FlutterSharedPreferences.xml` (التفضيلات) · `prefs-meta/*.json` (بصمات SHA-256 في R19) · `shell/*.txt` (أوامر الحقن ومخرجاتها في R19) · `logcat/*.txt` · `results.md` · `summary.json` · `net-check.txt` · `net-root.txt`.

**روابط مثبتة على الالتزام `ae0a7bf`** (تثبيت صريح كي لا تتغيّر؛ وحزم الأدلة نفسها قائمة على `cd43ea5` أيضًا لأنها لم تُعدّل بعده):
- مفضلة + F12 (R18): `…/blob/ae0a7bf/qa/evidence-r18/r18a2-favorites/ui/02_reader_after_star.xml`
- إكمال الصباح: `…/tree/ae0a7bf/qa/evidence-r18/r18q-morning`
- فشل الحفظ — المفضلة: `…/blob/ae0a7bf/qa/evidence-r19/r19a-remove-fail-closed/shots/a2_after_fail_tap.png`
- فشل الحفظ — القارئ: `…/blob/ae0a7bf/qa/evidence-r19/r19d-reader-snackbar/shots/d2_snackbar_reader.png`
- أوامر الحقن: `…/blob/ae0a7bf/qa/evidence-r19/r19a-remove-fail-closed/shell/inject.txt`
- بصمات التخزين: `…/tree/ae0a7bf/qa/evidence-r19/r19a-remove-fail-closed/prefs-meta`

---

## 6. تأكيد عدم وجود تغييرات غير مصرّح بها

| التحقق | الأمر | النتيجة |
|---|---|---|
| لا تغيير في كود التطبيق ولا الاختبارات ولا البناء منذ الـAPK | `git diff --stat 05e4dae cd43ea5 -- lib test pubspec.yaml pubspec.lock android .github` | **فارغ** |
| مطابقة رأس البناء للكود | `git diff --stat 05e4dae f479dfb -- lib test pubspec.yaml pubspec.lock android .github` | **فارغ** |
| طبيعة الالتزامات بعد `05e4dae` | **60 التزامًا** حتى `cd43ea5` (+ التزام هذا التصحيح = 61): 3× `docs(qa):` · 2× `qa(tool):` · 55× `qa:` — ولا التزام واحد يمسّ مسارًا خارج `qa/` و`tool/qa/` و`docs/` (تحقّق آلي). العدد النهائي يُقرأ بـ `git rev-list --count 05e4dae..HEAD` | لا كود تطبيق |
| التغيير الوحيد في الأدوات | `tool/qa/scenario.py` — إضافي (+164 سطرًا، 0 حذف) بإذن R19 | أدوات QA فقط |
| `main` | `git ls-remote origin refs/heads/main` | `de5fd51…` — **لم يُمسّ** |
| الوسوم/الإصدارات | `git tag -l` = 0 · `gh release list` = مسوّدة واحدة `v1.0.0` بتاريخ **2026‑11‑18** | لا وسم ولا إصدار أُنشئ في R14–R19 |
| Sync / Supabase / Backend / PRO / الدفع | لا التزام يمسّها (خارج نطاق الالتزامات أعلاه) | **لا تغيير** |
| النشر | لا رفع لمتجر ولا إصدار عام | **لا نشر** |
| بيانات المستخدم | الاختبارات على محاكي معزول فقط؛ لا مسح لبيانات حقيقية | — |

---

## 7. القيود المتبقية (بصراحة)

1. **لا يمكن طباعة القيمة البوليانية الراجعة من `setString` نفسها** دون تعديل التطبيق (ممنوع). المُثبت في R19: فرع الفشل داخل التطبيق اشتغل + **صفر كتابة** (بصمة الملف كاملًا) + **نجاح نفس العملية** بعد رفع السبب.
2. **رسالة القارئ** تُلتقط نصًّا في بعض المحاولات وتتأخّر في أخرى بحسب شجرة الإتاحة؛ أُغلقت بتشغيل مخصّص (`46784434768`) يجمع التحقّق النصّي واللقطة معًا.
3. خطوة `Upload evidence artifact` في `qa_scenario.yml` ما زالت تفشل بينما **إيداع الأدلة ينجح** (قيد CI قديم، خارج النطاق) — لذلك تعتمد الروابط على حزم الأدلة المحفوظة، لا على أرتيفاكت CI.
4. `qa_scenario.yml` يبقي **آخر 3 تشغيلات فقط** في `qa/runs/`؛ الحزم الدائمة في `qa/evidence-r18|r19` تحلّ ذلك.
5. جهاز الاختبار محاكي (KVM) لا هاتف مادي؛ القياسات (إحداثيات، مساحات) خاصة بهذا الإعداد 720×1600/320dpi.

---

## 8. الخلاصة

- **الكود النهائي:** `05e4dae602861dfeafd2ad77ceb627485ccbb936` — لم يتغيّر منذ بناء الـAPK.
- **الـAPK المختبَر:** `66ddd349af5e3ccbf7cab60e9d5a888cf0cdf14993e3d17c90d319ea907e7416`، موقّع بشهادة `6656d6533ffc1fa5343cc223c7d8f30b402d9cae80dc76df7f21fcaffead7d3d`، 285 اختبارًا، والأثر ما زال متاحًا.
- **الجهاز:** 9 سيناريوهات PASS على Android 14 بنفس الـAPK، تشمل F11 (نجاحًا وفشلًا فعليًا)، F12، F13، العادات، الفئة بلا عادة، السبحة، وإعادة التشغيل.
- **لا عطل تطبيق مُثبت** في أي جولة؛ كل تشغيل فاشل كان خطأ أداة/سيناريو/توقيت قياس، ومُوثّقًا هنا بسببه وإصلاحه.
- **لا تغييرات غير مصرّح بها:** لا كود تطبيق، لا اختبارات، لا بناء جديد، لا Sync/Supabase، لا `main`، لا نشر.

**بانتظار قرارك النهائي (دمج/نشر أو إغلاق). لا أُجري أي خطوة إضافية دون موافقة صريحة.**

---

## 9. سجل المراجعات الوثائقية

| المراجعة | التاريخ | التغيير | الأثر على التطبيق |
|---|---|---|---|
| **rev 1** | 2026-12-02 | الإصدار الأول للتقرير (الالتزام `cd43ea5`) | لا شيء |
| **rev 2** | 2026-12-02 | تصحيح بيانات وثائقية فقط: رأس الفرع في §1 (`ae0a7bf` ← `cd43ea5` + بيان التزام التصحيح) · عدد الالتزامات في §6 (**59 ← 60** بتصنيفها، مع صيغة قراءة العدد النهائي) · توضيح أن روابط §5 مثبتة على `ae0a7bf` عمدًا وهي نفسها صالحة على `cd43ea5` · تحديث أمر تحقّق §6 إلى `05e4dae cd43ea5` | **لا شيء** — لم يُمسّ `lib/` ولا `test/` ولا `pubspec*` ولا `android/` ولا `tool/qa/` ولا السيناريوهات ولا الأدلة |

تصحيحات rev 2 لا تُغيّر أي نتيجة QA ولا أي رقم قياس؛ هي مطابقة للواقع في المستودع فقط.
