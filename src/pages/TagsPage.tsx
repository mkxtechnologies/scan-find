import { useCallback, useEffect, useState } from "react";
import { Plus, Tag as TagIcon, Trash2 } from "lucide-react";
import { useAuth } from "@/contexts/AuthContext";
import { PageHeading } from "@/components/PageHeading";
import { Sheet } from "@/components/ui/Sheet";
import { EmptyState } from "@/components/ui/EmptyState";
import { createTag, deleteTag, listTags } from "@/services/tagService";
import type { TagRow } from "@/types/database";

export function TagsPage() {
  const { user } = useAuth();
  const [rows, setRows] = useState<TagRow[]>([]);
  const [error, setError] = useState<string | null>(null);
  const [loading, setLoading] = useState(true);
  const [sheetOpen, setSheetOpen] = useState(false);
  const [name, setName] = useState("");
  const [color, setColor] = useState("");
  const [saving, setSaving] = useState(false);

  const reload = useCallback(async () => {
    if (!user) return;
    setLoading(true);
    const res = await listTags(user.id);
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

  async function onCreate(e: React.FormEvent) {
    e.preventDefault();
    if (!user) return;
    setSaving(true);
    const res = await createTag(user.id, name, color || null);
    setSaving(false);
    if (!res.ok) {
      setError(res.message);
      return;
    }
    setSheetOpen(false);
    setName("");
    setColor("");
    void reload();
  }

  async function onDelete(t: TagRow) {
    if (!user) return;
    if (!window.confirm(`Tag “${t.name}” verwijderen?`)) return;
    const res = await deleteTag(user.id, t.id);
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
        title="Tags"
        subtitle="Groeperen en sneller filteren op items en bakken."
        actions={
          <button
            type="button"
            onClick={() => setSheetOpen(true)}
            className="sv-btn-secondary inline-flex h-10 items-center gap-1.5 px-3 text-sm"
          >
            <Plus size={18} />
            Nieuw
          </button>
        }
      />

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
          icon={TagIcon}
          title="Nog geen tags"
          description="Tags helpen je items en bakken te groeperen."
          action={
            <button
              type="button"
              onClick={() => setSheetOpen(true)}
              className="sv-btn-primary inline-flex"
            >
              Tag toevoegen
            </button>
          }
        />
      ) : (
        <ul className="space-y-2">
          {rows.map((t) => (
            <li
              key={t.id}
              className="sv-card flex items-center justify-between gap-2 px-4 py-3"
            >
              <div className="flex items-center gap-2">
                {t.color ? (
                  <span
                    className="h-4 w-4 rounded-full border border-ink-outlineSoft"
                    style={{ backgroundColor: t.color }}
                  />
                ) : null}
                <span className="font-extrabold text-ink">{t.name}</span>
              </div>
              <button
                type="button"
                onClick={() => void onDelete(t)}
                className="text-red-700"
                aria-label="Verwijderen"
              >
                <Trash2 size={18} />
              </button>
            </li>
          ))}
        </ul>
      )}

      <Sheet
        open={sheetOpen}
        onClose={() => setSheetOpen(false)}
        title="Nieuwe tag"
        fullHeight
      >
        <form onSubmit={onCreate} className="space-y-4 pb-6">
          <div>
            <label className="sv-label" htmlFor="tg-name">
              Naam *
            </label>
            <input
              id="tg-name"
              className="sv-input"
              value={name}
              onChange={(e) => setName(e.target.value)}
              required
            />
          </div>
          <div>
            <label className="sv-label" htmlFor="tg-color">
              Kleur (hex, optioneel)
            </label>
            <input
              id="tg-color"
              className="sv-input font-mono text-sm"
              value={color}
              onChange={(e) => setColor(e.target.value)}
              placeholder="#C68B32"
            />
          </div>
          <button type="submit" disabled={saving} className="sv-btn-primary w-full">
            {saving ? "Opslaan…" : "Tag aanmaken"}
          </button>
        </form>
      </Sheet>
    </div>
  );
}
