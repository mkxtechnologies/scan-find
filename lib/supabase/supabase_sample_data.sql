CREATE OR REPLACE FUNCTION insert_user_to_auth(
    email text,
    password text
) RETURNS UUID AS $$
DECLARE
  user_id uuid;
  encrypted_pw text;
BEGIN
  user_id := gen_random_uuid();
  encrypted_pw := crypt(password, gen_salt('bf'));
  
  INSERT INTO auth.users
    (instance_id, id, aud, role, email, encrypted_password, email_confirmed_at, recovery_sent_at, last_sign_in_at, raw_app_meta_data, raw_user_meta_data, created_at, updated_at, confirmation_token, email_change, email_change_token_new, recovery_token)
  VALUES
    (gen_random_uuid(), user_id, 'authenticated', 'authenticated', email, encrypted_pw, '2023-05-03 19:41:43.585805+00', '2023-04-22 13:10:03.275387+00', '2023-04-22 13:10:31.458239+00', '{"provider":"email","providers":["email"]}', '{}', '2023-05-03 19:41:43.580424+00', '2023-05-03 19:41:43.585948+00', '', '', '', '');
  
  INSERT INTO auth.identities (provider_id, user_id, identity_data, provider, last_sign_in_at, created_at, updated_at)
  VALUES
    (gen_random_uuid(), user_id, format('{"sub":"%s","email":"%s"}', user_id::text, email)::jsonb, 'email', '2023-05-03 19:41:43.582456+00', '2023-05-03 19:41:43.582497+00', '2023-05-03 19:41:43.582497+00');
  
  RETURN user_id;
END;
$$ LANGUAGE plpgsql;

-- Deterministic UUID helper for sample data.
-- Stable across runs so we can safely UPSERT by primary key.
-- NOTE: This is for sample/seeding only.
CREATE OR REPLACE FUNCTION public.sample_seed_uuid(seed text)
RETURNS uuid
LANGUAGE sql
IMMUTABLE
AS $$
  SELECT (
    substr(md5(seed), 1, 8) || '-' ||
    substr(md5(seed), 9, 4) || '-' ||
    substr(md5(seed), 13, 4) || '-' ||
    substr(md5(seed), 17, 4) || '-' ||
    substr(md5(seed), 21, 12)
  )::uuid;
$$;


-- Disable RLS for the duration of the script to allow inserts
SET row_level_security.enabled = off;

-- Get the existing user's ID for roaldmailly@gmail.com
-- This user is guaranteed to exist and will be the primary owner for all sample data.
DO $$
DECLARE
  roald_user_id uuid;
  org1_id uuid;
  org2_id uuid;
  sub1_id uuid;
  sub2_id uuid;
  loc1_id uuid;
  loc2_id uuid;
  loc3_id uuid;
  quickstash_container_id uuid;
  container1_id uuid;
  container2_id uuid;
  container3_id uuid;
  container4_id uuid;
  item1_id uuid;
  item2_id uuid;
  item3_id uuid;
  item4_id uuid;
  doc1_id uuid;
  doc2_id uuid;
  tag1_id uuid;
  tag2_id uuid;
  tag3_id uuid;
  member_user_id uuid;
  member1_id uuid;
  member2_id uuid;
BEGIN
  -- Retrieve the ID of the existing user 'roaldmailly@gmail.com'
  SELECT id INTO roald_user_id FROM auth.users WHERE email = 'roaldmailly@gmail.com';

  -- If the primary sample user doesn't exist yet, create it (idempotent).
  IF roald_user_id IS NULL THEN
    SELECT insert_user_to_auth('roaldmailly@gmail.com', 'password123') INTO roald_user_id;
  END IF;

  -- Set the auth.uid() for the session (so RLS policies that rely on auth.uid() pass)
  PERFORM set_config('request.jwt.claims', json_build_object('sub', roald_user_id)::text, TRUE);

  -- Fixed IDs for this dataset (so reruns always upsert the same rows)
  org1_id := public.sample_seed_uuid('sample:org:home:' || roald_user_id::text);
  org2_id := public.sample_seed_uuid('sample:org:corp:' || roald_user_id::text);
  sub1_id := public.sample_seed_uuid('sample:sub:home:' || roald_user_id::text);
  sub2_id := public.sample_seed_uuid('sample:sub:corp:' || roald_user_id::text);
  loc1_id := public.sample_seed_uuid('sample:loc:home_office:' || roald_user_id::text);
  loc2_id := public.sample_seed_uuid('sample:loc:garage:' || roald_user_id::text);
  loc3_id := public.sample_seed_uuid('sample:loc:warehouse_a:' || roald_user_id::text);
  quickstash_container_id := public.sample_seed_uuid('sample:container:quickstash:' || roald_user_id::text);
  container1_id := public.sample_seed_uuid('sample:container:desk_drawer:' || roald_user_id::text);
  container2_id := public.sample_seed_uuid('sample:container:toolbox:' || roald_user_id::text);
  container3_id := public.sample_seed_uuid('sample:container:pallet_1a:' || roald_user_id::text);
  container4_id := public.sample_seed_uuid('sample:container:shelf_b3:' || roald_user_id::text);
  item1_id := public.sample_seed_uuid('sample:item:car_keys:' || roald_user_id::text);
  item2_id := public.sample_seed_uuid('sample:item:usb_drive:' || roald_user_id::text);
  item3_id := public.sample_seed_uuid('sample:item:hammer:' || roald_user_id::text);
  item4_id := public.sample_seed_uuid('sample:item:laptops_model_x:' || roald_user_id::text);
  doc1_id := public.sample_seed_uuid('sample:doc:home_insurance:' || roald_user_id::text);
  doc2_id := public.sample_seed_uuid('sample:doc:laptop_warranty:' || roald_user_id::text);
  member1_id := public.sample_seed_uuid('sample:member:jane_doe:' || roald_user_id::text);
  member2_id := public.sample_seed_uuid('sample:member:john_smith:' || roald_user_id::text);

  -- 1. Insert into public.organizations
  INSERT INTO public.organizations (id, owner_user_id, name, contact_email, phone, address_line1, city, postal_code, country)
  VALUES (org1_id, roald_user_id, 'Mailly''s Home Organization', 'roaldmailly@gmail.com', '555-123-4567', '123 Main St', 'Anytown', '12345', 'USA')
  ON CONFLICT (id) DO UPDATE SET
    owner_user_id = EXCLUDED.owner_user_id,
    name = EXCLUDED.name,
    contact_email = EXCLUDED.contact_email,
    phone = EXCLUDED.phone,
    address_line1 = EXCLUDED.address_line1,
    city = EXCLUDED.city,
    postal_code = EXCLUDED.postal_code,
    country = EXCLUDED.country,
    updated_at = now();

  INSERT INTO public.organizations (id, owner_user_id, name, contact_email, phone, address_line1, city, postal_code, country)
  VALUES (org2_id, roald_user_id, 'Scan & Vind Corp', 'info@scanvind.com', '555-987-6543', '456 Tech Blvd', 'Metropolis', '98765', 'USA')
  ON CONFLICT (id) DO UPDATE SET
    owner_user_id = EXCLUDED.owner_user_id,
    name = EXCLUDED.name,
    contact_email = EXCLUDED.contact_email,
    phone = EXCLUDED.phone,
    address_line1 = EXCLUDED.address_line1,
    city = EXCLUDED.city,
    postal_code = EXCLUDED.postal_code,
    country = EXCLUDED.country,
    updated_at = now();

  -- 2. Insert into public.subscriptions
  INSERT INTO public.subscriptions (id, owner_user_id, organization_id, plan, billing_cycle, status, can_use_quickstash, can_use_documents, max_locations, max_containers, max_items, max_members, max_documents, current_period_start, current_period_end)
  VALUES (sub1_id, roald_user_id, org1_id, 'premium', 'monthly', 'active', TRUE, TRUE, 5, 50, 1000, 5, 100, now() - interval '30 days', now() + interval '30 days')
  ON CONFLICT (id) DO UPDATE SET
    owner_user_id = EXCLUDED.owner_user_id,
    organization_id = EXCLUDED.organization_id,
    plan = EXCLUDED.plan,
    billing_cycle = EXCLUDED.billing_cycle,
    status = EXCLUDED.status,
    can_use_quickstash = EXCLUDED.can_use_quickstash,
    can_use_documents = EXCLUDED.can_use_documents,
    max_locations = EXCLUDED.max_locations,
    max_containers = EXCLUDED.max_containers,
    max_items = EXCLUDED.max_items,
    max_members = EXCLUDED.max_members,
    max_documents = EXCLUDED.max_documents,
    current_period_start = EXCLUDED.current_period_start,
    current_period_end = EXCLUDED.current_period_end,
    updated_at = now();

  INSERT INTO public.subscriptions (id, owner_user_id, organization_id, plan, billing_cycle, status, can_use_quickstash, can_use_documents, max_locations, max_containers, max_items, max_members, max_documents, current_period_start, current_period_end)
  VALUES (sub2_id, roald_user_id, org2_id, 'business', 'yearly', 'active', TRUE, TRUE, 20, 200, 5000, 20, 500, now() - interval '60 days', now() + interval '300 days')
  ON CONFLICT (id) DO UPDATE SET
    owner_user_id = EXCLUDED.owner_user_id,
    organization_id = EXCLUDED.organization_id,
    plan = EXCLUDED.plan,
    billing_cycle = EXCLUDED.billing_cycle,
    status = EXCLUDED.status,
    can_use_quickstash = EXCLUDED.can_use_quickstash,
    can_use_documents = EXCLUDED.can_use_documents,
    max_locations = EXCLUDED.max_locations,
    max_containers = EXCLUDED.max_containers,
    max_items = EXCLUDED.max_items,
    max_members = EXCLUDED.max_members,
    max_documents = EXCLUDED.max_documents,
    current_period_start = EXCLUDED.current_period_start,
    current_period_end = EXCLUDED.current_period_end,
    updated_at = now();

  -- 3. Insert into public.locations
  INSERT INTO public.locations (id, owner_user_id, organization_id, name, type, address, description)
  VALUES (loc1_id, roald_user_id, org1_id, 'Home Office', 'Room', '123 Main St, Anytown', 'My main workspace')
  ON CONFLICT (id) DO UPDATE SET
    owner_user_id = EXCLUDED.owner_user_id,
    organization_id = EXCLUDED.organization_id,
    name = EXCLUDED.name,
    type = EXCLUDED.type,
    address = EXCLUDED.address,
    description = EXCLUDED.description,
    updated_at = now();

  INSERT INTO public.locations (id, owner_user_id, organization_id, name, type, address, description)
  VALUES (loc2_id, roald_user_id, org1_id, 'Garage', 'Storage', '123 Main St, Anytown', 'Storage for tools and outdoor gear')
  ON CONFLICT (id) DO UPDATE SET
    owner_user_id = EXCLUDED.owner_user_id,
    organization_id = EXCLUDED.organization_id,
    name = EXCLUDED.name,
    type = EXCLUDED.type,
    address = EXCLUDED.address,
    description = EXCLUDED.description,
    updated_at = now();

  INSERT INTO public.locations (id, owner_user_id, organization_id, name, type, address, description)
  VALUES (loc3_id, roald_user_id, org2_id, 'Warehouse A', 'Warehouse', '789 Industrial Way, Metropolis', 'Primary storage facility')
  ON CONFLICT (id) DO UPDATE SET
    owner_user_id = EXCLUDED.owner_user_id,
    organization_id = EXCLUDED.organization_id,
    name = EXCLUDED.name,
    type = EXCLUDED.type,
    address = EXCLUDED.address,
    description = EXCLUDED.description,
    updated_at = now();

  -- 4. Insert into public.containers (including a QuickStash container)
  INSERT INTO public.containers (id, owner_user_id, organization_id, location_id, name, type, color_key, qr_code, description, is_quickstash)
  VALUES (quickstash_container_id, roald_user_id, org1_id, loc1_id, 'QuickStash', 'Virtual', 'blue', 'QS-ROALD', 'Personal quick access container', TRUE)
  ON CONFLICT (id) DO UPDATE SET
    owner_user_id = EXCLUDED.owner_user_id,
    organization_id = EXCLUDED.organization_id,
    location_id = EXCLUDED.location_id,
    name = EXCLUDED.name,
    type = EXCLUDED.type,
    color_key = EXCLUDED.color_key,
    qr_code = EXCLUDED.qr_code,
    description = EXCLUDED.description,
    is_quickstash = EXCLUDED.is_quickstash,
    updated_at = now();

  INSERT INTO public.containers (id, owner_user_id, organization_id, location_id, name, type, color_key, qr_code, description)
  VALUES (container1_id, roald_user_id, org1_id, loc1_id, 'Desk Drawer', 'Drawer', 'red', 'DD-HO', 'Items in my desk drawer')
  ON CONFLICT (id) DO UPDATE SET
    owner_user_id = EXCLUDED.owner_user_id,
    organization_id = EXCLUDED.organization_id,
    location_id = EXCLUDED.location_id,
    name = EXCLUDED.name,
    type = EXCLUDED.type,
    color_key = EXCLUDED.color_key,
    qr_code = EXCLUDED.qr_code,
    description = EXCLUDED.description,
    updated_at = now();

  INSERT INTO public.containers (id, owner_user_id, organization_id, location_id, name, type, color_key, qr_code, description)
  VALUES (container2_id, roald_user_id, org1_id, loc2_id, 'Toolbox', 'Box', 'green', 'TB-GARAGE', 'Various tools for home repairs')
  ON CONFLICT (id) DO UPDATE SET
    owner_user_id = EXCLUDED.owner_user_id,
    organization_id = EXCLUDED.organization_id,
    location_id = EXCLUDED.location_id,
    name = EXCLUDED.name,
    type = EXCLUDED.type,
    color_key = EXCLUDED.color_key,
    qr_code = EXCLUDED.qr_code,
    description = EXCLUDED.description,
    updated_at = now();

  INSERT INTO public.containers (id, owner_user_id, organization_id, location_id, name, type, color_key, qr_code, description)
  VALUES (container3_id, roald_user_id, org2_id, loc3_id, 'Pallet 1A', 'Pallet', 'yellow', 'P1A-WA', 'Electronics inventory')
  ON CONFLICT (id) DO UPDATE SET
    owner_user_id = EXCLUDED.owner_user_id,
    organization_id = EXCLUDED.organization_id,
    location_id = EXCLUDED.location_id,
    name = EXCLUDED.name,
    type = EXCLUDED.type,
    color_key = EXCLUDED.color_key,
    qr_code = EXCLUDED.qr_code,
    description = EXCLUDED.description,
    updated_at = now();

  INSERT INTO public.containers (id, owner_user_id, organization_id, location_id, name, type, color_key, qr_code, description)
  VALUES (container4_id, roald_user_id, org2_id, loc3_id, 'Shelf B3', 'Shelf', 'purple', 'SB3-WA', 'Office supplies')
  ON CONFLICT (id) DO UPDATE SET
    owner_user_id = EXCLUDED.owner_user_id,
    organization_id = EXCLUDED.organization_id,
    location_id = EXCLUDED.location_id,
    name = EXCLUDED.name,
    type = EXCLUDED.type,
    color_key = EXCLUDED.color_key,
    qr_code = EXCLUDED.qr_code,
    description = EXCLUDED.description,
    updated_at = now();

  -- 5. Insert into public.users (profile for roaldmailly@gmail.com)
  INSERT INTO public.users (id, owner_user_id, account_type, display_name, organization_id, subscription_id, default_location_id, quickstash_container_id)
  VALUES (roald_user_id, roald_user_id, 'personal', 'Roald Mailly', org1_id, sub1_id, loc1_id, quickstash_container_id)
  ON CONFLICT (id) DO UPDATE SET
    owner_user_id = EXCLUDED.owner_user_id,
    account_type = EXCLUDED.account_type,
    display_name = EXCLUDED.display_name,
    organization_id = EXCLUDED.organization_id,
    subscription_id = EXCLUDED.subscription_id,
    default_location_id = EXCLUDED.default_location_id,
    quickstash_container_id = EXCLUDED.quickstash_container_id,
    updated_at = now();

  -- 6. Insert into public.members
  -- Create a new user for a member
  SELECT id INTO member_user_id FROM auth.users WHERE email = 'jane.doe@example.com';
  IF member_user_id IS NULL THEN
    SELECT insert_user_to_auth('jane.doe@example.com', 'password123') INTO member_user_id;
  END IF;

  INSERT INTO public.members (id, owner_user_id, member_type, organization_id, role, full_name, email, user_id, invite_status, invited_at)
  VALUES (member1_id, roald_user_id, 'family', org1_id, 'editor', 'Jane Doe', 'jane.doe@example.com', member_user_id, 'accepted', now() - interval '7 days')
  ON CONFLICT (id) DO UPDATE SET
    owner_user_id = EXCLUDED.owner_user_id,
    member_type = EXCLUDED.member_type,
    organization_id = EXCLUDED.organization_id,
    role = EXCLUDED.role,
    full_name = EXCLUDED.full_name,
    email = EXCLUDED.email,
    user_id = EXCLUDED.user_id,
    invite_status = EXCLUDED.invite_status,
    invited_at = EXCLUDED.invited_at,
    updated_at = now();

  INSERT INTO public.members (id, owner_user_id, member_type, organization_id, role, full_name, email, invite_status, invited_at)
  VALUES (member2_id, roald_user_id, 'business', org2_id, 'viewer', 'John Smith', 'john.smith@scanvind.com', 'pending', now() - interval '2 days')
  ON CONFLICT (id) DO UPDATE SET
    owner_user_id = EXCLUDED.owner_user_id,
    member_type = EXCLUDED.member_type,
    organization_id = EXCLUDED.organization_id,
    role = EXCLUDED.role,
    full_name = EXCLUDED.full_name,
    email = EXCLUDED.email,
    invite_status = EXCLUDED.invite_status,
    invited_at = EXCLUDED.invited_at,
    updated_at = now();

  -- 7. Insert into public.items
  INSERT INTO public.items (id, owner_user_id, organization_id, location_id, container_id, name, description, category, quantity, condition, estimated_value, is_quickstash)
  VALUES (item1_id, roald_user_id, org1_id, loc1_id, quickstash_container_id, 'Car Keys', 'Spare car keys for the family car', 'Automotive', 1, 'Good', 50.00, TRUE)
  ON CONFLICT (id) DO UPDATE SET
    owner_user_id = EXCLUDED.owner_user_id,
    organization_id = EXCLUDED.organization_id,
    location_id = EXCLUDED.location_id,
    container_id = EXCLUDED.container_id,
    name = EXCLUDED.name,
    description = EXCLUDED.description,
    category = EXCLUDED.category,
    quantity = EXCLUDED.quantity,
    condition = EXCLUDED.condition,
    estimated_value = EXCLUDED.estimated_value,
    is_quickstash = EXCLUDED.is_quickstash,
    updated_at = now();

  INSERT INTO public.items (id, owner_user_id, organization_id, location_id, container_id, name, description, category, quantity, condition, estimated_value)
  VALUES (item2_id, roald_user_id, org1_id, loc1_id, container1_id, 'USB Drive', '128GB USB 3.0 drive with backups', 'Electronics', 1, 'Excellent', 25.00)
  ON CONFLICT (id) DO UPDATE SET
    owner_user_id = EXCLUDED.owner_user_id,
    organization_id = EXCLUDED.organization_id,
    location_id = EXCLUDED.location_id,
    container_id = EXCLUDED.container_id,
    name = EXCLUDED.name,
    description = EXCLUDED.description,
    category = EXCLUDED.category,
    quantity = EXCLUDED.quantity,
    condition = EXCLUDED.condition,
    estimated_value = EXCLUDED.estimated_value,
    updated_at = now();

  INSERT INTO public.items (id, owner_user_id, organization_id, location_id, container_id, name, description, category, quantity, condition, estimated_value)
  VALUES (item3_id, roald_user_id, org1_id, loc2_id, container2_id, 'Hammer', 'Claw hammer, 16 oz', 'Tools', 1, 'Used', 15.00)
  ON CONFLICT (id) DO UPDATE SET
    owner_user_id = EXCLUDED.owner_user_id,
    organization_id = EXCLUDED.organization_id,
    location_id = EXCLUDED.location_id,
    container_id = EXCLUDED.container_id,
    name = EXCLUDED.name,
    description = EXCLUDED.description,
    category = EXCLUDED.category,
    quantity = EXCLUDED.quantity,
    condition = EXCLUDED.condition,
    estimated_value = EXCLUDED.estimated_value,
    updated_at = now();

  INSERT INTO public.items (id, owner_user_id, organization_id, location_id, container_id, name, description, category, quantity, condition, estimated_value)
  VALUES (item4_id, roald_user_id, org2_id, loc3_id, container3_id, 'Laptop (Model X)', 'New business laptop, sealed in box', 'Electronics', 5, 'New', 1200.00)
  ON CONFLICT (id) DO UPDATE SET
    owner_user_id = EXCLUDED.owner_user_id,
    organization_id = EXCLUDED.organization_id,
    location_id = EXCLUDED.location_id,
    container_id = EXCLUDED.container_id,
    name = EXCLUDED.name,
    description = EXCLUDED.description,
    category = EXCLUDED.category,
    quantity = EXCLUDED.quantity,
    condition = EXCLUDED.condition,
    estimated_value = EXCLUDED.estimated_value,
    updated_at = now();

  -- 8. Insert into public.documents
  INSERT INTO public.documents (id, owner_user_id, organization_id, title, doc_type, description, reminder_at, file_path, file_url, location_id, container_id, item_id)
  VALUES (doc1_id, roald_user_id, org1_id, 'Home Insurance Policy', 'Policy', 'Annual home insurance documents', now() + interval '6 months', 'documents/home_insurance.pdf', 'https://example.com/home_insurance.pdf', loc1_id, container1_id, NULL)
  ON CONFLICT (id) DO UPDATE SET
    owner_user_id = EXCLUDED.owner_user_id,
    organization_id = EXCLUDED.organization_id,
    title = EXCLUDED.title,
    doc_type = EXCLUDED.doc_type,
    description = EXCLUDED.description,
    reminder_at = EXCLUDED.reminder_at,
    file_path = EXCLUDED.file_path,
    file_url = EXCLUDED.file_url,
    location_id = EXCLUDED.location_id,
    container_id = EXCLUDED.container_id,
    item_id = EXCLUDED.item_id,
    updated_at = now();

  -- IMPORTANT: always keep column count == value count.
  -- Some generators include a NULL reminder_at value; by including reminder_at here we stay compatible.
  INSERT INTO public.documents (id, owner_user_id, organization_id, title, doc_type, description, reminder_at, file_path, file_url, location_id, container_id, item_id)
  VALUES (doc2_id, roald_user_id, org2_id, 'Laptop Warranty', 'Warranty', 'Warranty for Laptop (Model X)', NULL, 'documents/laptop_warranty.pdf', 'https://example.com/laptop_warranty.pdf', loc3_id, container3_id, item4_id)
  ON CONFLICT (id) DO UPDATE SET
    owner_user_id = EXCLUDED.owner_user_id,
    organization_id = EXCLUDED.organization_id,
    title = EXCLUDED.title,
    doc_type = EXCLUDED.doc_type,
    description = EXCLUDED.description,
    reminder_at = EXCLUDED.reminder_at,
    file_path = EXCLUDED.file_path,
    file_url = EXCLUDED.file_url,
    location_id = EXCLUDED.location_id,
    container_id = EXCLUDED.container_id,
    item_id = EXCLUDED.item_id,
    updated_at = now();

  -- 9. Insert into public.tags
  INSERT INTO public.tags (owner_user_id, organization_id, name, color)
  VALUES (roald_user_id, org1_id, 'Important', 'red')
  ON CONFLICT (owner_user_id, name) DO UPDATE SET
    organization_id = EXCLUDED.organization_id,
    color = EXCLUDED.color,
    updated_at = now()
  RETURNING id INTO tag1_id;

  INSERT INTO public.tags (owner_user_id, organization_id, name, color)
  VALUES (roald_user_id, org1_id, 'Electronics', 'blue')
  ON CONFLICT (owner_user_id, name) DO UPDATE SET
    organization_id = EXCLUDED.organization_id,
    color = EXCLUDED.color,
    updated_at = now()
  RETURNING id INTO tag2_id;

  INSERT INTO public.tags (owner_user_id, organization_id, name, color)
  VALUES (roald_user_id, org2_id, 'Inventory', 'green')
  ON CONFLICT (owner_user_id, name) DO UPDATE SET
    organization_id = EXCLUDED.organization_id,
    color = EXCLUDED.color,
    updated_at = now()
  RETURNING id INTO tag3_id;

  -- 10. Insert into public.tag_links
  INSERT INTO public.tag_links (id, owner_user_id, organization_id, tag_id, entity_type, entity_id)
  VALUES (public.sample_seed_uuid('sample:tag_link:important:item1:' || roald_user_id::text), roald_user_id, org1_id, tag1_id, 'item', item1_id)
  ON CONFLICT (tag_id, entity_type, entity_id) DO UPDATE SET updated_at = now();

  INSERT INTO public.tag_links (id, owner_user_id, organization_id, tag_id, entity_type, entity_id)
  VALUES (public.sample_seed_uuid('sample:tag_link:electronics:item2:' || roald_user_id::text), roald_user_id, org1_id, tag2_id, 'item', item2_id)
  ON CONFLICT (tag_id, entity_type, entity_id) DO UPDATE SET updated_at = now();

  INSERT INTO public.tag_links (id, owner_user_id, organization_id, tag_id, entity_type, entity_id)
  VALUES (public.sample_seed_uuid('sample:tag_link:important:doc1:' || roald_user_id::text), roald_user_id, org1_id, tag1_id, 'document', doc1_id)
  ON CONFLICT (tag_id, entity_type, entity_id) DO UPDATE SET updated_at = now();

  INSERT INTO public.tag_links (id, owner_user_id, organization_id, tag_id, entity_type, entity_id)
  VALUES (public.sample_seed_uuid('sample:tag_link:inventory:item4:' || roald_user_id::text), roald_user_id, org2_id, tag3_id, 'item', item4_id)
  ON CONFLICT (tag_id, entity_type, entity_id) DO UPDATE SET updated_at = now();

  INSERT INTO public.tag_links (id, owner_user_id, organization_id, tag_id, entity_type, entity_id)
  VALUES (public.sample_seed_uuid('sample:tag_link:electronics:item4:' || roald_user_id::text), roald_user_id, org2_id, tag2_id, 'item', item4_id)
  ON CONFLICT (tag_id, entity_type, entity_id) DO UPDATE SET updated_at = now();

END $$;

-- Re-enable RLS
SET row_level_security.enabled = on;
-- Clear the session variable
SELECT set_config('request.jwt.claims', '', TRUE);