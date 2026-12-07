# Gather project join

A React and Vite project-join form backed by Supabase. Visitors can submit a
contact identifier and surname. The submit button and nearby notice explain
that sending the form shares these details with the project admin for review.
Admins sign in with a Supabase email link to review and approve or reject
requests.

## Supabase setup

1. In the Supabase SQL Editor, run [`supabase/schema.sql`](./supabase/schema.sql).
   Row Level Security allows anonymous users to insert pending requests, but
   only listed project admins can read or update them.
2. Copy `.env.example` to `.env.local` and fill in the Supabase project URL and
   publishable/anon key. Restart the Vite dev server after changing env values.
3. In Supabase Auth URL Configuration, allow your local app URL
   (`http://localhost:5173`) and your deployed app URL for email-link redirects.
4. Open the app's **Admin sign-in** link and request a sign-in link using your
   admin email. Open the email link once so the account is created in Supabase
   Auth.
5. In the SQL Editor, add that Auth account as an admin. Replace the email:

   ```sql
   insert into public.project_admins (user_id)
   select id from auth.users where email = 'admin@example.com'
   on conflict do nothing;
   ```

   Refresh the app's admin view. Only this allowlisted account can see requests.

For a live website, set `VITE_SUPABASE_URL` and `VITE_SUPABASE_ANON_KEY` in your
hosting provider's environment settings, then redeploy. Add the deployed site
URL to Supabase Auth's allowed redirect URLs as well.

Never put a Supabase `service_role` key in this frontend or in `.env.local`.
Only the publishable/anon key belongs in the Vite client; access is restricted
by the database policies.

## Run locally

```sh
npm install
npm run dev
```

## Create a production build

```sh
npm run build
```
