import { supabase } from "@/lib/supabase";
import { fail, ok, type DbResult } from "@/lib/dbResult";
import type { ContainerRow } from "@/types/database";

export type ListContainersFilter = {
  locationId?: string;
  includeArchived?: boolean;
};

export async function listContainers(
  ownerUserId: string,
  filter: ListContainersFilter = {},
): Promise<DbResult<ContainerRow[]>> {
  let q = supabase
    .from("containers")
    .select("*")
    .eq("owner_user_id", ownerUserId)
    .order("name", { ascending: true });
  if (!filter.includeArchived) {
    q = q.eq("is_archived", false);
  }
  if (filter.locationId) {
    q = q.eq("location_id", filter.locationId);
  }
  const { data, error } = await q;
  if (error) return fail(error.message);
  return ok((data ?? []) as ContainerRow[]);
}

export async function getContainer(
  ownerUserId: string,
  containerId: string,
): Promise<DbResult<ContainerRow>> {
  const { data, error } = await supabase
    .from("containers")
    .select("*")
    .eq("owner_user_id", ownerUserId)
    .eq("id", containerId)
    .maybeSingle();
  if (error) return fail(error.message);
  if (!data) return fail("Bak niet gevonden.");
  return ok(data as ContainerRow);
}

function newQrValue(): string {
  return `sv-${crypto.randomUUID()}`;
}

export async function createContainer(
  ownerUserId: string,
  input: {
    locationId: string;
    name: string;
    zone?: string | null;
    description?: string | null;
    type?: string | null;
    qrCode?: string | null;
    isQuickstash?: boolean;
  },
): Promise<DbResult<ContainerRow>> {
  const qr = input.qrCode?.trim() || newQrValue();
  const { data, error } = await supabase
    .from("containers")
    .insert({
      owner_user_id: ownerUserId,
      location_id: input.locationId,
      name: input.name.trim(),
      zone: input.zone?.trim() || null,
      description: input.description?.trim() || null,
      type: input.type?.trim() || null,
      qr_code: qr,
      is_archived: false,
      is_quickstash: Boolean(input.isQuickstash),
    })
    .select("*")
    .single();
  if (error) return fail(error.message);
  return ok(data as ContainerRow);
}

export async function updateContainer(
  ownerUserId: string,
  containerId: string,
  patch: Partial<
    Pick<
      ContainerRow,
      | "name"
      | "description"
      | "zone"
      | "type"
      | "color_key"
      | "size"
      | "image_url"
      | "qr_code"
    >
  >,
): Promise<DbResult<ContainerRow>> {
  const { data, error } = await supabase
    .from("containers")
    .update({ ...patch, updated_at: new Date().toISOString() })
    .eq("owner_user_id", ownerUserId)
    .eq("id", containerId)
    .select("*")
    .single();
  if (error) return fail(error.message);
  return ok(data as ContainerRow);
}

export async function setContainerArchived(
  ownerUserId: string,
  containerId: string,
  archived: boolean,
): Promise<DbResult<void>> {
  const { error } = await supabase
    .from("containers")
    .update({ is_archived: archived, updated_at: new Date().toISOString() })
    .eq("owner_user_id", ownerUserId)
    .eq("id", containerId);
  if (error) return fail(error.message);
  return ok(undefined);
}

export async function findContainerByQr(
  ownerUserId: string,
  qrCode: string,
): Promise<DbResult<ContainerRow | null>> {
  const { data, error } = await supabase
    .from("containers")
    .select("*")
    .eq("owner_user_id", ownerUserId)
    .eq("qr_code", qrCode.trim())
    .maybeSingle();
  if (error) return fail(error.message);
  return ok((data ?? null) as ContainerRow | null);
}
