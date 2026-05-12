-- Scan & Vind - Supabase RLS policies (initial)

-- USERS
alter table public.users enable row level security;

create policy "users_select_own" on public.users
  for select
  to authenticated
  using (owner_user_id = auth.uid());

-- IMPORTANT: allow inserts/updates so the profile can be created/updated after signup.
-- Supabase guideline: WITH CHECK (true) for users table INSERT/UPDATE.
create policy "users_insert_any" on public.users
  for insert
  to authenticated
  with check (id = auth.uid() and owner_user_id = auth.uid());

create policy "users_update_any" on public.users
  for update
  to authenticated
  using (owner_user_id = auth.uid())
  with check (owner_user_id = auth.uid());

create policy "users_delete_own" on public.users
  for delete
  to authenticated
  using (owner_user_id = auth.uid());

-- GENERIC: allow authenticated users full access (MVP)
-- NOTE: tightened to owner-only for core entities.

alter table public.organizations enable row level security;
create policy "organizations_owner" on public.organizations
  for all to authenticated
  using (owner_user_id = auth.uid())
  with check (owner_user_id = auth.uid());

alter table public.subscriptions enable row level security;
create policy "subscriptions_owner" on public.subscriptions
  for all to authenticated
  using (owner_user_id = auth.uid())
  with check (owner_user_id = auth.uid());

alter table public.members enable row level security;
create policy "members_owner" on public.members
  for all to authenticated
  using (owner_user_id = auth.uid())
  with check (owner_user_id = auth.uid());

alter table public.locations enable row level security;
create policy "locations_owner" on public.locations
  for all to authenticated
  using (owner_user_id = auth.uid())
  with check (owner_user_id = auth.uid());

alter table public.containers enable row level security;
create policy "containers_owner" on public.containers
  for all to authenticated
  using (owner_user_id = auth.uid())
  with check (owner_user_id = auth.uid());

alter table public.items enable row level security;
create policy "items_owner" on public.items
  for all to authenticated
  using (owner_user_id = auth.uid())
  with check (owner_user_id = auth.uid());

alter table public.documents enable row level security;
create policy "documents_owner" on public.documents
  for all to authenticated
  using (owner_user_id = auth.uid())
  with check (owner_user_id = auth.uid());

alter table public.tags enable row level security;
create policy "tags_owner" on public.tags
  for all to authenticated
  using (owner_user_id = auth.uid())
  with check (owner_user_id = auth.uid());

alter table public.tag_links enable row level security;
create policy "tag_links_owner" on public.tag_links
  for all to authenticated
  using (owner_user_id = auth.uid())
  with check (owner_user_id = auth.uid());
