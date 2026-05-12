import { useLocation, useNavigate } from "react-router-dom";
import { ArrowLeft, Search, User } from "lucide-react";

const TITLE_BY_PATH: Array<{ match: RegExp; title: string }> = [
  { match: /^\/$/, title: "Scan & Vind" },
  { match: /^\/dashboard/, title: "Dashboard" },
  { match: /^\/admin/, title: "Admin" },
  { match: /^\/quick-stash/, title: "QuickStash" },
  { match: /^\/documents/, title: "Documenten" },
  { match: /^\/tags/, title: "Tags" },
  { match: /^\/locations\/[^/]+/, title: "Locatie" },
  { match: /^\/locations/, title: "Locaties" },
  { match: /^\/containers\/[^/]+/, title: "Bak" },
  { match: /^\/containers/, title: "Mijn bakken" },
  { match: /^\/qr-scan/, title: "Scannen" },
  { match: /^\/search/, title: "Zoeken" },
  { match: /^\/account\/settings/, title: "Instellingen" },
  { match: /^\/account/, title: "Mijn account" },
];

function titleFor(pathname: string): string {
  return TITLE_BY_PATH.find((p) => p.match.test(pathname))?.title ?? "Scan & Vind";
}

export function TopHeader() {
  const location = useLocation();
  const navigate = useNavigate();
  const canBack = location.pathname.split("/").filter(Boolean).length > 1;

  return (
    <header
      className="sticky top-0 z-30 flex items-center gap-2 border-b border-ink-outlineSoft/60 bg-surface-lowest/90 px-3 shadow-sm backdrop-blur-md supports-[backdrop-filter]:bg-surface-lowest/80"
      style={{ paddingTop: "calc(env(safe-area-inset-top) + 8px)", paddingBottom: 8 }}
    >
      {canBack ? (
        <button
          type="button"
          onClick={() => navigate(-1)}
          className="inline-flex h-9 w-9 items-center justify-center rounded-full text-ink-muted hover:bg-surface-low"
          aria-label="Terug"
        >
          <ArrowLeft size={18} />
        </button>
      ) : (
        <img
          src="/scan_find_logo.png"
          alt="Scan & Vind"
          className="ml-1 h-7 w-7 rounded-md"
        />
      )}
      <h1 className="ml-1 flex-1 text-[15px] font-extrabold text-ink">
        {titleFor(location.pathname)}
      </h1>
      <button
        type="button"
        onClick={() => navigate("/search")}
        className="inline-flex h-9 w-9 items-center justify-center rounded-full text-ink-muted hover:bg-surface-low"
        aria-label="Zoek"
      >
        <Search size={18} />
      </button>
      <button
        type="button"
        onClick={() => navigate("/account")}
        className="inline-flex h-9 w-9 items-center justify-center rounded-full text-ink-muted hover:bg-surface-low"
        aria-label="Account"
      >
        <User size={18} />
      </button>
    </header>
  );
}
