import { useEffect, useState } from "react";
import { Link, useParams } from "react-router-dom";
import { MapPin, Package } from "lucide-react";
import { useAuth } from "@/contexts/AuthContext";
import { supabase } from "@/lib/supabase";
import type { ContainerRow, ItemRow } from "@/types/database";

export function ContainerDetailPage() {
  const { id } = useParams<{ id: string }>();
  const { user } = useAuth();
  const [container, setContainer] = useState<ContainerRow | null>(null);
  const [items, setItems] = useState<ItemRow[]>([]);
  const [error, setError] = useState<string | null>(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    if (!user || !id) return;
    let cancelled = false;
    void (async () => {
      setLoading(true);
      const { data: c, error: cErr } = await supabase
        .from("containers")
        .select("*")
        .eq("id", id)
        .eq("owner_user_id", user.id)
        .maybeSingle();
      if (cancelled) return;
      if (cErr || !c) {
        setError(cErr?.message ?? "Bak niet gevonden.");
        setContainer(null);
        setItems([]);
        setLoading(false);
        return;
      }
      setContainer(c as ContainerRow);
      setError(null);
      const { data: its, error: iErr } = await supabase
        .from("items")
        .select("*")
        .eq("container_id", id)
        .eq("owner_user_id", user.id)
        .order("name", { ascending: true });
      if (cancelled) return;
      if (iErr) {
        setError(iErr.message);
        setItems([]);
      } else {
        setItems((its ?? []) as ItemRow[]);
      }
      setLoading(false);
    })();
    return () => {
      cancelled = true;
    };
  }, [user, id]);

  if (loading) {
    return (
      <div className="flex flex-1 flex-col items-center justify-center py-16">
        <div className="h-9 w-9 animate-spin rounded-full border-2 border-brand-primary border-t-transparent" />
      </div>
    );
  }

  if (error || !container) {
    return (
      <div className="space-y-4">
        <p className="text-sm font-semibold text-red-800">{error}</p>
        <Link to="/containers" className="sv-btn-outline inline-flex">
          Terug naar bakken
        </Link>
      </div>
    );
  }

  return (
    <div className="space-y-5 animate-fade-in">
      <section className="sv-card p-5">
        <h1 className="text-xl font-black text-ink">{container.name}</h1>
        {container.description ? (
          <p className="mt-2 text-sm text-ink-muted">{container.description}</p>
        ) : null}
        <div className="mt-3 flex flex-wrap gap-2 text-xs font-semibold text-ink-muted">
          {container.qr_code ? (
            <span className="sv-chip font-mono">QR: {container.qr_code}</span>
          ) : null}
          {container.is_quickstash ? (
            <span className="sv-chip-selected">QuickStash</span>
          ) : null}
        </div>
      </section>

      <section>
        <div className="mb-2 flex items-center gap-2">
          <Package size={18} className="text-brand-primary" />
          <p className="text-[13px] font-extrabold text-ink">Items in deze bak</p>
        </div>
        {items.length === 0 ? (
          <p className="text-sm text-ink-muted">Nog geen items in deze bak.</p>
        ) : (
          <ul className="space-y-2">
            {items.map((it) => (
              <li key={it.id} className="sv-card px-4 py-3">
                <p className="font-extrabold text-ink">{it.name}</p>
                {it.quantity !== 1 ? (
                  <p className="text-xs text-ink-muted">Aantal: {it.quantity}</p>
                ) : null}
              </li>
            ))}
          </ul>
        )}
      </section>

      <Link
        to="/locations"
        className="inline-flex items-center gap-2 text-sm font-bold text-brand-primary"
      >
        <MapPin size={16} />
        Locaties
      </Link>
    </div>
  );
}
