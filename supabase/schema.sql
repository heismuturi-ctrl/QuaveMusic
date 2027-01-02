
-- ============================================
-- QUAVEMUSIC DATABASE
-- Initial schema - Version 1.0
-- ============================================

create extension if not exists pgcrypto;

-- ============================================
-- ARTIST PROFILES
-- ============================================

create table if not exists public.profiles (
    id uuid primary key references auth.users(id)
        on delete cascade,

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

-- ============================================
-- ADMIN USERS
-- Admin access is assigned separately.
-- Never allow public self-registration as admin.
-- ============================================

create table if not exists public.admin_users (
    user_id uuid primary key references auth.users(id)
        on delete cascade,

    created_at timestamptz not null default now()
);

-- ============================================
-- ADMIN CHECK FUNCTION
-- ============================================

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

revoke all on function public.is_admin() from public;
grant execute on function public.is_admin() to authenticated;

-- ============================================
-- AUTOMATIC ARTIST PROFILE CREATION
-- ============================================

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
            nullif(new.raw_user_meta_data ->> 'display_name', ''),
            split_part(new.email, '@', 1)
        ),
        nullif(new.raw_user_meta_data ->> 'artist_name', '')
    );

    return new;

end;
$$;

-- ============================================
-- AUTHENTICATION TRIGGER
-- ============================================

drop trigger if exists on_auth_user_created
on auth.users;

create trigger on_auth_user_created
after insert on auth.users
for each row
execute function public.handle_new_user();

-- ============================================
-- UPDATED TIMESTAMP FUNCTION
-- ============================================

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

drop trigger if exists update_profiles_timestamp
on public.profiles;

create trigger update_profiles_timestamp
before update on public.profiles
for each row
execute function public.update_updated_at();

-- ============================================
-- ROW LEVEL SECURITY
-- ============================================

alter table public.profiles enable row level security;
alter table public.admin_users enable row level security;

-- Artists can view their own profiles.
create policy "Artists can view own profiles"
on public.profiles
for select
to authenticated
using (
    id = (select auth.uid())
    or (select public.is_admin())
);

-- Artists can update their own profiles.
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

-- Admin users are not directly accessible
-- through the public client.

revoke all on public.admin_users from anon, authenticated;

-- ============================================
-- TABLE PERMISSIONS
-- ============================================

revoke all on public.profiles from anon, authenticated;

grant select, update
on public.profiles
to authenticated;

-- ============================================
-- END OF QUAVEMUSIC DATABASE V1
-- ============================================
