import type { AuthError } from "@supabase/supabase-js";

/** Dutch copy for common Supabase Auth error codes / messages */
export function formatAuthError(error: AuthError | null): string {
  if (!error) return "Er ging iets mis. Probeer het opnieuw.";
  const msg = (error.message || "").toLowerCase();
  const code = error.status;

  if (msg.includes("invalid login credentials") || code === 400) {
    return "Onjuist e-mailadres of wachtwoord.";
  }
  if (msg.includes("email not confirmed")) {
    return "Bevestig eerst je e-mailadres via de link in je inbox.";
  }
  if (msg.includes("user already registered")) {
    return "Dit e-mailadres is al geregistreerd. Log in of gebruik ‘Wachtwoord vergeten’.";
  }
  if (msg.includes("password")) {
    return "Wachtwoord voldoet niet aan de eisen (minimaal 6 tekens).";
  }
  if (msg.includes("rate limit")) {
    return "Te veel pogingen. Wacht even en probeer het opnieuw.";
  }
  return error.message || "Er ging iets mis. Probeer het opnieuw.";
}
