import { useEffect, type ReactNode } from "react";
import { cn } from "@/lib/cn";

interface SheetProps {
  open: boolean;
  onClose: () => void;
  title?: string;
  children: ReactNode;
  /** Allow taller sheets (e.g. forms) up to nearly full screen */
  fullHeight?: boolean;
}

export function Sheet({ open, onClose, title, children, fullHeight }: SheetProps) {
  useEffect(() => {
    if (!open) return;
    const prev = document.body.style.overflow;
    document.body.style.overflow = "hidden";
    const onKey = (e: KeyboardEvent) => {
      if (e.key === "Escape") onClose();
    };
    window.addEventListener("keydown", onKey);
    return () => {
      document.body.style.overflow = prev;
      window.removeEventListener("keydown", onKey);
    };
  }, [open, onClose]);

  if (!open) return null;

  return (
    <div className="fixed inset-0 z-50 flex items-end justify-center">
      <button
        type="button"
        aria-label="Sluiten"
        onClick={onClose}
        className="absolute inset-0 bg-black/40 animate-fade-in"
      />
      <div
        className={cn(
          "relative z-10 w-full max-w-[560px] rounded-t-3xl bg-surface-lowest pb-[max(20px,env(safe-area-inset-bottom))] shadow-sheet animate-slide-up",
          fullHeight ? "max-h-[92vh]" : "max-h-[80vh]",
        )}
      >
        <div className="flex justify-center pt-3 pb-1">
          <div className="h-1.5 w-10 rounded-full bg-surface-high" />
        </div>
        {title ? (
          <div className="px-5 pb-2 pt-1">
            <h2 className="text-[18px] font-extrabold text-ink">{title}</h2>
          </div>
        ) : null}
        <div
          className={cn(
            "px-5 pb-2 overflow-y-auto",
            fullHeight ? "max-h-[80vh]" : "max-h-[68vh]",
          )}
        >
          {children}
        </div>
      </div>
    </div>
  );
}
