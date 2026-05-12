import { Outlet } from "react-router-dom";
import { TopHeader } from "@/components/TopHeader";
import { BottomNav } from "@/components/BottomNav";

export function AppShell() {
  return (
    <div className="mx-auto flex min-h-[100dvh] w-full max-w-[560px] flex-col bg-surface">
      <TopHeader />
      <main className="flex-1 px-4 pb-28 pt-3 sm:px-5 sm:pt-4">
        <Outlet />
      </main>
      <BottomNav />
    </div>
  );
}
