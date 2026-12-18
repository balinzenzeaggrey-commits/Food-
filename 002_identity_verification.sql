-- Balmart advertiser identity verification.
-- Run after database/schema.sql in the Supabase SQL Editor.

create table if not exists public.identity_verifications (
  user_id uuid primary key references public.profiles(id) on delete cascade,
  seller_type text not null check (seller_type in ('individual','business')),
  legal_name text not null,
  document_type text not null check (document_type in ('National ID','Passport','Driving permit')),
  identity_document_paths text[] not null default '{}',
  business_document_paths text[] not null default '{}',
  business_registration_number text,
  status public.seller_status not null default 'pending',
  review_note text,
  submitted_at timestamptz not null default now(),
  reviewed_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint identity_files_present check (cardinality(identity_document_paths) > 0),
  constraint business_file_present check (seller_type <> 'business' or cardinality(business_document_paths) > 0)
);

alter table public.identity_verifications enable row level security;

create policy "Applicants read own verification"
on public.identity_verifications for select to authenticated
using (auth.uid() = user_id);

create policy "Applicants create own verification"
on public.identity_verifications for insert to authenticated
with check (auth.uid() = user_id and status = 'pending');

create policy "Applicants resubmit rejected verification"
on public.identity_verifications for update to authenticated
using (auth.uid() = user_id and status = 'rejected')
with check (auth.uid() = user_id and status = 'pending');

create policy "Admins read all verifications"
on public.identity_verifications for select to authenticated
using ((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');

create policy "Admins review verifications"
on public.identity_verifications for update to authenticated
using ((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin')
with check ((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');

-- Keep identity documents in a PRIVATE bucket. Do not make this bucket public.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('seller-identity', 'seller-identity', false, 5242880, array['image/jpeg','image/png','application/pdf'])
on conflict (id) do update set public = false, file_size_limit = 5242880,
  allowed_mime_types = array['image/jpeg','image/png','application/pdf'];

create policy "Applicants upload identity files to own folder"
on storage.objects for insert to authenticated
with check (bucket_id = 'seller-identity' and (storage.foldername(name))[1] = auth.uid()::text);

create policy "Applicants read own identity files"
on storage.objects for select to authenticated
using (bucket_id = 'seller-identity' and (storage.foldername(name))[1] = auth.uid()::text);

create policy "Applicants delete own identity files"
on storage.objects for delete to authenticated
using (bucket_id = 'seller-identity' and (storage.foldername(name))[1] = auth.uid()::text);

create policy "Admins read identity files"
on storage.objects for select to authenticated
using (bucket_id = 'seller-identity' and (auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');

-- Only the project owner should assign this trusted app_metadata claim.
-- In Supabase Dashboard: Authentication > Users > select administrator > Edit app metadata:
-- { "role": "admin" }
-- Never place admin roles in user_metadata; users can edit that field themselves.

create policy "Admins update seller verification status"
on public.seller_profiles for update to authenticated
using ((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin')
with check ((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');
