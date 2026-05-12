import { useState } from "react";
import { Link, useNavigate } from "react-router-dom";
import {
  FileText,
  LayoutDashboard,
  LogOut,
  Settings,
  Shield,
  Tag,
  User,
  Zap,
} from "lucide-react";
import { useAuth } from "@/contexts/AuthContext";
import { isSuperAdminEmail } from "@/lib/adminAccess";

export function AccountPage() {
  const { user, signOut } = useAuth();
  const navigate = useNavigate();
  const [busy, setBusy] = useState(false);
  const showAdmin = isSuperAdminEmail(user?.email);

  async function onSignOut() {
    setBusy(true);
    try {
      await signOut();
      navigate("/", { replace: true });
    } finally {
      setBusy(false);
    }
  }

  return (
    <div className="space-y-6 animate-fade-in">
      <section className="sv-card p-5">
        <div className="flex items-start gap-3">
          <div className="inline-flex h-12 w-12 items-center justify-center rounded-2xl bg-brand-primaryContainer/25 text-brand-primary">
            <User size={24} />
          </div>
          <div className="min-w-0 flex-1">
            <p className="sv-section-label">Ingelogd als</p>
            <p className="mt-1 truncate text-[15px] font-extrabold text-ink">
              {user?.email ?? "—"}
            </p>
            <p className="mt-0.5 text-xs text-ink-muted">
              Account-ID: {user?.id ?? "—"}
            </p>
          </div>
        </div>
      </section>

      <ul className="space-y-2">
        <li>
          <Link
            to="/dashboard"
            className="sv-card flex items-center gap-3 p-4 font-bold text-ink transition hover:border-brand-primary/35"
          >
            <LayoutDashboard size={20} className="text-brand-primary" />
            Dashboard
          </Link>
        </li>
        <li>
          <Link
            to="/quick-stash"
            className="sv-card flex items-center gap-3 p-4 font-bold text-ink transition hover:border-brand-primary/35"
          >
            <Zap size={20} className="text-brand-secondary" />
            QuickStash
          </Link>
        </li>
        <li>
          <Link
            to="/documents"
            className="sv-card flex items-center gap-3 p-4 font-bold text-ink transition hover:border-brand-primary/35"
          >
            <FileText size={20} className="text-brand-primary" />
            Documenten
          </Link>
        </li>
        <li>
          <Link
            to="/tags"
            className="sv-card flex items-center gap-3 p-4 font-bold text-ink transition hover:border-brand-primary/35"
          >
            <Tag size={20} className="text-brand-primary" />
            Tags
          </Link>
        </li>
        <li>
          <Link
            to="/account/settings"
            className="sv-card flex items-center gap-3 p-4 font-bold text-ink transition hover:border-brand-primary/35"
          >
            <Settings size={20} className="text-brand-primary" />
            Instellingen
          </Link>
        </li>
        {showAdmin ? (
          <li>
            <Link
              to="/admin"
              className="sv-card flex items-center gap-3 p-4 font-bold text-ink transition hover:border-brand-primary/35"
            >
              <Shield size={20} className="text-brand-primary" />
              Admin
            </Link>
          </li>
        ) : null}
      </ul>

      <button
        type="button"
        onClick={() => void onSignOut()}
        disabled={busy}
        className="sv-btn-outline flex w-full items-center justify-center gap-2 border-red-200 text-red-800 hover:bg-red-50"
      >
        <LogOut size={18} />
        {busy ? "Bezig…" : "Uitloggen"}
      </button>
    </div>
  );
}
