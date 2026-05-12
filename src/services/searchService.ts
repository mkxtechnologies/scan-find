import { supabase } from "@/lib/supabase";
import { fail, ok, type DbResult } from "@/lib/dbResult";
import type { ContainerRow, ItemRow } from "@/types/database";

export type SearchHit = {
  items: ItemRow[];
  containers: ContainerRow[];
};

export async function searchItemsAndContainers(
  ownerUserId: string,
  term: string,
): Promise<DbResult<SearchHit>> {
  const q = term.trim();
  if (q.length < 2) {
    return ok({ items: [], containers: [] });
  }
  const pattern = `%${q.replace(/%/g, "\\%")}%`;

  const [itemsRes, containersRes] = await Promise.all([
    supabase
      .from("items")
      .select("*")
      .eq("owner_user_id", ownerUserId)
      .ilike("name", pattern)
      .order("name", { ascending: true })
      .limit(40),
    supabase
      .from("containers")
      .select("*")
      .eq("owner_user_id", ownerUserId)
      .eq("is_archived", false)
      .ilike("name", pattern)
      .order("name", { ascending: true })
      .limit(40),
  ]);

  if (itemsRes.error) return fail(itemsRes.error.message);
  if (containersRes.error) return fail(containersRes.error.message);

  return ok({
    items: (itemsRes.data ?? []) as ItemRow[],
    containers: (containersRes.data ?? []) as ContainerRow[],
  });
}
