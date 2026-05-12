import { supabase } from "@/lib/supabase";
import { fail, ok, type DbResult } from "@/lib/dbResult";
import type { ItemRow } from "@/types/database";

export async function listItemsInContainer(
  ownerUserId: string,
  containerId: string,
): Promise<DbResult<ItemRow[]>> {
  const { data, error } = await supabase
    .from("items")
    .select("*")
    .eq("owner_user_id", ownerUserId)
    .eq("container_id", containerId)
    .order("name", { ascending: true });
  if (error) return fail(error.message);
  return ok((data ?? []) as ItemRow[]);
}

export async function getItem(
  ownerUserId: string,
  itemId: string,
): Promise<DbResult<ItemRow>> {
  const { data, error } = await supabase
    .from("items")
    .select("*")
    .eq("owner_user_id", ownerUserId)
    .eq("id", itemId)
    .maybeSingle();
  if (error) return fail(error.message);
  if (!data) return fail("Item niet gevonden.");
  return ok(data as ItemRow);
}

export async function createItem(
  ownerUserId: string,
  input: {
    containerId: string;
    locationId: string;
    name: string;
    quantity?: number;
    description?: string | null;
    category?: string | null;
    isQuickstash?: boolean;
  },
): Promise<DbResult<ItemRow>> {
  const { data, error } = await supabase
    .from("items")
    .insert({
      owner_user_id: ownerUserId,
      container_id: input.containerId,
      location_id: input.locationId,
      name: input.name.trim(),
      quantity: input.quantity ?? 1,
      description: input.description?.trim() || null,
      category: input.category?.trim() || null,
      status: "active",
      is_quickstash: input.isQuickstash ?? false,
    })
    .select("*")
    .single();
  if (error) return fail(error.message);
  return ok(data as ItemRow);
}

export async function updateItem(
  ownerUserId: string,
  itemId: string,
  patch: Partial<
    Pick<
      ItemRow,
      | "name"
      | "description"
      | "category"
      | "quantity"
      | "condition"
      | "estimated_value"
      | "image_url"
      | "status"
      | "container_id"
      | "location_id"
      | "is_quickstash"
    >
  >,
): Promise<DbResult<ItemRow>> {
  const { data, error } = await supabase
    .from("items")
    .update({ ...patch, updated_at: new Date().toISOString() })
    .eq("owner_user_id", ownerUserId)
    .eq("id", itemId)
    .select("*")
    .single();
  if (error) return fail(error.message);
  return ok(data as ItemRow);
}

export async function deleteItem(
  ownerUserId: string,
  itemId: string,
): Promise<DbResult<void>> {
  const { error } = await supabase
    .from("items")
    .delete()
    .eq("owner_user_id", ownerUserId)
    .eq("id", itemId);
  if (error) return fail(error.message);
  return ok(undefined);
}

export async function listQuickstashItems(
  ownerUserId: string,
  quickstashContainerId: string,
): Promise<DbResult<ItemRow[]>> {
  const { data, error } = await supabase
    .from("items")
    .select("*")
    .eq("owner_user_id", ownerUserId)
    .eq("container_id", quickstashContainerId)
    .order("updated_at", { ascending: false });
  if (error) return fail(error.message);
  return ok((data ?? []) as ItemRow[]);
}
