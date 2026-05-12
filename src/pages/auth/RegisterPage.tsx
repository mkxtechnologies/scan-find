import { useState } from "react";
import { Link, useLocation } from "react-router-dom";
import { useAuth } from "@/contexts/AuthContext";
import { formatAuthError } from "@/lib/authErrors";

export function RegisterPage() {
  const location = useLocation();
  const { signUp, configured } = useAuth();

  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [password2, setPassword2] = useState("");
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [done, setDone] = useState(false);

  async function onSubmit(e: React.FormEvent) {
    e.preventDefault();
    setError(null);
    if (!configured) {
      setError(
        "Supabase is niet geconfigureerd. Vul VITE_SUPABASE_URL en VITE_SUPABASE_ANON_KEY in .env.local in.",
      );
      return;
    }
    if (password.length < 6) {
      setError("Kies een wachtwoord van minimaal 6 tekens.");
      return;
    }
    if (password !== password2) {
      setError("Wachtwoorden komen niet overeen.");
      return;
    }
    setBusy(true);
    try {
      const { error: authError } = await signUp(email.trim(), password);
      if (authError) {
        setError(formatAuthError(authError));
        return;
      }
      setDone(true);
    } finally {
      setBusy(false);
    }
  }

  if (done) {
    return (
      <div className="animate-fade-in">
        <h1 className="text-2xl font-black text-ink">Controleer je inbox</h1>
        <p className="mt-3 text-sm leading-relaxed text-ink-muted">
          We hebben je een e-mail gestuurd naar{" "}
          <span className="font-bold text-ink">{email}</span>. Klik op de link
          om je account te bevestigen. Daarna kun je inloggen.
        </p>
        <Link
          to="/login"
          state={location.state}
          className="sv-btn-primary mt-8 inline-flex w-full"
        >
          Naar inloggen
        </Link>
      </div>
    );
  }

  return (
    <div className="animate-fade-in">
      <h1 className="text-2xl font-black text-ink">Account aanmaken</h1>
      <p className="mt-1 text-sm text-ink-muted">
        Maak een gratis account aan om aan de slag te gaan.
      </p>

      <form onSubmit={onSubmit} className="mt-8 space-y-4">
        {error ? (
          <div
            role="alert"
            className="rounded-xl border border-red-200 bg-red-50 px-3 py-2 text-sm font-semibold text-red-900"
          >
            {error}
          </div>
        ) : null}

        <div>
          <label htmlFor="reg-email" className="sv-label">
            E-mailadres
          </label>
          <input
            id="reg-email"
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
          <label htmlFor="reg-password" className="sv-label">
            Wachtwoord
          </label>
          <input
            id="reg-password"
            name="password"
            type="password"
            autoComplete="new-password"
            required
            value={password}
            onChange={(e) => setPassword(e.target.value)}
            className="sv-input"
            minLength={6}
          />
        </div>
        <div>
          <label htmlFor="reg-password2" className="sv-label">
            Wachtwoord herhalen
          </label>
          <input
            id="reg-password2"
            name="password2"
            type="password"
            autoComplete="new-password"
            required
            value={password2}
            onChange={(e) => setPassword2(e.target.value)}
            className="sv-input"
            minLength={6}
          />
        </div>

        <button type="submit" disabled={busy} className="sv-btn-primary w-full">
          {busy ? "Bezig…" : "Registreren"}
        </button>
      </form>

      <p className="mt-6 text-center text-sm text-ink-muted">
        Heb je al een account?{" "}
        <Link
          to="/login"
          state={location.state}
          className="font-bold text-brand-primary underline-offset-2 hover:underline"
        >
          Inloggen
        </Link>
      </p>
    </div>
  );
}
