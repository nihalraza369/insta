create table if not exists public.project_join_requests (
  id uuid primary key default gen_random_uuid(),
  contact text not null check (char_length(btrim(contact)) between 3 and 254),
  surname text not null check (char_length(btrim(surname)) between 1 and 100),
  consent boolean not null default false check (consent),
  status text not null default 'pending'
    check (status in ('pending', 'approved', 'rejected')),
  created_at timestamptz not null default now()
);

create table if not exists public.project_admins (
  user_id uuid primary key references auth.users(id) on delete cascade
);

alter table public.project_join_requests enable row level security;
alter table public.project_admins enable row level security;

revoke all on public.project_join_requests from anon, authenticated;
revoke all on public.project_admins from anon, authenticated;
grant insert on public.project_join_requests to anon, authenticated;
grant select, update on public.project_join_requests to authenticated;

create or replace function public.is_project_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.project_admins
    where user_id = (select auth.uid())
  );
$$;

revoke all on function public.is_project_admin() from public;
grant execute on function public.is_project_admin() to authenticated;

drop policy if exists "Anyone can submit a consented request"
  on public.project_join_requests;
create policy "Anyone can submit a consented request"
  on public.project_join_requests
  for insert
  to anon, authenticated
  with check (consent is true and status = 'pending');

drop policy if exists "Project admins can view requests"
  on public.project_join_requests;
create policy "Project admins can view requests"
  on public.project_join_requests
  for select
  to authenticated
  using (public.is_project_admin());

drop policy if exists "Project admins can update requests"
  on public.project_join_requests;
create policy "Project admins can update requests"
  on public.project_join_requests
  for update
  to authenticated
  using (public.is_project_admin())
  with check (
    public.is_project_admin()
    and status in ('pending', 'approved', 'rejected')
  );
