import { useEffect, useState } from "react";
import { useNavigate } from "react-router-dom";
import { supabase } from "@/lib/supabase";

/**
 * Handles Supabase e-mail confirmation / magic-link redirects.
 * Session is parsed from the URL hash by the client (`detectSessionInUrl`).
 */
export function AuthCallbackPage() {
  const navigate = useNavigate();
  const [message, setMessage] = useState("Account bevestigen…");

  useEffect(() => {
    let cancelled = false;
    void supabase.auth.getSession().then(({ data: { session }, error }) => {
      if (cancelled) return;
      if (error) {
        setMessage("De link is ongeldig of verlopen.");
        return;
      }
      if (session) {
        setMessage("Je bent ingelogd. Even geduld…");
        navigate("/dashboard", { replace: true });
        return;
      }
      setMessage("Geen sessie gevonden. Probeer opnieuw in te loggen.");
      navigate("/login", { replace: true });
    });
    return () => {
      cancelled = true;
    };
  }, [navigate]);

  return (
    <div className="flex min-h-[50vh] flex-col items-center justify-center px-4">
      <div className="h-9 w-9 animate-spin rounded-full border-2 border-brand-primary border-t-transparent" />
      <p className="mt-4 text-center text-sm font-semibold text-ink-muted">
        {message}
      </p>
    </div>
  );
}
