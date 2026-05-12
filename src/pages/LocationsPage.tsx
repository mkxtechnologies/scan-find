import { useEffect, useState } from "react";
import { Link } from "react-router-dom";
import { MapPin } from "lucide-react";
import { useAuth } from "@/contexts/AuthContext";
import { supabase } from "@/lib/supabase";
import type { LocationRow } from "@/types/database";
import { EmptyState } from "@/components/ui/EmptyState";

export function LocationsPage() {
  const { user } = useAuth();
  const [rows, setRows] = useState<LocationRow[]>([]);
  const [error, setError] = useState<string | null>(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    if (!user) return;
    let cancelled = false;
    void (async () => {
      setLoading(true);
      const { data, error: qError } = await supabase
        .from("locations")
        .select("*")
        .eq("owner_user_id", user.id)
        .eq("is_active", true)
        .order("name", { ascending: true });
      if (cancelled) return;
      if (qError) {
        setError(qError.message);
        setRows([]);
      } else {
        setError(null);
        setRows((data ?? []) as LocationRow[]);
      }
      setLoading(false);
    })();
    return () => {
      cancelled = true;
    };
  }, [user]);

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

  if (error) {
    return (
      <div
        role="alert"
        className="rounded-xl border border-red-200 bg-red-50 px-3 py-3 text-sm font-semibold text-red-900"
      >
        {error}
      </div>
    );
  }

  if (rows.length === 0) {
    return (
      <EmptyState
        icon={MapPin}
        title="Nog geen locaties"
        description="Voeg locaties toe in Supabase of wacht op de volledige beheerflow in de app."
      />
    );
  }

  return (
    <ul className="space-y-2 animate-fade-in">
      {rows.map((loc) => (
        <li key={loc.id} className="sv-card p-4">
          <p className="font-extrabold text-ink">{loc.name}</p>
          {loc.address ? (
            <p className="mt-1 text-sm text-ink-muted">{loc.address}</p>
          ) : null}
          <Link
            to="/containers"
            className="mt-3 inline-block text-xs font-bold text-brand-primary hover:underline"
          >
            Bekijk bakken
          </Link>
        </li>
      ))}
    </ul>
  );
}
