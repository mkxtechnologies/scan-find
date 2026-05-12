import { useEffect, useState } from "react";
import { Link } from "react-router-dom";
import { Boxes } from "lucide-react";
import { useAuth } from "@/contexts/AuthContext";
import { supabase } from "@/lib/supabase";
import type { ContainerRow } from "@/types/database";
import { EmptyState } from "@/components/ui/EmptyState";

export function ContainersPage() {
  const { user } = useAuth();
  const [rows, setRows] = useState<ContainerRow[]>([]);
  const [error, setError] = useState<string | null>(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    if (!user) return;
    let cancelled = false;
    void (async () => {
      setLoading(true);
      const { data, error: qError } = await supabase
        .from("containers")
        .select("*")
        .eq("owner_user_id", user.id)
        .eq("is_archived", false)
        .order("name", { ascending: true });
      if (cancelled) return;
      if (qError) {
        setError(qError.message);
        setRows([]);
      } else {
        setError(null);
        setRows((data ?? []) as ContainerRow[]);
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
        <p className="mt-3 text-sm font-semibold text-ink-muted">Bakken laden…</p>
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
        icon={Boxes}
        title="Nog geen bakken"
        description="Zodra je bakken toevoegt in Supabase (of via een volgende app-fase), verschijnen ze hier."
      />
    );
  }

  return (
    <ul className="space-y-2 animate-fade-in">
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
            {c.qr_code ? (
              <span className="sv-chip max-w-[120px] truncate font-mono text-[10px]">
                QR
              </span>
            ) : null}
          </Link>
        </li>
      ))}
    </ul>
  );
}
