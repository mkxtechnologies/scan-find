import { useEffect, useState } from "react";
import { Link, useNavigate } from "react-router-dom";
import { useAuth } from "@/contexts/AuthContext";
import { formatAuthError } from "@/lib/authErrors";
import { supabase } from "@/lib/supabase";

function hashLooksLikeRecovery(): boolean {
  if (typeof window === "undefined") return false;
  return window.location.hash.includes("type=recovery");
}

export function ResetPasswordPage() {
  const navigate = useNavigate();
  const { resetPasswordForEmail, updatePassword, configured, user, loading } =
    useAuth();

  const [recoveryMode, setRecoveryMode] = useState(false);
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [password2, setPassword2] = useState("");
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [requestSent, setRequestSent] = useState(false);

  useEffect(() => {
    if (hashLooksLikeRecovery()) {
      setRecoveryMode(true);
      return;
    }
    const {
      data: { subscription },
    } = supabase.auth.onAuthStateChange((event) => {
      if (event === "PASSWORD_RECOVERY") {
        setRecoveryMode(true);
      }
    });
    return () => subscription.unsubscribe();
  }, []);

  async function onRequestSubmit(e: React.FormEvent) {
    e.preventDefault();
    setError(null);
    if (!configured) {
      setError(
        "Supabase is niet geconfigureerd. Vul .env.local in met je projectkeys.",
      );
      return;
    }
    setBusy(true);
    try {
      const { error: authError } = await resetPasswordForEmail(email.trim());
      if (authError) {
        setError(formatAuthError(authError));
        return;
      }
      setRequestSent(true);
    } finally {
      setBusy(false);
    }
  }

  async function onNewPasswordSubmit(e: React.FormEvent) {
    e.preventDefault();
    setError(null);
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
      const { error: authError } = await updatePassword(password);
      if (authError) {
        setError(formatAuthError(authError));
        return;
      }
      navigate("/login", {
        replace: true,
        state: { flash: "Je wachtwoord is bijgewerkt. Je kunt nu inloggen." },
      });
    } finally {
      setBusy(false);
    }
  }

  if (recoveryMode && loading) {
    return (
      <div className="flex min-h-[40vh] flex-col items-center justify-center gap-3">
        <div className="h-9 w-9 animate-spin rounded-full border-2 border-brand-primary border-t-transparent" />
        <p className="text-sm font-semibold text-ink-muted">Link verwerken…</p>
      </div>
    );
  }

  if (recoveryMode && !user && !loading) {
    return (
      <div className="animate-fade-in">
        <h1 className="text-2xl font-black text-ink">Link ongeldig</h1>
        <p className="mt-3 text-sm text-ink-muted">
          Deze resetlink is verlopen of al gebruikt. Vraag een nieuwe link aan.
        </p>
        <Link to="/reset-password" className="sv-btn-primary mt-8 inline-flex w-full">
          Nieuwe resetlink
        </Link>
        <Link
          to="/login"
          className="sv-btn-outline mt-3 inline-flex w-full"
        >
          Naar inloggen
        </Link>
      </div>
    );
  }

  if (recoveryMode && user) {
    return (
      <div className="animate-fade-in">
        <h1 className="text-2xl font-black text-ink">Nieuw wachtwoord</h1>
        <p className="mt-1 text-sm text-ink-muted">
          Kies een nieuw wachtwoord voor je account.
        </p>
        <form onSubmit={onNewPasswordSubmit} className="mt-8 space-y-4">
          {error ? (
            <div
              role="alert"
              className="rounded-xl border border-red-200 bg-red-50 px-3 py-2 text-sm font-semibold text-red-900"
            >
              {error}
            </div>
          ) : null}
          <div>
            <label htmlFor="np-password" className="sv-label">
              Nieuw wachtwoord
            </label>
            <input
              id="np-password"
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
            <label htmlFor="np-password2" className="sv-label">
              Herhaal wachtwoord
            </label>
            <input
              id="np-password2"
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
            {busy ? "Bezig…" : "Wachtwoord opslaan"}
          </button>
        </form>
      </div>
    );
  }

  if (requestSent) {
    return (
      <div className="animate-fade-in">
        <h1 className="text-2xl font-black text-ink">E-mail verstuurd</h1>
        <p className="mt-3 text-sm leading-relaxed text-ink-muted">
          Als dit adres bij ons bekend is, ontvang je zo een link om je
          wachtwoord te resetten. Controleer ook je spamfolder.
        </p>
        <Link to="/login" className="sv-btn-primary mt-8 inline-flex w-full">
          Terug naar inloggen
        </Link>
      </div>
    );
  }

  return (
    <div className="animate-fade-in">
      <h1 className="text-2xl font-black text-ink">Wachtwoord vergeten</h1>
      <p className="mt-1 text-sm text-ink-muted">
        Vul je e-mailadres in. Je ontvangt een link om een nieuw wachtwoord te
        kiezen.
      </p>
      <form onSubmit={onRequestSubmit} className="mt-8 space-y-4">
        {error ? (
          <div
            role="alert"
            className="rounded-xl border border-red-200 bg-red-50 px-3 py-2 text-sm font-semibold text-red-900"
          >
            {error}
          </div>
        ) : null}
        <div>
          <label htmlFor="rp-email" className="sv-label">
            E-mailadres
          </label>
          <input
            id="rp-email"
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
        <button type="submit" disabled={busy} className="sv-btn-primary w-full">
          {busy ? "Bezig…" : "Stuur resetlink"}
        </button>
      </form>
      <p className="mt-6 text-center text-sm text-ink-muted">
        <Link
          to="/login"
          className="font-bold text-brand-primary underline-offset-2 hover:underline"
        >
          Terug naar inloggen
        </Link>
      </p>
    </div>
  );
}
