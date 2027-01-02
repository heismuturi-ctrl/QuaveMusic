
-- =========================================================
-- QUAVEMUSIC DATABASE SCHEMA
-- Supabase / PostgreSQL
-- =========================================================

-- 1. REQUIRED EXTENSIONS
create extension if not exists pgcrypto;


-- 2. ARTIST PROFILES
create table if not exists public.profiles (
    id uuid primary key references auth.users(id) on delete cascade,
    display_name text,
    artist_name text,
    bio text,
    avatar_url text,
    website_url text,
    instagram_url text,
    spotify_artist_url text,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now()
);


-- 3. ADMIN USERS
create table if not exists public.admin_users (
    user_id uuid primary key references auth.users(id) on delete cascade,
    created_at timestamptz not null default now()
);


-- 4. ADMIN CHECK FUNCTION
create or replace function public.is_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
    select exists (
        select 1
        from public.admin_users
        where user_id = (select auth.uid())
    );
$$;


-- 5. AUTOMATIC PROFILE CREATION
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
    insert into public.profiles (
        id,
        display_name,
        artist_name
    )
    values (
        new.id,
        coalesce(
            new.raw_user_meta_data ->> 'display_name',
            split_part(coalesce(new.email, ''), '@', 1)
        ),
        new.raw_user_meta_data ->> 'artist_name'
    )
    on conflict (id) do nothing;

    return new;
end;
$$;


-- 6. AUTH USER TRIGGER
drop trigger if exists on_auth_user_created on auth.users;

create trigger on_auth_user_created
after insert on auth.users
for each row
execute function public.handle_new_user();


-- 7. AUTOMATIC UPDATED_AT FUNCTION
create or replace function public.update_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
    new.updated_at = now();
    return new;
end;
$$;


-- 8. PROFILE UPDATED_AT TRIGGER
drop trigger if exists update_profiles_updated_at on public.profiles;

create trigger update_profiles_updated_at
before update on public.profiles
for each row
execute function public.update_updated_at();


-- 9. ENABLE ROW LEVEL SECURITY
alter table public.profiles enable row level security;
alter table public.admin_users enable row level security;


-- 10. REMOVE OLD PROFILE POLICIES
drop policy if exists "Artists can view own profiles"
on public.profiles;

drop policy if exists "Artists can update own profiles"
on public.profiles;


-- 11. PROFILE VIEW POLICY
create policy "Artists can view own profiles"
on public.profiles
for select
to authenticated
using (
    id = (select auth.uid())
    or (select public.is_admin())
);


-- 12. PROFILE UPDATE POLICY
create policy "Artists can update own profiles"
on public.profiles
for update
to authenticated
using (
    id = (select auth.uid())
    or (select public.is_admin())
)
with check (
    id = (select auth.uid())
    or (select public.is_admin())
);


-- 13. TABLE PERMISSIONS
revoke all on public.profiles from anon, authenticated;
grant select, update on public.profiles to authenticated;

revoke all on public.admin_users from anon, authenticated;


-- 14. FUNCTION PERMISSIONS
revoke all on function public.is_admin() from public, anon;
grant execute on function public.is_admin() to authenticated;

revoke all on function public.handle_new_user() from public, anon, authenticated;

revoke all on function public.update_updated_at() from public, anon, authenticated;


-- =========================================================
-- END OF QUAVEMUSIC DATABASE SCHEMA
-- =========================================================
