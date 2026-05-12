import { useCallback, useEffect, useMemo, useState } from "react";
import { Link, useNavigate, useSearchParams } from "react-router-dom";
import { Boxes, Plus } from "lucide-react";
import { useAuth } from "@/contexts/AuthContext";
import { PageHeading } from "@/components/PageHeading";
import { Sheet } from "@/components/ui/Sheet";
import { EmptyState } from "@/components/ui/EmptyState";
import { listActiveLocations } from "@/services/locationService";
import { createContainer, listContainers } from "@/services/containerService";
import type { ContainerRow, LocationRow } from "@/types/database";

export function ContainersPage() {
  const { user } = useAuth();
  const [params, setParams] = useSearchParams();
  const navigate = useNavigate();
  const filterLocationId = params.get("locationId") ?? undefined;

  const [rows, setRows] = useState<ContainerRow[]>([]);
  const [locations, setLocations] = useState<LocationRow[]>([]);
  const [error, setError] = useState<string | null>(null);
  const [loading, setLoading] = useState(true);
  const [sheetOpen, setSheetOpen] = useState(false);
  const [name, setName] = useState("");
  const [zone, setZone] = useState("");
  const [description, setDescription] = useState("");
  const [pickLocationId, setPickLocationId] = useState("");
  const [saving, setSaving] = useState(false);

  const reload = useCallback(async () => {
    if (!user) return;
    setLoading(true);
    const [lr, cr] = await Promise.all([
      listActiveLocations(user.id),
      listContainers(user.id, {
        locationId: filterLocationId,
        includeArchived: false,
      }),
    ]);
    if (!lr.ok) setError(lr.message);
    else {
      setLocations(lr.data);
      setError(null);
    }
    if (!cr.ok) {
      setError(cr.message);
      setRows([]);
    } else {
      setRows(cr.data);
    }
    setLoading(false);
  }, [user, filterLocationId]);

  useEffect(() => {
    void reload();
  }, [reload]);

  const defaultPick = useMemo(() => {
    if (filterLocationId) return filterLocationId;
    return locations[0]?.id ?? "";
  }, [filterLocationId, locations]);

  useEffect(() => {
    if (sheetOpen && !pickLocationId && defaultPick) {
      setPickLocationId(defaultPick);
    }
  }, [sheetOpen, pickLocationId, defaultPick]);

  async function onCreate(e: React.FormEvent) {
    e.preventDefault();
    if (!user) return;
    const locId = pickLocationId || defaultPick;
    if (!locId) {
      setError("Maak eerst een locatie aan.");
      return;
    }
    setSaving(true);
    const res = await createContainer(user.id, {
      locationId: locId,
      name,
      zone: zone || null,
      description: description || null,
    });
    setSaving(false);
    if (!res.ok) {
      setError(res.message);
      return;
    }
    setSheetOpen(false);
    setName("");
    setZone("");
    setDescription("");
    setPickLocationId("");
    void reload();
  }

  function clearLocationFilter() {
    params.delete("locationId");
    setParams(params);
  }

  if (loading) {
    return (
      <div className="flex flex-1 flex-col items-center justify-center py-16">
        <div className="h-9 w-9 animate-spin rounded-full border-2 border-brand-primary border-t-transparent" />
        <p className="mt-3 text-sm font-semibold text-ink-muted">Bakken laden…</p>
      </div>
    );
  }

  const filterLabel = locations.find((l) => l.id === filterLocationId)?.name;

  return (
    <div className="space-y-5 animate-fade-in">
      <PageHeading
        title="Mijn bakken"
        subtitle="Elke bak hoort bij een locatie en kan een eigen QR-code hebben."
        actions={
          <button
            type="button"
            onClick={() => {
              setPickLocationId(filterLocationId ?? defaultPick);
              setSheetOpen(true);
            }}
            className="sv-btn-secondary inline-flex h-10 items-center gap-1.5 px-3 text-sm"
          >
            <Plus size={18} />
            Nieuw
          </button>
        }
      />

      {filterLocationId ? (
        <div className="flex flex-wrap items-center gap-2">
          <span className="sv-chip">
            Locatie: {filterLabel ?? filterLocationId.slice(0, 8)}…
          </span>
          <button
            type="button"
            onClick={clearLocationFilter}
            className="text-xs font-bold text-brand-primary underline"
          >
            Filter wissen
          </button>
        </div>
      ) : null}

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
          icon={Boxes}
          title="Nog geen bakken"
          description="Voeg een bak toe op een locatie om items te kunnen organiseren."
          action={
            <button
              type="button"
              onClick={() => {
                setPickLocationId(defaultPick);
                setSheetOpen(true);
              }}
              className="sv-btn-primary inline-flex"
            >
              Bak toevoegen
            </button>
          }
        />
      ) : (
        <ul className="space-y-2">
          {rows.map((c) => (
            <li key={c.id}>
              <Link
                to={`/containers/${c.id}`}
                className="sv-card flex items-center justify-between p-4 transition hover:border-brand-primary/35"
              >
                <div>
                  <p className="font-extrabold text-ink">{c.name}</p>
                  {c.zone ? (
                    <p className="text-xs font-semibold text-ink-muted">{c.zone}</p>
                  ) : null}
                </div>
                {c.is_quickstash ? (
                  <span className="sv-chip-selected text-[10px]">QuickStash</span>
                ) : c.qr_code ? (
                  <span className="sv-chip font-mono text-[10px]">QR</span>
                ) : null}
              </Link>
            </li>
          ))}
        </ul>
      )}

      <div className="flex justify-center">
        <Link to="/locations" className="text-sm font-bold text-brand-primary">
          Naar locaties
        </Link>
      </div>

      <Sheet
        open={sheetOpen}
        onClose={() => setSheetOpen(false)}
        title="Nieuwe bak"
        fullHeight
      >
        <form onSubmit={onCreate} className="space-y-4 pb-6">
          <div>
            <label className="sv-label" htmlFor="nc-loc">
              Locatie *
            </label>
            <select
              id="nc-loc"
              className="sv-input"
              value={pickLocationId || defaultPick}
              onChange={(e) => setPickLocationId(e.target.value)}
              required
            >
              {locations.length === 0 ? (
                <option value="">— geen locatie —</option>
              ) : (
                locations.map((l) => (
                  <option key={l.id} value={l.id}>
                    {l.name}
                  </option>
                ))
              )}
            </select>
            {locations.length === 0 ? (
              <button
                type="button"
                className="mt-2 text-sm font-bold text-brand-primary underline"
                onClick={() => navigate("/locations")}
              >
                Eerst locatie aanmaken
              </button>
            ) : null}
          </div>
          <div>
            <label className="sv-label" htmlFor="nc-name">
              Naam bak *
            </label>
            <input
              id="nc-name"
              className="sv-input"
              value={name}
              onChange={(e) => setName(e.target.value)}
              required
            />
          </div>
          <div>
            <label className="sv-label" htmlFor="nc-zone">
              Zone / plek
            </label>
            <input
              id="nc-zone"
              className="sv-input"
              value={zone}
              onChange={(e) => setZone(e.target.value)}
              placeholder="Bijv. zolder"
            />
          </div>
          <div>
            <label className="sv-label" htmlFor="nc-desc">
              Beschrijving
            </label>
            <textarea
              id="nc-desc"
              className="sv-input min-h-[80px]"
              value={description}
              onChange={(e) => setDescription(e.target.value)}
            />
          </div>
          <button
            type="submit"
            disabled={saving || locations.length === 0}
            className="sv-btn-primary w-full"
          >
            {saving ? "Opslaan…" : "Bak aanmaken"}
          </button>
        </form>
      </Sheet>
    </div>
  );
}
