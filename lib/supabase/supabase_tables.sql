-- Scan & Vind - Supabase schema (initial)
-- NOTE: Apply this using the Supabase module in Dreamflow.

create extension if not exists "pgcrypto";

-- USERS (app profile; 1:1 with auth.users)
create table if not exists public.users (
  id uuid primary key references auth.users(id) on delete cascade,
  owner_user_id uuid not null references auth.users(id) on delete cascade,
  account_type text not null default 'personal',
  display_name text,
  organization_id uuid,
  subscription_id uuid,
  default_location_id uuid,
  quickstash_container_id uuid,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- ORGANIZATIONS (lightweight MVP)
create table if not exists public.organizations (
  id uuid primary key default gen_random_uuid(),
  owner_user_id uuid not null references auth.users(id) on delete cascade,
  name text not null,
  contact_email text,
  phone text,
  address_line1 text,
  address_line2 text,
  city text,
  postal_code text,
  country text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

do $$
begin
  if not exists (
    select 1 from pg_constraint where conname = 'users_organization_id_fkey'
  ) then
    alter table public.users
      add constraint users_organization_id_fkey
      foreign key (organization_id) references public.organizations(id) on delete set null;
  end if;
end
$$;

-- SUBSCRIPTIONS (Apple IAP entitlement mirror)
create table if not exists public.subscriptions (
  id uuid primary key default gen_random_uuid(),
  owner_user_id uuid not null references auth.users(id) on delete cascade,
  organization_id uuid references public.organizations(id) on delete cascade,
  plan text not null default 'free',
  billing_cycle text,
  status text not null default 'active',
  apple_product_id text,
  apple_original_transaction_id text,
  apple_subscription_group_id text,
  current_period_start timestamptz,
  current_period_end timestamptz,
  renewal_at timestamptz,
  can_use_quickstash boolean not null default false,
  can_use_documents boolean not null default false,
  max_locations int not null default 1,
  max_containers int not null default 10,
  max_items int not null default 200,
  max_members int not null default 0,
  max_documents int not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

do $$
begin
  if not exists (
    select 1 from pg_constraint where conname = 'users_subscription_id_fkey'
  ) then
    alter table public.users
      add constraint users_subscription_id_fkey
      foreign key (subscription_id) references public.subscriptions(id) on delete set null;
  end if;
end
$$;

-- MEMBERS (family + business)
create table if not exists public.members (
  id uuid primary key default gen_random_uuid(),
  owner_user_id uuid not null references auth.users(id) on delete cascade,
  member_type text not null,
  organization_id uuid references public.organizations(id) on delete cascade,
  role text not null default 'viewer',
  full_name text,
  email text,
  user_id uuid references auth.users(id) on delete set null,
  invite_status text not null default 'pending',
  invite_token text,
  invited_at timestamptz,
  accepted_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- LOCATIONS
create table if not exists public.locations (
  id uuid primary key default gen_random_uuid(),
  owner_user_id uuid not null references auth.users(id) on delete cascade,
  organization_id uuid references public.organizations(id) on delete cascade,
  name text not null,
  type text,
  address text,
  image_url text,
  description text,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

do $$
begin
  if not exists (
    select 1 from pg_constraint where conname = 'users_default_location_id_fkey'
  ) then
    alter table public.users
      add constraint users_default_location_id_fkey
      foreign key (default_location_id) references public.locations(id) on delete set null;
  end if;
end
$$;

-- CONTAINERS (includes QuickStash hidden container)
create table if not exists public.containers (
  id uuid primary key default gen_random_uuid(),
  owner_user_id uuid not null references auth.users(id) on delete cascade,
  organization_id uuid references public.organizations(id) on delete cascade,
  location_id uuid not null references public.locations(id) on delete cascade,
  name text not null,
  type text,
  color_key text,
  size text,
  qr_code text,
  zone text,
  image_url text,
  description text,
  is_archived boolean not null default false,
  is_quickstash boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create unique index if not exists containers_owner_qr_code_unique
  on public.containers(owner_user_id, qr_code)
  where qr_code is not null;

do $$
begin
  if not exists (
    select 1 from pg_constraint where conname = 'users_quickstash_container_id_fkey'
  ) then
    alter table public.users
      add constraint users_quickstash_container_id_fkey
      foreign key (quickstash_container_id) references public.containers(id) on delete set null;
  end if;
end
$$;

-- ITEMS
create table if not exists public.items (
  id uuid primary key default gen_random_uuid(),
  owner_user_id uuid not null references auth.users(id) on delete cascade,
  organization_id uuid references public.organizations(id) on delete cascade,
  location_id uuid not null references public.locations(id) on delete cascade,
  container_id uuid not null references public.containers(id) on delete cascade,
  name text not null,
  description text,
  category text,
  quantity int not null default 1,
  condition text,
  estimated_value numeric(12,2),
  image_url text,
  status text not null default 'stored',
  is_quickstash boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- DOCUMENTS
create table if not exists public.documents (
  id uuid primary key default gen_random_uuid(),
  owner_user_id uuid not null references auth.users(id) on delete cascade,
  organization_id uuid references public.organizations(id) on delete cascade,
  title text not null,
  doc_type text,
  description text,
  reminder_at timestamptz,
  file_path text,
  file_url text,
  location_id uuid references public.locations(id) on delete set null,
  container_id uuid references public.containers(id) on delete set null,
  item_id uuid references public.items(id) on delete set null,
  is_archived boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- TAGS
create table if not exists public.tags (
  id uuid primary key default gen_random_uuid(),
  owner_user_id uuid not null references auth.users(id) on delete cascade,
  organization_id uuid references public.organizations(id) on delete cascade,
  name text not null,
  color text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique(owner_user_id, name)
);

-- TAG LINKS (polymorphic)
create table if not exists public.tag_links (
  id uuid primary key default gen_random_uuid(),
  owner_user_id uuid not null references auth.users(id) on delete cascade,
  organization_id uuid references public.organizations(id) on delete cascade,
  tag_id uuid not null references public.tags(id) on delete cascade,
  entity_type text not null,
  entity_id uuid not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique(tag_id, entity_type, entity_id)
);
