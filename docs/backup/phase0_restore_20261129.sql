-- =====================================================================
-- أذكاري — سكربت استرجاع المرحلة 0 (لقطة 2026-11-29)
-- الغرض: إعادة المشروع إلى حالته **قبل** تغييرات المرحلة 1 (أي إرجاع
--        السياسات القديمة والصلاحيات القديمة ونوع user_id النصي).
-- المصدر: جدول public._backup_20261129_schema + جداول _backup_20261129_<table>
-- الترتيب إلزامي: table -> column -> constraint -> index -> policy -> grant -> data
-- لا حذف لأي جدول في هذا السكربت. لا يحتوي أي أسرار.
-- =====================================================================

-- ---------------------------------------------------------------------
-- 1) الجداول
-- ---------------------------------------------------------------------
create table if not exists public.azkari_sync ();
create table if not exists public.bybit_verified_transfers ();
create table if not exists public.developer_contributions ();
create table if not exists public.pro_promo_codes ();
create table if not exists public.user_subscriptions ();

-- ---------------------------------------------------------------------
-- 2) الأعمدة (34)
-- ---------------------------------------------------------------------
alter table public.azkari_sync add column user_id text not null;
alter table public.azkari_sync add column payload jsonb not null;
alter table public.azkari_sync add column updated_at timestamp with time zone default now();

alter table public.bybit_verified_transfers add column tx_id text not null;
alter table public.bybit_verified_transfers add column plan text not null;
alter table public.bybit_verified_transfers add column amount numeric not null;
alter table public.bybit_verified_transfers add column coin text default 'USDT'::text;
alter table public.bybit_verified_transfers add column user_id text;
alter table public.bybit_verified_transfers add column created_at timestamp with time zone default now();

alter table public.developer_contributions add column id bigint generated always as identity not null;
alter table public.developer_contributions add column country text not null;
alter table public.developer_contributions add column method text not null;
alter table public.developer_contributions add column amount numeric not null;
alter table public.developer_contributions add column currency text not null;
alter table public.developer_contributions add column reference text;
alter table public.developer_contributions add column message text;
alter table public.developer_contributions add column created_at timestamp with time zone default now();

alter table public.pro_promo_codes add column code text not null;
alter table public.pro_promo_codes add column discount_percent integer default 0;
alter table public.pro_promo_codes add column free_days integer default 0;
alter table public.pro_promo_codes add column max_uses integer default 1;
alter table public.pro_promo_codes add column used_count integer default 0;
alter table public.pro_promo_codes add column active boolean default true;
alter table public.pro_promo_codes add column expires_at timestamp with time zone;
alter table public.pro_promo_codes add column created_at timestamp with time zone default now();

alter table public.user_subscriptions add column fb_user_id text not null;
alter table public.user_subscriptions add column plan_label text not null default 'أذكاري PRO'::text;
alter table public.user_subscriptions add column expires_at timestamp with time zone not null;
alter table public.user_subscriptions add column device_ids text[] not null default '{}'::text[];
alter table public.user_subscriptions add column contributor_badge boolean not null default false;
alter table public.user_subscriptions add column trial_used boolean not null default false;
alter table public.user_subscriptions add column loyalty_days_count integer not null default 0;
alter table public.user_subscriptions add column last_loyalty_date date;
alter table public.user_subscriptions add column updated_at timestamp with time zone default now();

-- ---------------------------------------------------------------------
-- 3) القيود
-- ---------------------------------------------------------------------
alter table public.azkari_sync add constraint azkari_sync_pkey PRIMARY KEY (user_id);
alter table public.bybit_verified_transfers add constraint bybit_verified_transfers_pkey PRIMARY KEY (tx_id);
alter table public.developer_contributions add constraint developer_contributions_pkey PRIMARY KEY (id);
alter table public.pro_promo_codes add constraint pro_promo_codes_pkey PRIMARY KEY (code);
alter table public.user_subscriptions add constraint user_subscriptions_pkey PRIMARY KEY (fb_user_id);

-- ---------------------------------------------------------------------
-- 4) الفهارس (كلها ناتجة عن المفاتيح الأساسية، مذكورة للتوثيق)
-- ---------------------------------------------------------------------
-- azkari_sync_pkey (user_id) / bybit_verified_transfers_pkey (tx_id)
-- developer_contributions_pkey (id) / pro_promo_codes_pkey (code)
-- user_subscriptions_pkey (fb_user_id)

-- ---------------------------------------------------------------------
-- 5) سياسات RLS الأصلية (ما قبل المرحلة 1)
-- ---------------------------------------------------------------------
alter table public.azkari_sync enable row level security;
alter table public.bybit_verified_transfers enable row level security;
alter table public.developer_contributions enable row level security;
alter table public.pro_promo_codes enable row level security;
alter table public.user_subscriptions enable row level security;

create policy "Allow app sync" on public.azkari_sync
  as permissive for ALL to public using (true) with check (true);
create policy "Service role manages bybit transfers" on public.bybit_verified_transfers
  as permissive for SELECT to public using (true);
create policy "Allow insert contribution message" on public.developer_contributions
  as permissive for INSERT to public with check (true);
create policy "Allow promo read and increment" on public.pro_promo_codes
  as permissive for ALL to public using (true) with check (true);
create policy "Client read only subscriptions" on public.user_subscriptions
  as permissive for SELECT to public using (true);

-- ---------------------------------------------------------------------
-- 6) الصلاحيات الأصلية (كما كانت قبل المرحلة 1)
-- ---------------------------------------------------------------------
grant TRUNCATE, REFERENCES, TRIGGER on public.azkari_sync to anon;
grant TRUNCATE, REFERENCES, TRIGGER on public.azkari_sync to authenticated;
grant TRUNCATE, REFERENCES, TRIGGER on public.azkari_sync to service_role;

grant TRUNCATE, REFERENCES, TRIGGER on public.bybit_verified_transfers to anon;
grant TRUNCATE, REFERENCES, TRIGGER on public.bybit_verified_transfers to authenticated;
grant TRIGGER, TRUNCATE, REFERENCES on public.bybit_verified_transfers to service_role;

grant TRIGGER, TRUNCATE, REFERENCES on public.developer_contributions to anon;
grant TRUNCATE, TRIGGER, REFERENCES on public.developer_contributions to authenticated;
grant TRIGGER, REFERENCES, TRUNCATE on public.developer_contributions to service_role;

grant TRIGGER, REFERENCES, TRUNCATE on public.pro_promo_codes to anon;
grant REFERENCES, TRUNCATE, TRIGGER on public.pro_promo_codes to authenticated;
grant TRIGGER, TRUNCATE, REFERENCES on public.pro_promo_codes to service_role;

grant TRIGGER, TRUNCATE, REFERENCES on public.user_subscriptions to anon;
grant TRIGGER, REFERENCES, TRUNCATE on public.user_subscriptions to authenticated;
grant TRIGGER, REFERENCES, TRUNCATE on public.user_subscriptions to service_role;

-- ---------------------------------------------------------------------
-- 7) البيانات (من جداول النسخة الاحتياطية)
--    للجداول الفارغة لا شيء يُدرج، ويُبقى السطر للتوثيق.
-- ---------------------------------------------------------------------
-- azkari_sync: 0 صف
-- user_subscriptions: 0 صف
-- bybit_verified_transfers: 0 صف
-- developer_contributions: 0 صف
insert into public.pro_promo_codes (code, discount_percent, free_days, max_uses, used_count, active, expires_at, created_at)
select code, discount_percent, free_days, max_uses, used_count, active, expires_at, created_at
from public._backup_20261129_pro_promo_codes
on conflict (code) do nothing;

-- ---------------------------------------------------------------------
-- 8) تحقّق بعد الاسترجاع (يجب أن يعطي 13 صفًا وبصمة 7a3b37cbcc6643247a1aacd93b0d53ad)
-- ---------------------------------------------------------------------
-- select count(*),
--        md5(string_agg(concat_ws('|', code, discount_percent, free_days, max_uses,
--                                 used_count, active, expires_at, created_at), '#' order by code))
-- from public.pro_promo_codes;

-- ---------------------------------------------------------------------
-- 9) ملاحظة مهمة عن المرحلة 1
--    هذا السكربت يعيد الوضع **الأصلي** بما فيه السياسة العامة "Allow app sync"
--    ونوع user_id النصي. لإرجاع المرحلة 1 بعد استرجاعه:
--      alter table public.azkari_sync alter column user_id type uuid using user_id::uuid;
--      drop policy "Allow app sync" on public.azkari_sync;  -- ثم سياسات auth.uid()
--    (نفس ما في migration باسم phase1_sync_own_row_rls في سجل المشروع)
-- =====================================================================
