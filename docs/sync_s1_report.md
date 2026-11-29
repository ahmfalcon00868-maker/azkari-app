# تقرير S1 — أساس طبقة المزامنة (بلا مزامنة، بلا جلسات)

**الفرع:** `arena/61463075-azkari-app` · **آخر التزام مُقاس:** `HEAD` (SHA في §6) · **الإصدار:** `1.1.0+2` (بلا تغيير)
**التاريخ:** 2026-11-29

**النطاق المنفَّذ = S1 فقط:** إضافة الحزمتين · Secure Storage · تهيئة Supabase غير حاجبة · اختبار Offline Startup.
**لم يُنفَّذ ولن يُنفَّذ في هذه المرحلة:** إنشاء أي جلسة (مجهولة أو غيرها)، أي طلب مزامنة، أي تغيير على الدفع/PRO،
Edge Functions، سياسات RLS، `version`، `kUpdatesEnabled`. **ولا تغيير واحد في قاعدة البيانات.**

---

## 1) الملفات المتغيرة (8 ملفات، +917 سطرًا)

| الملف | التغيير | الأسطر |
| --- | --- | --- |
| `pubspec.yaml` | إضافة `supabase_flutter: ^2.18.3` و`flutter_secure_storage: ^10.3.4` | +3 |
| `lib/services/auth/secure_session_store.dart` | **جديد**: تجريد خزن آمن + `SecureSessionStore extends LocalStorage` | +112 |
| `lib/services/supabase_bootstrap.dart` | **جديد**: تهيئة غير حاجبة بمهلة وفشل صامت | +140 |
| `lib/main.dart` | استيراد + استدعاء واحد داخل `_initOptionalServices()` بعد أول إطار | +10 |
| `test/secure_session_store_test.dart` | **جديد**: 6 اختبارات | +94 |
| `test/supabase_bootstrap_test.dart` | **جديد**: 10 اختبارات | +148 |
| `docs/sync_layer_design.md` | قراراتك المعتمدة + نموذج الدمج الجديد (Op log / G-Counter) | +403 |
| `.github/workflows/ci_checks.yml` | عند فشل `flutter pub get` تُطبع آخر 8 أسطر كتنبيهات مقروءة | +8/−1 |

**لم تُمَس:** `lib/screens/sha7nawy_payment_screen.dart` · `supabase/functions/verify-bybit` · أي سياسة RLS ·
`pubspec.yaml: version` · `UpdateService.kUpdatesEnabled`.

---

## 2) قرار الحزم — ومشكلة حقيقية اكتُشفت وأُصلحت

المحاولة الأولى كانت `flutter_secure_storage: ^11.2.0`، وفشلت في CI عند `flutter pub get`:

```
Because flutter_secure_storage >=11.0.0-beta.1 depends on flutter_secure_storage_windows ^4.2.2
  which depends on win32 ^6.0.1, flutter_secure_storage >=11.0.0-beta.1 requires win32 ^6.0.1.
And because package_info_plus 8.3.1 depends on win32 ^5.5.3 …
So, because azkari depends on both package_info_plus ^8.3.1 and flutter_secure_storage ^11.2.0, version solving failed.
```

**الحل المعتمد:** `flutter_secure_storage: ^10.3.4` (وهو نفس ما اقترحه pub نفسه).
- v10 يحمل نفس التحسينات الأمنية: **RSA-OAEP + AES-GCM** افتراضيًا على أندروید، `minSdk 23` (مطابق لتطبيقنا).
- **لم نرقِّ `package_info_plus`** لأن ذلك خارج نطاق S1 وله أثر على البناء.
- بديل مستقبلي: ترقية `package_info_plus` إلى 9.x ⇒ يتيح v11 (يُقيَّم في مرحلة لاحقة).

## 3) تصميم «التهيئة غير الحاجبة»

```
main() → _bootstrap() → … → _startApplication(prefs)
          runApp(...)                     ← أول إطار يُرسم هنا
          addPostFrameCallback → _initOptionalServices()
                                   ├─ guardedStartup('supabase-client', …, 10s)
                                   └─ guardedStartup('notifications', …, 6s)
```

`SupabaseBootstrap.start()`:
- `idle → starting → ready | timedOut | failed`، وقيمة واحدة قابلة للمراقبة.
- **مهلة داخلية 8s** + مهلة `guardedStartup` 10s ⇒ لا تعليق أبدًا.
- لا يرمي: `TimeoutException` ⇒ `timedOut`، أي خطأ آخر ⇒ `failed` (يُسجَّل في `StartupDiagnostics`).
- `start()` متكرر ⇒ يعيد نفس الـ`Future` (لا تهيئة مزدوجة؛ `Supabase.initialize` يرمي عند التكرار).
- `startAfterFirstFrame()` للتشغيل الذاتي: يجدول فقط ويعود فورًا.
- **لا ينشئ أي جلسة**، ولا يستدعي `signInAnonymously` ولا أي شبكة بنفسه.

خيارات Auth الممرَّرة الآن:
| الخيار | القيمة | السبب |
| --- | --- | --- |
| `localStorage` | `SecureSessionStore()` | منع التخزين غير المشفّر الافتراضي |
| `persistSession` | `true` | الاستعادة بعد إعادة التشغيل (S2+) |
| `autoRefreshToken` | `true` | التجديد التلقائي لاحقًا |
| `detectSessionInUri` | **`false`** | لا Deep Links/OAuth في S1 — لا نفتح مستمع روابط |
| `debug` | `kDebugMode` | لا سجلات في الإصدار المبني |

المفتاح العام يُقرأ من `CloudSyncService.kSupabaseAnonKey` (مصدر واحد للحقيقة، والمفتاح publishable عام).

## 4) تصميم التخزين الآمن

- `SecureKeyValueStore` (واجهة) + `PlatformSecureKeyValueStore` (تنفيذ `flutter_secure_storage`).
  الفصل يسمح باختبار المنطق بمخزن في الذاكرة بلا قنوات منصة.
- `SecureSessionStore extends LocalStorage` ويُنفّذ `initialize/accessToken/hasAccessToken/persistSession/removePersistedSession`.
- **مفتاح واحد فقط**: `azkari_supabase_session_v1` (لا تسمية داخلية لـSupabase قد تتغيّر بين الإصدارات).
- **لا يرمي أبدًا**: فشل Keystore/الجهاز ⇒ `null`/`false` + سطر تشخيص في وضع التطوير فقط.
- لا شيء يُكتب في `SharedPreferences` من هذه الطبقة.

---

## 5) الاختبارات (117 اختبارًا، كلها ناجحة)

| المجموعة | عدد | التغطية |
| --- | --- | --- |
| الاختبارات القائمة | 101 | بلا أي تراجع |
| `SecureSessionStore` | 6 | لا جلسة في البداية · حفظ/قراءة خيط الجلسة كاملًا · الحذف · مفتاح واحد فقط · **لا رمي عند فشل التخزين (قراءة/كتابة/حذف/فحص)** · `initialize` بلا أثر |
| `SupabaseBootstrap` | 10 | idle عند البداية · النجاح ⇒ ready · **`start()` متكرر ⇒ تهيئة واحدة** · **`SocketException` ⇒ failed بلا رمي** · **تهيئة معلّقة ⇒ timedOut خلال المهلة** · تسلسل الحالات · مراقب مكسور لا يُسقط التهيئة · **لا تهيئة قبل أول إطار** · فشل ما بعد الإطار لا يصل للواجهة · جدولة واحدة |
| **المجموع** | **117** | `+117: All tests passed` |

## 6) نتائج CI (الأدلة)

### فحوصات الكود — run `46274770464`
```
analyze-errors=0-warnings=0-infos=180      ← مطابق تمامًا لخط الأساس قبل S1
tests +117: All tests passed
Release guard: success        (kUpdatesEnabled=false سليم)
```

### بناء الـAPK — run `46274926337` (من `HEAD`)
| البند | القيمة |
| --- | --- |
| sha256 | `bf5fb70073f38947180f01bdb7cc237d7e2ed7186e5d690d3ff7b5ea2d9776f8` |
| الحجم | **66,019,439 بايت** |
| خط الأساس (قبل S1) | 65,080,159 بايت |
| **الفرق** | **+939,280 بايت (+0.94 MB · +1.44%)** — داخل السقف المقبول (3 MB) |
| الشهادة | `6656d653…ad7d3d` (بلا تغيير) |
| `version` | `1.1.0+2` (بلا تغيير) |

### محاكيات API 24–36 — run `46274300503` (نفس الـAPK)
لكل API ثلاث عمليات تشغيل: **أول** · **إعادة فتح** · **بلا شبكة (offline)**:

| API | 24 | 26 | 28 | 29 | 30 | 31 | 33 | 34 | 35 | 36 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| شاشات مُلتقطة | 3 | 3 | 3 | 3 | 3 | 3 | 3 | 3 | 3 | 3 |
| نسبة البياض | 0% | 0% | 0% | 0% | 0% | 0% | 0% | 0% | 0% | 0% |
| `startup_ok` | 8 | 8 | 8 | 8 | 8 | 8 | 8 | 8 | 8 | 8 |

**ملاحظة أمانة:** في التشغيل الأول ظهر API 35 بـ`displayed=1` (لقطتان فارغتان) — أعدت التشغيل فجاء
`displayed=3` وبياض 0% في الثلاث، أي **ارتجاف في أداة التصوير لا خلل في التطبيق** (وسجّلته هنا لأنه فرق عن خط الأساس).

**Offline Startup مُثبت عمليًا:** العمود الثالث في كل API هو تشغيل بشبكة مقطوعة، وظهر 0% بياض في العشرة،
إلى جانب اختبارات الوحدة التي تثبت أن فشل الشبكة/التخزين لا يُسقط التطبيق ولا يمنع الإقلاع.

---

## 7) تقييدات وتنبيهات متبقية (تحتاج قرارك قبل S2)

1. **`pubspec.lock` لم يُحدَّث في المستودع**: لا يوجد Flutter/pub في بيئة التنفيذ (pub.dev محجوب)،
   وCI حلّ التبعيات ونجح. الأثر: حتى أول `flutter pub get` على جهاز مطوّر، قد تُحلّ إصدارات أحدث
   ضمن حدود `^`. **التوصية:** تنفيذ `flutter pub get` مرة على جهازك وتثبيت الـlock.
2. **حجم الـAPK** زاد 0.94 MB (إضافات Supabase + تخزين آمن). لا توجد طريقة لتقليله دون التخلّي عن إحدى الحزمتين.
3. **لم تُقس فرملة الإقلاع زمنيًا** بشكل مباشر (لا مقياس ms في CI)، الدليل المتاح: 0% بياض في أول إطار
   على 10 واجهات API، وأن التهيئة تحدث بعد `addPostFrameCallback` بمهلة.
4. **`flutter_secure_storage` مثبّت على 10.x** بسبب تعارض `win32` مع `package_info_plus 8.3.1` (§2).
5. **لا شيء يُكتب في التخزين الآمن بعد** (لا جلسة) ⇒ لا خطر تسريب ولا حاجة لسياسة `allowBackup` الآن؛
   ستُعالج عند S3 (نسخ احتياطي أندروید قد ينقل الجلسة بين أجهزة).
6. **PKCE verifier** ما زال يستخدم مخزن Supabase الافتراضي (`SharedPreferences`) لأن OAuth غير مفعّل في S1؛
   يُنقل إلى التخزين الآمن عند تنفيذ ترقية الحساب (S5) — وهو محتوى قصير العمر وغير حساس (يُستهلك مرة).
7. **تحسين CI مقصود**: أُضيف طباعة أسطر `flutter pub get` الأخيرة عند الفشل، لأن سجلات التشغيل غير متاحة
   لنا — بدونه لم يكن ممكنًا تشخيص تعارض §2.

---

## 8) الخطوة التالية (بانتظار موافقتك الصريحة)

S2 كما في `docs/sync_layer_design.md`: `sync_keys` (قائمة بيضاء معتمدة) + `local_state` بنموذج v2
(مجموعات / G-Counter / عناصر بمعرّف ثابت) + استبعاد مفاتيح الدفع + تصدير/مشاركة JSON محلي — **بلا شبكة وبلا جلسات**.

لن أبدأ S2، ولن أنشئ جلسة، ولن ألمس الدفع أو Edge Functions أو سياسات RLS، ولن أدمج إلى `main`
أو أنشئ Release أو أنشر تحديثًا، حتى تصدر موافقتك.
