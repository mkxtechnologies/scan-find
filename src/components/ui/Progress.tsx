import { cn } from "@/lib/cn";

interface ProgressProps {
  value: number; // 0..1
  className?: string;
  tone?: "primary" | "secondary" | "danger";
}

export function Progress({ value, className, tone = "secondary" }: ProgressProps) {
  const pct = Math.min(100, Math.max(0, value * 100));
  const fill =
    tone === "primary"
      ? "bg-brand-primary"
      : tone === "danger"
        ? "bg-red-500"
        : "bg-brand-secondary";
  return (
    <div
      className={cn(
        "h-2 w-full overflow-hidden rounded-full bg-surface-mid",
        className,
      )}
    >
      <div
        className={cn("h-full rounded-full transition-all", fill)}
        style={{ width: `${pct}%` }}
      />
    </div>
  );
}
