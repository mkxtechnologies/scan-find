import { useCallback, useEffect, useState } from "react";
import { FileText, Plus, Trash2 } from "lucide-react";
import { useAuth } from "@/contexts/AuthContext";
import { Sheet } from "@/components/ui/Sheet";
import { EmptyState } from "@/components/ui/EmptyState";
import {
  archiveDocument,
  listDocuments,
  uploadDocument,
} from "@/services/documentService";
import type { DocumentRow } from "@/types/database";

export function DocumentsPage() {
  const { user } = useAuth();
  const [rows, setRows] = useState<DocumentRow[]>([]);
  const [error, setError] = useState<string | null>(null);
  const [loading, setLoading] = useState(true);
  const [sheetOpen, setSheetOpen] = useState(false);
  const [title, setTitle] = useState("");
  const [file, setFile] = useState<File | null>(null);
  const [uploading, setUploading] = useState(false);

  const reload = useCallback(async () => {
    if (!user) return;
    setLoading(true);
    const res = await listDocuments(user.id);
    if (!res.ok) {
      setError(res.message);
      setRows([]);
    } else {
      setError(null);
      setRows(res.data);
    }
    setLoading(false);
  }, [user]);

  useEffect(() => {
    void reload();
  }, [reload]);

  async function onUpload(e: React.FormEvent) {
    e.preventDefault();
    if (!user || !file) return;
    setUploading(true);
    const res = await uploadDocument(user.id, file, title || file.name);
    setUploading(false);
    if (!res.ok) {
      setError(res.message);
      return;
    }
    setSheetOpen(false);
    setTitle("");
    setFile(null);
    void reload();
  }

  async function onArchive(doc: DocumentRow) {
    if (!user) return;
    if (!window.confirm(`“${doc.title}” archiveren?`)) return;
    const res = await archiveDocument(user.id, doc.id, true);
    if (!res.ok) {
      setError(res.message);
      return;
    }
    void reload();
  }

  if (loading) {
    return (
      <div className="flex flex-1 justify-center py-16">
        <div className="h-9 w-9 animate-spin rounded-full border-2 border-brand-primary border-t-transparent" />
      </div>
    );
  }

  return (
    <div className="space-y-4 animate-fade-in">
      <div className="flex items-center justify-between gap-2">
        <h1 className="text-lg font-black text-ink">Documenten</h1>
        <button
          type="button"
          onClick={() => setSheetOpen(true)}
          className="sv-btn-secondary inline-flex h-10 items-center gap-1.5 px-3 text-sm"
        >
          <Plus size={18} />
          Upload
        </button>
      </div>

      <p className="text-xs text-ink-muted">
        Bestanden gaan naar Supabase Storage (bucket:{" "}
        <span className="font-mono">
          {import.meta.env.VITE_SUPABASE_DOCUMENTS_BUCKET ?? "documents"}
        </span>
        ). Zorg dat deze bucket bestaat en policies kloppen.
      </p>

      {error ? (
        <div
          role="alert"
          className="rounded-xl border border-red-200 bg-red-50 px-3 py-2 text-sm font-semibold text-red-900"
        >
          {error}
        </div>
      ) : null}

      {rows.length === 0 ? (
        <EmptyState
          icon={FileText}
          title="Nog geen documenten"
          description="Upload bonnetjes, handleidingen of andere bestanden."
          action={
            <button
              type="button"
              onClick={() => setSheetOpen(true)}
              className="sv-btn-primary inline-flex"
            >
              Bestand uploaden
            </button>
          }
        />
      ) : (
        <ul className="space-y-2">
          {rows.map((doc) => (
            <li key={doc.id} className="sv-card flex items-start justify-between gap-2 p-4">
              <div className="min-w-0">
                <p className="font-extrabold text-ink">{doc.title}</p>
                <p className="text-xs text-ink-muted">
                  {new Date(doc.created_at).toLocaleString("nl-NL")}
                </p>
                {doc.file_url ? (
                  <a
                    href={doc.file_url}
                    target="_blank"
                    rel="noreferrer"
                    className="mt-2 inline-block text-xs font-bold text-brand-primary underline"
                  >
                    Open bestand
                  </a>
                ) : null}
              </div>
              <button
                type="button"
                onClick={() => void onArchive(doc)}
                className="shrink-0 text-red-700"
                aria-label="Archiveren"
              >
                <Trash2 size={18} />
              </button>
            </li>
          ))}
        </ul>
      )}

      <Sheet open={sheetOpen} onClose={() => setSheetOpen(false)} title="Upload" fullHeight>
        <form onSubmit={onUpload} className="space-y-4 pb-6">
          <div>
            <label className="sv-label" htmlFor="du-title">
              Titel
            </label>
            <input
              id="du-title"
              className="sv-input"
              value={title}
              onChange={(e) => setTitle(e.target.value)}
              placeholder="Optioneel — standaard bestandsnaam"
            />
          </div>
          <div>
            <label className="sv-label" htmlFor="du-file">
              Bestand *
            </label>
            <input
              id="du-file"
              type="file"
              className="sv-input py-2 text-sm"
              onChange={(e) => setFile(e.target.files?.[0] ?? null)}
              required
            />
          </div>
          <button
            type="submit"
            disabled={uploading || !file}
            className="sv-btn-primary w-full"
          >
            {uploading ? "Uploaden…" : "Uploaden"}
          </button>
        </form>
      </Sheet>
    </div>
  );
}
