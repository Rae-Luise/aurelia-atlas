-- ============================================================
-- Aurelia Atlas (星旅世界志) — Cloud Database & RLS Schema
-- Compatible with:
--   • MemFire Cloud (国内直连免翻墙，Supabase 协议兼容)
--   • Supabase (海外标准版)
-- ============================================================

-- 1. User Profiles (with 3-tier planet visibility & invite code)
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null default '旅人',
  avatar text not null default '🧭',
  handle text unique,
  invite_code text unique not null,
  privacy text not null default 'friends' check (privacy in ('private', 'friends', 'public')),
  preferred_lang text not null default 'zh' check (preferred_lang in ('zh', 'en', 'de')),
  onboarding_completed boolean not null default false,
  home_realm_id text not null default 'EU',
  bio text default '',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- 2. User Illuminated Realms & Footprints (Cities + Routes)
create table if not exists public.user_atlases (
  user_id uuid primary key references public.profiles(id) on delete cascade,
  active_realms text[] not null default array['EU', 'CN', 'RU', 'AU', 'ID'],
  cities jsonb not null default '[]'::jsonb,
  routes jsonb not null default '[]'::jsonb,
  updated_at timestamptz not null default now()
);

-- 3. Bidirectional Friendships & Requests
create table if not exists public.friendships (
  id uuid primary key default gen_random_uuid(),
  requester_id uuid not null references public.profiles(id) on delete cascade,
  addressee_id uuid not null references public.profiles(id) on delete cascade,
  status text not null default 'pending' check (status in ('pending', 'accepted', 'declined')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint friendships_no_self check (requester_id <> addressee_id),
  constraint friendships_unique_pair unique (requester_id, addressee_id)
);

-- Enable Row Level Security (RLS)
alter table public.profiles enable row level security;
alter table public.user_atlases enable row level security;
alter table public.friendships enable row level security;

-- Helper function: checks whether two users are accepted friends
create or replace function public.are_friends(u1 uuid, u2 uuid)
returns boolean
language sql
stable
security definer
as $$
  select exists (
    select 1
    from public.friendships f
    where f.status = 'accepted'
      and (
        (f.requester_id = u1 and f.addressee_id = u2)
        or (f.requester_id = u2 and f.addressee_id = u1)
      )
  );
$$;

-- Profiles RLS:
-- Anyone signed in can look up basic profile info (or public profiles); users edit only their own.
create policy "profiles_select_visible"
  on public.profiles for select
  using (
    auth.uid() = id
    or privacy = 'public'
    or (privacy = 'friends' and public.are_friends(auth.uid(), id))
    or auth.role() = 'authenticated'
  );

create policy "profiles_insert_own"
  on public.profiles for insert
  with check (auth.uid() = id);

create policy "profiles_update_own"
  on public.profiles for update
  using (auth.uid() = id);

-- User Atlases RLS (strictly enforces 3-tier planet privacy on the database level!):
--   • private: only owner can read
--   • friends: owner or accepted friends can read
--   • public : anyone (even unauthenticated share-link visitors) can read
create policy "atlases_select_by_privacy"
  on public.user_atlases for select
  using (
    auth.uid() = user_id
    or exists (
      select 1 from public.profiles p
      where p.id = user_atlases.user_id
        and (
          p.privacy = 'public'
          or (p.privacy = 'friends' and public.are_friends(auth.uid(), p.id))
        )
    )
  );

create policy "atlases_write_own"
  on public.user_atlases for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- Friendships RLS:
create policy "friendships_select_own"
  on public.friendships for select
  using (auth.uid() = requester_id or auth.uid() = addressee_id);

create policy "friendships_insert_requester"
  on public.friendships for insert
  with check (auth.uid() = requester_id);

create policy "friendships_update_participant"
  on public.friendships for update
  using (auth.uid() = addressee_id or auth.uid() = requester_id);

create policy "friendships_delete_participant"
  on public.friendships for delete
  using (auth.uid() = requester_id or auth.uid() = addressee_id);

-- Grant table privileges to API roles (RLS policies above enforce per-row access)
grant usage on schema public to anon, authenticated;
grant select, insert, update, delete on public.profiles to authenticated;
grant select on public.profiles to anon;
grant select, insert, update, delete on public.user_atlases to authenticated;
grant select on public.user_atlases to anon;
grant select, insert, update, delete on public.friendships to authenticated;
grant execute on function public.are_friends(uuid, uuid) to anon, authenticated;

