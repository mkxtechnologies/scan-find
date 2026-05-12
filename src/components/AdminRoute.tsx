import { Navigate, Outlet } from "react-router-dom";
import { useAuth } from "@/contexts/AuthContext";
import { isSuperAdminEmail } from "@/lib/adminAccess";

export function AdminRoute() {
  const { user } = useAuth();
  if (!isSuperAdminEmail(user?.email)) {
    return <Navigate to="/dashboard" replace />;
  }
  return <Outlet />;
}
