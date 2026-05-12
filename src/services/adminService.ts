import { supabase } from "@/lib/supabase";
import { fail, ok, type DbResult } from "@/lib/dbResult";

export type AdminCounts = {
  users: number;
  locations: number;
  containers: number;
  items: number;
  documents: number;
};

export async function fetchAdminCounts(): Promise<DbResult<AdminCounts>> {
  const [u, l, c, i, d] = await Promise.all([
    supabase.from("users").select("id", { count: "exact", head: true }),
    supabase.from("locations").select("id", { count: "exact", head: true }),
    supabase.from("containers").select("id", { count: "exact", head: true }),
    supabase.from("items").select("id", { count: "exact", head: true }),
    supabase.from("documents").select("id", { count: "exact", head: true }),
  ]);
  if (u.error) return fail(u.error.message);
  if (l.error) return fail(l.error.message);
  if (c.error) return fail(c.error.message);
  if (i.error) return fail(i.error.message);
  if (d.error) return fail(d.error.message);
  return ok({
    users: u.count ?? 0,
    locations: l.count ?? 0,
    containers: c.count ?? 0,
    items: i.count ?? 0,
    documents: d.count ?? 0,
  });
}
