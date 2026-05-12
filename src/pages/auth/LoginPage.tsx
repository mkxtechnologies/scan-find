import { useState } from "react";
import { Link, useLocation, useNavigate } from "react-router-dom";
import { useAuth } from "@/contexts/AuthContext";
import { formatAuthError } from "@/lib/authErrors";
import { safeAppPath } from "@/lib/navPaths";

export function LoginPage() {
  const navigate = useNavigate();
  const location = useLocation();
  const { signInWithPassword, configured } = useAuth();

  const from = safeAppPath(
    (location.state as { from?: string } | null)?.from,
    "/dashboard",
  );

  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const flash = (location.state as { flash?: string } | null)?.flash ?? null;

  async function onSubmit(e: React.FormEvent) {
    e.preventDefault();
    setError(null);
    if (!configured) {
      setError(
        "Supabase is niet geconfigureerd. Vul VITE_SUPABASE_URL en VITE_SUPABASE_ANON_KEY in .env.local in.",
      );
      return;
    }
    setBusy(true);
    try {
      const { error: authError } = await signInWithPassword(
        email.trim(),
        password,
      );
      if (authError) {
        setError(formatAuthError(authError));
        return;
      }
      navigate(from, { replace: true });
    } finally {
      setBusy(false);
    }
  }

  return (
    <div className="animate-fade-in">
      <h1 className="text-2xl font-black text-ink">Inloggen</h1>
      <p className="mt-1 text-sm text-ink-muted">
        Log in om je locaties, bakken en items te beheren.
      </p>

      <form onSubmit={onSubmit} className="mt-8 space-y-4">
        {flash ? (
          <div
            role="status"
            className="rounded-xl border border-emerald-200 bg-emerald-50 px-3 py-2 text-sm font-semibold text-emerald-900"
          >
            {flash}
          </div>
        ) : null}
        {error ? (
          <div
            role="alert"
            className="rounded-xl border border-red-200 bg-red-50 px-3 py-2 text-sm font-semibold text-red-900"
          >
            {error}
          </div>
        ) : null}

        <div>
          <label htmlFor="login-email" className="sv-label">
            E-mailadres
          </label>
          <input
            id="login-email"
            name="email"
            type="email"
            autoComplete="email"
            required
            value={email}
            onChange={(e) => setEmail(e.target.value)}
            className="sv-input"
            placeholder="jij@voorbeeld.nl"
          />
        </div>
        <div>
          <label htmlFor="login-password" className="sv-label">
            Wachtwoord
          </label>
          <input
            id="login-password"
            name="password"
            type="password"
            autoComplete="current-password"
            required
            value={password}
            onChange={(e) => setPassword(e.target.value)}
            className="sv-input"
          />
        </div>

        <button type="submit" disabled={busy} className="sv-btn-primary w-full">
          {busy ? "Bezig…" : "Inloggen"}
        </button>
      </form>

      <p className="mt-6 text-center text-sm text-ink-muted">
        <Link
          to="/reset-password"
          className="font-bold text-brand-primary underline-offset-2 hover:underline"
        >
          Wachtwoord vergeten?
        </Link>
      </p>
      <p className="mt-3 text-center text-sm text-ink-muted">
        Nog geen account?{" "}
        <Link
          to="/register"
          state={location.state}
          className="font-bold text-brand-primary underline-offset-2 hover:underline"
        >
          Registreren
        </Link>
      </p>
    </div>
  );
}
