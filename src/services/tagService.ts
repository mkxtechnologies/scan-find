import { supabase } from "@/lib/supabase";
import { fail, ok, type DbResult } from "@/lib/dbResult";
import type { EntityType, TagLinkRow, TagRow } from "@/types/database";

export async function listTags(ownerUserId: string): Promise<DbResult<TagRow[]>> {
  const { data, error } = await supabase
    .from("tags")
    .select("*")
    .eq("owner_user_id", ownerUserId)
    .order("name", { ascending: true });
  if (error) return fail(error.message);
  return ok((data ?? []) as TagRow[]);
}

export async function createTag(
  ownerUserId: string,
  name: string,
  color?: string | null,
): Promise<DbResult<TagRow>> {
  const { data, error } = await supabase
    .from("tags")
    .insert({
      owner_user_id: ownerUserId,
      name: name.trim(),
      color: color?.trim() || null,
    })
    .select("*")
    .single();
  if (error) return fail(error.message);
  return ok(data as TagRow);
}

export async function deleteTag(
  ownerUserId: string,
  tagId: string,
): Promise<DbResult<void>> {
  const { error } = await supabase
    .from("tags")
    .delete()
    .eq("owner_user_id", ownerUserId)
    .eq("id", tagId);
  if (error) return fail(error.message);
  return ok(undefined);
}

export async function listTagLinksForEntity(
  ownerUserId: string,
  entityType: EntityType,
  entityId: string,
): Promise<DbResult<TagLinkRow[]>> {
  const { data, error } = await supabase
    .from("tag_links")
    .select("*")
    .eq("owner_user_id", ownerUserId)
    .eq("entity_type", entityType)
    .eq("entity_id", entityId);
  if (error) return fail(error.message);
  return ok((data ?? []) as TagLinkRow[]);
}

export async function addTagLink(
  ownerUserId: string,
  tagId: string,
  entityType: EntityType,
  entityId: string,
): Promise<DbResult<TagLinkRow>> {
  const { data, error } = await supabase
    .from("tag_links")
    .insert({
      owner_user_id: ownerUserId,
      tag_id: tagId,
      entity_type: entityType,
      entity_id: entityId,
    })
    .select("*")
    .single();
  if (error) return fail(error.message);
  return ok(data as TagLinkRow);
}

export async function removeTagLink(
  ownerUserId: string,
  linkId: string,
): Promise<DbResult<void>> {
  const { error } = await supabase
    .from("tag_links")
    .delete()
    .eq("owner_user_id", ownerUserId)
    .eq("id", linkId);
  if (error) return fail(error.message);
  return ok(undefined);
}
