import { useState } from "react";
import { Boxes, FileText, MapPin, Package, ScanLine, Tag, Zap } from "lucide-react";
import { PageHeading } from "@/components/PageHeading";
import { Card } from "@/components/ui/Card";
import { EmptyState } from "@/components/ui/EmptyState";
import { IconBadge } from "@/components/ui/IconBadge";
import { Pill } from "@/components/ui/Pill";
import { Progress } from "@/components/ui/Progress";
import { Sheet } from "@/components/ui/Sheet";

/**
 * Design preview: tokens + primitives (Fase 2) + page layout patterns (Fase 6).
 * Open onder /design tijdens visuele afstemming met het oude Flutter-thema.
 */
export function DesignPreviewPage() {
  const [sheetOpen, setSheetOpen] = useState(false);

  return (
    <div className="space-y-6 animate-fade-in">
      <header>
        <p className="sv-section-label">Design preview</p>
        <h1 className="mt-1 text-xl font-black text-ink">UI primitives</h1>
        <p className="text-sm text-ink-muted">
          Kleurtokens, typografie, knoppen en componenten — zelfde basis als de Flutter{" "}
          <code className="rounded bg-surface-low px-1 font-mono text-xs">
            theme.dart
          </code>
          .
        </p>
      </header>

      <section>
        <p className="sv-section-label mb-2">Pagina-opbouw (Fase 6)</p>
        <div className="space-y-3 rounded-2xl border border-ink-outlineSoft/55 bg-surface-low p-4">
          <PageHeading
            title="Voorbeeldpagina"
            subtitle="Eén vaste titelregel + korte uitleg + acties rechts op breder scherm."
            actions={
              <button type="button" className="sv-btn-secondary h-10 px-3 text-sm">
                Actie
              </button>
            }
          />
          <div className="sv-info-panel">
            <p>
              <strong>Info-paneel</strong> — gebruikt voor “later”-uitleg (zoals
              Storage) zonder alarmrood; zachte primary-tint zoals helper-cards in
              Material.
            </p>
          </div>
        </div>
      </section>

      <section>
        <p className="sv-section-label mb-2">Brand kleuren</p>
        <div className="grid grid-cols-4 gap-2">
          <Swatch
            className="bg-brand-primary text-white"
            label="Primary"
            hex="#003073"
          />
          <Swatch
            className="bg-brand-primaryContainer text-white"
            label="Primary C"
            hex="#1C4792"
          />
          <Swatch
            className="bg-brand-secondary text-white"
            label="Secondary"
            hex="#C68B32"
          />
          <Swatch
            className="bg-brand-secondaryContainer text-brand-onSecondaryContainer"
            label="Secondary C"
            hex="#F3D7AA"
          />
          <Swatch className="bg-surface text-ink" label="Surface" hex="#F7F9FC" />
          <Swatch
            className="bg-surface-lowest text-ink ring-1 ring-ink-outlineSoft/55"
            label="Lowest"
            hex="#FFFFFF"
          />
          <Swatch className="bg-surface-low text-ink" label="Low" hex="#F2F4F7" />
          <Swatch className="bg-surface-mid text-ink" label="Mid" hex="#ECEEF1" />
        </div>
      </section>

      <section>
        <p className="sv-section-label mb-2">Typografie (Inter)</p>
        <Card>
          <div className="space-y-1">
            <p className="text-3xl font-black text-ink">Heading 3xl · Black</p>
            <p className="text-xl font-black text-ink">Heading xl · Black</p>
            <p className="text-base font-extrabold text-ink">Body extrabold</p>
            <p className="text-sm text-ink-muted">
              Body small muted — lange uitleg met regelafstand zoals in de echte
              schermen, comfortabel leesbaar op mobiel.
            </p>
            <p className="text-xs font-bold uppercase tracking-wider text-ink-muted">
              Label · uppercase
            </p>
          </div>
        </Card>
      </section>

      <section>
        <p className="sv-section-label mb-2">Knoppen</p>
        <div className="flex flex-wrap gap-2">
          <button className="sv-btn-primary">Primary</button>
          <button className="sv-btn-secondary">Secondary</button>
          <button className="sv-btn-outline">Outline</button>
          <button className="sv-btn-ghost">Ghost</button>
        </div>
      </section>

      <section>
        <p className="sv-section-label mb-2">Inputs</p>
        <div className="space-y-3">
          <div>
            <label className="sv-label">E-mail</label>
            <input className="sv-input" placeholder="naam@voorbeeld.nl" />
          </div>
          <div>
            <label className="sv-label">Wachtwoord</label>
            <input className="sv-input" type="password" placeholder="••••••••" />
          </div>
        </div>
      </section>

      <section>
        <p className="sv-section-label mb-2">Icoonbadges</p>
        <div className="flex flex-wrap items-center gap-3">
          <IconBadge icon={Boxes} tone="primary" />
          <IconBadge icon={ScanLine} tone="secondary" />
          <IconBadge icon={Package} tone="muted" />
          <IconBadge icon={FileText} tone="primary" size="lg" />
          <IconBadge icon={MapPin} tone="danger" />
        </div>
      </section>

      <section>
        <p className="sv-section-label mb-2">Pills</p>
        <div className="flex flex-wrap gap-2">
          <Pill tone="primary">Primary</Pill>
          <Pill tone="secondary">Secondary</Pill>
          <Pill tone="success">Active ✓</Pill>
          <Pill tone="danger">Gestopt</Pill>
          <Pill>Neutraal</Pill>
        </div>
      </section>

      <section>
        <p className="sv-section-label mb-2">Progress</p>
        <div className="space-y-2">
          <Progress value={0.25} />
          <Progress value={0.6} tone="primary" />
          <Progress value={0.92} tone="danger" />
        </div>
      </section>

      <section>
        <p className="sv-section-label mb-2">Empty state</p>
        <EmptyState
          icon={Tag}
          title="Nog geen tags"
          description="Voeg tags toe aan een bak om sneller te vinden."
          action={
            <button className="sv-btn-outline mt-3">
              <Zap size={16} /> Nieuwe tag
            </button>
          }
        />
      </section>

      <section>
        <p className="sv-section-label mb-2">Bottom sheet</p>
        <button className="sv-btn-secondary" onClick={() => setSheetOpen(true)}>
          Open sheet voorbeeld
        </button>
      </section>

      <Sheet
        open={sheetOpen}
        onClose={() => setSheetOpen(false)}
        title="Voorbeeld sheet"
      >
        <p className="text-sm text-ink-muted">
          Sheets gebruiken we voor: nieuwe item toevoegen, QuickStash, document metadata
          (upload volgt na Storage-setup) en confirmaties.
        </p>
        <div className="mt-4 flex gap-2">
          <button className="sv-btn-primary flex-1" onClick={() => setSheetOpen(false)}>
            OK
          </button>
          <button className="sv-btn-outline flex-1" onClick={() => setSheetOpen(false)}>
            Annuleer
          </button>
        </div>
      </Sheet>
    </div>
  );
}

function Swatch({
  className,
  label,
  hex,
}: {
  className: string;
  label: string;
  hex: string;
}) {
  return (
    <div
      className={`rounded-lg p-3 text-[10px] font-extrabold leading-tight shadow-card ${className}`}
    >
      <div className="text-xs">{label}</div>
      <div className="opacity-80">{hex}</div>
    </div>
  );
}
