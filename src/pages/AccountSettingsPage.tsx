import { useEffect, useState } from "react";
import { useAuth } from "@/contexts/AuthContext";
import { supabase } from "@/lib/supabase";
import type { UserRow } from "@/types/database";

export function AccountSettingsPage() {
  const { user } = useAuth();
  const [profile, setProfile] = useState<UserRow | null>(null);
  const [error, setError] = useState<string | null>(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    if (!user) return;
    let cancelled = false;
    void (async () => {
      const { data, error: qError } = await supabase
        .from("users")
        .select("*")
        .eq("id", user.id)
        .maybeSingle();
      if (cancelled) return;
      if (qError) {
        setError(qError.message);
        setProfile(null);
      } else {
        setError(null);
        setProfile(data as UserRow | null);
      }
      setLoading(false);
    })();
    return () => {
      cancelled = true;
    };
  }, [user]);

  if (loading) {
    return (
      <div className="flex justify-center py-12">
        <div className="h-9 w-9 animate-spin rounded-full border-2 border-brand-primary border-t-transparent" />
      </div>
    );
  }

  return (
    <div className="space-y-5 animate-fade-in">
      <p className="text-sm text-ink-muted">
        Profielgegevens uit je Scan & Vind-database (tabel{" "}
        <span className="font-mono text-xs">users</span>).
      </p>

      {error ? (
        <div
          role="alert"
          className="rounded-xl border border-amber-200 bg-amber-50 px-3 py-2 text-sm font-semibold text-amber-950"
        >
          {error}
        </div>
      ) : null}

      <dl className="sv-card divide-y divide-ink-outlineSoft/40">
        <div className="flex justify-between gap-4 px-4 py-3">
          <dt className="text-sm font-semibold text-ink-muted">Weergavenaam</dt>
          <dd className="text-right text-sm font-bold text-ink">
            {profile?.display_name ?? "—"}
          </dd>
        </div>
        <div className="flex justify-between gap-4 px-4 py-3">
          <dt className="text-sm font-semibold text-ink-muted">Accounttype</dt>
          <dd className="text-right text-sm font-bold text-ink">
            {profile?.account_type ?? "—"}
          </dd>
        </div>
        <div className="flex justify-between gap-4 px-4 py-3">
          <dt className="text-sm font-semibold text-ink-muted">Aangemaakt</dt>
          <dd className="text-right text-sm font-bold text-ink">
            {profile?.created_at
              ? new Date(profile.created_at).toLocaleString("nl-NL")
              : "—"}
          </dd>
        </div>
      </dl>
    </div>
  );
}
