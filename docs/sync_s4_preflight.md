# S4 — فحص قراءة فقط (Preflight) قبل التنفيذ

**التاريخ:** 2026-11-26 · **المشروع:** `knwtqvzwojywtascbeil` · **الفرع:** `arena/61463075-azkari-app`
**النطاق:** فحص فقط. **لم يُنفَّذ أي DDL/DML**، ولا migration، ولا Edge Function، ولا كتابة/قراءة لبيانات مستخدمين (الجدول فارغ)، ولا تشغيل مزامنة، ولا تعديل كود تطبيق.

---

## 0) ما نُفِّذ فعليًا (قائمة الاستعلامات)

ثلاثة استعلامات قراءة على كتالوجات PostgreSQL + استدعاء `get_auth_config`:

1. `pg_class` / `information_schema.columns` / `pg_constraint` / `pg_indexes` / `pg_policy` / `pg_trigger` / `information_schema.role_table_grants` + `count(*)`.
2. `has_table_privilege` / `has_schema_privilege` لـ`anon` و`authenticated`، `pg_roles`, `pg_class` (كل علاقات `public`)، `pg_proc` (دوال `SECURITY DEFINER`)، `auth.uid()` signature.
3. صلاحيات جداول `_backup_20261129_*`، `pg_default_acl`، أعداد صفوف الجداول.
4. `get_auth_config` لإعادة تأكيد إعدادات المصادقة.

لا `INSERT/UPDATE/DELETE/TRUNCATE/CREATE/ALTER/DROP/GRANT` في أي منها.

---

## 1) جدول `public.azkari_sync` — الواقع الفعلي

**الوجود والمخطط:** موجود، المالك `postgres`، **RLS مُفعَّل** (`relrowsecurity = true`)، `FORCE ROW LEVEL SECURITY = false` (المالك يتجاوزه — غير قابل للوصول من العميل).

| العمود | النوع | Nullable | Default |
| --- | --- | --- | --- |
| `user_id` | **`uuid`** | NO | — |
| `payload` | `jsonb` | NO | — |
| `updated_at` | `timestamptz` | YES | `now()` |

**القيود والفهارس:** `azkari_sync_pkey = PRIMARY KEY (user_id)` · الفهرس الوحيد: `UNIQUE btree (user_id)` · **لا FOREIGN KEY** على `auth.users` · **لا CHECK** على حجم `payload` · **لا triggers** (أي أن `updated_at` لا يُحدَّث تلقائيًا؛ يُرسله العميل).

**السياسات (كلها PERMISSIVE، والدور الوحيد: `authenticated` = oid 16481):**

| الاسم | الأمر | USING | WITH CHECK |
| --- | --- | --- | --- |
| `sync own row select` | SELECT | `auth.uid() = user_id` | — |
| `sync own row insert` | INSERT | — | `auth.uid() = user_id` |
| `sync own row update` | UPDATE | `auth.uid() = user_id` | `auth.uid() = user_id` |

**لا سياسة DELETE** (ولا `ALL`) · لا سياسة لأي دور آخر.

**الصلاحيات الفعلية:**

| الدور | schema USAGE | SELECT | INSERT | UPDATE | DELETE | TRUNCATE |
| --- | --- | --- | --- | --- | --- | --- |
| `authenticated` | ✅ | ✅ | ✅ | ✅ | ❌ | ❌ |
| `anon` | ✅ | ❌ | ❌ | ❌ | ❌ | ❌ |

**عزل المستخدمين:** مضمون بثلاث طبقات — (أ) `anon` بلا أي صلاحية على الجدول أصلًا؛ (ب) سياسات `authenticated` تقارن `auth.uid() = user_id` في القراءة والكتابة؛ (ج) `WITH CHECK` على INSERT/UPDATE يمنع كتابة صف بـ`user_id` آخر أو نقل صف إلى مستخدم آخر. لا توجد دالة `SECURITY DEFINER` في `public` إطلاقًا ⇒ **لا مسار لتجاوز RLS**.

**دقة النوع:** `auth.uid()` تُرجِع **`uuid`** ⇒ المقارنة `auth.uid() = user_id` بلا cast ولا غموض، و`user_id` يقبل `auth.users.id` مباشرةً.

**صفوف:** `count(*) = 0` (الجدول فارغ — لا بيانات مستخدمين على السحابة).

**جداول `public` الأخرى:** 5 جداول حيّة (`user_subscriptions`, `bybit_verified_transfers`, `pro_promo_codes`, `developer_contributions`, `azkari_sync`) + 6 نسخ `_backup_20261129_*`. النسخ الاحتياطية **RLS معطّل** عليها، لكن `anon` و`authenticated` **بلا أي صلاحية** عليها (`has_table_privilege = false` للجميع) ⇒ غير قابلة للوصول عبر PostgREST (تحقّقت صراحةً). أعدادها: promo 13، schema 78، والباقي 0.

**الصلاحيات الافتراضية للجداول المستقبلية (`pg_default_acl`, المالك `postgres`, schema `public`):** `anon`/`authenticated` يحصلان على `Dxtm` فقط (TRUNCATE/REFERENCES/TRIGGER) **بلا** `arwd` ⇒ أي جدول جديد يبدأ بلا وصول من العميل. جيد.

## 2) إعدادات المصادقة (أُعيد التحقق، لم تُفترض)

`external_anonymous_users_enabled = true` ✅ · `jwt_exp = 3600` · `refresh_token_rotation_enabled = true` · `rate_limit_anonymous_users = 30` · `rate_limit_token_refresh = 150` · `security_manual_linking_enabled = false` · `sessions_inactivity_timeout = 0` · لا SMTP.
⇒ **مطابق لافتراضات S3/خطة S4، ولا حاجة لأي تغيير إعداد.**

## 3) مسار الجلسة (S3) — هل ستستخدم المزامنة الجلسة نفسها؟

| الدليل | النتيجة |
| --- | --- |
| `Supabase.initialize` الحقيقي | **واحد فقط**: `lib/services/supabase_bootstrap.dart:161` بـ`localStorage: SecureSessionStore.shared`، `persistSession: true`، `autoRefreshToken: true` (بقية المواضع الست تعليقات توثيقية) |
| مسار الهوية الوحيد | `SupabaseAuthPort.manager.ensureIdentity()` — يُنادى من `supabase_bootstrap.dart:142` فقط |
| عميل S4 | `Supabase.instance.client` هو **نفس** العميل الذي يملك الجلسة المستعادة، ويُرفق `access_token` تلقائيًا ويجدّده (`autoRefreshToken`) |
| بوّابة الحالة | `AuthIdentityResult.status` / `hasAccessToken` تسمح بخطوة «جلسة؟ لا ⇒ needsAuth» بلا شبكة ولا لمس بيانات |
| تجاوز التخزين | لا يوجد: لا `SharedPreferences` في طبقة المصادقة، ولا `FlutterSecureStorage` آخر، ولا قراءة توكن من مكان غير `SecureSessionStore` |

**شرط إلزامي للتنفيذ (قرار معتمد):** `sync_remote.dart` يجب أن يُبنى على `Supabase.instance.client` (أو يمرّر `Authorization: Bearer ${session.accessToken}` صراحةً)، وأن يقرأ `uid` من `client.auth.currentUser!.id` — **لا** من `prefs`. ويُمنع استخدام `CloudSyncService.jsonAuthHeaders` (مفتاح anon فقط).

## 4) الفرق الحقيقي عن الخطة (نقطة حرجة)

**الكود القديم `CloudSyncService.pushToCloud/pullFromCloud`** (يُنادى من `lib/main.dart:4617` و`:4628`):

```dart
final accountId = prefs.getString('fbUserId') ?? prefs.getString('userName') ?? 'azkari_local_user';
... headers: {...jsonAuthHeaders}   // apikey = anon فقط، بلا Bearer للمستخدم
... 'user_id': accountId
```

أي أن المسار القديم يرسل **معرّفًا محليًا ليس `auth.uid()`** و**بلا توكن مستخدم**. مقابل الحالة الفعلية للجدول:
- `anon` بلا صلاحية ⇒ 401/403 من البوابة.
- `user_id` نوعه `uuid` ⇒ قيمة مثل `azkari_local_user` تُرفض بـ400 (invalid input syntax for type uuid).
⇒ **زرّا «رفع/استعادة من السحابة» لا يعملان اليوم ولا يمكن أن يعملا**، ولا يوجد أي خطر تسريب (مرفوضان قبل التنفيذ). الخطة تغطي إعادة توصيلهما عبر المحرك (§4.4) — وهذا **شرط** لا تحسين.

## 5) مطابقة افتراضات الخطة بالواقع

| افتراض الخطة | الواقع | الحكم |
| --- | --- | --- |
| جدول `azkari_sync` موجود: `user_id` PK + `payload jsonb not null` + `updated_at` | مطابق | ✅ |
| نوع `user_id` «نص/UUID يقبل `auth.users.id`» | **`uuid`** (لا نص) | ⚠️ فرق نصّي — مقبول وظيفيًا، ويجب تحديث الخطة وقصر الكتابة على `auth.uid()` |
| RLS: `authenticated` SELECT/INSERT/UPDATE للصف نفسه | مطابق حرفيًا (3 سياسات، permissive) | ✅ |
| لا DELETE، ولا وصول لـ`anon` | مطابق (لا grant، لا policy) | ✅ |
| «لا تغيير في RLS/Migrations» | مطلوب: لا شيء ناقص | ✅ |
| `updated_at` كمرجع تزامن | لا trigger؛ يرسله العميل ⇒ عرضة لانحراف ساعات | ⚠️ لا تُبنَ القرارات على الطوابع الزمنية |
| مفتاح المساهمة لكل جهاز | `deviceKey` محلي غير مربوط بـ`uid` | ⚠️ يُستحسن `"$uid:$deviceKey"` |

## 6) المخاطر ونقاط القرار

1. **هوية مجهولة لكل جهاز:** لا ربط حسابات (`manual_linking=false`) ⇒ «المزامنة» بين جهازين لن تتبادل البيانات إلا بعد ترقية الحساب (S5). مقبول؟
2. **آخر كاتب يفوز على مستوى الصف:** لا دمج على الخادم؛ تعافي الزيادة المفقودة يعتمد على `max` لكل جهاز في الدورة التالية (كما في الخطة). مقبول؟
3. **حجم `payload`:** لا CHECK على الحجم؛ الحدود العملية من البوابة/PostgREST غير مؤكدة. يُستحسن سقف حجم + رفض واضح في S4 (اختبار).
4. **لا DELETE للمستخدم:** لا يمكن للمستخدم حذف صفه بنفسه. مقبول (لا ميزة حذف مخططة)؟
5. **ازدواج `deviceKey`** بعد استعادة يدوية لنسخة قديمة (Android Backup مغلق الآن، لكن نسخ JSON اليدوي قائم) ⇒ يُغلق بربط المفتاح بـ`uid`.
6. **`updated_at` غير موثوق** بين الأجهزة ⇒ عدم استخدامه للحسم.
7. **`FORCE ROW LEVEL SECURITY = false`:** `postgres`/`service_role` يتجاوزان RLS — لا يستخدمهما التطبيق (المفتاح العام فقط) ⇒ لا خطر عملي.

## 7) التوصية

**نعم — يمكن الانتقال إلى تنفيذ S4** بلا أي تغيير في قاعدة البيانات أو السياسات أو الإعدادات.

**شروط إلزامية قبل كتابة الكود:**
1. `SyncRemote` عبر `Supabase.instance.client` مع `ensureIdentity()` كبوّابة (بلا جلسة ⇒ `needsAuth`، بلا شبكة).
2. `user_id` من `client.auth.currentUser!.id` (UUID) حصرًا — لا `fbUserId` ولا أي مفتاح محلي.
3. إعادة توصيل زرّي الرفع/الاستعادة القديمين عبر المحرك وحذف مسار anon-key (وإلا 400/401 دائمًا).
4. عدم استخدام `CloudSyncService.jsonAuthHeaders` في أي مسار مزامنة جديد.

**مُستحسن (غير حاجز):** ربط `deviceKey` بـ`uid` · سقف لحجم `payload` · عدم استخدام `updated_at` للحسم · تحديث نص الخطة ليقول `uuid` بدل نص.
