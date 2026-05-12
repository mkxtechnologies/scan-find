import { NavLink, useLocation } from "react-router-dom";
import {
  Home as HomeIcon,
  Boxes,
  ScanLine,
  Search,
  User,
} from "lucide-react";
import type { LucideIcon } from "lucide-react";
import { cn } from "@/lib/cn";

type BottomNavItem = {
  to: string;
  label: string;
  icon: LucideIcon;
  /** Match index route only (React Router NavLink `end`) */
  end?: boolean;
  /** Accent style for central action */
  primary?: boolean;
};

const ITEMS: BottomNavItem[] = [
  { to: "/", label: "Home", icon: HomeIcon, end: true },
  { to: "/containers", label: "Bakken", icon: Boxes },
  { to: "/qr-scan", label: "Scan", icon: ScanLine, primary: true },
  { to: "/search", label: "Zoek", icon: Search },
  { to: "/account", label: "Account", icon: User },
];

export function BottomNav() {
  const location = useLocation();
  return (
    <nav
      className="sticky bottom-0 z-30 border-t border-ink-outlineSoft/60 bg-surface-lowest/90 backdrop-blur-md supports-[backdrop-filter]:bg-surface-lowest/85"
      style={{ paddingBottom: "max(8px, env(safe-area-inset-bottom))" }}
    >
      <ul className="mx-auto grid max-w-[560px] grid-cols-5 px-2 py-1.5">
        {ITEMS.map((item) => {
          const Icon = item.icon;
          const active =
            item.end
              ? location.pathname === item.to
              : location.pathname === item.to ||
                location.pathname.startsWith(`${item.to}/`);
          return (
            <li key={item.to} className="flex items-center justify-center">
              <NavLink
                to={item.to}
                end={Boolean(item.end)}
                className={cn(
                  "flex h-14 w-full flex-col items-center justify-center gap-0.5 rounded-xl text-[11px] font-extrabold transition",
                  item.primary
                    ? "text-brand-secondary"
                    : active
                      ? "text-brand-primary"
                      : "text-ink-muted",
                )}
              >
                <span
                  className={cn(
                    "inline-flex h-9 w-9 items-center justify-center rounded-xl",
                    item.primary
                      ? "bg-brand-secondary text-white shadow-card"
                      : active
                        ? "bg-brand-primaryContainer/25"
                        : "",
                  )}
                >
                  <Icon size={item.primary ? 20 : 18} />
                </span>
                <span>{item.label}</span>
              </NavLink>
            </li>
          );
        })}
      </ul>
    </nav>
  );
}
