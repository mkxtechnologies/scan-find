import { useCallback, useEffect, useState } from "react";
import { Link, useParams } from "react-router-dom";
import { Boxes, MapPin, Pencil } from "lucide-react";
import { useAuth } from "@/contexts/AuthContext";
import { PageHeading } from "@/components/PageHeading";
import { Sheet } from "@/components/ui/Sheet";
import { EmptyState } from "@/components/ui/EmptyState";
import {
  getLocation,
  updateLocation,
  setLocationActive,
} from "@/services/locationService";
import { listContainers } from "@/services/containerService";
import type { ContainerRow, LocationRow } from "@/types/database";

export function LocationDetailPage() {
  const { id } = useParams<{ id: string }>();
  const { user } = useAuth();
  const [loc, setLoc] = useState<LocationRow | null>(null);
  const [containers, setContainers] = useState<ContainerRow[]>([]);
  const [error, setError] = useState<string | null>(null);
  const [loading, setLoading] = useState(true);
  const [editOpen, setEditOpen] = useState(false);
  const [editName, setEditName] = useState("");
  const [editAddress, setEditAddress] = useState("");
  const [editDesc, setEditDesc] = useState("");
  const [saving, setSaving] = useState(false);

  const reload = useCallback(async () => {
    if (!user || !id) return;
    setLoading(true);
    const lr = await getLocation(user.id, id);
    if (!lr.ok) {
      setError(lr.message);
      setLoc(null);
      setLoading(false);
      return;
    }
    setLoc(lr.data);
    setEditName(lr.data.name);
    setEditAddress(lr.data.address ?? "");
    setEditDesc(lr.data.description ?? "");
    setError(null);
    const cr = await listContainers(user.id, { locationId: id });
    setContainers(cr.ok ? cr.data : []);
    if (!cr.ok) setError(cr.message);
    setLoading(false);
  }, [user, id]);

  useEffect(() => {
    void reload();
  }, [reload]);

  async function onSaveEdit(e: React.FormEvent) {
    e.preventDefault();
    if (!user || !id) return;
    setSaving(true);
    const res = await updateLocation(user.id, id, {
      name: editName,
      address: editAddress || null,
      description: editDesc || null,
    });
    setSaving(false);
    if (!res.ok) {
      setError(res.message);
      return;
    }
    setLoc(res.data);
    setEditOpen(false);
  }

  async function onDeactivate() {
    if (!user || !id) return;
    if (!window.confirm("Locatie deactiveren? Bakken blijven bestaan.")) return;
    const res = await setLocationActive(user.id, id, false);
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

  if (error || !loc) {
    return (
      <div className="space-y-3">
        <p className="text-sm font-semibold text-red-800">{error}</p>
        <Link to="/locations" className="sv-btn-outline inline-flex">
          Terug
        </Link>
      </div>
    );
  }

  return (
    <div className="space-y-5 animate-fade-in">
      <PageHeading
        title={loc.name}
        subtitle={loc.address ?? undefined}
        actions={
          <button
            type="button"
            onClick={() => setEditOpen(true)}
            className="inline-flex h-10 w-10 shrink-0 items-center justify-center rounded-xl border border-ink-outlineSoft bg-surface-lowest text-brand-primary shadow-sm"
            aria-label="Bewerken"
          >
            <Pencil size={18} />
          </button>
        }
      />

      {loc.description ? (
        <div className="sv-card p-4 text-sm leading-relaxed text-ink-muted">
          {loc.description}
        </div>
      ) : null}

      {!loc.is_active ? (
        <p className="rounded-xl border border-amber-200 bg-amber-50 px-3 py-2 text-xs font-bold text-amber-900">
          Deze locatie is inactief.
        </p>
      ) : null}

      <div className="flex flex-wrap gap-2">
        <Link
          to={`/containers?locationId=${loc.id}`}
          className="sv-btn-primary inline-flex flex-1 min-w-[140px] justify-center"
        >
          <Boxes size={16} />
          Nieuwe bak
        </Link>
        <button
          type="button"
          onClick={onDeactivate}
          className="sv-btn-outline text-red-800"
        >
          Deactiveren
        </button>
      </div>

      <section>
        <div className="mb-2 flex items-center gap-2">
          <Boxes size={18} className="text-brand-primary" />
          <p className="text-[13px] font-extrabold text-ink">Bakken op deze locatie</p>
        </div>
        {containers.length === 0 ? (
          <EmptyState
            icon={MapPin}
            title="Nog geen bakken"
            description="Voeg een bak toe via de knop hierboven."
            action={
              <Link
                to={`/containers?locationId=${loc.id}`}
                className="sv-btn-secondary inline-flex"
              >
                Bak toevoegen
              </Link>
            }
          />
        ) : (
          <ul className="space-y-2">
            {containers.map((c) => (
              <li key={c.id}>
                <Link
                  to={`/containers/${c.id}`}
                  className="sv-card flex items-center justify-between p-4"
                >
                  <span className="font-extrabold text-ink">{c.name}</span>
                </Link>
              </li>
            ))}
          </ul>
        )}
      </section>

      <Sheet
        open={editOpen}
        onClose={() => setEditOpen(false)}
        title="Locatie bewerken"
      >
        <form onSubmit={onSaveEdit} className="space-y-4 pb-4">
          <div>
            <label className="sv-label" htmlFor="el-name">
              Naam
            </label>
            <input
              id="el-name"
              className="sv-input"
              value={editName}
              onChange={(e) => setEditName(e.target.value)}
              required
            />
          </div>
          <div>
            <label className="sv-label" htmlFor="el-addr">
              Adres
            </label>
            <input
              id="el-addr"
              className="sv-input"
              value={editAddress}
              onChange={(e) => setEditAddress(e.target.value)}
            />
          </div>
          <div>
            <label className="sv-label" htmlFor="el-desc">
              Beschrijving
            </label>
            <textarea
              id="el-desc"
              className="sv-input min-h-[88px]"
              value={editDesc}
              onChange={(e) => setEditDesc(e.target.value)}
            />
          </div>
          <button type="submit" disabled={saving} className="sv-btn-primary w-full">
            {saving ? "Opslaan…" : "Opslaan"}
          </button>
        </form>
      </Sheet>
    </div>
  );
}
