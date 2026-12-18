# Balmart — marketplace foundation with advertiser verification

This is the Next.js 15 / React 19 / TypeScript Balmart project prepared for Cloudflare Workers with Supabase.

## Added in this build
- Real advertiser application submission for signed-in users.
- Individual advertiser verification using National ID, passport or driving permit.
- Business advertiser verification using a representative's identity document and a business registration document.
- Identity files uploaded to a private Supabase Storage bucket (`seller-identity`), with a 5 MB per-file limit and JPG, PNG or PDF validation.
- Database records for applications, review status and administrator notes.
- Administrator review page at `/admin/verification` with short-lived signed document links, approval and rejection.
- RLS policies that restrict applicants to their own records and documents, and allow only trusted administrator accounts to review all applications.

## Important: this is the advertiser-verification milestone
Buyer phone OTP authentication and the SMS.UG integration are not included in this milestone. Existing sign-in remains email/password or Google through Supabase. Do not describe all account sign-ins as phone-verified until the separate OTP integration is installed and tested.

## Setup / deployment
1. Create or open your Supabase project.
2. Run `database/schema.sql` if the original base schema has not already been installed.
3. Then run `database/migrations/002_identity_verification.sql` in Supabase SQL Editor.
4. Confirm the `seller-identity` bucket is **private**. The migration creates/updates it as private and applies upload/download policies.
5. In Supabase Dashboard, assign the trusted administrator account the following **app_metadata** (not user_metadata): `{ "role": "admin" }`. This must only be assigned by the project owner using the Supabase dashboard or a trusted server. Users must never be able to assign themselves this role.
6. Add the existing Supabase project URL and anon/publishable key to Cloudflare environment variables as `NEXT_PUBLIC_SUPABASE_URL` and `NEXT_PUBLIC_SUPABASE_ANON_KEY`.
7. Deploy the updated repository. A signed-in advertiser can open `/sell`; an administrator can open `/admin/verification`.

## Security and privacy
- Never make `seller-identity` public.
- Never put a Supabase service-role/secret key in a `NEXT_PUBLIC_` variable or browser code.
- Admin authorization uses trusted `app_metadata.role`; it does not trust user-editable profile metadata.
- Signed document links expire after 60 seconds. Reviewers should not copy or share them.
- Limit administrator accounts, review documents only when necessary, and define a retention/deletion schedule before opening public registration.
- Identity verification is a human review process; uploading documents does not automatically verify a person or business.

## Local development
```bash
npm install
npm run dev
```

## Cloudflare
Keep the current Cloudflare OpenNext deployment workflow and environment variables. Run the Supabase migration before enabling the new application form.
