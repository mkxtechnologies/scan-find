import { Outlet } from "react-router-dom";
import { TopHeader } from "@/components/TopHeader";
import { BottomNav } from "@/components/BottomNav";

export function AppShell() {
  return (
    <div className="mx-auto flex min-h-screen w-full max-w-[560px] flex-col bg-surface">
      <TopHeader />
      <main className="flex-1 px-4 pb-24 pt-4">
        <Outlet />
      </main>
      <BottomNav />
    </div>
  );
}
