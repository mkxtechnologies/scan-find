export function usageText(used: number, max: number): string {
  if (max <= 0) return `${used}`;
  return `${used} / ${max}`;
}

export function progress(used: number, max: number): number {
  if (max <= 0) return 0;
  return Math.min(1, Math.max(0, used / max));
}

export function formatDate(value: string | null | undefined): string {
  if (!value) return "—";
  const d = new Date(value);
  if (Number.isNaN(d.getTime())) return "—";
  return d.toLocaleDateString("nl-NL", {
    day: "2-digit",
    month: "short",
    year: "numeric",
  });
}

export function formatRelative(value: string | null | undefined): string {
  if (!value) return "—";
  const d = new Date(value);
  if (Number.isNaN(d.getTime())) return "—";
  const diff = (Date.now() - d.getTime()) / 1000;
  if (diff < 60) return "zojuist";
  if (diff < 3600) return `${Math.floor(diff / 60)} min geleden`;
  if (diff < 86_400) return `${Math.floor(diff / 3600)} uur geleden`;
  if (diff < 7 * 86_400) return `${Math.floor(diff / 86_400)} dagen geleden`;
  return formatDate(value);
}

export function makeQrCode(): string {
  const n = Math.floor(Math.random() * 900000 + 100000);
  return `CONT-${n}`;
}

export function parseTagNames(raw: string): string[] {
  return Array.from(
    new Set(
      raw
        .split(/[,\n]/)
        .map((s) => s.trim())
        .filter(Boolean),
    ),
  );
}
