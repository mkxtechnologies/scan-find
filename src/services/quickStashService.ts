import { createContainer, getContainer } from "@/services/containerService";
import { listActiveLocations } from "@/services/locationService";
import { getUserRow, setQuickstashContainerId } from "@/services/userService";
import { fail, ok, type DbResult } from "@/lib/dbResult";

/**
 * Returns the QuickStash container id for this user, creating the container
 * (and linking it on `users`) when missing.
 */
export async function ensureQuickStashContainer(
  ownerUserId: string,
): Promise<DbResult<{ containerId: string }>> {
  const profileRes = await getUserRow(ownerUserId);
  if (!profileRes.ok) return profileRes;
  const profile = profileRes.data;

  const existingId = profile?.quickstash_container_id ?? null;
  if (existingId) {
    const c = await getContainer(ownerUserId, existingId);
    if (c.ok && c.data.is_quickstash) {
      return ok({ containerId: c.data.id });
    }
  }

  const locs = await listActiveLocations(ownerUserId);
  if (!locs.ok) return locs;
  const locationId =
    profile?.default_location_id ?? locs.data[0]?.id ?? null;
  if (!locationId) {
    return fail("Maak eerst een actieve locatie aan voor QuickStash.");
  }

  const created = await createContainer(ownerUserId, {
    locationId,
    name: "QuickStash",
    description: "Snel tijdelijk parkeren van items.",
    isQuickstash: true,
  });
  if (!created.ok) return created;

  if (profile) {
    const link = await setQuickstashContainerId(ownerUserId, created.data.id);
    if (!link.ok) return link;
  }

  return ok({ containerId: created.data.id });
}
