import { useEffect, useState } from "react";
import { Search as SearchIcon } from "lucide-react";
import { useAuth } from "@/contexts/AuthContext";
import { supabase } from "@/lib/supabase";
import type { ItemRow } from "@/types/database";
import { EmptyState } from "@/components/ui/EmptyState";

export function SearchPage() {
  const { user } = useAuth();
  const [q, setQ] = useState("");
  const [results, setResults] = useState<ItemRow[]>([]);
  const [error, setError] = useState<string | null>(null);
  const [loading, setLoading] = useState(false);

  useEffect(() => {
    if (!user) return;
    const term = q.trim();
    if (term.length < 2) {
      setResults([]);
      setError(null);
      return;
    }

    let cancelled = false;
    const t = window.setTimeout(() => {
      void (async () => {
        setLoading(true);
        const { data, error: qError } = await supabase
          .from("items")
          .select("*")
          .eq("owner_user_id", user.id)
          .ilike("name", `%${term}%`)
          .order("name", { ascending: true })
          .limit(50);
        if (cancelled) return;
        if (qError) {
          setError(qError.message);
          setResults([]);
        } else {
          setError(null);
          setResults((data ?? []) as ItemRow[]);
        }
        setLoading(false);
      })();
    }, 300);

    return () => {
      cancelled = true;
      window.clearTimeout(t);
    };
  }, [q, user]);

  return (
    <div className="space-y-4 animate-fade-in">
      <div>
        <label htmlFor="search-q" className="sv-label">
          Zoek op itemnaam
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

      {!loading && q.trim().length >= 2 && results.length === 0 ? (
        <EmptyState
          icon={SearchIcon}
          title="Geen resultaten"
          description="Probeer een andere zoekterm of controleer of items in je account staan."
        />
      ) : null}

      {results.length > 0 ? (
        <ul className="space-y-2">
          {results.map((it) => (
            <li key={it.id} className="sv-card px-4 py-3">
              <p className="font-extrabold text-ink">{it.name}</p>
              <p className="text-xs text-ink-muted">
                Bak-ID: {it.container_id.slice(0, 8)}…
              </p>
            </li>
          ))}
        </ul>
      ) : null}
    </div>
  );
}
