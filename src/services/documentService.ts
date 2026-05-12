/**
 * Document files in Supabase Storage. `uploadDocument` is ready for when the
 * Storage bucket + RLS policies are configured; the UI upload flow is parked until then.
 */
import { supabase } from "@/lib/supabase";
import { fail, ok, type DbResult } from "@/lib/dbResult";
import type { DocumentRow } from "@/types/database";

export function documentsBucket(): string {
  return import.meta.env.VITE_SUPABASE_DOCUMENTS_BUCKET ?? "documents";
}

export async function listDocuments(
  ownerUserId: string,
): Promise<DbResult<DocumentRow[]>> {
  const { data, error } = await supabase
    .from("documents")
    .select("*")
    .eq("owner_user_id", ownerUserId)
    .eq("is_archived", false)
    .order("created_at", { ascending: false });
  if (error) return fail(error.message);
  return ok((data ?? []) as DocumentRow[]);
}

export async function uploadDocument(
  ownerUserId: string,
  file: File,
  title: string,
  meta?: {
    docType?: string | null;
    description?: string | null;
    locationId?: string | null;
    containerId?: string | null;
    itemId?: string | null;
  },
): Promise<DbResult<DocumentRow>> {
  const bucket = documentsBucket();
  const cleanTitle = title.trim() || file.name;

  const { data: row, error: insErr } = await supabase
    .from("documents")
    .insert({
      owner_user_id: ownerUserId,
      title: cleanTitle,
      doc_type: meta?.docType?.trim() || null,
      description: meta?.description?.trim() || null,
      location_id: meta?.locationId ?? null,
      container_id: meta?.containerId ?? null,
      item_id: meta?.itemId ?? null,
    })
    .select("*")
    .single();

  if (insErr) return fail(insErr.message);
  const doc = row as DocumentRow;

  const path = `${ownerUserId}/${doc.id}/${file.name}`;
  const { error: upErr } = await supabase.storage
    .from(bucket)
    .upload(path, file, { upsert: true, contentType: file.type || undefined });

  if (upErr) {
    await supabase
      .from("documents")
      .delete()
      .eq("id", doc.id)
      .eq("owner_user_id", ownerUserId);
    return fail(upErr.message);
  }

  const { data: pub } = supabase.storage.from(bucket).getPublicUrl(path);

  const { data: updated, error: updErr } = await supabase
    .from("documents")
    .update({
      file_path: path,
      file_url: pub.publicUrl,
      updated_at: new Date().toISOString(),
    })
    .eq("id", doc.id)
    .eq("owner_user_id", ownerUserId)
    .select("*")
    .single();

  if (updErr) return fail(updErr.message);
  return ok(updated as DocumentRow);
}

export async function archiveDocument(
  ownerUserId: string,
  documentId: string,
  archived: boolean,
): Promise<DbResult<void>> {
  const { error } = await supabase
    .from("documents")
    .update({ is_archived: archived, updated_at: new Date().toISOString() })
    .eq("owner_user_id", ownerUserId)
    .eq("id", documentId);
  if (error) return fail(error.message);
  return ok(undefined);
}
