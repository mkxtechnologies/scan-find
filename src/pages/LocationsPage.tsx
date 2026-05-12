import { useCallback, useEffect, useState } from "react";
import { Link } from "react-router-dom";
import { MapPin, Plus } from "lucide-react";
import { useAuth } from "@/contexts/AuthContext";
import { PageHeading } from "@/components/PageHeading";
import { Sheet } from "@/components/ui/Sheet";
import { EmptyState } from "@/components/ui/EmptyState";
import {
  createLocation,
  listActiveLocations,
} from "@/services/locationService";
import type { LocationRow } from "@/types/database";

export function LocationsPage() {
  const { user } = useAuth();
  const [rows, setRows] = useState<LocationRow[]>([]);
  const [error, setError] = useState<string | null>(null);
  const [loading, setLoading] = useState(true);
  const [sheetOpen, setSheetOpen] = useState(false);
  const [name, setName] = useState("");
  const [address, setAddress] = useState("");
  const [description, setDescription] = useState("");
  const [saving, setSaving] = useState(false);

  const reload = useCallback(async () => {
    if (!user) return;
    setLoading(true);
    const res = await listActiveLocations(user.id);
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
    const res = await createLocation(user.id, {
      name,
      address: address || null,
      description: description || null,
    });
    setSaving(false);
    if (!res.ok) {
      setError(res.message);
      return;
    }
    setSheetOpen(false);
    setName("");
    setAddress("");
    setDescription("");
    void reload();
  }

  if (loading) {
    return (
      <div className="flex flex-1 flex-col items-center justify-center py-16">
        <div className="h-9 w-9 animate-spin rounded-full border-2 border-brand-primary border-t-transparent" />
        <p className="mt-3 text-sm font-semibold text-ink-muted">
          Locaties laden…
        </p>
      </div>
    );
  }

  return (
    <div className="space-y-5 animate-fade-in">
      <PageHeading
        title="Locaties"
        subtitle="Thuis, schuur, kantoor — elke plek waar je bakken hebt staan."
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
          icon={MapPin}
          title="Nog geen locaties"
          description="Voeg je eerste locatie toe (bijv. thuis, schuur, kantoor)."
          action={
            <button
              type="button"
              onClick={() => setSheetOpen(true)}
              className="sv-btn-primary inline-flex"
            >
              Locatie toevoegen
            </button>
          }
        />
      ) : (
        <ul className="space-y-2">
          {rows.map((loc) => (
            <li key={loc.id}>
              <Link
                to={`/locations/${loc.id}`}
                className="sv-card block p-4 transition hover:border-brand-primary/35"
              >
                <p className="font-extrabold text-ink">{loc.name}</p>
                {loc.address ? (
                  <p className="mt-1 text-sm text-ink-muted">{loc.address}</p>
                ) : null}
              </Link>
            </li>
          ))}
        </ul>
      )}

      <Sheet
        open={sheetOpen}
        onClose={() => setSheetOpen(false)}
        title="Nieuwe locatie"
        fullHeight
      >
        <form onSubmit={onCreate} className="space-y-4 pb-6">
          <div>
            <label className="sv-label" htmlFor="nl-name">
              Naam *
            </label>
            <input
              id="nl-name"
              className="sv-input"
              value={name}
              onChange={(e) => setName(e.target.value)}
              required
              placeholder="Bijv. Thuis"
            />
          </div>
          <div>
            <label className="sv-label" htmlFor="nl-addr">
              Adres
            </label>
            <input
              id="nl-addr"
              className="sv-input"
              value={address}
              onChange={(e) => setAddress(e.target.value)}
            />
          </div>
          <div>
            <label className="sv-label" htmlFor="nl-desc">
              Beschrijving
            </label>
            <textarea
              id="nl-desc"
              className="sv-input min-h-[88px]"
              value={description}
              onChange={(e) => setDescription(e.target.value)}
            />
          </div>
          <button type="submit" disabled={saving} className="sv-btn-primary w-full">
            {saving ? "Opslaan…" : "Locatie aanmaken"}
          </button>
        </form>
      </Sheet>
    </div>
  );
}
