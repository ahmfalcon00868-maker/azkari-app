# تصميم طبقة المزامنة والمصادقة — وثيقة قرار (بلا تنفيذ)

**التاريخ:** 2026-11-29 · **الفرع:** `arena/61463075-azkari-app` · **الإصدار الحالي:** `1.1.0+2`
**الحالة:** تصميم معتمد جزئيًا — **S1 قيد التنفيذ فقط**. لا مزامنة فعلية، ولا إنشاء جلسات،
ولا تعديل على الدفع/PRO، ولا على Edge Functions، ولا على سياسات Supabase.

---

## قرارات المستخدم المعتمدة (2026-11-29)

| # | القرار |
| --- | --- |
| 1 | `customHabits` **تُزامَن** بالدمج على **معرّف ثابت لكل عادة**. |
| 2 | `qada_*` **تُزامَن** بحماية العدادات من فقدان الزيادات أو احتسابها مرتين. |
| 3 | `sabhaSkin` و`qiblaCityIdx` **تُستثنيان** (تفضيلات جهازية). |
| 4 | كل مفاتيح PRO والدفع **مستبعدة نهائيًا** (`is_azkari_pro`, `pro_support_total_egp`, `pro_*`, `azkari_last_payment_ref`). |
| 5 | `fbUserId` و`azkari_device_uid` **مستبعدان**. |
| 6 | **لا LWW بسيط** للعدادات/التسبيح/القضاء ⇒ **سجل عمليات (Event/Op log) بمعرّفات فريدة** يضمن عدم الضياع وعدم الاحتساب المزدوج. |
| 7 | `supabase_flutter` + `flutter_secure_storage` معتمدان. |
| 8 | الرموز كلها (خصوصًا Refresh Token) في Secure Storage؛ منع تزامن التجديد. |
| 9 | عند فشل التجديد: **لا هوية جديدة تلقائيًا**، ولا فقدان Outbox/البيانات، والمزامنة تبقى متوقفة حتى إعادة المصادقة. |
| 10 | الترقية: **Google أولًا** لاحقًا (ربط بالحساب المجهول نفسه مع حفاظ UUID)، والبريد مؤجل حتى SMTP. لا تنفيذ قبل تجهيز Manual Linking + Google Provider + OAuth + اختبار الحفاظ على الهوية. |
| 11 | **S1 فقط معتمد الآن:** إضافة الحزمتين، Secure Storage، تهيئة Supabase غير حاجبة، اختبار Offline Startup. **بلا جلسات وبلا مزامنة.** |

> القرارات 1–5 تُلغي ما ورد في §2.4/§2.3 الأصلي أدناه حيث تتعارض؛ الأقسام حُدِّثت لتطابقها.

---

## ملخّص تنفيذي

- الوضع الحالي: مزامنة REST يدوية بلا مصادقة، تُرسل معرّفًا نصيًا (`azkari_local_user`) بلا جلسة ⇒ ترجع `401`،
  والاستعادة السحابية تستبدل المحلي بلا فحص زمني. **لا يوجد** طابور، ولا معالجة `401`، ولا مصادقة.
- التوصية: **`supabase_flutter`** لإدارة الجلسة والتجديد والتخزين + **إبقاء `CloudSyncService`** كواجهة
  تخزين محلية/سحابية فوقه، مع **طبقة مزامنة جديدة** مستقلة (طابور + دمج + Backoff).
  الحجم المتوقع: ~1,000–1,300 سطر جديد في 8 ملفات صغيرة، وتعديل ~60 سطرًا في `main.dart`،
  وتعديل واحد في `cloud_sync_service.dart` — **بلا إعادة كتابة**.
- اكتشاف مهم يجب معالجته قبل أي مزامنة: قائمة `_syncKeys` الحالية تتضمن **`is_azkari_pro`**
  و`pro_support_total_egp` ⇒ بمزامنتها يمكن **تزوير حالة PRO** عبر نسخة سحابية/JSON. يجب استبعادهما
  (وسائر مفاتيح الدفع) من أي مزامنة — هذا متوافق مع قرارك بتجميد مسار الدفع.
- الحساب المجهول قابل للترقية **بلا تغيير الـUUID**، لكنه **غير جاهز اليوم**: SMTP غير مهيأ،
  Manual Linking معطّل، وقائمة Redirect URLs فارغة. الوثيقة تحدد المتطلبات بدقة (§5).

---

# الجزء الأول — المقارنة: REST يدوي + Auth يدوي  ⇄  `supabase_flutter`

## 1.1 الوضع الحالي (حقائق من الكود)

| البند | الواقع |
| --- | --- |
| الملف | `lib/services/cloud_sync_service.dart` (223 سطرًا) — عميل REST وحيد |
| الهوية | `main.dart:4583` → `fbUserId ?? userName ?? 'azkari_local_user'` (**نص، لا UUID، لا جلسة**) |
| المصادقة | لا شيء. ترويسة `apikey` فقط (صحيح لبقية المفاتيح، لكن RLS تحتاج جلسة) |
| الرفع | `POST azkari_sync?on_conflict=user_id` بكل الحالة (`Prefer: merge-duplicates`) |
| السحب | `GET ...&select=payload` ثم `importSnapshotJson` — **يستبدل المحلي بلا فحص `updated_at`** |
| الطابور | لا يوجد. فشل الشبكة = رسالة SnackBar وفقدان المحاولة |
| معالجة 401 | رسالة عربية فقط (`describeHttpFailure`) |
| المفاتيح | 12 مفتاحًا في `_syncKeys` (منها `is_azkari_pro`, `pro_support_total_egp`) |
| التخزين المحلي | `SharedPreferences` فقط، ~60+ مفتاحًا، أنواع مختلطة (int/bool/String/StringList) |
| اكتشاف الشبكة | لا شيء (`connectivity_plus` غير موجود، ولا فحص واجهة) |
| تخزين آمن | لا شيء (`flutter_secure_storage` غير موجود) |
| حزم ذات صلة | `http ^1.2.2`, `shared_preferences ^2.2.3`, `flutter_facebook_auth`, `url_launcher` |

## 1.2 الخيار أ — REST الحالي + إدارة Auth يدويًا

ما يجب بناؤه يدويًا (كله مسؤوليتنا):
1. `POST /auth/v1/signup` لإنشاء مجهول + استخراج `access_token`/`refresh_token` (+ حفظ آمن).
2. تجديد: `POST /auth/v1/token?grant_type=refresh_token` + **قفل (mutex)** لأن التدوير مفعّل ونافذة
   إعادة الاستخدام 10 ثوانٍ فقط ⇒ أي تجديدين متوازيين يفشل أحدهما ويُسقط الجلسة.
3. جدولة التجديد قبل الانتهاء (`exp` 3600s) + معالجة `401` وإعادة المحاولة مرة واحدة.
4. ترميز/فك JWT لمعرفة `sub` و`exp` (لا حزمة `dart-jwt` حاليًا ⇒ فك يدوي أو إضافة حزمة).
5. حفظ الجلسة واستعادتها عند الإقلاع (تشمل ترميزها إن أردنا التخزين الآمن).
6. لاحقًا: OAuth/PKCE + Deep Links لترقية الحساب ⇒ **الأثقل**: `app_links` + intent-filter + state/verifier.

المخاطر: انحراف عن بروتوكول GoTrue (أخطاء `error_code` مثل `refresh_token_already_used`,
`session_not_found`)، أخطاء زمنية دقيقة، صيانة مستمرة، وسطح خطأ أكبر في مسار أمني.
الميزة: **صفر حزم جديدة**، وتحمّل كامل لتفاصيل خدمتنا فقط.

## 1.3 الخيار ب — `supabase_flutter`

ما نحصل عليه جاهزًا:
- إنشاء مجهول: `client.auth.signInAnonymously()`.
- **تجديد تلقائي بسياسة واحدة** + `onAuthStateChange` + معالجة الأخطاء القابلة لإعادة المحاولة
  (`AuthRetryableFetchException`) + قفل داخلي على التجديد.
- استعادة الجلسة تلقائيًا عند البدء، مع إمكانية **`LocalStorage` مخصّص** (مثال رسمي: `flutter_secure_storage`).
- حقن الـJWT تلقائيًا في طلبات PostgREST ⇒ نكتب `from('azkari_sync').upsert(...)` بدل بناء URL/ترويسات.
- لاحقًا: `linkIdentity(provider)` + معالجة Deep Links (حزمة `app_links` تأتي معها) للترقية إلى Google/Apple.
- `updateUser(email:…)` لترقية بالبريد.

التكلفة: حزم إضافية، سطح أكبر، وسلوك افتراضي **غير آمن للتخزين** (SharedPreferences) يجب استبداله
بـ`LocalStorage` مخصّص على `flutter_secure_storage`.

حزم `supabase_flutter` (v2.18.x) المعلنة: `supabase`, `supabase_common`, `gotrue`, `postgrest`,
`realtime_client`, `storage_client`, `functions_client`, `app_links`, `shared_preferences`,
`url_launcher`, `http`, `logging`, `meta`.
⇒ **`shared_preferences` و`url_launcher` و`http` موجودة عندنا بالفعل**؛ الجديدة فعليًا: شجرة
`supabase/*` + `app_links` + `logging`.

## 1.4 جدول المقارنة على متطلباتك الاثني عشر

| # | المتطلب | REST يدوي | `supabase_flutter` | الحكم |
| --- | --- | --- | --- | --- |
| 1 | جلسة مجهولة مستقلة | نبنيها | `signInAnonymously()` | ب |
| 2 | حفظ/استعادة الجلسة | نبنيها | تلقائي + `LocalStorage` | ب |
| 3 | تخزين آمن للرموز | يدوي | `LocalStorage` مخصّص (+حزمة) | تعادل (كلاهما يحتاج `flutter_secure_storage`) |
| 4 | تجديد صحيح + منع تعارض | **قفل يدوي دقيق** | مُدار داخليًا | ب |
| 5 | طابور محلي | نبنيها | نبنيها (طبقة مستقلة) | تعادل |
| 6 | إعادة محاولة + Backoff | نبنيها | نبنيها (خارج العميل) | تعادل |
| 7 | معالجة 401 دون فقدان | يدوي | استثناءات مصنّفة + تجديد تلقائي | ب |
| 8 | عدم استبدال الأحدث بالأقدم | نبنيها | نبنيها (منطق دمج خاص بنا) | تعادل |
| 9 | تعارض أجهزة متعددة | نبنيها | نبنيها | تعادل |
| 10 | منع التكرار/الفقدان | نبنيها | نبنيها | تعادل |
| 11 | مزامنة محددة فقط | نبنيها | نبنيها | تعادل |
| 12 | Offline-First كامل | ✅ بطبيعتها | ✅ بشرط ألا ننتظر `initialize()` | تعادل |

**الخلاصة:** الفرق الحقيقي كله في محور **المصادقة (1–4، 7)** — وهو أكثر محور خطرًا وأقل محور
تميّزًا لنا. المزامنة نفسها (5،6،8–12) ستُبنى عندنا في الحالتين.

## 1.5 القرار الموصى به

**نعم لـ`supabase_flutter`** — بشرطين غير قابلين للتفاوض:
1. **لا نعتمد على تخزينه الافتراضي**: `LocalStorage` مخصّص فوق `flutter_secure_storage`.
2. **لا نستخدم `Onboarding`/`AuthGate`**: الإقلاع يبقى محليًا بالكامل، و`Supabase.initialize()`
   يُنفَّذ بعد أول إطار وبمهلة (`guardedStartup`) وبلا `await` يحجب الواجهة.

## 1.6 الحزم: تُضاف / تُزال / تبقى

| الحزمة | القرار | السبب |
| --- | --- | --- |
| `supabase_flutter: ^2.18.3` | **تُضاف** | Auth + PostgREST + Deep Links |
| `flutter_secure_storage: ^9.x` | **تُضاف** | تخزين الرموز في Keystore/Keychain (متطلب 3) |
| `connectivity_plus` | **لا تُضاف** | تحتاج صلاحية `ACCESS_NETWORK_STATE`؛ نستغني عنها بإشارات الفشل + مؤقّت + دورة الحياة |
| `uuid` | **لا تُضاف** | نولّد `sync_device_id` من `Random.secure()` (16 بايت hex) |
| `http` | **تبقى** | مستخدمة في `verify-bybit` (مسار مجمّد) وفحوص صغيرة |
| `shared_preferences` | **تبقى** | مصدر الحقيقة المحلي — لا نُهاجر التخزين الآن |
| `flutter_facebook_auth` | **تبقى كما هي** | تُستخدم اليوم لـ`fbUserId`؛ **لن نلمسها** ولن نغيّر معناها |

أثر الحجم: زيادة متوقعة في APK **+1.0–1.8 MB** (تُقاس في مرحلة S1 ويجب ألا تتجاوز 3 MB).
`minSdk` الحالي 23 كافٍ (الحزمتان تحتاجان ≤21)، ولن نرفعه.

## 1.7 الملفات المتأثرة

| الملف | نوع التغيير | الحجم/الخطورة |
| --- | --- | --- |
| `pubspec.yaml` | إضافة حزمتين | سطران — منخفضة |
| `lib/main.dart` | تهيئة `Supabase` بعد أول إطار + نقطة بدء المزامنة + ربط زر/شاشة | ~60 سطرًا — متوسطة (ملف ضخم 7,485 سطرًا) |
| `lib/services/cloud_sync_service.dart` | تحويل `push/pull` لاستخدام الجلسة + إصدار `v2` + إزالة مفاتيح الدفع | ~150 سطرًا — **متوسطة/عالية** (المسار الحالي) |
| `lib/services/sync/*.dart` | **جديدة** (7 ملفات) | ~900 سطر — منخفضة (معزولة) |
| `lib/services/auth/*.dart` | **جديدة** (2 ملفان) | ~250 سطرًا — منخفضة |
| شاشة الإعدادات (`more_screen.dart` أو قسم المزامنة الحالي في `main.dart`) | إضافة حالة المزامنة + ترقية الحساب | ~80 سطرًا — منخفضة |
| `android/app/src/main/AndroidManifest.xml` | `intent-filter` للـDeep Link (**مرحلة الترقية فقط**) | 6 أسطر — متوسطة (تختبر على الأجهزة) |
| **لا يُلمس** | `sha7nawy_payment_screen.dart`, `functions/verify-bybit`, سياسات Supabase | — |

## 1.8 المخاطر وكيف نُديرها

| الخطر | الأثر | التخفيف |
| --- | --- | --- |
| تهيئة `Supabase` تُبطئ/تُسقط الإقلاع | **مرتفع** (درس شاشة بيضاء سابقة) | تهيئة بعد أول إطار + `guardedStartup` + مهلة 5s + فشل صامت |
| افتراضيًا يُخزَّن الرمز في SharedPreferences (غير مشفّر) | مرتفع | `LocalStorage` مخصّص إلزامي + اختبار وحدة |
| `minSdk`/إضافات Android للحزم | متوسط | `minSdk 23` كافٍ؛ مصفوفة CI 24–36 |
| تكرار منطق HTTP (عميلان) | منخفض | `CloudSyncService` يصبح الواجهة الوحيدة؛ لا `http` جديد للمزامنة |
| عمليات الخلفية (Widget/Notifications isolates) | متوسط | **ممنوع** تهيئة Supabase داخل `widget_service`/`reminder_bootstrap` |
| تسريب بيانات غير مطلوبة للسحابة | مرتفع | قائمة بيضاء صريحة (§4.4) + اختبار يمنع أي مفتاح `pro_*` |
| سلوك غير متوقع عند 401 داخل أنبوب `postgrest` | متوسط | طبقة `SyncException` تُغلّف الأخطاء وتعيد التصنيف |
| iOS لاحقًا (Keychain/entitlements) | منخفض الآن | التطبيق Android فقط حاليًا |

---

# الجزء الثاني — تصميم طبقة المزامنة

## 2.1 المعمارية (8 مكوّنات صغيرة)

```
lib/services/auth/
  secure_session_store.dart   LocalStorage فوق flutter_secure_storage (1 مفتاح: supabase session)
  session_manager.dart        createIfNeeded / restore / refreshMutex / signOut / userIsAnonymous
lib/services/sync/
  sync_keys.dart              القائمة البيضاء + الأنواع + schema=2 + حدود الحجم
  local_state.dart            قراءة/كتابة prefs + ختم زمني لكل مفتاح + dirty set
  outbox.dart                 طابور عمليات مبني على prefs (JSON)، idempotent
  sync_engine.dart            التنسيق: debounce، backoff، دمج، دفع/سحب، دورة حياة
  conflict.dart               قواعد الدمج الحتمية (LWW على مستوى المفتاح + tombstone)
  sync_status.dart            حالة قابلة للمراقبة (idle/syncing/offline/needsUpgrade/error) + آخر وقت
```

التدفق: `UI event → local_state.markDirty(key) → outbox.enqueue(op) → sync_engine.schedule()`
ثم `push`: `postgrest.upsert(snapshotV2)` → `pull`: `select(payload,updated_at)` → `conflict.merge` → `local_state.apply`.

## 2.2 نموذج البيانات (v2) — بعد تغيير استراتيجية الدمج

```jsonc
// الحالة المحلية: prefs['azkari_sync_v2'] (JSON) — والسحابة تحمل نفس البنية بلا "dirty"
{ "schema": 2, "device": "a1b2…", "rev": 42,
  "dirty": ["counters.totalTasbihCount", "items.customHabits"],

  // 1) مجموعات (CRDT: اتحاد، لا حذف إلا بـtombstone)
  "sets": { "activityDays": ["2026-11-01", "…"],
            "favoriteAzkarIds": ["zikr_12"],
            "bookmarkedSurahs": [2, 18] },

  // 2) عدادات (G-Counter لكل جهاز + op إعادة تعيين)
  "counters": {
    "totalTasbihCount": { "devices": { "d1": {"n": 120, "seq": 120, "last": 1764500000000} },
                          "reset": null },
    "qada_days_done":   { "devices": { "d2": {"n": 7,   "seq": 7,   "last": 1764500000000} },
                          "reset": {"ts": 0, "d": ""} } },

  // 3) عناصر بمعرّف ثابت (عادة/ذكر مخصص): دمج على مستوى العنصر
  "items": {
    "customHabits":   { "h_9f3c": {"v": {"title": "…", "target": 3}, "ts": 1764500000000, "d": "d1", "del": false} },
    "customAzkar":    { "z_1a77": {"v": {"text": "…", "count": 33},       "ts": 1764499000000, "d": "d2", "del": false} } },

  // 4) قيم مفردة: LWW لكل مفتاح (وهي الحالة الوحيدة التي يبقى فيها LWW)
  "scalars": { "lastQuranSurah": {"v": 18, "ts": 1764500000000, "d": "d1"},
               "quranReciterId": {"v": 3,  "ts": 1764490000000, "d": "d2"},
               "quranFontScale": {"v": 1.15, "ts": 1764480000000, "d": "d1"},
               "firstInstallDate": {"v": "2026-01-04", "min": true} } }
```

### لماذا هذا النموذج؟

| نوع البيانات | الاستراتيجية | الضمان |
| --- | --- | --- |
| **عدادات (تسبيح، قضاء، سلسلة)** | **G-Counter موزّع**: كل جهاز يزيد `n` و`seq` محليًا فقط؛ الدمج = `max` لكل جهاز؛ الإجمالي = `Σ n` | **لا فقدان زيادة** (كل زيادة محلية تُحفظ) و**لا احتساب مزدوج** (لا يُجمع إلا `max` مرة واحدة). تبديل ترتيب الرسائل لا يغيّر الناتج (تبادلي/تجميعي) |
| **إعادة تعيين عداد** | op صريحة `reset:{ts,d}`؛ تُطبَّق فقط إذا كانت أحدث من `reset` السابق، وتُسقط مساهمات الأجهزة التي `last < reset.ts` | "تصفير" لا يعود للظهور من جهاز آخر متأخر |
| **`activityDays`, `favoriteAzkarIds`, `bookmarkedSurahs`** | **مجموعة متزايدة (union)**، والحذف عبر tombstone بزمن | لا ضياع عنصر من جهاز آخر |
| **`customHabits`, `customAzkar`** | **عناصر بمعرّف ثابت + LWW لكل عنصر** (`ts`, `d`, `del`) | تعديل عادة على جهازين ⇒ يفوز الأحدث **لهذا العنصر فقط**، والبقية لا تتأثر |
| **`qada_days_total`** | قيمة مفردة LWW (المستخدم يصحّحها صعودًا/هبوطًا) | لا "max" أعمى يمنع التصحيح |
| **`firstInstallDate`** | `min` — لا يتغيّر للأمام أبدًا | ثابت عبر الأجهزة |
| **إعدادات القراءة (`lastQuran*`, reciter, font, tajweed, volume)** | LWW لكل مفتاح مع `ts` | لا تراجع لاختيار أقدم |

**معرّفات العمليات:** كل زيادة تحمل `(device, seq)` متزايدًا؛ جهاز يستعيد نسخة قديمة لا يمكنه
"إرجاع" العدّاد لأن `max` لا ينقص. ولو أُعيد إرسال نفس الدفعة عشر مرات فالنتيجة نفسها (idempotent).

**التوافق الرجعي:** عند قراءة `schema:"azkari_sync_v1"` (النسخ الحالية) تُحوَّل مفاتيحه إلى v2 مع
`ts = 0` ⇒ **لا يمكن أن تطغى نسخة قديمة v1 على محلي أحدث**، وتُقبل فقط لملء مفاتيح ناقصة محليًا.

## 2.3 تغطية المتطلبات الاثني عشر

| # | المتطلب | التنفيذ المحدد |
| --- | --- | --- |
| 1 | جلسة مجهولة مستقلة عند الحاجة | `SessionManager.ensureSession()` يُنادى **فقط** عند أول مزامنة يدوية/تلقائية (لا عند الإقلاع). كل تثبيت ⇒ UUID مستقل. **بلا** أي معرّف ثابت |
| 2 | حفظ/استعادة بعد إعادة التشغيل | جلسة محفوظة في `flutter_secure_storage`؛ تُقرأ بعد أول إطار؛ واجهة التطبيق لا تنتظرها |
| 3 | تخزين آمن | `SecureSessionStore` (Keystore على Android؛ `EncryptedSharedPreferences`/RSA عبر الحزمة) — المفتاح الوحيد المحفوظ: `supabasePersistSessionKey` |
| 4 | تجديد صحيح + منع تعارض | تجديد واحد في المرة عبر `Completer` مشترك (`_refreshing ??= …`) + إعادة المحاولة مرة واحدة فقط عند `AuthRetryableFetchException` + احترام نافذة 10 ثوانٍ |
| 5 | طابور عند الانقطاع | `Outbox` يُكتب **قبل** الشبكة ويُمسح بعد ACK فقط؛ كل عملية لها `op_id` و`attempts` وتُدمج لو تكرّرت نفس المفاتيح |
| 6 | إعادة محاولة + Backoff | 2s → 4s → 8s → 16s → 32s → 60s (سقف 5 دقائق) + jitter ±20%، يبدأ من جديد عند تغيّر حالة الشبكة أو عند فتح التطبيق؛ أقصى 5 محاولات تلقائية ثم "يدوي" |
| 7 | 401 دون فقدان | تسلسل: `401` → تجديد صامت → إعادة المحاولة مرّة → إن فشل التجديد: `status = needsUpgrade`، **لا حذف محلي، لا استبدال هوية صامت**، ومطالبة صريحة في الواجهة |
| 8 | لا استبدال الأحدث بالأقدم | حسب النوع (§2.2): عدادات = G-Counter (لا يتراجع أبدًا)، مجموعات = اتحاد، عناصر = LWW لكل عنصر، مفردات = LWW لكل مفتاح مع `ts`/`d` |
| 9 | تعارض أجهزة متعددة | **لا LWW على الكيانات الكلية**: العدادات عبر `max` لكل جهاز، والعادات/الأذكار المخصصة عنصرًا بعنصر بمعرّفها الثابت، والحذف tombstone بزمن (لا حذف أعمى) |
| 10 | منع التكرار/الفقدان | (أ) قفل `_inFlight` واحد لكل اتجاه، (ب) الرفع upsert كامل الحالة ⇒ idempotent بطبيعته، (ج) لا مسح للـOutbox قبل ACK، (د) `rev` محلي يمنع دفع نسخة أقدم من نسخة دُفعت للتو |
| 11 | مزامنة المحدد فقط | قائمة بيضاء صريحة في `sync_keys.dart` + **اختبار وحدة يفشل إن أُضيف أي مفتاح `pro_*`/`azkari_last_payment_ref`/`fbUserId`/`azkari_device_uid`** + سقف 64KB للحقل (customAzkar) وإلا يُستثنى مع تسجيل |
| 12 | Offline-First كامل | كل القراءات من `prefs`؛ المزامنة اختيارية تمامًا وتعمل بلا شبكة (تفشل بصمت وتُعيد المحاولة). **اختبار: التطبيق يعمل بلا `initialize()` أصلًا** |

## 2.4 القائمة البيضاء — **معتمدة** (قرار المستخدم)

**تُزامَن:**

| المجموعة | المفاتيح | استراتيجية الدمج |
| --- | --- | --- |
| عدادات | `totalTasbihCount`, `qada_days_done` | G-Counter + `reset` |
| عدادات مشتقة | `streakCount`, `streakFreezeCount` | تُحسب محليًا من اليوميات؛ `streakFreezeCount` كـG-Counter |
| مجموعات | `activityDays`, `favoriteAzkarIds`, `bookmarkedSurahs` | اتحاد + tombstone |
| عناصر | `customAzkar`, **`customHabits`** | معرّف ثابت لكل عنصر + LWW للعنصر |
| مفردات | `qada_days_total`, `lastQuranSurah`, `lastQuranAyah`, `quranReciterId`, `quranFontFamily`, `quranFontScale`, `quranTajweedColors`, `volumeButtonsEnabled`, `firstInstallDate` | LWW (و`min` للأخير) |

**تُستثنى نهائيًا (أمن/دفع/جهاز) — معتمدة:**
`is_azkari_pro`, `pro_support_total_egp`, `pro_fatiha_trial_used`, `pro_contributor_badge`,
`pro_linked_devices_count`, `azkari_last_payment_ref`, **`fbUserId`**, **`azkari_device_uid`**,
**`sabhaSkin`**, **`qiblaCityIdx`**, `userName`, `lastStartupAudioDate`, `widget_*`, `task*`,
`seen*Tour`, `loyalty_*`, `friday_*`.

> سبب الاستثناء الأمني: `is_azkari_pro` داخل `_syncKeys` اليوم ⇒ رفع/استعادة نسخة سحابية
> **يمنح PRO مجانًا**. أي مزامنة تتضمنه تعني تجاوزًا كاملًا لنظام الدفع المجمّد.

## 2.5 التوقيت ودورة الحياة

| المُشغِّل | السلوك |
| --- | --- |
| بدء التطبيق (بعد أول إطار) | استعادة الجلسة فقط — **بلا** مزامنة تلقائية إن لم توجد جلسة |
| تغيير مفتاح مُزامَن | `markDirty` + debounce 2s |
| `AppLifecycleState.resumed` | فحص Outbox ⇒ محاولة فورية |
| فشل شبكة سابق | مؤقّت Backoff يعمل ما دام التطبيق في المقدمة |
| يدوي (زر "مزامنة الآن") | تجاهل الـBackoff مرة واحدة |
| الخلفية/Widget/Notifications | **لا مزامنة** (لا تهيئة Supabase في هذه الـisolates) |

## 2.6 أنماط الفشل وكيف تُعالَج

| الحالة | السلوك | أثر البيانات |
| --- | --- | --- |
| لا شبكة | يبقى في Outbox، Backoff، حالة "offline" | لا شيء |
| `401` + تجديد ناجح | إعادة المحاولة صامتة | لا شيء |
| `401` + فشل التجديد | `needsUpgrade` + بانر؛ لا هوية جديدة صامتة | لا شيء (محلي سليم) |
| `403` (RLS) | **لا إعادة محاولة**؛ تُعرض رسالة تشخيصية وتُسجَّل | لا شيء |
| `429` | احترام `Retry-After` أو Backoff مضاعف | لا شيء |
| `5xx` | Backoff | لا شيء |
| انقطاع منتصف الرفع | العملية تبقى في Outbox وتُعاد (idempotent) | لا شيء |
| إغلاق التطبيق مفاجئ | Outbox في `prefs` محفوظ | لا شيء |
| جلسة مختلفة (تغيّر `sub`) | إيقاف الدفع، `status=sessionChanged`، مطالبة صريحة | لا شيء |

---

# الجزء الثالث — ترقية الحساب المجهول إلى دائم

## 3.1 المبدأ

الترقية **ليست ترحيل بيانات**: تُضاف هوية (بريد/Google/Apple) إلى **نفس** المستخدم، فيبقى
`auth.users.id` كما هو، و`is_anonymous` تصبح `false`. أي أن صف `azkari_sync` والمفاتيح المحلية
تظل مربوطة بلا أي نسخ أو دمج. **هذا مُثبت في سلوك GoTrue وموثق في المراجع.**

## 3.2 المساران — **الترتيب المعتمد: Google أولًا، والبريد مؤجل**

- **Google** يُعتمد كأول مسار (لا يحتاج SMTP).
- **البريد مؤجل** حتى تجهيز SMTP مخصّص.
- لا تنفيذ للترقية قبل: تفعيل **Manual Linking** + **Google Provider** + **Redirect URLs**
  + Deep Link في التطبيق + **اختبار الحفاظ على الهوية** (نفس `id` قبل/بعد، ونفس صفوف `azkari_sync`).

### أ) بالبريد — `updateUser(email: …, password: …)`
- يعمل **بلا** تفعيل Manual Linking (ليس رابط هوية خارجية).
- يحتاج **تأكيد بريد** لأن `mailer_autoconfirm=false`.
- **العائق الحالي:** لا SMTP مخصّص ⇒ الرسائل تمرّ عبر بريد Supabase المدمج بحدّ **2/ساعة**
  ⇒ غير صالح للإنتاج. البديل المؤقت: رمز OTP 6–8 أرقام يُدخل داخل التطبيق (لا رابط)، يظل محتاجًا
  إرسال بريد ⇒ نفس العائق.

### ب) بـGoogle/Apple — `linkIdentity(provider)`
- **يحتاج `security_manual_linking_enabled = true`** (معطّل الآن).
- يحتاج مزوّدًا مهيّأ (`external_google_enabled` + Client ID، وApple يحتاج حساب مطوّر).
- يحتاج **Redirect URLs** مسموحة (`uri_allow_list` فارغة الآن) + Deep Link في التطبيق
  (`akzari://auth-callback` مثلًا) + `site_url` سليم (حاليًا `http://localhost:3000`).
- `app_links` تأتي مع `supabase_flutter` وتساعد في التقاط المتابعة.

## 3.3 المتطلبات قبل اعتماد الميزة (جدول تنفيذي)

| البند | الحالة الآن | المطلوب | من ينفّذه | حاجب؟ |
| --- | --- | --- | --- | --- |
| Anonymous sign-ins | ✅ `true` | — | — | — |
| Manual Linking | ❌ `false` | `true` (لو سنستخدم Google/Apple) | لوحة Supabase | **نعم** للمسار ب |
| SMTP مخصّص | ❌ لا شيء (2/ساعة) | مزوّد SMTP موثّق | لوحة + DNS | **نعم** للمسار أ |
| مزوّد Google | ❌ معطّل | Client ID (+SHA-1 للأندروید) | Google Cloud + اللوحة | نعم للمسار ب |
| مزوّد Apple | ❌ معطّل | Service ID/Key | حساب Apple Developer | نعم لـ iOS |
| `uri_allow_list` | ❌ فارغ | `akzari://auth-callback` (+ نطاق ويب إن وُجد) | اللوحة | نعم للمسار ب |
| `site_url` | ⚠️ `http://localhost:3000` | رابط تطبيق صالح أو تركه مع PKCE/Deep Link | اللوحة | متوسط |
| عرض الحالة في الواجهة | ❌ لا شيء | "حسابك محلي — اربطه" + شرح خطر حذف البيانات | Flutter | نعم للتجربة |
| اختبار حفاظ الـUUID | — | قبل/بعد: نفس `id` + نفس صفوف `azkari_sync` | Flutter + Supabase | **نعم** |

## 3.4 التصميم المقترح للترقية (يوضع في S5، لا الآن)

1. شاشة "حالة الحساب": إن `user.isAnonymous` ⇒ بطاقة تحذير: *"بياناتك محفوظة على هذا الجهاز فقط.
   إن حذفت التطبيق أو غيّرت هاتفك فلن تستطيع استعادتها"*.
2. إجراء "اربط حسابك": Google أولًا (بلا بريد)، ثم البريد عند توفر SMTP.
3. بعد المتابعة: تحقّق من `id` قبل/بعد (تسجيل في سجل التشخيص) و`isAnonymous == false`.
4. **التعارض:** لو البريد/الحساب موجود مسبقًا ⇒ خطأ صريح (`email_exists`/`identity_already_exists`)
   ⇒ **لا دمج صامت** ولاحقًا فقط: شاشة "تبديل إلى الحساب القديم؟" مع تحذير أن البيانات المحلية
   ستنتقل بمنطق الدمج المعتاد (§2.3/8–9) وليس بالكتابة فوقها.
5. **التدحرج للخلف:** لا شيء لتُرجعه — لا تغيير في المخطط ولا نسخ بيانات.

## 3.5 خطة الطوارئ قبل جاهزية الترقية

بما أن خطر فقدان الوصول قائم، تُضاف **الآن** (كجزء من S2، بلا أي تغيير سحابي):
- تصدير/استيراد JSON محلي يعمل بالكامل (موجود أصلًا: نسخ/لصق JSON) + **مشاركة ملف** عبر `share_plus`.
- تنبيه دوري هادئ (مرة كل 30 يومًا) للتذكير بحفظ نسخة.

---

# الجزء الرابع — خطة التنفيذ المرحلية (بوابات موافقة)

> لا شيء منها يبدأ قبل موافقتك. كل مرحلة تُغلق بتقرير + اختبارات + بناء APK، وممنوع كسر أي ميزة.

| المرحلة | المحتوى | ملفات | اختبارات البوابة | المخاطر |
| --- | --- | --- | --- | --- |
| **S1** ✅ *معتمدة الآن* | إضافة `supabase_flutter` + `flutter_secure_storage` · `SecureSessionStore` (LocalStorage آمن، قابل للاختبار) · تهيئة Supabase **غير حاجبة** بعد أول إطار (مهلة + فشل صامت + `detectSessionInUri:false`) · **بلا إنشاء جلسات وبلا مزامنة** · اختبارات Offline Startup | `pubspec.yaml`, `lib/main.dart`, `lib/services/auth/secure_session_store.dart`, `lib/services/supabase_bootstrap.dart`, `test/*` | analyze 0 أخطاء، كل الاختبارات تمرّ (101 + الجديدة)، APK يبني، الإقلاع لا يعتمد على الشبكة | تهيئة تُبطئ الإقلاع (تُقاس) |
| **S2** (بانتظار موافقة صريحة) | `sync_keys` + `local_state` (v2 + ختم زمني) + تصدير/مشاركة JSON + استبعاد مفاتيح الدفع | `sync/sync_keys.dart`, `sync/local_state.dart`, `cloud_sync_service.dart` | اختبار: لا مفتاح `pro_*` مُزامن؛ v1-vs-v2 لا يطغى؛ استيراد لا يفقد مفتاحًا | مساس بالمسار الحالي |
| **S3** (بانتظار موافقة) | `session_manager` + `ensureSession` + تجديد بقفل + `needsUpgrade` (بلا مزامنة شبكية بعد) | `auth/session_manager.dart` | اختبار وحدة: تجديد متوازٍ ⇒ طلب واحد؛ 401 ⇒ حالة صحيحة؛ بلا شبكة ⇒ لا انهيار | تجديد متزامن |
| **S4** (بانتظار موافقة) | `engine` + `outbox` + Backoff + دفع/سحب v2 + دمج على مستوى المفتاح | `sync/sync_engine.dart`, `outbox.dart`, `conflict.dart`, `sync_status.dart` | اختبارات: انقطاع/عودة، إغلاق مفاجئ، جهازان يتعارضان، 403 بلا حلقة إعادة | **أعلى مرحلة خطرًا** — بوابة مراجعة دقيقة |
| **S5** (بانتظار موافقة) | واجهة الحالة + "مزامنة الآن" + بطاقة "اربط حسابك" (Google) + Deep Link | `more_screen.dart`/قسم المزامنة، `AndroidManifest.xml` | اختبار يدوي على محاكي: الترقية تحفظ `id`؛ فشل الربط لا يفقد شيئًا | Deep Links |
| **S6** (بانتظار موافقة) | تحسينات: تنظيف tombstones، سقف حجم، مقاييس تشخيص محلية | `sync/*` | لا تسرّب حساسة؛ بلا رفع بيانات إضافية | — |

**ممنوع في كل المراحل:** لمس `sha7nawy_payment_screen.dart`، `verify-bybit`، سياسات Supabase،
`version`/`kUpdatesEnabled`، أو حذف/استبدال أي بيانات محلية قائمة.

---

# الجزء الخامس — قرارات مطلوبة منك

1. **اعتماد `supabase_flutter`** (مع `LocalStorage` آمن إلزامي) مقابل إبقاء REST يدويًا؟ (توصيتي: اعتمادها)
2. **`flutter_secure_storage`**: تُضاف الآن أم نُرجئها؟ (توصيتي: تُضاف في S1)
3. **القائمة البيضاء (§2.4)**: هل توافق على القائمة؟ وبالأخص استبعاد `customHabits`/`qada_*`
   أو إبقاؤهما؟ وهل نزامن `sabhaSkin`/`qiblaCityIdx` (تفضيلات جهاز) أم نستثنيها؟
4. **مفاتيح PRO**: أوافق على **استبعادها من المزامنة نهائيًا** الآن؟ (توصيتي: نعم، واجب)
5. **سياسة الجلسة عند فشل التجديد**: لا نُنشئ هوية مجهولة جديدة صامتة (توصيتي) — توافق؟
6. **ترتيب الترقية**: Google أولًا (لا يحتاج SMTP) أم بريد أولًا (يحتاج SMTP)؟
7. **هل أبدأ S1 فقط** بعد موافقتك، وأتوقف لتقرير قبل S2؟

---

## مراجع فنية استُند إليها

- Supabase — Anonymous Users: الترقية بـ`updateUser(email)` أو `linkIdentity(provider)` مع
  **حفاظ `user.id`**، وقيود المزوّدين.
- Supabase — `linkIdentity`: **يستلزم تفعيل Enable Manual Linking** + تسجيل دخول قائم + PKCE.
- supabase_flutter v2.x: حزم `app_links`, `shared_preferences`, `supabase`, `gotrue`, `postgrest`,
  `realtime_client`…؛ والجلسة تُحفظ افتراضيًا في `shared_preferences` ⇒ يجب استبدال `LocalStorage`.
- `guardedStartup`/`startup_diagnostics` الموجودة في هذا المستودع: أساس آمن لتهيئة غير حاجبة.
