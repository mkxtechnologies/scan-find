import type { ReactNode } from "react";
import { cn } from "@/lib/cn";

interface PillProps {
  tone?: "primary" | "secondary" | "muted" | "danger" | "success";
  children: ReactNode;
  className?: string;
}

export function Pill({ tone = "muted", children, className }: PillProps) {
  const toneCls =
    tone === "primary"
      ? "bg-brand-primaryContainer/20 text-brand-primary border-brand-primary/20"
      : tone === "secondary"
        ? "bg-brand-secondaryContainer/45 text-brand-secondary border-brand-secondary/30"
        : tone === "danger"
          ? "bg-red-100 text-red-700 border-red-200"
          : tone === "success"
            ? "bg-emerald-100 text-emerald-700 border-emerald-200"
            : "bg-surface-low text-ink-muted border-ink-outlineSoft/55";
  return (
    <span className={cn("sv-pill border", toneCls, className)}>{children}</span>
  );
}
