import { useEffect, useState } from "react";
import { Link } from "react-router-dom";
import { Boxes, Search as SearchIcon } from "lucide-react";
import { useAuth } from "@/contexts/AuthContext";
import { PageHeading } from "@/components/PageHeading";
import { searchItemsAndContainers } from "@/services/searchService";
import type { ContainerRow, ItemRow } from "@/types/database";
import { EmptyState } from "@/components/ui/EmptyState";

export function SearchPage() {
  const { user } = useAuth();
  const [q, setQ] = useState("");
  const [items, setItems] = useState<ItemRow[]>([]);
  const [containers, setContainers] = useState<ContainerRow[]>([]);
  const [error, setError] = useState<string | null>(null);
  const [loading, setLoading] = useState(false);

  useEffect(() => {
    if (!user) return;
    const term = q.trim();
    if (term.length < 2) {
      setItems([]);
      setContainers([]);
      setError(null);
      return;
    }

    let cancelled = false;
    const t = window.setTimeout(() => {
      void (async () => {
        setLoading(true);
        const res = await searchItemsAndContainers(user.id, term);
        if (cancelled) return;
        if (!res.ok) {
          setError(res.message);
          setItems([]);
          setContainers([]);
        } else {
          setError(null);
          setItems(res.data.items);
          setContainers(res.data.containers);
        }
        setLoading(false);
      })();
    }, 300);

    return () => {
      cancelled = true;
      window.clearTimeout(t);
    };
  }, [q, user]);

  const hasHits = items.length > 0 || containers.length > 0;

  return (
    <div className="space-y-5 animate-fade-in">
      <PageHeading
        title="Zoeken"
        subtitle="Doorzoek je items en bakken op naam (minimaal 2 tekens)."
      />

      <div>
        <label htmlFor="search-q" className="sv-label">
          Zoekterm
        </label>
        <div className="relative">
          <SearchIcon
            className="pointer-events-none absolute left-3 top-1/2 -translate-y-1/2 text-ink-muted"
            size={18}
          />
          <input
            id="search-q"
            type="search"
            value={q}
            onChange={(e) => setQ(e.target.value)}
            placeholder="Minimaal 2 tekens…"
            className="sv-input pl-10"
            autoComplete="off"
          />
        </div>
      </div>

      {error ? (
        <p className="text-sm font-semibold text-red-800">{error}</p>
      ) : null}

      {q.trim().length > 0 && q.trim().length < 2 ? (
        <p className="text-sm text-ink-muted">Typ minstens 2 tekens om te zoeken.</p>
      ) : null}

      {loading ? (
        <p className="text-sm text-ink-muted">Zoeken…</p>
      ) : null}

      {!loading && q.trim().length >= 2 && !hasHits ? (
        <EmptyState
          icon={SearchIcon}
          title="Geen resultaten"
          description="Probeer een andere term of voeg data toe in je account."
        />
      ) : null}

      {containers.length > 0 ? (
        <section>
          <p className="sv-section-label mb-2">Bakken</p>
          <ul className="space-y-2">
            {containers.map((c) => (
              <li key={c.id}>
                <Link
                  to={`/containers/${c.id}`}
                  className="sv-card flex items-center gap-2 px-4 py-3"
                >
                  <Boxes size={18} className="text-brand-primary" />
                  <span className="font-extrabold text-ink">{c.name}</span>
                </Link>
              </li>
            ))}
          </ul>
        </section>
      ) : null}

      {items.length > 0 ? (
        <section>
          <p className="sv-section-label mb-2">Items</p>
          <ul className="space-y-2">
            {items.map((it) => (
              <li key={it.id}>
                <Link
                  to={`/containers/${it.container_id}`}
                  className="sv-card block px-4 py-3"
                >
                  <p className="font-extrabold text-ink">{it.name}</p>
                  <p className="text-xs text-ink-muted">Tap om bij de bak te komen</p>
                </Link>
              </li>
            ))}
          </ul>
        </section>
      ) : null}
    </div>
  );
}
