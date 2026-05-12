import { supabase } from "@/lib/supabase";
import { fail, ok, type DbResult } from "@/lib/dbResult";
import type { UserRow } from "@/types/database";

export async function getUserRow(
  userId: string,
): Promise<DbResult<UserRow | null>> {
  const { data, error } = await supabase
    .from("users")
    .select("*")
    .eq("id", userId)
    .maybeSingle();
  if (error) return fail(error.message);
  return ok((data ?? null) as UserRow | null);
}

export async function updateUserProfile(
  userId: string,
  patch: Partial<Pick<UserRow, "display_name" | "default_location_id">>,
): Promise<DbResult<UserRow>> {
  const { data, error } = await supabase
    .from("users")
    .update({ ...patch, updated_at: new Date().toISOString() })
    .eq("id", userId)
    .select("*")
    .single();
  if (error) return fail(error.message);
  return ok(data as UserRow);
}

export async function setQuickstashContainerId(
  userId: string,
  containerId: string,
): Promise<DbResult<void>> {
  const { error } = await supabase
    .from("users")
    .update({
      quickstash_container_id: containerId,
      updated_at: new Date().toISOString(),
    })
    .eq("id", userId);
  if (error) return fail(error.message);
  return ok(undefined);
}
