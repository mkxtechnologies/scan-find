import { useEffect, useState } from "react";
import { Link } from "react-router-dom";
import { MapPin, Boxes, Package, FileText, Tag, Zap } from "lucide-react";
import { useAuth } from "@/contexts/AuthContext";
import { loadDashboardSummary } from "@/services/dashboardService";
import type { ContainerRow } from "@/types/database";

export function DashboardPage() {
  const { user } = useAuth();
  const [counts, setCounts] = useState<{
    locations: number;
    containers: number;
    items: number;
  } | null>(null);
  const [recent, setRecent] = useState<ContainerRow[]>([]);
  const [error, setError] = useState<string | null>(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    if (!user) return;
    let cancelled = false;
    void (async () => {
      setLoading(true);
      const res = await loadDashboardSummary(user.id);
      if (cancelled) return;
      if (!res.ok) {
        setError(res.message);
        setCounts({ locations: 0, containers: 0, items: 0 });
        setRecent([]);
      } else {
        setError(null);
        setCounts({
          locations: res.data.locationCount,
          containers: res.data.containerCount,
          items: res.data.itemCount,
        });
        setRecent(res.data.recentContainers);
      }
      setLoading(false);
    })();
    return () => {
      cancelled = true;
    };
  }, [user]);

  const displayName =
    user?.user_metadata?.display_name ??
    user?.user_metadata?.full_name ??
    user?.email?.split("@")[0] ??
    "daar";

  return (
    <div className="space-y-6 animate-fade-in">
      <section className="sv-card p-5">
        <p className="sv-section-label">Overzicht</p>
        <h1 className="mt-1 text-xl font-black text-ink">
          Hoi, {displayName}
        </h1>
        <p className="mt-1 text-sm text-ink-muted">
          Hier zie je hoeveel data er aan je account hangt.
        </p>
      </section>

      {error ? (
        <div
          role="alert"
          className="rounded-xl border border-amber-200 bg-amber-50 px-3 py-2 text-sm font-semibold text-amber-950"
        >
          {error}
        </div>
      ) : null}

      <section className="grid grid-cols-2 gap-2 sm:grid-cols-3">
        <StatCard
          icon={MapPin}
          label="Locaties"
          value={loading ? "…" : String(counts?.locations ?? 0)}
        />
        <StatCard
          icon={Boxes}
          label="Bakken"
          value={loading ? "…" : String(counts?.containers ?? 0)}
        />
        <StatCard
          icon={Package}
          label="Items"
          value={loading ? "…" : String(counts?.items ?? 0)}
        />
      </section>

      <section className="grid grid-cols-2 gap-2">
        <Link
          to="/quick-stash"
          className="sv-card flex flex-col gap-2 p-4 transition hover:border-brand-secondary/50"
        >
          <Zap className="text-brand-secondary" size={22} />
          <span className="text-sm font-extrabold text-ink">QuickStash</span>
        </Link>
        <Link
          to="/documents"
          className="sv-card flex flex-col gap-2 p-4 transition hover:border-brand-primary/35"
        >
          <FileText className="text-brand-primary" size={22} />
          <span className="text-sm font-extrabold text-ink">Documenten</span>
        </Link>
        <Link
          to="/tags"
          className="sv-card flex flex-col gap-2 p-4 transition hover:border-brand-primary/35"
        >
          <Tag className="text-brand-primary" size={22} />
          <span className="text-sm font-extrabold text-ink">Tags</span>
        </Link>
        <Link
          to="/locations"
          className="sv-card flex flex-col gap-2 p-4 transition hover:border-brand-primary/35"
        >
          <MapPin className="text-brand-primary" size={22} />
          <span className="text-sm font-extrabold text-ink">Locaties</span>
        </Link>
      </section>

      <section>
        <div className="mb-2 flex items-center justify-between">
          <p className="sv-section-label">Recent bijgewerkt</p>
          <Link
            to="/containers"
            className="text-xs font-bold text-brand-primary hover:underline"
          >
            Alle bakken
          </Link>
        </div>
        {loading ? (
          <p className="text-sm text-ink-muted">Laden…</p>
        ) : recent.length === 0 ? (
          <div className="sv-card p-4 text-sm text-ink-muted">
            Nog geen bakken. Voeg een{" "}
            <Link to="/locations" className="font-bold text-brand-primary">
              locatie
            </Link>{" "}
            en{" "}
            <Link to="/containers" className="font-bold text-brand-primary">
              bak
            </Link>{" "}
            toe.
          </div>
        ) : (
          <ul className="space-y-2">
            {recent.map((c) => (
              <li key={c.id}>
                <Link
                  to={`/containers/${c.id}`}
                  className="sv-card flex items-center justify-between p-3.5 transition hover:border-brand-primary/35"
                >
                  <span className="font-extrabold text-ink">{c.name}</span>
                  <span className="text-xs font-semibold text-ink-muted">
                    {new Date(c.updated_at).toLocaleDateString("nl-NL")}
                  </span>
                </Link>
              </li>
            ))}
          </ul>
        )}
      </section>
    </div>
  );
}

function StatCard({
  icon: Icon,
  label,
  value,
}: {
  icon: typeof MapPin;
  label: string;
  value: string;
}) {
  return (
    <div className="sv-card flex flex-col items-center gap-1 p-3 text-center">
      <Icon className="text-brand-primary" size={20} />
      <span className="text-2xl font-black text-ink">{value}</span>
      <span className="text-[10px] font-bold uppercase tracking-wide text-ink-muted">
        {label}
      </span>
    </div>
  );
}
