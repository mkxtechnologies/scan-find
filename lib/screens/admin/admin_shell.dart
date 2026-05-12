import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;
import 'package:scan__vind/theme.dart';

/// Web-only shell for the admin panel.
///
/// Uses a sidebar (NavigationRail) layout that works well on desktop web.
class AdminShell extends StatelessWidget {
  final Widget child;
  const AdminShell({super.key, required this.child});

  static const destinations = <_AdminDestination>[
    _AdminDestination(label: 'Dashboard', icon: Icons.space_dashboard_outlined, location: '/admin'),
    _AdminDestination(label: 'Gebruikers', icon: Icons.people_outline, location: '/admin/users'),
    _AdminDestination(label: 'Data', icon: Icons.storage_outlined, location: '/admin/data'),
    _AdminDestination(label: 'Audit logs', icon: Icons.history_outlined, location: '/admin/audit'),
    _AdminDestination(label: 'Tickets', icon: Icons.support_agent_outlined, location: '/admin/tickets'),
  ];

  int _selectedIndex(String location) {
    for (var i = 0; i < destinations.length; i++) {
      final d = destinations[i];
      if (location == d.location || location.startsWith('${d.location}/')) return i;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    // Force admin panel to always render in light mode.
    // This ensures consistent contrast/readability for web admin workflows.
    return Theme(
      data: lightTheme,
      child: Builder(
        builder: (context) {
          final cs = Theme.of(context).colorScheme;
          final location = GoRouterState.of(context).uri.toString();
          final index = _selectedIndex(location);
          final email = sb.Supabase.instance.client.auth.currentUser?.email ?? '—';

          return Scaffold(
            backgroundColor: LightModeColors.surfaceContainerLowest,
            body: Row(
              children: [
                SafeArea(
                  child: Container(
                    width: 280,
                    padding: const EdgeInsets.fromLTRB(14, 16, 14, 14),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      border: Border(right: BorderSide(color: LightModeColors.outlineVariant.withValues(alpha: 0.45))),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(AppRadius.md),
                                gradient: LinearGradient(colors: [cs.primary, cs.secondary]),
                              ),
                              child: Icon(Icons.admin_panel_settings_outlined, color: cs.onPrimary, size: 22),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Scan & Vind',
                                      style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
                                  Text('Admin panel',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(color: LightModeColors.onSurfaceVariant)),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        Expanded(
                          child: NavigationRail(
                            backgroundColor: Colors.transparent,
                            selectedIndex: index,
                            useIndicator: true,
                            indicatorColor: cs.secondaryContainer.withValues(alpha: 0.55),
                            selectedIconTheme: IconThemeData(color: cs.primary),
                            unselectedIconTheme: IconThemeData(color: LightModeColors.onSurfaceVariant),
                            selectedLabelTextStyle: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(fontWeight: FontWeight.w800, color: cs.primary),
                            unselectedLabelTextStyle: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(fontWeight: FontWeight.w700, color: LightModeColors.onSurfaceVariant),
                            labelType: NavigationRailLabelType.all,
                            groupAlignment: -0.9,
                            onDestinationSelected: (i) {
                              if (i < 0 || i >= destinations.length) return;
                              final target = destinations[i].location;
                              if (target == location) return;
                              context.go(target);
                            },
                            destinations: [
                              for (final d in destinations)
                                NavigationRailDestination(
                                  icon: Icon(d.icon),
                                  selectedIcon: Icon(d.icon),
                                  label: Text(d.label),
                                )
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                          decoration: BoxDecoration(
                            color: LightModeColors.surfaceContainerLowest,
                            borderRadius: BorderRadius.circular(AppRadius.lg),
                            border: Border.all(color: LightModeColors.outlineVariant.withValues(alpha: 0.5)),
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 14,
                                backgroundColor: cs.primaryContainer.withValues(alpha: 0.6),
                                child: Icon(Icons.person_outline, size: 16, color: cs.primary),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      email,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w800),
                                    ),
                                    Text('Superadmin',
                                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                              color: LightModeColors.onSurfaceVariant,
                                            )),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: () => context.go('/'),
                            icon: Icon(Icons.phone_iphone, color: cs.primary, size: 18),
                            label: Text('Terug naar app', style: TextStyle(color: cs.primary, fontWeight: FontWeight.w800)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: SafeArea(
                    child: Column(
                      children: [
                        _AdminTopBar(currentLocation: location),
                        Expanded(
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 200),
                            switchInCurve: Curves.easeOutCubic,
                            switchOutCurve: Curves.easeInCubic,
                            child: Container(
                              key: ValueKey(location),
                              padding: const EdgeInsets.fromLTRB(22, 14, 22, 22),
                              child: child,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _AdminTopBar extends StatelessWidget {
  final String currentLocation;
  const _AdminTopBar({required this.currentLocation});

  String _crumb() {
    for (final d in AdminShell.destinations) {
      if (currentLocation == d.location || currentLocation.startsWith('${d.location}/')) {
        return d.label;
      }
    }
    return 'Admin';
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 14, 22, 12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(bottom: BorderSide(color: LightModeColors.outlineVariant.withValues(alpha: 0.45))),
      ),
      child: Row(
        children: [
          Text('Admin', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: LightModeColors.onSurfaceVariant)),
          const SizedBox(width: 6),
          Icon(Icons.chevron_right, size: 14, color: LightModeColors.onSurfaceVariant),
          const SizedBox(width: 6),
          Text(
            _crumb(),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: cs.primary,
                ),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: cs.primaryContainer.withValues(alpha: 0.25),
              borderRadius: BorderRadius.circular(AppRadius.full),
              border: Border.all(color: LightModeColors.outlineVariant.withValues(alpha: 0.55)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.circle, size: 8, color: Colors.green.shade600),
                const SizedBox(width: 8),
                Text('Live · Supabase',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w800)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AdminDestination {
  final String label;
  final IconData icon;
  final String location;
  const _AdminDestination({required this.label, required this.icon, required this.location});
}
