-- Dreamflow incremental migration
-- Fix: Postgres does not support `ALTER TABLE ... ADD CONSTRAINT IF NOT EXISTS ...`
-- This migration adds the missing foreign keys in an idempotent way.

do $$
begin
  if to_regclass('public.users') is null then
    raise notice 'public.users does not exist yet; skipping FK additions.';
    return;
  end if;

  if to_regclass('public.organizations') is not null and not exists (
    select 1 from pg_constraint where conname = 'users_organization_id_fkey'
  ) then
    alter table public.users
      add constraint users_organization_id_fkey
      foreign key (organization_id) references public.organizations(id) on delete set null;
  end if;

  if to_regclass('public.subscriptions') is not null and not exists (
    select 1 from pg_constraint where conname = 'users_subscription_id_fkey'
  ) then
    alter table public.users
      add constraint users_subscription_id_fkey
      foreign key (subscription_id) references public.subscriptions(id) on delete set null;
  end if;

  if to_regclass('public.locations') is not null and not exists (
    select 1 from pg_constraint where conname = 'users_default_location_id_fkey'
  ) then
    alter table public.users
      add constraint users_default_location_id_fkey
      foreign key (default_location_id) references public.locations(id) on delete set null;
  end if;

  if to_regclass('public.containers') is not null and not exists (
    select 1 from pg_constraint where conname = 'users_quickstash_container_id_fkey'
  ) then
    alter table public.users
      add constraint users_quickstash_container_id_fkey
      foreign key (quickstash_container_id) references public.containers(id) on delete set null;
  end if;
end
$$;
