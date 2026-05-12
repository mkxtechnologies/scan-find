/**
 * Minimal Supabase Database typings for Scan & Vind.
 *
 * Mirrors the SQL schema (see supabase_tables.sql in git history). We keep the
 * shapes loose where the backend may evolve so the UI layer stays forgiving.
 */

export type AccountType = "personal" | "business";
export type PlanId = "free" | "plus" | "pro" | "business";
export type EntityType =
  | "location"
  | "container"
  | "item"
  | "document"
  | "quickstash";

export interface UserRow {
  id: string;
  owner_user_id: string;
  account_type: AccountType;
  display_name: string | null;
  organization_id: string | null;
  subscription_id: string | null;
  default_location_id: string | null;
  quickstash_container_id: string | null;
  created_at: string;
  updated_at: string;
}

export interface SubscriptionRow {
  id: string;
  owner_user_id: string;
  organization_id: string | null;
  plan: PlanId;
  billing_cycle: string | null;
  status: string;
  apple_product_id: string | null;
  apple_original_transaction_id: string | null;
  apple_subscription_group_id: string | null;
  current_period_start: string | null;
  current_period_end: string | null;
  renewal_at: string | null;
  can_use_quickstash: boolean;
  can_use_documents: boolean;
  max_locations: number;
  max_containers: number;
  max_items: number;
  max_members: number;
  max_documents: number;
  created_at: string;
  updated_at: string;
}

export interface LocationRow {
  id: string;
  owner_user_id: string;
  organization_id: string | null;
  name: string;
  type: string | null;
  address: string | null;
  image_url: string | null;
  description: string | null;
  is_active: boolean;
  created_at: string;
  updated_at: string;
}

export interface ContainerRow {
  id: string;
  owner_user_id: string;
  organization_id: string | null;
  location_id: string;
  name: string;
  type: string | null;
  color_key: string | null;
  size: string | null;
  qr_code: string | null;
  zone: string | null;
  image_url: string | null;
  description: string | null;
  is_archived: boolean;
  is_quickstash: boolean;
  created_at: string;
  updated_at: string;
}

export interface ItemRow {
  id: string;
  owner_user_id: string;
  organization_id: string | null;
  location_id: string;
  container_id: string;
  name: string;
  description: string | null;
  category: string | null;
  quantity: number;
  condition: string | null;
  estimated_value: number | null;
  image_url: string | null;
  status: string;
  is_quickstash: boolean;
  created_at: string;
  updated_at: string;
}

export interface DocumentRow {
  id: string;
  owner_user_id: string;
  organization_id: string | null;
  title: string;
  doc_type: string | null;
  description: string | null;
  reminder_at: string | null;
  file_path: string | null;
  file_url: string | null;
  location_id: string | null;
  container_id: string | null;
  item_id: string | null;
  is_archived: boolean;
  created_at: string;
  updated_at: string;
}

export interface TagRow {
  id: string;
  owner_user_id: string;
  organization_id: string | null;
  name: string;
  color: string | null;
  created_at: string;
  updated_at: string;
}

export interface TagLinkRow {
  id: string;
  owner_user_id: string;
  organization_id: string | null;
  tag_id: string;
  entity_type: EntityType;
  entity_id: string;
  created_at: string;
  updated_at: string;
}

export interface Database {
  public: {
    Tables: {
      users: {
        Row: UserRow;
        Insert: Partial<UserRow> & Pick<UserRow, "id" | "owner_user_id">;
        Update: Partial<UserRow>;
      };
      subscriptions: {
        Row: SubscriptionRow;
        Insert: Partial<SubscriptionRow> &
          Pick<SubscriptionRow, "owner_user_id">;
        Update: Partial<SubscriptionRow>;
      };
      locations: {
        Row: LocationRow;
        Insert: Partial<LocationRow> &
          Pick<LocationRow, "owner_user_id" | "name">;
        Update: Partial<LocationRow>;
      };
      containers: {
        Row: ContainerRow;
        Insert: Partial<ContainerRow> &
          Pick<ContainerRow, "owner_user_id" | "name" | "location_id">;
        Update: Partial<ContainerRow>;
      };
      items: {
        Row: ItemRow;
        Insert: Partial<ItemRow> &
          Pick<
            ItemRow,
            "owner_user_id" | "name" | "container_id" | "location_id"
          >;
        Update: Partial<ItemRow>;
      };
      documents: {
        Row: DocumentRow;
        Insert: Partial<DocumentRow> &
          Pick<DocumentRow, "owner_user_id" | "title">;
        Update: Partial<DocumentRow>;
      };
      tags: {
        Row: TagRow;
        Insert: Partial<TagRow> & Pick<TagRow, "owner_user_id" | "name">;
        Update: Partial<TagRow>;
      };
      tag_links: {
        Row: TagLinkRow;
        Insert: Partial<TagLinkRow> &
          Pick<TagLinkRow, "owner_user_id" | "tag_id" | "entity_type" | "entity_id">;
        Update: Partial<TagLinkRow>;
      };
    };
    Views: Record<string, never>;
    Functions: Record<string, never>;
    Enums: Record<string, never>;
    CompositeTypes: Record<string, never>;
  };
}
