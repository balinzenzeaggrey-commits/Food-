-- Balmart initial Supabase schema. Review and run in Supabase SQL Editor.
create extension if not exists pgcrypto;
create type public.seller_status as enum ('not_applied','pending','verified','rejected','suspended');
create type public.listing_status as enum ('draft','pending','active','rejected','sold','expired');
create table public.profiles (
 id uuid primary key references auth.users(id) on delete cascade,
 full_name text not null default '',
 phone text unique,
 email text,
 district text,
 avatar_url text,
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now()
);
create table public.seller_profiles (
 user_id uuid primary key references public.profiles(id) on delete cascade,
 seller_type text not null check (seller_type in ('individual','business')),
 display_name text not null,
 category text not null,
 district text not null,
 about text default '',
 status public.seller_status not null default 'pending',
 review_note text,
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now()
);
create table public.listings (
 id uuid primary key default gen_random_uuid(),
 seller_id uuid not null references public.profiles(id) on delete cascade,
 title text not null,
 category text not null,
 description text not null,
 price numeric(14,2),
 currency text not null default 'UGX',
 district text not null,
 condition text,
 delivery_options text[] not null default '{}',
 image_urls text[] not null default '{}',
 status public.listing_status not null default 'draft',
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now()
);
create table public.favorites (
 user_id uuid references public.profiles(id) on delete cascade,
 listing_id uuid references public.listings(id) on delete cascade,
 created_at timestamptz not null default now(),
 primary key(user_id,listing_id)
);
create table public.conversations (
 id uuid primary key default gen_random_uuid(),
 listing_id uuid references public.listings(id) on delete set null,
 buyer_id uuid not null references public.profiles(id) on delete cascade,
 seller_id uuid not null references public.profiles(id) on delete cascade,
 created_at timestamptz not null default now(),
 unique(listing_id,buyer_id,seller_id)
);
create table public.messages (
 id uuid primary key default gen_random_uuid(),
 conversation_id uuid not null references public.conversations(id) on delete cascade,
 sender_id uuid not null references public.profiles(id) on delete cascade,
 body text not null check(length(body) between 1 and 5000),
 created_at timestamptz not null default now(),
 read_at timestamptz
);
create table public.reports (
 id uuid primary key default gen_random_uuid(),
 reporter_id uuid not null references public.profiles(id) on delete cascade,
 listing_id uuid references public.listings(id) on delete cascade,
 reason text not null,
 details text,
 status text not null default 'open',
 created_at timestamptz not null default now()
);
alter table public.profiles enable row level security;
alter table public.seller_profiles enable row level security;
alter table public.listings enable row level security;
alter table public.favorites enable row level security;
alter table public.conversations enable row level security;
alter table public.messages enable row level security;
alter table public.reports enable row level security;
-- No broad profile SELECT policy: phone/email are private. Add a narrowly scoped public-profile view later.
create policy "users update own profile" on public.profiles for update to authenticated using (auth.uid()=id) with check(auth.uid()=id);
create policy "users insert own profile" on public.profiles for insert to authenticated with check(auth.uid()=id);
create policy "seller reads own application" on public.seller_profiles for select to authenticated using(auth.uid()=user_id);
create policy "seller creates own application" on public.seller_profiles for insert to authenticated with check(auth.uid()=user_id);
create policy "seller updates own pending application" on public.seller_profiles for update to authenticated using(auth.uid()=user_id and status in ('pending','rejected')) with check(auth.uid()=user_id);
create policy "public reads active listings" on public.listings for select using(status='active');
create policy "seller reads own listings" on public.listings for select to authenticated using(auth.uid()=seller_id);
create policy "verified sellers create listings" on public.listings for insert to authenticated with check(auth.uid()=seller_id and exists(select 1 from public.seller_profiles s where s.user_id=auth.uid() and s.status='verified'));
create policy "seller edits own listings" on public.listings for update to authenticated using(auth.uid()=seller_id) with check(auth.uid()=seller_id);
create policy "users manage own favorites" on public.favorites for all to authenticated using(auth.uid()=user_id) with check(auth.uid()=user_id);
create policy "participants read conversations" on public.conversations for select to authenticated using(auth.uid()=buyer_id or auth.uid()=seller_id);
create policy "buyers create conversations" on public.conversations for insert to authenticated with check(auth.uid()=buyer_id);
create policy "participants read messages" on public.messages for select to authenticated using(exists(select 1 from public.conversations c where c.id=conversation_id and (c.buyer_id=auth.uid() or c.seller_id=auth.uid())));
create policy "participants send messages" on public.messages for insert to authenticated with check(auth.uid()=sender_id and exists(select 1 from public.conversations c where c.id=conversation_id and (c.buyer_id=auth.uid() or c.seller_id=auth.uid())));
create policy "users create reports" on public.reports for insert to authenticated with check(auth.uid()=reporter_id);
create policy "users read own reports" on public.reports for select to authenticated using(auth.uid()=reporter_id);
-- Create private storage buckets named seller-identity and listing-images in Supabase.
-- Do NOT make seller-identity public. Add restrictive storage policies before enabling uploads.
