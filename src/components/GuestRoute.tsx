import { Navigate, Outlet, useLocation } from "react-router-dom";
import { useAuth } from "@/contexts/AuthContext";
import { safeAppPath } from "@/lib/navPaths";

/**
 * Auth screens: redirect signed-in users away (e.g. to `from` or dashboard).
 */
export function GuestRoute() {
  const { user, loading, configured } = useAuth();
  const location = useLocation();

  const redirectTo = safeAppPath(
    (location.state as { from?: string } | null)?.from,
    "/dashboard",
  );

  if (!configured) {
    return <Outlet />;
  }

  if (loading) {
    return (
      <div
        className="flex min-h-[40vh] flex-col items-center justify-center gap-3"
        aria-busy="true"
      >
        <div className="h-9 w-9 animate-spin rounded-full border-2 border-brand-primary border-t-transparent" />
        <p className="text-sm font-semibold text-ink-muted">Bezig met laden…</p>
      </div>
    );
  }

  if (user) {
    return <Navigate to={redirectTo} replace />;
  }

  return <Outlet />;
}
