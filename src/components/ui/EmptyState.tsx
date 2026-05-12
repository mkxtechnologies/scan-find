import type { ComponentType, ReactNode, SVGProps } from "react";

interface EmptyStateProps {
  icon: ComponentType<SVGProps<SVGSVGElement>>;
  title: string;
  description: string;
  action?: ReactNode;
}

export function EmptyState({
  icon: Icon,
  title,
  description,
  action,
}: EmptyStateProps) {
  return (
    <div className="sv-card flex flex-col items-center gap-3 p-6 text-center">
      <div className="inline-flex h-12 w-12 items-center justify-center rounded-xl bg-brand-primaryContainer/25 text-brand-primary">
        <Icon width={24} height={24} />
      </div>
      <div>
        <p className="text-[15px] font-extrabold text-ink">{title}</p>
        <p className="mt-1 text-sm leading-relaxed text-ink-muted">{description}</p>
      </div>
      {action}
    </div>
  );
}
