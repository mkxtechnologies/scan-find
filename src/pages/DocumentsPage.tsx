import { useCallback, useEffect, useState } from "react";
import { FileText, Trash2 } from "lucide-react";
import { useAuth } from "@/contexts/AuthContext";
import { PageHeading } from "@/components/PageHeading";
import { EmptyState } from "@/components/ui/EmptyState";
import { archiveDocument, listDocuments } from "@/services/documentService";
import type { DocumentRow } from "@/types/database";

export function DocumentsPage() {
  const { user } = useAuth();
  const [rows, setRows] = useState<DocumentRow[]>([]);
  const [error, setError] = useState<string | null>(null);
  const [loading, setLoading] = useState(true);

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
    <div className="space-y-5 animate-fade-in">
      <PageHeading
        title="Documenten"
        subtitle="Bonnetjes, handleidingen en andere bestanden die bij je spullen horen."
      />

      <div className="sv-info-panel space-y-2">
        <p>
          <strong>Upload (later): bestanden in de cloud</strong>
        </p>
        <p>
          In Supabase zit <strong>Storage</strong>: dat is een plek om bestanden (PDF,
          foto, …) op te slaan, los van je gewone databasetabellen. Een{" "}
          <strong>bucket</strong> is daar een soort map met eigen{" "}
          <strong>toegangsregels</strong> (wie mag uploaden, lezen of verwijderen).
        </p>
        <p>
          Zodra we die bucket en policies voor je project hebben ingericht, komt hier
          een uploadknop. Tot die tijd kun je wél documenten in de lijst zien die al een
          bestandslink hebben — zonder nieuwe uploads.
        </p>
      </div>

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
          description="Zodra er rijen met een bestandslink in je database staan, verschijnen ze hier. Bestanden uploaden schakelen we later in via Supabase Storage."
        />
      ) : (
        <ul className="space-y-2">
          {rows.map((doc) => (
            <li
              key={doc.id}
              className="sv-card flex items-start justify-between gap-2 p-4"
            >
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
                ) : (
                  <p className="mt-2 text-xs text-ink-muted">
                    Nog geen bestand gekoppeld
                  </p>
                )}
              </div>
              <button
                type="button"
                onClick={() => void onArchive(doc)}
                className="shrink-0 rounded-lg p-2 text-red-700 hover:bg-red-50"
                aria-label="Archiveren"
              >
                <Trash2 size={18} />
              </button>
            </li>
          ))}
        </ul>
      )}
    </div>
  );
}
