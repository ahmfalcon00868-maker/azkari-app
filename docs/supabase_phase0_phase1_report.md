# تقرير تنفيذ المرحلة 0 و1 — مشروع Supabase الحقيقي

**المشروع:** `knwtqvzwojywtascbeil` (azkari) — **نفس المشروع، لم يُنشأ غيره ولم تُغيَّر بيانات الاتصال.**
**التاريخ:** 2026-11-29 · **قاعدة البيانات:** PostgreSQL 17.12 · **المنطقة:** eu-west-1
**النطاق المنفَّذ:** المرحلة 0 (نسخة احتياطية + اختبار استرجاع) والمرحلة 1 (جانب قاعدة البيانات فقط).
**حدود مُعلنة:** لم أُعدّل Edge Function، ولم أمسّ `pro_promo_codes` أو بيانات الدفع، ولم أمنح
صلاحيات لـ `anon`، ولم أُنشئ أي مستخدم.

---

## 0) ملخّص الحالة في سطور

| البند | النتيجة |
| --- | --- |
| نسخة احتياطية غير مدمِّرة (بيانات + بنية + سياسات + صلاحيات + Auth + Edge) | ✅ منفّذة |
| اختبار استرجاع فعلي (Restore Drill) | ✅ ناجح — البصمة متطابقة |
| `azkari_sync.user_id` → `uuid` مطابق لـ `auth.uid()` | ✅ منفّذ (الجدول كان 0 صفوف) |
| RLS بملكية الصف على `azkari_sync` | ✅ 3 سياسات `auth.uid() = user_id` |
| صلاحيات `authenticated` | ✅ `SELECT, INSERT, UPDATE` فقط (بلا DELETE/TRUNCATE) |
| صلاحيات `anon` على `azkari_sync` | ✅ **صفر** (لا قراءة ولا كتابة) |
| عزل القراءة/الكتابة بين مستخدمين | ✅ مُثبت بالاختبار (أدناه) |
| **تفعيل Anonymous Sign-In** | ⛔ **لم يُنفَّذ — الأداة المتصلة لا توفّر المفتاح** (تفصيل §3) |
| بيانات الأكواد (13) ونظام الدفع | ✅ **بلا أي تغيير** (بصمة متطابقة + الوظيفة v3 كما هي) |

---

## 1) النسخة الاحتياطية (المرحلة 0)

### داخل قاعدة البيانات

| الجدول | المحتوى | الصفوف |
| --- | --- | --- |
| `_backup_20261129_azkari_sync` | نسخة بيانات | 0 |
| `_backup_20261129_user_subscriptions` | نسخة بيانات | 0 |
| `_backup_20261129_pro_promo_codes` | **أكواد PRO** | **13** |
| `_backup_20261129_bybit_verified_transfers` | نسخة بيانات | 0 |
| `_backup_20261129_developer_contributions` | نسخة بيانات | 0 |
| `_backup_20261129_schema` | DDL + سياسات + صلاحيات + Auth + بيانات Edge | **78 صفًا** |

نُفِّذت عبر `create_migration` باسم `phase0_backup_20261129` ثم `phase0_backup_add_table_ddl`
(مسجّلة في سجل المشروع، لا تعديلات يدوية غير موثقة).

تفصيل محتوى `_backup_20261129_schema`: `table`=5، `column`=34، `constraint`=5، `index`=5،
`policy`=5، `grant`=20، `note`=1، `auth_config`=1، `auth_users`=1، `edge_function`=1.

### داخل المستودع

- `docs/backup/phase0_restore_20261129.sql` — سكربت استرجاع كامل (يعيد الحالة الأصلية).
- `docs/backup/verify-bybit-v3.recovered.ts` — نسخة مرجعية من كود الوظيفة **بلا أسرار**.
- `docs/backup/README.md` — الدليل والتحقّق.

### دليل صلاحية النسخة (Restore Drill)

أُنشئ مخطط مؤقت `restore_drill`، وأُعيد بناء الجدول **من DDL المحفوظ وحده**، ونُقلت البيانات
من جدول النسخة، ثم قورنت البصمة:

| المجموعة | الصفوف | البصمة المعيارية |
| --- | --- | --- |
| `original` (الجدول الحقيقي) | 13 | `7a3b37cbcc6643247a1aacd93b0d53ad` |
| `backup_table` | 13 | `7a3b37cbcc6643247a1aacd93b0d53ad` |
| `restored` (من DDL + بيانات) | 13 | `7a3b37cbcc6643247a1aacd93b0d53ad` |

ثم `drop schema restore_drill cascade` ⇒ لا بقايا للاختبار.
(ملاحظة منهجية: المقارنة بـ `t::text` تعطي بصمة مختلفة لأن ترتيب الأعمدة يختلف؛ لذلك
استُخدمت بصمة على أعمدة صريحة بترتيب ثابت.)

---

## 2) المرحلة 1 — ما نُفِّذ في قاعدة البيانات

`create_migration` باسم **`phase1_sync_own_row_rls`** (موثّقة في سجل المشروع):

```sql
alter table public.azkari_sync alter column user_id type uuid using user_id::uuid;
drop policy if exists "Allow app sync" on public.azkari_sync;
create policy "sync own row select" on public.azkari_sync for select to authenticated
  using (auth.uid() = user_id);
create policy "sync own row insert" on public.azkari_sync for insert to authenticated
  with check (auth.uid() = user_id);
create policy "sync own row update" on public.azkari_sync for update to authenticated
  using (auth.uid() = user_id) with check (auth.uid() = user_id);
revoke all on public.azkari_sync from anon, authenticated;
grant select, insert, update on public.azkari_sync to authenticated;
```

**لماذا هذا آمن اليوم:** `azkari_sync` كان **0 صفوف**، و`anon` بلا أي صلاحية (لم تُفتح أي
كتابة للعامة)، و`authenticated` لا يحصل على شيء إلا بجلسة Auth حقيقية — وهي غير ممكنة حاليًا
لأن المجهول معطّل. أي أن الوضع الحالي = **مغلق تمامًا** كما كان، لكن البنية جاهزة للهوية.

---

## 3) Anonymous Sign-In — الحالة الحقيقية والعائق

### ما حاولت فعله
استدعيت أداة تحديث إعدادات Auth مع `external_anonymous_users_enabled = true`، فرفضت الأداة
الطلب **قبل إرساله إلى Supabase**:

> `The arguments do not match the tool input schema: An unsupported property was sent.
> Allowed properties: disable_signup, external_email_enabled, external_phone_enabled, jwt_exp,
> mailer_autoconfirm, project_ref, security_refresh_token_reuse_interval,
> security_refresh_token_rotation_enabled, site_url, sms_autoconfirm, uri_allow_list.`

⇒ **التحكم في Anonymous Sign-In غير مكشوف في الأداة المتصلة**، والطلب لم يصل إلى المشروع
أصلًا (تحقّق على مستوى المخطط، لا على مستوى الـ API). لذلك **إعدادات Auth لم تتغيّر**، وما زال
`external_anonymous_users_enabled = false`، وعدد المستخدمين 0 (مطابق للقطة الاحتياط).

### المطلوب منك (خطوة واحدة، ~20 ثانية)
Supabase Dashboard → المشروع `azkari` → **Authentication → Sign In / Providers** →
**Anonymous sign-ins** → **Enable** → Save.

أو عبر Management API بمفتاح إداري (خارج التطبيق):
```
PATCH https://api.supabase.com/v1/projects/knwtqvzwojywtascbeil/config/auth
body: { "external_anonymous_users_enabled": true }
```

بعد التفعيل أخبرني، وسأتحقق بـ `get_auth_config` وأتابع اختبار الهويتين الحقيقيتين.

---

## 4) إثبات العزل بين مستخدمين — كيف تم فعلًا

بما أن إنشاء مستخدمين مجهولين يحتاج التفعيل (ومساحة العمل لا تصل إلى `*.supabase.co`
عبر الشبكة)، أثبتُّ سلوك السياسات **بنفس الطريقة التي يعمل بها PostgREST تمامًا**:
تبديل الدور إلى `authenticated` + تمرير `request.jwt.claims` كما يفعل الخادم، ثم تنفيذ
الاستعلامات داخل معاملة تُلغى بـ `rollback`:

```sql
begin;
insert into public.azkari_sync(user_id, payload) values
  ('11111111-1111-4111-8111-111111111111','{"who":"user1"}'),
  ('22222222-2222-4222-8222-222222222222','{"who":"user2"}');
set local role authenticated;
set local request.jwt.claims = '{"sub":"11111111-1111-4111-8111-111111111111","role":"authenticated"}';
select auth.uid(), current_role, (select count(*) from public.azkari_sync) ...;
rollback;
```

### النتائج الفعلية

| الاختبار | النتيجة |
| --- | --- |
| `auth.uid()` كما يراه الخادم | `11111111-1111-4111-8111-111111111111` ✅ |
| الدور الفعلي | `authenticated` ✅ |
| الصفوف المرئية للمستخدم A | **1** (صفّه فقط) ✅ |
| صفوف المستخدم B المرئية لـ A | **0** ✅ |
| محتوى الصف المرئي | `user1` ✅ (ليس بيانات الآخر) |
| `INSERT` باسم المستخدم B من جلسة A | ❌ مرفوض: `42501 new row violates row-level security policy` ✅ |
| `UPDATE` لصف B من جلسة A | **0 صفوف متأثرة**، وبيانات B سليمة ✅ |
| `DELETE` من جلسة A | ❌ مرفوض: `42501 permission denied for table azkari_sync` (لا صلاحية DELETE أصلًا) ✅ |
| صفوف الاختبار بعد كل ذلك | **0** (كل شيء داخل `rollback`) ✅ |

---

## 5) نتائج `pg_policies` و`has_table_privilege`

### سياسات `azkari_sync`

| policyname | cmd | roles | using | with check |
| --- | --- | --- | --- | --- |
| `sync own row select` | SELECT | authenticated | `(auth.uid() = user_id)` | — |
| `sync own row insert` | INSERT | authenticated | — | `(auth.uid() = user_id)` |
| `sync own row update` | UPDATE | authenticated | `(auth.uid() = user_id)` | `(auth.uid() = user_id)` |

السياسة القديمة `Allow app sync` (ALL / using true) **أُزيلت** — نسختها محفوظة في
`_backup_20261129_schema` وفي سكربت الاسترجاع.

### الصلاحيات

| الدور | الصلاحيات على `azkari_sync` |
| --- | --- |
| `anon` | **لا شيء** (لا SELECT/INSERT/UPDATE/DELETE/TRUNCATE) |
| `authenticated` | `SELECT, INSERT, UPDATE` فقط |
| `postgres` / `service_role` | كما كانت (لم تُغيَّر) |

### نوع العمود

| العمود | النوع الآن |
| --- | --- |
| `azkari_sync.user_id` | `uuid` (كان `text`) |

---

## 6) إثبات عدم المساس بالأكواد والدفع

| التحقق | القيمة |
| --- | --- |
| صفوف `pro_promo_codes` | **13** (قبل وبعد) |
| بصمة الأكواد المعيارية | `7a3b37cbcc6643247a1aacd93b0d53ad` (قبل وبعد) |
| مجموع `used_count` | **0** (بلا تغيير) |
| سياسة الأكواد `Allow promo read and increment` | **كما هي** (لم تُمَس) |
| صلاحيات جدول الأكواد | **كما هي** (لم تُمَس) |
| Edge Function `verify-bybit` | الإصدار **3**، `verify_jwt: false`، `ezbr_sha256 = 45f19044…84b2` — **بلا تغيير**، ولم يُنشر إصدار جديد |
| `user_subscriptions` / `bybit_verified_transfers` | 0 صف، سياساتها وصلاحياتها كما هي |

**تنبيه أمني مستمر (لمعالجته مرحلة مستقلة):** مسار الدفع مجمّد أمنيًا كما طلبت — لا يُعتدّ
بأي تفعيل PRO محلي كإثبات اشتراك، ولا يجوز إصدار نسخة تعتمد على المسار الحالي كآمن.

---

## 7) ما لم يُنفَّذ (بالترتيب المقترح القادم)

1. **تفعيل Anonymous Sign-In** — بانتظار خطوتك (§3).
2. **اختبار الهويتين الحقيقيتين + العزل عبر REST** — السكربت جاهز:
   `bash tool/supabase_isolation_check.sh` (ينشئ مستخدمَين مجهولَين، يرفع صفًّا لكل واحد،
   ويتحقق من العزل، ثم يطبع SQL لتنظيف صفوف الاختبار). يمكنك تشغيله من جهازك الآن بعد التفعيل
   وسأراجع النتيجة، أو أُشغّله أنا في جلسة تصل للشبكة.
3. **مقارنة REST الحالي مقابل `supabase_flutter`** — تقرير مقارنة مطلوب قبل القرار (لم أبدأه).
4. `my_subscription()` و`redeem_promo()` وإصلاح `verify-bybit` — مرحلة لاحقة بموافقتك.

---

## 8) كيف تراجع هذا التقرير بنفسك

```sql
-- السياسات
select policyname, cmd, roles, qual, with_check from pg_policies
where schemaname='public' and tablename='azkari_sync';

-- الصلاحيات
select p, has_table_privilege('anon','public.azkari_sync',p)      as anon,
          has_table_privilege('authenticated','public.azkari_sync',p) as auth
from unnest(array['SELECT','INSERT','UPDATE','DELETE','TRUNCATE']) p;

-- الأكواد لم تتغيّر
select count(*),
       md5(string_agg(concat_ws('|', code, discount_percent, free_days, max_uses,
                                used_count, active, expires_at, created_at), '#' order by code))
from public.pro_promo_codes;
-- المتوقع: 13 | 7a3b37cbcc6643247a1aacd93b0d53ad
```

**سجل التغييرات في المشروع (كلها عبر `create_migration`):**
`phase0_backup_20261129` → `phase1_sync_own_row_rls` → `phase0_backup_add_table_ddl`.
