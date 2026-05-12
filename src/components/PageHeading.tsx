import type { ReactNode } from "react";

type PageHeadingProps = {
  title: string;
  subtitle?: string;
  /** Primary actions (e.g. “Nieuw”) — stacks under title on narrow screens */
  actions?: ReactNode;
};

/**
 * Consistent page title block (Flutter app-bar density, mobile-first).
 */
export function PageHeading({ title, subtitle, actions }: PageHeadingProps) {
  return (
    <div className="mb-5 flex flex-col gap-3 sm:flex-row sm:items-start sm:justify-between">
      <div className="min-w-0">
        <h1 className="text-xl font-black tracking-tight text-ink sm:text-[22px]">
          {title}
        </h1>
        {subtitle ? (
          <p className="mt-1 max-w-prose text-sm leading-relaxed text-ink-muted">
            {subtitle}
          </p>
        ) : null}
      </div>
      {actions ? (
        <div className="flex shrink-0 flex-wrap items-center gap-2">{actions}</div>
      ) : null}
    </div>
  );
}
