import type { ComponentType, SVGProps } from "react";
import { cn } from "@/lib/cn";

interface IconBadgeProps {
  icon: ComponentType<SVGProps<SVGSVGElement>>;
  tone?: "primary" | "secondary" | "muted" | "danger";
  size?: "sm" | "md" | "lg";
  className?: string;
}

export function IconBadge({
  icon: Icon,
  tone = "primary",
  size = "md",
  className,
}: IconBadgeProps) {
  const dim =
    size === "sm"
      ? "w-9 h-9 rounded-md"
      : size === "lg"
        ? "w-12 h-12 rounded-xl"
        : "w-10 h-10 rounded-lg";
  const iconSize = size === "sm" ? 18 : size === "lg" ? 22 : 20;
  const toneCls =
    tone === "primary"
      ? "bg-brand-primaryContainer/25 text-brand-primary"
      : tone === "secondary"
        ? "bg-brand-secondaryContainer/55 text-brand-secondary"
        : tone === "danger"
          ? "bg-red-100 text-red-600"
          : "bg-surface-mid text-ink-muted";
  return (
    <div
      className={cn(
        "inline-flex shrink-0 items-center justify-center",
        dim,
        toneCls,
        className,
      )}
    >
      <Icon width={iconSize} height={iconSize} />
    </div>
  );
}
