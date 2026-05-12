import { Route, Routes } from "react-router-dom";
import { AdminRoute } from "@/components/AdminRoute";
import { AppShell } from "@/components/AppShell";
import { AuthLayout } from "@/components/AuthLayout";
import { GuestRoute } from "@/components/GuestRoute";
import { ProtectedRoute } from "@/components/ProtectedRoute";
import { AccountPage } from "@/pages/AccountPage";
import { AccountSettingsPage } from "@/pages/AccountSettingsPage";
import { AdminDashboardPage } from "@/pages/AdminDashboardPage";
import { AuthCallbackPage } from "@/pages/auth/AuthCallbackPage";
import { LoginPage } from "@/pages/auth/LoginPage";
import { RegisterPage } from "@/pages/auth/RegisterPage";
import { ResetPasswordPage } from "@/pages/auth/ResetPasswordPage";
import { ContainerDetailPage } from "@/pages/ContainerDetailPage";
import { ContainersPage } from "@/pages/ContainersPage";
import { DashboardPage } from "@/pages/DashboardPage";
import { DesignPreviewPage } from "@/pages/DesignPreviewPage";
import { DocumentsPage } from "@/pages/DocumentsPage";
import { LocationDetailPage } from "@/pages/LocationDetailPage";
import { LocationsPage } from "@/pages/LocationsPage";
import { NotFoundPage } from "@/pages/NotFoundPage";
import { QrScanPage } from "@/pages/QrScanPage";
import { QuickStashPage } from "@/pages/QuickStashPage";
import { SearchPage } from "@/pages/SearchPage";
import { TagsPage } from "@/pages/TagsPage";
import { WelcomePage } from "@/pages/WelcomePage";

export function App() {
  return (
    <Routes>
      <Route path="/auth/callback" element={<AuthCallbackPage />} />

      <Route element={<AuthLayout />}>
        <Route path="/reset-password" element={<ResetPasswordPage />} />
        <Route element={<GuestRoute />}>
          <Route path="/login" element={<LoginPage />} />
          <Route path="/register" element={<RegisterPage />} />
        </Route>
      </Route>

      <Route element={<AppShell />}>
        <Route index element={<WelcomePage />} />
        <Route path="/design" element={<DesignPreviewPage />} />

        <Route element={<ProtectedRoute />}>
          <Route path="/dashboard" element={<DashboardPage />} />
          <Route path="/locations/:id" element={<LocationDetailPage />} />
          <Route path="/locations" element={<LocationsPage />} />
          <Route path="/containers/:id" element={<ContainerDetailPage />} />
          <Route path="/containers" element={<ContainersPage />} />
          <Route path="/quick-stash" element={<QuickStashPage />} />
          <Route path="/documents" element={<DocumentsPage />} />
          <Route path="/tags" element={<TagsPage />} />
          <Route path="/qr-scan" element={<QrScanPage />} />
          <Route path="/search" element={<SearchPage />} />
          <Route path="/account" element={<AccountPage />} />
          <Route path="/account/settings" element={<AccountSettingsPage />} />

          <Route element={<AdminRoute />}>
            <Route path="/admin" element={<AdminDashboardPage />} />
          </Route>
        </Route>

        <Route path="*" element={<NotFoundPage />} />
      </Route>
    </Routes>
  );
}
