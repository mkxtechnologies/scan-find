import { supabase } from "@/lib/supabase";
import { fail, ok, type DbResult } from "@/lib/dbResult";
import type { LocationRow } from "@/types/database";

export async function listActiveLocations(
  ownerUserId: string,
): Promise<DbResult<LocationRow[]>> {
  const { data, error } = await supabase
    .from("locations")
    .select("*")
    .eq("owner_user_id", ownerUserId)
    .eq("is_active", true)
    .order("name", { ascending: true });
  if (error) return fail(error.message);
  return ok((data ?? []) as LocationRow[]);
}

export async function listAllLocations(
  ownerUserId: string,
): Promise<DbResult<LocationRow[]>> {
  const { data, error } = await supabase
    .from("locations")
    .select("*")
    .eq("owner_user_id", ownerUserId)
    .order("is_active", { ascending: false })
    .order("name", { ascending: true });
  if (error) return fail(error.message);
  return ok((data ?? []) as LocationRow[]);
}

export async function getLocation(
  ownerUserId: string,
  locationId: string,
): Promise<DbResult<LocationRow>> {
  const { data, error } = await supabase
    .from("locations")
    .select("*")
    .eq("owner_user_id", ownerUserId)
    .eq("id", locationId)
    .maybeSingle();
  if (error) return fail(error.message);
  if (!data) return fail("Locatie niet gevonden.");
  return ok(data as LocationRow);
}

export async function createLocation(
  ownerUserId: string,
  input: { name: string; address?: string | null; description?: string | null },
): Promise<DbResult<LocationRow>> {
  const { data, error } = await supabase
    .from("locations")
    .insert({
      owner_user_id: ownerUserId,
      name: input.name.trim(),
      address: input.address?.trim() || null,
      description: input.description?.trim() || null,
      is_active: true,
    })
    .select("*")
    .single();
  if (error) return fail(error.message);
  return ok(data as LocationRow);
}

export async function updateLocation(
  ownerUserId: string,
  locationId: string,
  patch: Partial<
    Pick<LocationRow, "name" | "address" | "description" | "type" | "image_url">
  >,
): Promise<DbResult<LocationRow>> {
  const { data, error } = await supabase
    .from("locations")
    .update({ ...patch, updated_at: new Date().toISOString() })
    .eq("owner_user_id", ownerUserId)
    .eq("id", locationId)
    .select("*")
    .single();
  if (error) return fail(error.message);
  return ok(data as LocationRow);
}

export async function setLocationActive(
  ownerUserId: string,
  locationId: string,
  isActive: boolean,
): Promise<DbResult<void>> {
  const { error } = await supabase
    .from("locations")
    .update({ is_active: isActive, updated_at: new Date().toISOString() })
    .eq("owner_user_id", ownerUserId)
    .eq("id", locationId);
  if (error) return fail(error.message);
  return ok(undefined);
}
