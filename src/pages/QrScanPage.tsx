import { useState } from "react";
import { Link } from "react-router-dom";
import { ScanLine } from "lucide-react";
import { useAuth } from "@/contexts/AuthContext";
import { findContainerByQr } from "@/services/containerService";
import type { ContainerRow } from "@/types/database";

export function QrScanPage() {
  const { user } = useAuth();
  const [code, setCode] = useState("");
  const [found, setFound] = useState<ContainerRow | null>(null);
  const [notFound, setNotFound] = useState(false);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string | null>(null);

  async function onLookup(e: React.FormEvent) {
    e.preventDefault();
    setError(null);
    setFound(null);
    setNotFound(false);
    const raw = code.trim();
    if (!raw || !user) return;
    setBusy(true);
    try {
      const res = await findContainerByQr(user.id, raw);
      if (!res.ok) {
        setError(res.message);
        return;
      }
      if (!res.data) {
        setNotFound(true);
        return;
      }
      setFound(res.data);
    } finally {
      setBusy(false);
    }
  }

  return (
    <div className="space-y-5 animate-fade-in">
      <section className="sv-card p-5">
        <div className="flex items-start gap-3">
          <div className="inline-flex h-10 w-10 items-center justify-center rounded-xl bg-brand-secondaryContainer/55 text-brand-secondary">
            <ScanLine size={22} />
          </div>
          <div>
            <h1 className="text-[15px] font-extrabold text-ink">QR-code</h1>
            <p className="mt-1 text-sm text-ink-muted">
              Plak de QR-waarde van je bak om direct te openen. Camerascan volgt
              in een latere iteratie.
            </p>
          </div>
        </div>
      </section>

      <form onSubmit={onLookup} className="space-y-3">
        <div>
          <label htmlFor="qr-code" className="sv-label">
            QR-inhoud / code
          </label>
          <textarea
            id="qr-code"
            value={code}
            onChange={(e) => setCode(e.target.value)}
            className="sv-input min-h-[88px] resize-y font-mono text-sm"
            placeholder="Plak de waarde van de QR-code"
            autoComplete="off"
          />
        </div>
        <button type="submit" disabled={busy} className="sv-btn-secondary w-full">
          {busy ? "Zoeken…" : "Zoek bak"}
        </button>
      </form>

      {error ? (
        <p className="text-sm font-semibold text-red-800">{error}</p>
      ) : null}
      {notFound ? (
        <p className="text-sm text-ink-muted">
          Geen bak met deze QR-code voor jouw account.
        </p>
      ) : null}
      {found ? (
        <div className="sv-card space-y-3 p-4">
          <p className="text-sm font-semibold text-ink-muted">Gevonden</p>
          <p className="text-lg font-black text-ink">{found.name}</p>
          <Link
            to={`/containers/${found.id}`}
            className="sv-btn-primary inline-flex w-full"
          >
            Bak openen
          </Link>
        </div>
      ) : null}
    </div>
  );
}
