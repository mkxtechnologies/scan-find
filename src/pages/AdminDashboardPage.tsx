import { useEffect, useState } from "react";
import { useAuth } from "@/contexts/AuthContext";
import { SUPER_ADMIN_EMAIL } from "@/lib/supabase";
import { fetchAdminCounts } from "@/services/adminService";

export function AdminDashboardPage() {
  const { user } = useAuth();
  const [counts, setCounts] = useState<{
    users: number;
    locations: number;
    containers: number;
    items: number;
    documents: number;
  } | null>(null);
  const [error, setError] = useState<string | null>(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    void (async () => {
      setLoading(true);
      const res = await fetchAdminCounts();
      if (!res.ok) {
        setError(res.message);
        setCounts(null);
      } else {
        setError(null);
        setCounts(res.data);
      }
      setLoading(false);
    })();
  }, []);

  return (
    <div className="space-y-6 animate-fade-in">
      <section className="sv-card p-5">
        <p className="sv-section-label">Beheer</p>
        <h1 className="mt-1 text-xl font-black text-ink">Admin</h1>
        <p className="mt-2 text-sm text-ink-muted">
          Ingelogd als <span className="font-bold text-ink">{user?.email}</span>.
          Alleen het adres{" "}
          <span className="font-mono text-xs">{SUPER_ADMIN_EMAIL}</span> krijgt
          dit scherm te zien. Tellingen volgen je Supabase RLS: als je maar je
          eigen rijen ziet, zijn dit geen globale totalen.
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

      {loading ? (
        <div className="flex justify-center py-8">
          <div className="h-9 w-9 animate-spin rounded-full border-2 border-brand-primary border-t-transparent" />
        </div>
      ) : counts ? (
        <section className="grid grid-cols-2 gap-2 sm:grid-cols-3">
          <AdminStat label="Users" value={counts.users} />
          <AdminStat label="Locaties" value={counts.locations} />
          <AdminStat label="Bakken" value={counts.containers} />
          <AdminStat label="Items" value={counts.items} />
          <AdminStat label="Documenten" value={counts.documents} />
        </section>
      ) : null}

      <p className="text-xs leading-relaxed text-ink-muted">
        Voor globale statistieken en gebruikersbeheer gebruik je het Supabase
        Dashboard of een Edge Function met service role — nooit de service key
        in deze webapp.
      </p>
    </div>
  );
}

function AdminStat({ label, value }: { label: string; value: number }) {
  return (
    <div className="sv-card p-4 text-center">
      <p className="text-2xl font-black text-ink">{value}</p>
      <p className="text-[10px] font-bold uppercase tracking-wide text-ink-muted">
        {label}
      </p>
    </div>
  );
}
