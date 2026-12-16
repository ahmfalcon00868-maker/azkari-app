# تقرير فحص Supabase الفعلي — مشروع أذكاري

**المشروع المفحوص:** `knwtqvzwojywtascbeil` (الاسم: `azkari`) — نفس المشروع المستخدم في
التطبيق (`cloud_sync_service.dart:17`)، ولم أُنشئ أي مشروع آخر ولا غيّرت أي إعداد.
**الحالة:** `ACTIVE_HEALTHY`، المنطقة `eu-west-1`، PostgreSQL **17.12**.
**نوع الفحص:** قراءة فقط (SELECT / معلومات نظام / قراءة كود الدوال). **لم أُعدّل أي شيء.**

---

## 1) خلاصة تنفيذية — المفاجأة الكبرى

> **المزامنة السحابية لا تعمل من الأصل، ولا يمكن أن تعمل بحالتها الحالية.**
> أدوار `anon` و`authenticated` **لا تملك أي صلاحية SELECT/INSERT/UPDATE/DELETE** على أي جدول
> في `public` (تحقّقت بـ `has_table_privilege`). وكل جداول المستخدمين **فارغة تمامًا**:

| الجدول | عدد الصفوف |
| --- | --- |
| `azkari_sync` (نسخ المستخدمين) | **0** |
| `user_subscriptions` (الاشتراكات) | **0** |
| `bybit_verified_transfers` | **0** |
| `developer_contributions` | **0** |
| `pro_promo_codes` | **13** (بيانات يجب الحفاظ عليها) |
| `auth.users` | **0** (لا حساب واحد) |

وهذا يعني أمرين مهمّين:
1. **لا توجد بيانات مستخدمين معرّضة للخطر الآن** — مشكلة «الصف المشترك `azkari_local_user`»
   موجودة في الكود لكنها **لم تُنتج ضررًا فعليًا** لأن كل طلبات REST تُرفض قبلها.
2. **الترحيل إلى نظام آمن بلا مخاطر تقريبًا**: لا صفوف ننقلها، ولا تعارضات، ولا حاجة لحذف
   أو إعادة إنشاء أي جدول.

---

## 2) الوضع الحالي لقاعدة البيانات

- **5 جداول في `public`**، كلها بأحجام صغيرة (16–32 ك.ب) وبلا فهارس غير مفاتيحها الأساسية.
- **لا Triggers، ولا Functions مُعرّفة من المستخدم** في `public` (صفر).
- **لا Storage Buckets** (صفر).
- **سجل Migrations فارغ تمامًا** (`list_migrations` → `[]`) ⇒ كل التغييرات تمت يدويًا من
  محرّر SQL، ولا يوجد تاريخ قابل للتتبع أو رجوع مُسجَّل. هذا بحد ذاته خطر تشغيلي.
- المفاتيح: `anon` و`service_role` (legacy JWT) + `publishable` (`sb_publishable_…` وهو
  المستخدم في التطبيق) + `secret` (`sb_secret_…` **غير موجود في التطبيق، وهذا صحيح**).

### بنية الجداول

| الجدول | الحقول | القيود | ملاحظات |
| --- | --- | --- | --- |
| `azkari_sync` | `user_id text PK`، `payload jsonb NOT NULL`، `updated_at timestamptz default now()` | PK(user_id) | لا عمود `schema_version`، `updated_at` لا يُحدَّث تلقائيًا (لا trigger) |
| `user_subscriptions` | `fb_user_id text PK`، `plan_label`، `expires_at`، `device_ids text[]`، `contributor_badge`، `trial_used`، `loyalty_days_count`، `last_loyalty_date`، `updated_at` | PK(fb_user_id) | مفتاح الهوية = **معرّف فيسبوك نصي**، بلا ربط بـ `auth.users` |
| `pro_promo_codes` | `code PK`، `discount_percent`، `free_days`، `max_uses`، `used_count`، `active`، `expires_at`، `created_at` | PK(code) | لا شيء يمنع `used_count > max_uses` (التزامن) |
| `bybit_verified_transfers` | `tx_id PK`، `plan`، `amount numeric`، `coin`، `user_id text`، `created_at` | PK(tx_id) | `user_id` نصّي حر من العميل |
| `developer_contributions` | `id bigint IDENTITY ALWAYS PK`، `country`، `method`، `amount`، `currency`، `reference`، `message`، `created_at` | PK(id) | نموذج مساهمات؛ لا قراءة للعميل |

---

## 3) سياسات RLS — كما هي فعليًا

| الجدول | RLS | السياسة | الأدوار | الأمر | USING / WITH CHECK |
| --- | --- | --- | --- | --- | --- |
| `azkari_sync` | مفعّل | `Allow app sync` | `{public}` | **ALL** | `true` / `true` |
| `user_subscriptions` | مفعّل | `Client read only subscriptions` | `{public}` | SELECT | `true` |
| `pro_promo_codes` | مفعّل | `Allow promo read and increment` | `{public}` | **ALL** | `true` / `true` |
| `bybit_verified_transfers` | مفعّل | `Service role manages bybit transfers` | `{public}` | SELECT | `true` |
| `developer_contributions` | مفعّل | `Allow insert contribution message` | `{public}` | INSERT | — / `true` |

**التفسير الحقيقي (مهم):**
- هذه السياسات **بلا معنى أمني**: كلها `PERMISSIVE` ومُوجّهة إلى `public` بـ `true`، أي
  «اسمعح للجميع بكل شيء» — لا يوجد أي ربط بـ `auth.uid()`.
- لكنها **غير قابلة للاستغلال** لأن الطبقة الأهم (صلاحيات الجدول) **مسحوبة**:

```
anon.azkari_sync        : SELECT=false INSERT=false UPDATE=false DELETE=false TRUNCATE=true
authenticated.azkari_sync: SELECT=false … (نفس الشيء لكل الجداول الخمسة)
```

⇒ أي طلب PostgREST من التطبيق يُرفض بـ `42501 permission denied for table …`.
**النتيجة العملية: زر «رفع النسخة للسحابة» و«استعادة من السحابة» و«تفعيل كود خصم» و«إرسال
مساهمة» كلها تفشل دائمًا**، وتظهر للمستخدم رسالة خطأ عامة.

### مخاطر أمنية مؤكدة (بغضّ النظر عن عمل المزامنة)

| # | الخطر | التفصيل | الخطورة |
| --- | --- | --- | --- |
| A | `TRUNCATE` ممنوح لـ `anon` | غير مستغل عبر PostgREST، لكنه سطح خطر غير مبرَّر (TRUNCATE لا يخضع لـ RLS) | متوسطة |
| B | لو أُعيدت الصلاحيات بلا إصلاح السياسات | سيصبح `azkari_sync` **قابلًا للقراءة والتعديل والحذف لكل من يملك المفتاح العام** — وهذه هي القنبلة المؤجَّلة في نظامك الحالي | **حرجة (كامنة)** |
| C | `user_subscriptions` مقروء للجميع | لو مُنحت الصلاحية، تُكشف اشتراكات كل المستخدمين + `device_ids` | **حرجة (كامنة)** |
| D | `verify-bybit` مفتوح بلا JWT | `verify_jwt: false` | عالية |
| E | `pro_promo_codes` قابل للتعديل من العميل (سياسة ALL) | لو مُنحت الصلاحية: تصفير `used_count` أو إضافة أكواد | عالية (كامنة) |

---

## 4) إعدادات Auth (الفعلي)

| الإعداد | القيمة | الأثر |
| --- | --- | --- |
| **Anonymous Sign-In** | **معطّل** (`external_anonymous_users_enabled: false`) | لا يمكن حاليًا إنشاء هوية مجهولة؛ ولن تعمل `auth.uid()` لأي مستخدم |
| Email | مفعّل، و**تأكيد البريد مطلوب** (`mailer_autoconfirm: false`) | تسجيل بالبريد يتطلب رسالة تأكيد |
| SMTP مخصّص | **غير مُعد** (`smtp_host: null`) | الإرسال عبر خادم Supabase الافتراضي بحد صارم (2 رسالة/ساعة) ⇒ غير صالح للإنتاج |
| مزوّدو OAuth (Facebook/Google/Apple…) | **كلهم معطّلون** | فيسبوك في التطبيق **ليس** مصادقة Supabase، بل مجرد جلب `fbUserId` |
| `auth.users` | 0 | لا يوجد أي مستخدم مسجّل |
| JWT expiry | 3600 ثانية، تدوير refresh مفعّل | سليم |
| حد المعدل للمجهول | 30/ساعة (لو فُعّل) | يجب أخذه في الحساب لاحقًا |
| Captcha / كلمة مرور | معطّل / الحد 6 أحرف | مقبول لمشروع صغير |

**الخلاصة:** نظام المصادقة موجود لكنه **غير مستخدم إطلاقًا**، والهوية الحالية للمستخدم هي
`fbUserId` أو اسم حر أو الثابت `azkari_local_user`.

---

## 5) Edge Functions

| الوظيفة | الإصدار | JWT | الحالة | تستخدم service role؟ |
| --- | --- | --- | --- | --- |
| `verify-bybit` | 3 | **false** (عامّة) | ACTIVE | نعم (سريه على السيرفر) |

**كيف تعمل:** تستقبل `{tx_id, plan, expected_amount, user_id}` من العميل، تتحقّق من إيداع
Bybit الداخلي عبر API (المفتاح موجود في Secrets ✓)، تتأكد أن `tx_id` لم يُستخدم، تُسجّل الصف
في `bybit_verified_transfers`، وتُرجع `{success, verified_amount, days}`.

**ثغرات مؤكدة في الوظيفة:**

1. 🔴 **`expected_amount` و`plan` يأتيان من العميل**: `minAmount = expected_amount ?? (plan==='yearly'?16.7:…)`.
   فأي عميل يستطيع إرسال `plan: 'yearly'` مع `expected_amount: 0.1` ⇒ إيداع بـ 0.1 USDT
   يُرجع `days: 365`. **تجاوز دفع فعلي.**
2. 🔴 **منح الاشتراك يحدث في التطبيق** (`AzkariProManager.unlockPro` يكتب `is_azkari_pro`
   محليًا) ⇒ لا يوجد تحقق خادمي لنتيجة الدفع.
3. 🟠 `user_id` من العميل بلا ربط بهوية ⇒ إسناد الاشتراك لأي شخص.
4. 🟠 لا حدّ لمعدل الطلبات ⇒ إمكانية استنزاف حصة Bybit API.
5. 🟡 `verify_jwt: false` يعني أن أي شخص على الإنترنت يمكنه استدعاؤها.

**ما سيبقى كما هو في خطتي:** نفس الوظيفة، نفس الاسم، نفس منطق التحقق من Bybit، نفس السرّية
(`BYBIT_API_KEY`/`BYBIT_API_SECRET` موجودة). التغيير سيكون في **مصدر السعر/الخطة** و**كتابة
الاشتراك على السيرفر** فقط.

---

## 6) مشكلة المزامنة الحالية ومصدرها (ثلاث طبقات)

1. **الطبقة القاتلة (الأساس):** سحب صلاحيات DML من `anon`/`authenticated` ⇒ كل طلب يفشل.
   （على الأرجح أُجري هذا «تشديدًا» سابقًا دون إعادة منح الأدوار الصحيحة.)
2. **طبقة الهوية:** `accountId = fbUserId ?? userName ?? 'azkari_local_user'`
   (`main.dart:4583`) ⇒ بلا مصادقة، وبلا تمييز حقيقي للأجهزة.
3. **طبقة المنطق:** `pullFromCloud` يكتب فوق المحلي بلا مقارنة `updated_at`، و`updated_at`
   في القاعدة لا يُحدَّث تلقائيًا (لا trigger) ⇒ لا يمكن بناء دمج تعارضات صحيح عليه.

---

## 7) التغييرات المطلوبة بالتحديد (خطة SQL — **لم تُنفَّذ**)

> كل ما يلي مقترح للمراجعة. لا صفوف مستخدمين ⇒ أي تغيير على البنية اليوم آمن. الثابت الوحيد
> الذي يجب حمايته: **13 صفًا في `pro_promo_codes`**.

### المرحلة 0 — نسخة احتياطية غير مدمِّرة (قبل أي شيء)
```sql
create table if not exists public._backup_promo_20261129 as select * from public.pro_promo_codes;
create table if not exists public._backup_subs_20261129  as select * from public.user_subscriptions;
create table if not exists public._backup_sync_20261129  as select * from public.azkari_sync;
```
الرجوع: `drop table public._backup_…` (لا يمسّ الجداول الأصلية).

### المرحلة 1 — تفعيل الهوية المجهولة (يتطلب موافقتك)
- تشغيل **Anonymous Sign-In** من إعدادات Auth (متاح عبر الـ API: `update_auth_config`).
- في التطبيق: `supabase_flutter` → `signInAnonymously()` عند أول تشغيل، وحفظ الجلسة.
- لا حاجة لـ SMTP (المجهول لا يحتاج بريدًا) ⇒ يتجاوز مشكلة SMTP تمامًا.
- لاحقًا: ربط الحساب المجهول ببريد/Google للاستعادة على جهاز آخر (`linkIdentity`).

### المرحلة 2 — الصلاحيات + RLS بملكية الصف
```sql
-- 2.1 سحب الممنوح (بما فيه TRUNCATE غير المبرَّر)
revoke all on public.azkari_sync, public.user_subscriptions, public.pro_promo_codes,
              public.bybit_verified_transfers, public.developer_contributions
  from anon, authenticated;

-- 2.2 الحد الأدنى
grant select, insert, update on public.azkari_sync to authenticated;   -- لا DELETE
grant insert on public.developer_contributions to anon, authenticated; -- نموذج فقط
-- user_subscriptions / bybit_verified_transfers / pro_promo_codes: بلا صلاحية مباشرة
-- (الوصول عبر RPC آمن أو service_role)

-- 2.3 سياسات ملكية الصف
drop policy if exists "Allow app sync" on public.azkari_sync;
create policy "own row select" on public.azkari_sync for select to authenticated
  using (auth.uid()::text = user_id);
create policy "own row insert" on public.azkari_sync for insert to authenticated
  with check (auth.uid()::text = user_id);
create policy "own row update" on public.azkari_sync for update to authenticated
  using (auth.uid()::text = user_id) with check (auth.uid()::text = user_id);
```
> الإبقاء على `user_id` نصيًا ومقارنته بـ `auth.uid()::text` هو الخيار **الأقل تدخّلًا**؛
> تحويله إلى `uuid` أنظف لكنه تغيير نوع (آمن اليوم لأن الجدول فارغ). أفضّل النصي أولًا،
> والتحويل في دفعة لاحقة إن أردت.

### المرحلة 3 — إغلاق مسارات الاشتراكات والأكواد
```sql
-- قراءة اشتراك المستخدم نفسه فقط عبر دالة آمنة
create or replace function public.my_subscription()
returns table(plan_label text, expires_at timestamptz, contributor_badge boolean, trial_used boolean)
language sql security definer set search_path = public as $$
  select s.plan_label, s.expires_at, s.contributor_badge, s.trial_used
  from public.user_subscriptions s where s.fb_user_id = auth.uid()::text;
$$;
revoke all on function public.my_subscription() from public, anon;
grant execute on function public.my_subscription() to authenticated;

-- استبدال أكواد الخصم: دالة ذرّية واحدة بدل صلاحية ALL على الجدول
create or replace function public.redeem_promo(p_code text)
returns table(free_days int, discount_percent int)
language plpgsql security definer set search_path = public as $$
declare r public.pro_promo_codes;
begin
  update public.pro_promo_codes c
     set used_count = c.used_count + 1
   where c.code = p_code and c.active = true
     and c.used_count < c.max_uses
     and (c.expires_at is null or c.expires_at > now())
  returning * into r;
  if r.code is null then raise exception 'invalid_or_exhausted_code'; end if;
  return query select r.free_days, r.discount_percent;
end $$;
revoke all on function public.redeem_promo(text) from public, anon;
grant execute on function public.redeem_promo(text) to authenticated;

-- وسحب سياسة ALL على الأكواد
drop policy if exists "Allow promo read and increment" on public.pro_promo_codes;
```

### المرحلة 4 — إصلاح `verify-bybit` (نفس الوظيفة، بلا حذف)
- جدول أسعار ثابت **على السيرفر**: `monthly=1.99`، `yearly=16.7`، `contribution≥1` (ويمكن
  تحويله لجدول `pro_prices` لاحقًا).
- **تجاهل** `expected_amount` و`plan` القادمين من العميل (أو التحقق منهما مقابل الجدول ورفض
  أي تعارض بـ 400).
- بعد التحقق: الكتابة في `user_subscriptions` بـ `service_role` (تمديد `expires_at`) +
  إرجاع النتيجة. لا يعتمد التفعيل على التطبيق.
- `verify_jwt: true` بعد تفعيل الهوية المجهولة (والتحقق من `sub` مقابل `user_id`).
- حدّ معدل بسيط (مثلاً صف في `bybit_verified_transfers` كافٍ؛ ويمكن إضافة عدّاد لكل IP).
- **لا حذف** للوظيفة ولا تغيير لاسمها ولا لِـ secrets الخاصة بها.

### المرحلة 5 — التطبيق (Flutter)
- إضافة `supabase_flutter` وإزالة استخدام `kSupabaseAnonKey` اليدوي (نفس المفتاح العام، لكن
  إدارة الجلسة تصبح صحيحة).
- `push`: `upsert on user_id=auth.uid()` مع `updated_at = now()` من السيرفر.
- `pull`: قراءة `updated_at`؛ **لا كتابة على المحلي إذا كان المحلي أحدث**؛ ويُحفظ نسخة قبل أي
  استبدال (نسخة `pre_restore_backup` في `prefs`).
- طابور فشل: كل عملية دفع تفشل تُحفظ محليًا وتُعاد عند توفر الشبكة (لا فقدان بيانات).
- إبقاء المسار القديم (`azkari_local_user`) **مقروءًا فقط** ثم إزالته بعد إصدارين.

### المرحلة 6 — الحوكمة
- كل تغيير مستقبلي عبر `create_migration` (السجل فارغ الآن، وهذا سبب الفوضى الحالية).
- مراجعة دورية: `has_table_privilege` + `pg_policies`.

---

## 8) هل توجد مخاطر على البيانات الحالية؟

| البند | التقييم |
| --- | --- |
| بيانات مستخدمين (`azkari_sync`, `user_subscriptions`, `bybit_verified_transfers`) | **صفر صفوف** ⇒ لا خطر فقدان |
| `pro_promo_codes` (13 صفًا) | **الخطر الوحيد الحقيقي** ⇒ نسخة احتياطية في المرحلة 0، ولا تعديل على الجدول نفسه |
| `developer_contributions` | صفر صفوف |
| `auth.users` | صفر ⇒ تفعيل المجهول لا يتعارض مع أي حساب |
| مسار الدفع | **حسّاس**: تعديل `verify-bybit` قد يوقف الدفع إن أخطأنا ⇒ يُنفّذ منفردًا، بعد اختبار بمبلغ صغير، مع نسخة من الكود الحالي (v3) محفوظة قبل التحديث |
| التطبيق الحالي | لن ينكسر: كل طلباته تفشل أصلًا اليوم، وسيستمر الفشل حتى يصدر إصدار يدعم المصادقة |

---

## 9) خطة تنفيذ آمنة مع الرجوع

| الخطوة | ما يُنفَّذ | الرجوع (Rollback) |
| --- | --- | --- |
| 1 | نسخ احتياطية (`_backup_*_20261129`) + حفظ كود `verify-bybit` v3 | حذف جداول النسخ |
| 2 | تفعيل Anonymous Sign-In | إعادة تعطيله بإعداد واحد |
| 3 | سحب/منح الصلاحيات + سياسات RLS الجديدة | `revoke/grant` معاكسة (محفوظة كنصّ) |
| 4 | دوال `my_subscription` و`redeem_promo` + سحب سياسة الأكواد | `drop function` + إعادة السياسة القديمة |
| 5 | إصلاح `verify-bybit` (سعر من السيرفر + كتابة الاشتراك) | إعادة نشر الإصدار 3 (الكود محفوظ) |
| 6 | إصدار تطبيق يدعم `supabase_flutter` + مزامنة آمنة | التطبيق يعود للمسار المحلي فقط (المزامنة تبقى معطّلة كما هي اليوم) |

**التحقق بعد كل خطوة:** استعلام `pg_policies` + `has_table_privilege`، ومحاولة قراءة صف
مستخدم آخر يجب أن تُرجع 0 صفوف.

---

## 10) موافقات مطلوبة منك قبل التنفيذ

1. **تفعيل Anonymous Sign-In** على المشروع الحالي؟ (بديله: تسجيل بالبريد — يحتاج SMTP، أو
   رمز جهاز محلي بلا هوية حقيقية).
2. **إضافة `supabase_flutter`** إلى التطبيق وإزالة الاتصال اليدوي بـ REST؟
3. **إصلاح `verify-bybit` الآن** أم بعد المزامنة؟ (أنصح بفصله في دفعة مستقلة لأنه يمسّ المال).
4. **`user_id` نصّي** (أقل تدخلًا) أم تحويله إلى `uuid` (أنظف، والجدول فارغ)؟
5. **`pro_promo_codes`**: نقله إلى `redeem_promo()` (يمنع التلاعب) — موافق؟
6. هل أُنشئ نسخة احتياطية من الجداول الخمسة الآن كخطوة أولى (غير مدمِّرة)؟

بعد موافقتك سأبدأ بالمرحلة 0+1 فقط، وأقدّم دليلًا (`pg_policies` + `has_table_privilege` +
اختبار عزل بين مستخدمين) قبل الانتقال لأي مرحلة تالية.
