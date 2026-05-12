import { useEffect, useState } from "react";
import { Link } from "react-router-dom";
import { MapPin, Boxes, Package } from "lucide-react";
import { useAuth } from "@/contexts/AuthContext";
import { supabase } from "@/lib/supabase";
import type { ContainerRow } from "@/types/database";

type Counts = {
  locations: number;
  containers: number;
  items: number;
};

export function DashboardPage() {
  const { user } = useAuth();
  const [counts, setCounts] = useState<Counts | null>(null);
  const [recent, setRecent] = useState<ContainerRow[]>([]);
  const [error, setError] = useState<string | null>(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    if (!user) return;

    let cancelled = false;
    const uid = user.id;

    void (async () => {
      setError(null);
      try {
        const [loc, con, itm, recentRes] = await Promise.all([
          supabase
            .from("locations")
            .select("id", { count: "exact", head: true })
            .eq("owner_user_id", uid),
          supabase
            .from("containers")
            .select("id", { count: "exact", head: true })
            .eq("owner_user_id", uid)
            .eq("is_archived", false),
          supabase
            .from("items")
            .select("id", { count: "exact", head: true })
            .eq("owner_user_id", uid),
          supabase
            .from("containers")
            .select("*")
            .eq("owner_user_id", uid)
            .eq("is_archived", false)
            .order("updated_at", { ascending: false })
            .limit(5),
        ]);

        if (cancelled) return;

        if (loc.error || con.error || itm.error) {
          setError(
            loc.error?.message ||
              con.error?.message ||
              itm.error?.message ||
              "Kon geen overzicht laden.",
          );
          setCounts({ locations: 0, containers: 0, items: 0 });
        } else {
          setCounts({
            locations: loc.count ?? 0,
            containers: con.count ?? 0,
            items: itm.count ?? 0,
          });
        }

        if (recentRes.error) {
          setRecent([]);
        } else {
          setRecent((recentRes.data ?? []) as ContainerRow[]);
        }
      } finally {
        if (!cancelled) setLoading(false);
      }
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

      <section className="grid grid-cols-3 gap-2">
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
            Nog geen bakken. Voeg straks een locatie en bak toe vanuit{" "}
            <Link to="/containers" className="font-bold text-brand-primary">
              Mijn bakken
            </Link>
            .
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
