import { Navigate, Outlet, useLocation } from "react-router-dom";
import { useAuth } from "@/contexts/AuthContext";

export function ProtectedRoute() {
  const { user, loading, configured } = useAuth();
  const location = useLocation();

  if (!configured) {
    return (
      <Navigate to="/login" replace state={{ from: location.pathname }} />
    );
  }

  if (loading) {
    return (
      <div
        className="flex flex-1 flex-col items-center justify-center gap-3 py-20"
        aria-busy="true"
        aria-live="polite"
      >
        <div className="h-9 w-9 animate-spin rounded-full border-2 border-brand-primary border-t-transparent" />
        <p className="text-sm font-semibold text-ink-muted">Bezig met laden…</p>
      </div>
    );
  }

  if (!user) {
    return (
      <Navigate to="/login" replace state={{ from: location.pathname }} />
    );
  }

  return <Outlet />;
}
