import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:scan__vind/screens/dashboard_screen.dart';
import 'package:scan__vind/screens/containers_screen.dart';
import 'package:scan__vind/screens/container_detail_screen.dart';
import 'package:scan__vind/screens/container_edit_screen.dart';
import 'package:scan__vind/screens/search_screen.dart';
import 'package:scan__vind/screens/qr_scan_screen.dart';
import 'package:scan__vind/screens/locations_screen.dart';
import 'package:scan__vind/screens/account_screen.dart';
import 'package:scan__vind/screens/settings_screen.dart';
import 'package:scan__vind/screens/login_screen.dart';
import 'package:scan__vind/screens/splash_screen.dart';
import 'package:scan__vind/widgets/app_shell.dart';
import 'package:scan__vind/screens/admin/admin_shell.dart';
import 'package:scan__vind/screens/admin/admin_pages.dart';
import 'package:scan__vind/screens/auth/auth_callback_screen.dart';
import 'package:scan__vind/screens/auth/reset_password_screen.dart';
import 'package:scan__vind/services/admin_access_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: AppRoutes.splash,
    redirect: (context, state) {
      // Fix for Supabase email links that redirect to the site root.
      // Example: http://localhost:3000/?code=... (PKCE)
      // Without this, go_router matches '/' and shows the Dashboard instead of
      // running the session-exchange logic in AuthCallbackScreen.
      // Avoid redirect loops.
      if (state.uri.path == AppRoutes.authCallback) return null;

      final uri = state.uri;
      final hasAuthQuery = uri.queryParameters.containsKey('code') || uri.queryParameters.containsKey('access_token') || uri.queryParameters.containsKey('refresh_token') || uri.queryParameters.containsKey('error') || uri.queryParameters.containsKey('error_description');

      // Also handle fragment-based flows (implicit) where tokens can be stored in the URL fragment.
      final frag = uri.fragment;
      final hasAuthFragment = frag.contains('access_token=') || frag.contains('refresh_token=') || frag.contains('type=recovery') || frag.contains('error=');

      // When Supabase (OAuth/recovery) returns to the site root with PKCE code
      // or tokens, go_router would otherwise just render the dashboard.
      // Use uri.path rather than matchedLocation for reliability.
      if ((hasAuthQuery || hasAuthFragment) && uri.path == AppRoutes.home) {
        final q = uri.query;
        if (q.isNotEmpty) return '${AppRoutes.authCallback}?$q';

        // If the auth data is in the fragment, preserve it through the redirect
        // by passing it as a query param.
        final f = uri.fragment;
        if (f.isNotEmpty) return '${AppRoutes.authCallback}?__fragment=${Uri.encodeComponent(f)}';
        return AppRoutes.authCallback;
      }

      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        name: 'splash',
        pageBuilder: (context, state) => const NoTransitionPage(child: SplashScreen()),
      ),
      GoRoute(
        path: AppRoutes.login,
        name: 'login',
        pageBuilder: (context, state) => const NoTransitionPage(child: LoginScreen()),
      ),

      GoRoute(
        path: AppRoutes.authCallback,
        name: 'auth-callback',
        pageBuilder: (context, state) => const NoTransitionPage(child: AuthCallbackScreen()),
      ),
      GoRoute(
        path: AppRoutes.resetPassword,
        name: 'reset-password',
        pageBuilder: (context, state) => const NoTransitionPage(child: ResetPasswordScreen()),
      ),

      // Web-only admin panel (same Flutter app, separate route-space).
      GoRoute(
        path: AppRoutes.admin,
        name: 'admin',
        redirect: (context, state) {
          final authUser = Supabase.instance.client.auth.currentUser;
          if (authUser == null) {
            return '${AppRoutes.login}?next=${Uri.encodeComponent(state.uri.toString())}';
          }
          final allowed = AdminAccessService.isWebAdminPanelAllowed(authUser: authUser);
          if (!allowed) return AppRoutes.adminForbidden;
          return null;
        },
        pageBuilder: (context, state) => NoTransitionPage(
          child: AdminShell(child: const AdminDashboardScreen()),
        ),
        routes: [
          GoRoute(
            path: 'users',
            name: 'admin-users',
            pageBuilder: (context, state) => NoTransitionPage(child: AdminShell(child: const AdminUsersScreen())),
          ),
          GoRoute(
            path: 'data',
            name: 'admin-data',
            pageBuilder: (context, state) => NoTransitionPage(child: AdminShell(child: const AdminDataScreen())),
          ),
          GoRoute(
            path: 'audit',
            name: 'admin-audit',
            pageBuilder: (context, state) => NoTransitionPage(child: AdminShell(child: const AdminAuditLogsScreen())),
          ),
          GoRoute(
            path: 'tickets',
            name: 'admin-tickets',
            pageBuilder: (context, state) => NoTransitionPage(child: AdminShell(child: const AdminTicketsScreen())),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.adminForbidden,
        name: 'admin-forbidden',
        pageBuilder: (context, state) => const NoTransitionPage(child: AdminForbiddenScreen()),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                name: 'home',
                pageBuilder: (context, state) => const NoTransitionPage(child: DashboardScreen()),
                routes: [
                  GoRoute(
                    path: 'locations',
                    name: 'locations',
                    pageBuilder: (context, state) => const NoTransitionPage(child: LocationsScreen()),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.containers,
                name: 'containers',
                pageBuilder: (context, state) => const NoTransitionPage(child: ContainersScreen()),
                routes: [
                  GoRoute(
                    path: 'detail/:id',
                    name: 'container-detail',
                    pageBuilder: (context, state) {
                      final id = state.pathParameters['id']!;
                      return NoTransitionPage(child: ContainerDetailScreen(containerId: id));
                    },
                  ),
                  GoRoute(
                    path: 'edit',
                    name: 'container-new',
                    pageBuilder: (context, state) {
                      final prefillQr = state.uri.queryParameters['qr'];
                      return MaterialPage(child: ContainerEditScreen(prefillQrCode: prefillQr));
                    },
                  ),
                  GoRoute(
                    path: 'edit/:id',
                    name: 'container-edit',
                    pageBuilder: (context, state) {
                      final id = state.pathParameters['id']!;
                      return MaterialPage(child: ContainerEditScreen(containerId: id));
                    },
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.qrScan,
                name: 'qr-scan',
                pageBuilder: (context, state) => const NoTransitionPage(child: QRScanScreen()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.search,
                name: 'search',
                pageBuilder: (context, state) => const NoTransitionPage(child: SearchScreen()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.account,
                name: 'account',
                pageBuilder: (context, state) => const NoTransitionPage(child: AccountScreen()),
                routes: [
                  GoRoute(
                    path: 'settings',
                    name: 'settings',
                    pageBuilder: (context, state) => const NoTransitionPage(child: SettingsScreen()),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

class AppRoutes {
  static const String splash = '/splash';
  static const String home = '/';
  static const String containers = '/containers';
  static const String search = '/search';
  static const String qrScan = '/qr-scan';
  static const String account = '/account';
  static const String settings = '/account/settings';
  static const String login = '/login';

  // Supabase email-link callback + recovery
  static const String authCallback = '/auth/callback';
  static const String resetPassword = '/reset-password';

  // Admin (web-only)
  static const String admin = '/admin';
  static const String adminForbidden = '/admin/forbidden';
}
