import { supabase } from "@/lib/supabase";
import { fail, ok, type DbResult } from "@/lib/dbResult";
import type { ContainerRow } from "@/types/database";

export type DashboardSummary = {
  locationCount: number;
  containerCount: number;
  itemCount: number;
  recentContainers: ContainerRow[];
};

export async function loadDashboardSummary(
  ownerUserId: string,
): Promise<DbResult<DashboardSummary>> {
  const [loc, con, itm, recentRes] = await Promise.all([
    supabase
      .from("locations")
      .select("id", { count: "exact", head: true })
      .eq("owner_user_id", ownerUserId)
      .eq("is_active", true),
    supabase
      .from("containers")
      .select("id", { count: "exact", head: true })
      .eq("owner_user_id", ownerUserId)
      .eq("is_archived", false),
    supabase
      .from("items")
      .select("id", { count: "exact", head: true })
      .eq("owner_user_id", ownerUserId),
    supabase
      .from("containers")
      .select("*")
      .eq("owner_user_id", ownerUserId)
      .eq("is_archived", false)
      .order("updated_at", { ascending: false })
      .limit(5),
  ]);

  if (loc.error) return fail(loc.error.message);
  if (con.error) return fail(con.error.message);
  if (itm.error) return fail(itm.error.message);
  if (recentRes.error) return fail(recentRes.error.message);

  return ok({
    locationCount: loc.count ?? 0,
    containerCount: con.count ?? 0,
    itemCount: itm.count ?? 0,
    recentContainers: (recentRes.data ?? []) as ContainerRow[],
  });
}
