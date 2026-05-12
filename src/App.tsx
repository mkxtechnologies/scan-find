import { Route, Routes } from "react-router-dom";
import { AppShell } from "@/components/AppShell";
import { WelcomePage } from "@/pages/WelcomePage";
import { DesignPreviewPage } from "@/pages/DesignPreviewPage";
import { NotFoundPage } from "@/pages/NotFoundPage";

/**
 * Phase 2 routing — design baseline only.
 * Real auth flow, dashboard, locations, containers, items, search, account
 * and admin routes are added in subsequent phases.
 */
export function App() {
  return (
    <Routes>
      <Route element={<AppShell />}>
        <Route index element={<WelcomePage />} />
        <Route path="design" element={<DesignPreviewPage />} />
        <Route path="*" element={<NotFoundPage />} />
      </Route>
    </Routes>
  );
}
