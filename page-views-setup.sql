-- Bilal Tricks visitor counter setup.
-- Run this ONCE in Supabase Dashboard > SQL Editor > New query > Run.
-- Project: BilalTricks (mgcemzgeixjbdysmoood)
-- Visitors can only ADD a view row. They cannot read the count.
-- Only Bilal (admin) / the Supabase dashboard can see the count.

create table if not exists public.page_views (
  id uuid primary key default gen_random_uuid(),
  path text not null check (char_length(path) <= 200),
  created_at timestamptz not null default now()
);

create index if not exists page_views_created_at_idx
  on public.page_views (created_at desc);

alter table public.page_views enable row level security;

grant insert on public.page_views to anon;
grant select on public.page_views to authenticated;

drop policy if exists "Visitors can record a page view" on public.page_views;
create policy "Visitors can record a page view"
  on public.page_views for insert to anon
  with check (path like '/BilalTricks%');

drop policy if exists "Admins can read page views" on public.page_views;
create policy "Admins can read page views"
  on public.page_views for select to authenticated
  using (
    exists (
      select 1 from public.admin_users
      where admin_users.user_id = (select auth.uid())
    )
  );

-- See total visits any time in SQL Editor:
-- select count(*) as total_visits from public.page_views;
-- See visits per day:
-- select created_at::date as day, count(*) as visits
-- from public.page_views group by day order by day desc;
