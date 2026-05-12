import { supabase } from "@/lib/supabase";
import { fail, ok, type DbResult } from "@/lib/dbResult";
import type { SubscriptionRow } from "@/types/database";

export async function getSubscriptionForOwner(
  ownerUserId: string,
): Promise<DbResult<SubscriptionRow | null>> {
  const { data, error } = await supabase
    .from("subscriptions")
    .select("*")
    .eq("owner_user_id", ownerUserId)
    .order("updated_at", { ascending: false })
    .limit(1)
    .maybeSingle();
  if (error) return fail(error.message);
  return ok((data ?? null) as SubscriptionRow | null);
}
