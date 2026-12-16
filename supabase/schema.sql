-- LifeSMART Toastmasters agenda app: database schema.
-- Run this once in Supabase: Dashboard → SQL Editor → New query → paste → Run.
-- Then run seed.sql to load the starting data.

-- Each table stores one JSON document per row, so the app can evolve without migrations.
create table if not exists public.settings (
  id int primary key default 1 check (id = 1),
  data jsonb not null,
  updated_at timestamptz not null default now()
);

create table if not exists public.meetings (
  id text primary key,
  date date not null,
  published boolean not null default false,
  data jsonb not null,
  updated_at timestamptz not null default now()
);
create index if not exists meetings_date_idx on public.meetings (date desc);

create table if not exists public.members (
  id text primary key,
  data jsonb not null,
  updated_at timestamptz not null default now()
);

create or replace function public.touch_updated_at() returns trigger language plpgsql as $$
begin new.updated_at = now(); return new; end $$;
drop trigger if exists settings_touch on public.settings;
create trigger settings_touch before update on public.settings for each row execute function public.touch_updated_at();
drop trigger if exists meetings_touch on public.meetings;
create trigger meetings_touch before update on public.meetings for each row execute function public.touch_updated_at();
drop trigger if exists members_touch on public.members;
create trigger members_touch before update on public.members for each row execute function public.touch_updated_at();

-- Who counts as an admin --------------------------------------------------------
-- Only the e-mail addresses in this table can change anything, even if someone
-- manages to create another login. To add a second admin later, insert their e-mail here.
create table if not exists public.admins (
  email text primary key
);
alter table public.admins enable row level security; -- no policies: not readable from the website
insert into public.admins (email) values ('admin@lifesmart-toastmasters.org') on conflict do nothing;

create or replace function public.is_admin() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (
    select 1 from public.admins
    where lower(email) = lower(coalesce(auth.jwt() ->> 'email', ''))
  );
$$;
revoke all on function public.is_admin() from public;
grant execute on function public.is_admin() to anon, authenticated;

-- Row-level security ---------------------------------------------------------
-- Public: read settings and PUBLISHED meetings only. Members (phone, notes) stay private.
-- Admin (e-mail in public.admins): read and write everything.
-- Also turn OFF "Allow new users to sign up" (Authentication → Sign In / Providers).
alter table public.settings enable row level security;
alter table public.meetings enable row level security;
alter table public.members  enable row level security;

drop policy if exists "settings public read" on public.settings;
create policy "settings public read" on public.settings for select using (true);
drop policy if exists "settings admin write" on public.settings;
create policy "settings admin write" on public.settings for all to authenticated using (public.is_admin()) with check (public.is_admin());

drop policy if exists "meetings public read" on public.meetings;
create policy "meetings public read" on public.meetings for select using (published or public.is_admin());
drop policy if exists "meetings admin write" on public.meetings;
create policy "meetings admin write" on public.meetings for all to authenticated using (public.is_admin()) with check (public.is_admin());

drop policy if exists "members admin only" on public.members;
create policy "members admin only" on public.members for all to authenticated using (public.is_admin()) with check (public.is_admin());

-- Poster and logo storage ---------------------------------------------------------
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('posters', 'posters', true, 10485760, array['image/png','image/jpeg','image/webp','image/gif','image/svg+xml'])
on conflict (id) do update set public = true, file_size_limit = excluded.file_size_limit, allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "posters public read" on storage.objects;
create policy "posters public read" on storage.objects for select using (bucket_id = 'posters');
drop policy if exists "posters admin upload" on storage.objects;
create policy "posters admin upload" on storage.objects for insert to authenticated with check (bucket_id = 'posters' and public.is_admin());
drop policy if exists "posters admin update" on storage.objects;
create policy "posters admin update" on storage.objects for update to authenticated using (bucket_id = 'posters' and public.is_admin());
drop policy if exists "posters admin delete" on storage.objects;
create policy "posters admin delete" on storage.objects for delete to authenticated using (bucket_id = 'posters' and public.is_admin());
