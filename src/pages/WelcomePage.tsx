import { Link } from "react-router-dom";
import {
  Boxes,
  FileText,
  MapPin,
  Package,
  ScanLine,
  Search,
  Sparkles,
  Tag,
  Zap,
} from "lucide-react";
import { useAuth } from "@/contexts/AuthContext";
import { Pill } from "@/components/ui/Pill";

/**
 * Welcome / landing — brand + feature overview.
 * Logged-in users see a shortcut to the dashboard.
 */
export function WelcomePage() {
  const { user, loading } = useAuth();

  return (
    <div className="space-y-6 animate-fade-in">
      <section className="relative overflow-hidden rounded-2xl bg-gradient-to-br from-brand-primary to-brand-primaryContainer p-5 text-white shadow-card ring-1 ring-white/15">
        <div
          aria-hidden="true"
          className="pointer-events-none absolute inset-0 opacity-25"
          style={{
            backgroundImage: "url(/SVBACKGROUND.png)",
            backgroundSize: "cover",
            backgroundPosition: "center",
          }}
        />
        <div className="relative">
          <div className="flex items-center gap-3">
            <img
              src="/scan_find_logo.png"
              alt="Scan & Vind"
              className="h-10 w-10 rounded-xl bg-white/15 p-1 backdrop-blur"
            />
            <div>
              <p className="text-[11px] font-extrabold uppercase tracking-wider text-white/80">
                Welkom bij
              </p>
              <h1 className="text-2xl font-black leading-tight">Scan & Vind</h1>
            </div>
          </div>
          <p className="mt-3 max-w-prose text-sm text-white/85">
            Organiseer je spullen als een pro. Scan een QR-code op je bak en zie
            direct wat erin zit, of zoek een item en vind precies waar het ligt.
          </p>
          <div className="mt-4 flex flex-wrap gap-2">
            <span className="rounded-full border border-white/25 bg-white/10 px-3 py-1 text-[12px] font-bold text-white backdrop-blur">
              QR scannen
            </span>
            <span className="rounded-full border border-white/25 bg-white/10 px-3 py-1 text-[12px] font-bold text-white backdrop-blur">
              Snel terugvinden
            </span>
            <span className="rounded-full border border-white/25 bg-white/10 px-3 py-1 text-[12px] font-bold text-white backdrop-blur">
              Familie & teams
            </span>
          </div>
        </div>
      </section>

      <section>
        <div className="mb-3 flex items-center justify-between">
          <p className="sv-section-label">Wat krijg je</p>
          <Pill tone="secondary">PWA · Supabase</Pill>
        </div>
        <ul className="grid grid-cols-2 gap-3">
          <FeatureTile icon={MapPin} label="Locaties" />
          <FeatureTile icon={Boxes} label="Bakken" />
          <FeatureTile icon={Package} label="Items" />
          <FeatureTile icon={FileText} label="Documenten" />
          <FeatureTile icon={Tag} label="Tags" />
          <FeatureTile icon={Zap} label="QuickStash" />
        </ul>
      </section>

      <section className="sv-card p-5">
        <div className="flex items-start gap-3">
          <div className="inline-flex h-10 w-10 items-center justify-center rounded-lg bg-brand-secondaryContainer/55 text-brand-secondary">
            <Sparkles size={20} />
          </div>
          <div className="flex-1">
            <h2 className="text-[15px] font-extrabold text-ink">
              {loading
                ? "Bezig met laden…"
                : user
                  ? "Ga verder waar je was"
                  : "Aan de slag"}
            </h2>
            <p className="mt-1 text-sm leading-relaxed text-ink-muted">
              {user
                ? "Je bent ingelogd. Open je dashboard om je data te bekijken."
                : "Log in of maak een account om je locaties, bakken en items te beheren."}
            </p>
            <div className="mt-3 flex flex-wrap gap-2">
              {user ? (
                <Link to="/dashboard" className="sv-btn-primary">
                  <ScanLine size={16} />
                  Dashboard
                </Link>
              ) : (
                <>
                  <Link to="/login" className="sv-btn-primary">
                    Inloggen
                  </Link>
                  <Link to="/register" className="sv-btn-outline">
                    Registreren
                  </Link>
                </>
              )}
              <Link to="/design" className="sv-btn-ghost">
                <Search size={16} />
                Design preview
              </Link>
            </div>
          </div>
        </div>
      </section>
    </div>
  );
}

function FeatureTile({
  icon: Icon,
  label,
}: {
  icon: typeof Boxes;
  label: string;
}) {
  return (
    <li>
      <div className="sv-card flex items-center gap-3 p-3.5">
        <div className="inline-flex h-9 w-9 items-center justify-center rounded-lg bg-brand-primaryContainer/25 text-brand-primary">
          <Icon size={18} />
        </div>
        <span className="text-[14px] font-extrabold text-ink">{label}</span>
      </div>
    </li>
  );
}
