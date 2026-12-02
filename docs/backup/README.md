# نسخة المرحلة 0 — دليل المحتويات والاسترجاع

**التاريخ:** 2026-11-29 · **المشروع:** `knwtqvzwojywtascbeil` (azkari) · **Postgres 17.12**
**الطبيعة:** نسخة **غير مدمِّرة** — لم يُحذف أي جدول أو صف أو دالة.

## أين النسخة؟

### أ) داخل قاعدة البيانات (استرجاع فوري)

| الكائن | المحتوى |
| --- | --- |
| `public._backup_20261129_azkari_sync` | نسخة بيانات `azkari_sync` (0 صف) |
| `public._backup_20261129_user_subscriptions` | نسخة بيانات `user_subscriptions` (0 صف) |
| `public._backup_20261129_pro_promo_codes` | **13 كود PRO** (البصمة `7a3b37cbcc6643247a1aacd93b0d53ad`) |
| `public._backup_20261129_bybit_verified_transfers` | 0 صف |
| `public._backup_20261129_developer_contributions` | 0 صف |
| `public._backup_20261129_schema` | 78 صفًا: تعريفات الجداول والأعمدة والقيود والفهارس وسياسات RLS والصلاحيات والدوال والمشغلات + لقطة إعدادات Auth + بيانات وصفية لـ `verify-bybit` |

هذه الجداول **غير ممنوحة لأي دور** (`anon`/`authenticated`) ⇒ غير قابلة للوصول عبر REST.

### ب) داخل المستودع (نسخة قابلة للقراءة والمراجعة)

| الملف | المحتوى |
| --- | --- |
| `docs/backup/phase0_restore_20261129.sql` | سكربت استرجاع كامل يعيد الحالة الأصلية (جداول + أعمدة + قيود + سياسات + صلاحيات + بيانات الأكواد) |
| `docs/backup/verify-bybit-v3.recovered.ts` | نسخة مرجعية من كود Edge Function (الإصدار 3) — **بلا أي سرّ** |
| `docs/backup/README.md` | هذا الملف |

## ما لم يُخزَّن (وهذا مقصود)

- **قيم الأسرار**: `BYBIT_API_KEY`, `BYBIT_API_SECRET`, `SUPABASE_SERVICE_ROLE_KEY`,
  `SUPABASE_DB_URL`, `sb_secret_…` — موجودة فقط في Supabase Secrets ولا تُنسخ إلى أي ملف.
- بيانات `auth.users`: لا يوجد أي مستخدم (0).

## كيف تُستعاد؟

1. **بيانات الأكواد فقط** (الحالة الشائعة):
   ```sql
   insert into public.pro_promo_codes (code, discount_percent, free_days, max_uses, used_count, active, expires_at, created_at)
   select code, discount_percent, free_days, max_uses, used_count, active, expires_at, created_at
   from public._backup_20261129_pro_promo_codes
   on conflict (code) do nothing;
   ```
2. **البنية كاملة** (لو حُذف جدول أو أُفسدت سياسة): نفّذ
   `docs/backup/phase0_restore_20261129.sql` بالترتيب.
3. **Edge Function**: من لوحة Supabase → Edge Functions → `verify-bybit` → Version history →
   الإصدار 3. للمقارنة استخدم `verify-bybit-v3.recovered.ts` ولمطابقة
   `ezbr_sha256 = 45f1904483d1295ba1671a6a4e184703c5977422392abbb9aeea16d50df484b2`.

## كيف نتأكد أن النسخة صالحة؟

نُفِّذ **اختبار استرجاع فعلي** (Restore Drill) في مخطط مؤقت `restore_drill`:

1. أُنشئ جدول `pro_promo_codes` من الصفر باستخدام DDL المحفوظ في `_backup_20261129_schema` فقط.
2. نُقلت البيانات من `_backup_20261129_pro_promo_codes`.
3. قورنت البصمة المعيارية:

| المجموعة | عدد الصفوف | البصمة المعيارية |
| --- | --- | --- |
| الأصلي | 13 | `7a3b37cbcc6643247a1aacd93b0d53ad` |
| النسخة الاحتياطية | 13 | `7a3b37cbcc6643247a1aacd93b0d53ad` |
| **المُستعاد** | 13 | `7a3b37cbcc6643247a1aacd93b0d53ad` |

4. ثم حُذف المخطط المؤقت (`restore_drill`) — أثر الاختبار أُزيل ولم يُلمس الجدول الأصلي.

> البصمة تُحسب على أعمدة صريحة بترتيب ثابت:
> `md5(string_agg(concat_ws('|', code, discount_percent, free_days, max_uses, used_count, active, expires_at, created_at), '#' order by code))`
> (استخدام `t::text` غير صالح للمقارنة لأن ترتيب الأعمدة يختلف بين الجدولين.)
