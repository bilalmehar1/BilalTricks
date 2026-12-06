-- Run this in Supabase Dashboard > SQL Editor.
-- It records successful sign-ins only. Passwords are never stored in these tables.

create table if not exists public.admin_users (
  user_id uuid primary key references auth.users(id) on delete cascade,
  created_at timestamptz not null default now()
);

create table if not exists public.login_events (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  email text not null,
  signed_in_at timestamptz not null default now(),
  user_agent text
);

create index if not exists login_events_signed_in_at_idx
  on public.login_events (signed_in_at desc);
create index if not exists login_events_user_id_idx
  on public.login_events (user_id);

alter table public.admin_users enable row level security;
alter table public.login_events enable row level security;

-- A signed-in user can only check whether their own ID is an admin.
drop policy if exists "Admins can read their own admin record" on public.admin_users;
create policy "Admins can read their own admin record"
  on public.admin_users for select to authenticated
  using (user_id = (select auth.uid()));

-- Users can add a login event only for themselves and their verified auth email.
drop policy if exists "Users can record their own login" on public.login_events;
create policy "Users can record their own login"
  on public.login_events for insert to authenticated
  with check (
    user_id = (select auth.uid())
    and lower(email) = lower((select auth.jwt() ->> 'email'))
  );

-- Only an admin can read all login activity.
drop policy if exists "Admins can read all login events" on public.login_events;
create policy "Admins can read all login events"
  on public.login_events for select to authenticated
  using (
    exists (
      select 1 from public.admin_users
      where admin_users.user_id = (select auth.uid())
    )
  );

-- After creating your own account through login.html, run this separately
-- after replacing the email with YOUR exact signup email:
-- insert into public.admin_users (user_id)
-- select id from auth.users where lower(email) = lower('YOUR-ADMIN-EMAIL')
-- on conflict (user_id) do nothing;
