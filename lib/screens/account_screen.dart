import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:scan__vind/nav.dart';
import 'package:scan__vind/services/subscription_service.dart';
import 'package:scan__vind/services/user_service.dart';
import 'package:scan__vind/models/user.dart';
import 'package:scan__vind/auth/supabase_auth_manager.dart';
import 'package:scan__vind/services/location_service.dart';
import 'package:scan__vind/services/container_service.dart';
import 'package:scan__vind/services/item_service.dart';
import 'package:scan__vind/services/scanned_document_service.dart';
import 'package:scan__vind/services/tag_service.dart';
import 'package:scan__vind/services/admin_access_service.dart';
import 'package:scan__vind/theme.dart';
import 'package:scan__vind/app_assets.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;

Future<void> _openExternalUrl(BuildContext context, String url) async {
  final cs = Theme.of(context).colorScheme;
  try {
    final uri = Uri.parse(url);
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: const Text('Kan link niet openen.'), backgroundColor: cs.primary),
      );
    }
  } catch (e) {
    debugPrint('Failed to open url ($url): $e');
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: const Text('Kan link niet openen.'), backgroundColor: cs.primary),
    );
  }
}

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final sub = context.watch<SubscriptionService>();
    final locationService = context.watch<LocationService>();
    final containerService = context.watch<ContainerService>();
    final itemService = context.watch<ItemService>();
    final docService = context.watch<ScannedDocumentService>();

    final currentPlanId = sub.planId;
    final currentPlanName = switch (currentPlanId) {
      SubscriptionService.planFree => 'Free',
      SubscriptionService.planPlus => 'Plus',
      SubscriptionService.planFamily => 'Family',
      SubscriptionService.planPro => 'Pro',
      SubscriptionService.planBusiness => 'Business',
      _ => 'Free',
    };

    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan & Vind'),
        leadingWidth: 56,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16, top: 8, bottom: 8),
          child: CircleAvatar(
            radius: 16,
            backgroundColor: LightModeColors.surfaceContainerLowest,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.full),
              child: Image.asset(
                AppAssets.logo,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stack) {
                  debugPrint('Logo asset not found (${AppAssets.logo}): $error');
                  return Icon(Icons.qr_code_2, color: cs.primary, size: 18);
                },
              ),
            ),
          ),
        ),
        actions: [
          IconButton(
              onPressed: () => context.push(AppRoutes.settings),
              icon: Icon(Icons.notifications_none, color: cs.onPrimary)),
          IconButton(
              onPressed: () => context.push(AppRoutes.settings),
              icon: Icon(Icons.settings_outlined, color: cs.onPrimary)),
          const SizedBox(width: 8),
        ],
      ),
      body: FutureBuilder<User?>(
        future: UserService().getCurrentUser(),
        builder: (context, snap) {
          final user = snap.data;
          final name = user?.name ?? 'Gebruiker';
          final email = user?.email ?? '—';
          final role = ' '; // optioneel; blijft leeg in demo
          final organization = null; // organisatie wordt alleen getoond als gezet
          final usedLocations = locationService.locations.length;
          final usedContainers = containerService.containers.length;
          final usedItems = itemService.items.length;
          final usedDocuments = docService.documents.length;
          final usedMembers = 1; // MVP: owner only; members UI comes later.

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.containerMargin, 18, AppSpacing.containerMargin, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Mijn Account',
                    style: Theme.of(context)
                        .textTheme
                        .headlineLarge
                        ?.copyWith(fontWeight: FontWeight.w800, color: cs.primary)),
                const SizedBox(height: 6),
                Text('Beheer uw profiel, teamleden en abonnementen.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: LightModeColors.onSurfaceVariant)),
                const SizedBox(height: 16),
                _ProfileCard(
                  name: name,
                  role: role.trim().isEmpty ? null : role,
                  email: email,
                  organization: organization,
                  onEdit: () {},
                ),
                const SizedBox(height: 14),
                _UsageLimitsCard(
                  planName: currentPlanName,
                  usedLocations: usedLocations,
                  maxLocations: sub.maxLocations,
                  usedContainers: usedContainers,
                  maxContainers: sub.maxContainers,
                  usedItems: usedItems,
                  maxItems: sub.maxItems,
                  usedMembers: usedMembers,
                  maxMembers: sub.maxMembers,
                  usedDocuments: usedDocuments,
                  maxDocuments: sub.maxDocuments,
                  canQuickStash: sub.canQuickStash,
                  canDocuments: sub.canDocumentScan,
                ),
                const SizedBox(height: 14),
                _CurrentPlanCard(
                  planName: currentPlanName,
                  usageLabel: 'Bakken',
                  usageText: _usageText(used: usedContainers, max: sub.maxContainers),
                  progress: _progress(used: usedContainers, max: sub.maxContainers),
                ),
                const SizedBox(height: 14),
                _SubscriptionSection(
              currentPlanId: currentPlanId,
              plans: const [
                _SubscriptionPlan(
                  id: SubscriptionService.planFree,
                  title: 'Free',
                  price: '€0',
                  priceSuffix: '',
                  bullets: [
                    '1 locatie',
                    'Max 5 containers',
                    'Max 50 items',
                    'QR scannen',
                    'Zoeken',
                    'Basis labels',
                    'Basic dashboard',
                  ],
                ),
                _SubscriptionPlan(
                  id: SubscriptionService.planPlus,
                  title: 'Plus',
                  price: '€4,99',
                  priceSuffix: '/mnd of €49/jr',
                  bullets: [
                    'Alles uit Free',
                    '5 locaties',
                    '50 containers',
                    '1000 items',
                    "Foto’s toevoegen",
                    'Custom categorieën',
                    'QuickStash',
                    'Print labels',
                    'Moving mode',
                    'Room management',
                    'Advanced search',
                    'Backup',
                  ],
                ),
                _SubscriptionPlan(
                  id: SubscriptionService.planFamily,
                  title: 'Family',
                  price: '€9,99',
                  priceSuffix: '/mnd of €99/jr',
                  bullets: [
                    'Alles uit Plus',
                    '10 gebruikers',
                    'Family sharing',
                    'Live sync',
                    'Shared containers',
                    'Shared locations',
                    'Borrowed items tracking',
                    'Permissions per user',
                    'Gezamenlijke verhuisplanning',
                  ],
                ),
                _SubscriptionPlan(
                  id: SubscriptionService.planPro,
                  title: 'Pro',
                  price: '€14,99',
                  priceSuffix: '/mnd of €149/jr',
                  bullets: [
                    'Alles uit Family',
                    'Unlimited locations',
                    'Unlimited containers',
                    'Unlimited items',
                    'AI Moving Assistant',
                    'Document scanner',
                    'Verzekeringsinventaris',
                    'Export PDF',
                    'Export CSV',
                    'Waarde-inschatting items',
                    'Priority support',
                    'History logs',
                    'Advanced analytics',
                  ],
                ),
                _SubscriptionPlan(
                  id: SubscriptionService.planBusiness,
                  title: 'Business',
                  price: '€29,99',
                  priceSuffix: 'zakelijk',
                  bullets: [
                    'Alles uit Pro',
                    'Team accounts',
                    'Warehouse support',
                    'Bulk QR management',
                    'Employee permissions',
                    'Business inventory',
                    'Asset tracking',
                    'Business exports',
                    'Team analytics',
                    'Multi-location warehouse',
                  ],
                ),
              ],
              onSelectPlan: (id) async {
                await context.read<SubscriptionService>().setPlanId(id);
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Plan gewijzigd naar ${id.toUpperCase()}.'),
                    backgroundColor: cs.primary,
                  ),
                );
              },
            ),
                const SizedBox(height: 18),
                if (kIsWeb && AdminAccessService.isWebAdminPanelAllowed(authUser: sb.Supabase.instance.client.auth.currentUser)) ...[
                  _AdminPanelCard(onOpen: () => context.go(AppRoutes.admin)),
                  const SizedBox(height: 14),
                ],
                const _LegalLinksCard(),
                const SizedBox(height: 14),
                _LogoutButton(
                  onPressed: () async {
                    try {
                      await SupabaseAuthManager().signOut();
                    } catch (_) {}
                    if (!context.mounted) return;
                    await Future.wait([
                      context.read<SubscriptionService>().refresh(),
                      context.read<LocationService>().loadLocations(),
                      context.read<ContainerService>().loadContainers(),
                      context.read<ItemService>().loadItems(),
                      context.read<TagService>().load(),
                    ]);
                    if (!context.mounted) return;
                    context.go(AppRoutes.login);
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

String _usageText({required int used, required int max}) {
  if (max <= 0) return '$used';
  return '$used / $max';
}

double _progress({required int used, required int max}) {
  if (max <= 0) return 0;
  return (used / max).clamp(0.0, 1.0);
}

class _UsageLimitsCard extends StatelessWidget {
  final String planName;
  final int usedLocations;
  final int maxLocations;
  final int usedContainers;
  final int maxContainers;
  final int usedItems;
  final int maxItems;
  final int usedMembers;
  final int maxMembers;
  final int usedDocuments;
  final int maxDocuments;
  final bool canQuickStash;
  final bool canDocuments;

  const _UsageLimitsCard({
    required this.planName,
    required this.usedLocations,
    required this.maxLocations,
    required this.usedContainers,
    required this.maxContainers,
    required this.usedItems,
    required this.maxItems,
    required this.usedMembers,
    required this.maxMembers,
    required this.usedDocuments,
    required this.maxDocuments,
    required this.canQuickStash,
    required this.canDocuments,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text('Gebruik & limieten',
                      style: t.titleMedium?.copyWith(
                          fontWeight: FontWeight.w900, color: cs.primary)),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: cs.primaryContainer.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(AppRadius.full),
                    border: Border.all(
                        color: LightModeColors.outlineVariant
                            .withValues(alpha: 0.6)),
                  ),
                  child: Text(planName,
                      style: t.labelSmall?.copyWith(
                          fontWeight: FontWeight.w900,
                          color: cs.onSurfaceVariant)),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Je limieten worden bepaald door je abonnement. Upgrade wanneer je meer nodig hebt.',
              style: t.bodyMedium
                  ?.copyWith(color: LightModeColors.onSurfaceVariant, height: 1.35),
            ),
            const SizedBox(height: 14),
            _UsageLine(label: 'Locaties', used: usedLocations, max: maxLocations),
            const SizedBox(height: 10),
            _UsageLine(label: 'Bakken', used: usedContainers, max: maxContainers),
            const SizedBox(height: 10),
            _UsageLine(label: 'Items', used: usedItems, max: maxItems),
            const SizedBox(height: 10),
            _UsageLine(label: 'Documenten', used: usedDocuments, max: maxDocuments),
            const SizedBox(height: 10),
            _UsageLine(label: 'Leden', used: usedMembers, max: maxMembers),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _FeaturePill(label: 'QuickStash', enabled: canQuickStash),
                _FeaturePill(label: 'Document scanner', enabled: canDocuments),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _UsageLine extends StatelessWidget {
  final String label;
  final int used;
  final int max;

  const _UsageLine({required this.label, required this.used, required this.max});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;
    final ratio = max <= 0 ? 0.0 : (used / max).clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(label,
                  style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w800)),
            ),
            Text(
              _usageText(used: used, max: max),
              style: t.bodySmall?.copyWith(
                  color: cs.onSurfaceVariant, fontWeight: FontWeight.w900),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.full),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 7,
            backgroundColor: LightModeColors.surfaceContainerHigh,
            valueColor: AlwaysStoppedAnimation<Color>(cs.secondary),
          ),
        ),
      ],
    );
  }
}

class _FeaturePill extends StatelessWidget {
  final String label;
  final bool enabled;
  const _FeaturePill({required this.label, required this.enabled});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: enabled
            ? cs.secondaryContainer.withValues(alpha: 0.30)
            : LightModeColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppRadius.full),
        border: Border.all(
          color: enabled
              ? cs.secondary.withValues(alpha: 0.45)
              : LightModeColors.outlineVariant.withValues(alpha: 0.6),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(enabled ? Icons.check_circle : Icons.lock_outline,
              size: 16,
              color: enabled ? cs.secondary : cs.onSurfaceVariant),
          const SizedBox(width: 6),
          Text(
            label,
            style: t.labelSmall?.copyWith(
              fontWeight: FontWeight.w900,
              color: enabled ? cs.onSurface : cs.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _AdminPanelCard extends StatelessWidget {
  final VoidCallback onOpen;
  const _AdminPanelCard({required this.onOpen});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text('Admin',
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.w900, color: cs.primary)),
                ),
                Icon(Icons.admin_panel_settings_outlined, color: cs.secondary),
              ],
            ),
            const SizedBox(height: 8),
            Text('Open het web-only admin panel om gebruikers, data en support te beheren.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: LightModeColors.onSurfaceVariant)),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: onOpen,
                icon: Icon(Icons.open_in_new, color: cs.onPrimary, size: 18),
                label: Text('Admin panel openen', style: TextStyle(color: cs.onPrimary, fontWeight: FontWeight.w800)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LegalLinksCard extends StatelessWidget {
  const _LegalLinksCard();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Juridisch',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900, color: cs.primary)),
            const SizedBox(height: 10),
            _LinkRow(
              icon: Icons.description_outlined,
              title: 'Algemene Voorwaarden',
              onTap: () => _openExternalUrl(context, 'https://example.com/terms'),
            ),
            const SizedBox(height: 10),
            _LinkRow(
              icon: Icons.privacy_tip_outlined,
              title: 'Privacy Policy',
              onTap: () => _openExternalUrl(context, 'https://example.com/privacy'),
            ),
          ],
        ),
      ),
    );
  }
}

class _LinkRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _LinkRow({required this.icon, required this.title, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
        decoration: BoxDecoration(
          color: LightModeColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: LightModeColors.outlineVariant.withValues(alpha: 0.6)),
        ),
        child: Row(
          children: [
            Icon(icon, color: cs.primary, size: 20),
            const SizedBox(width: 12),
            Expanded(child: Text(title, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w800))),
            Icon(Icons.open_in_new, color: LightModeColors.onSurfaceVariant, size: 18),
          ],
        ),
      ),
    );
  }
}

class _LogoutButton extends StatelessWidget {
  final VoidCallback onPressed;

  const _LogoutButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Align(
      alignment: Alignment.centerLeft,
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: cs.secondary,
          foregroundColor: cs.onSecondary,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        ),
        onPressed: onPressed,
        icon: Icon(Icons.logout, color: cs.onSecondary, size: 18),
        label: Text('Uitloggen',
            style:
                TextStyle(color: cs.onSecondary, fontWeight: FontWeight.w700)),
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  final String name;
  final String? role;
  final String email;
  final String? organization;
  final VoidCallback onEdit;

  const _ProfileCard(
      {required this.name,
      required this.role,
      required this.email,
      required this.organization,
      required this.onEdit});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Container(height: 54, color: LightModeColors.surfaceContainerLow),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
            child: Column(
              children: [
                Transform.translate(
                  offset: const Offset(0, -26),
                  child: Stack(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                            color: LightModeColors.surfaceContainerLowest,
                            shape: BoxShape.circle,
                            border: Border.all(
                                color: LightModeColors.outlineVariant
                                    .withValues(alpha: 0.6))),
                        child: CircleAvatar(
                          radius: 40,
                          backgroundColor:
                              cs.primaryContainer.withValues(alpha: 0.22),
                          child: Text(
                            _initialsFromName(name),
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(
                                    fontWeight: FontWeight.w900,
                                    color: cs.primary),
                          ),
                        ),
                      ),
                      Positioned(
                        right: 2,
                        bottom: 2,
                        child: InkWell(
                          onTap: onEdit,
                          borderRadius: BorderRadius.circular(AppRadius.full),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                                color: cs.secondary,
                                shape: BoxShape.circle,
                                border: Border.all(
                                    color:
                                        LightModeColors.surfaceContainerLowest,
                                    width: 2)),
                            child: Icon(Icons.edit,
                                size: 16, color: cs.onSecondary),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Text(name,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w900, color: cs.primary)),
                const SizedBox(height: 4),
                if (role != null) ...[
                  Text(role!,
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: LightModeColors.onSurfaceVariant)),
                ],
                const SizedBox(height: 14),
                _InfoTile(
                    icon: Icons.mail_outline, title: 'Email', value: email),
                if (organization != null && organization!.trim().isNotEmpty) ...[
                  const SizedBox(height: 10),
                  _InfoTile(icon: Icons.apartment_outlined, title: 'Organisatie', value: organization!),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _InfoTile(
      {required this.icon, required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: LightModeColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(
            color: LightModeColors.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: Row(
        children: [
          Icon(icon, color: cs.primary, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: Theme.of(context)
                        .textTheme
                        .labelSmall
                        ?.copyWith(color: LightModeColors.onSurfaceVariant)),
                const SizedBox(height: 2),
                Text(value,
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CurrentPlanCard extends StatelessWidget {
  final String planName;
  final String usageLabel;
  final String usageText;
  final double progress;

  const _CurrentPlanCard(
      {required this.planName,
      required this.usageLabel,
      required this.usageText,
      required this.progress});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      decoration: BoxDecoration(
        color: cs.primary,
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: cs.secondary,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
                child: Text(
                  'ACTIEF',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: cs.onSecondary,
                        fontWeight: FontWeight.w800,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(planName,
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(color: cs.onPrimary, fontWeight: FontWeight.w900)),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(usageLabel,
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: cs.onPrimary.withValues(alpha: 0.9))),
              Text(usageText,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: cs.onPrimary, fontWeight: FontWeight.w800)),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.full),
            child: LinearProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              minHeight: 8,
              backgroundColor: Colors.white.withValues(alpha: 0.25),
              valueColor: AlwaysStoppedAnimation<Color>(cs.secondary),
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                  foregroundColor: cs.onPrimary,
                  side: BorderSide(color: Colors.white.withValues(alpha: 0.7))),
              onPressed: () {},
              child: const Text('Details bekijken'),
            ),
          ),
        ],
      ),
    );
  }
}

class _SubscriptionSection extends StatelessWidget {
  final String currentPlanId;
  final List<_SubscriptionPlan> plans;
  final ValueChanged<String> onSelectPlan;

  const _SubscriptionSection(
      {required this.currentPlanId,
      required this.plans,
      required this.onSelectPlan});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Abonnementen',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w900, color: cs.primary),
                  ),
                ),
                Icon(Icons.workspace_premium_outlined, color: cs.secondary),
              ],
            ),
            const SizedBox(height: 12),
            ...plans.expand((p) {
              final isCurrent = p.id == currentPlanId;
              return [
                _SubscriptionPlanCard(
                    plan: p,
                    isCurrent: isCurrent,
                    onPressed: () => onSelectPlan(p.id)),
                if (p != plans.last) const SizedBox(height: 12),
              ];
            }),
          ],
        ),
      ),
    );
  }
}

class _SubscriptionPlan {
  final String id;
  final String title;
  final String price;
  final String priceSuffix;
  final List<String> bullets;

  const _SubscriptionPlan(
      {required this.id,
      required this.title,
      required this.price,
      required this.priceSuffix,
      required this.bullets});
}

class _SubscriptionPlanCard extends StatelessWidget {
  final _SubscriptionPlan plan;
  final bool isCurrent;
  final VoidCallback onPressed;

  const _SubscriptionPlanCard(
      {required this.plan, required this.isCurrent, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final borderColor = isCurrent
        ? cs.secondary
        : LightModeColors.outlineVariant.withValues(alpha: 0.7);
    final bg = isCurrent
        ? cs.secondaryContainer.withValues(alpha: 0.18)
        : LightModeColors.surfaceContainerLowest;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                  child: Text(plan.title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w900, color: cs.primary))),
              Text(plan.price,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w900, color: cs.primary)),
            ],
          ),
          if (plan.priceSuffix.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(plan.priceSuffix,
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: LightModeColors.onSurfaceVariant)),
          ],
          const SizedBox(height: 12),
          ...plan.bullets.take(8).map(
                (b) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Icon(Icons.check_circle_outline,
                          size: 18, color: cs.secondary),
                      const SizedBox(width: 10),
                      Expanded(
                          child: Text(b,
                              style: Theme.of(context).textTheme.bodyMedium)),
                    ],
                  ),
                ),
              ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: isCurrent
                ? ElevatedButton(
                    onPressed: null, child: const Text('Uw huidige plan'))
                : OutlinedButton(
                    onPressed: onPressed, child: const Text('Kies dit plan')),
          ),
        ],
      ),
    );
  }
}

class _UserManagementSection extends StatelessWidget {
  final VoidCallback onAddUser;
  final List<_TeamUser> users;

  const _UserManagementSection({required this.onAddUser, required this.users});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Gebruikersbeheer',
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w900, color: cs.primary)),
            const SizedBox(height: 6),
            Text('Beheer wie toegang heeft tot uw dashboards.',
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: LightModeColors.onSurfaceVariant)),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: onAddUser,
                icon:
                    Icon(Icons.person_add_alt_1, color: cs.onPrimary, size: 18),
                label: Text('Nieuwe Gebruiker',
                    style: TextStyle(
                        color: cs.onPrimary, fontWeight: FontWeight.w800)),
              ),
            ),
            const SizedBox(height: 12),
            ...users.expand((u) {
              return [
                _TeamUserRow(user: u),
                if (u != users.last) const SizedBox(height: 8),
              ];
            }),
          ],
        ),
      ),
    );
  }
}

class _TeamUser {
  final String name;
  final String email;
  final String initials;
  final bool isInvitePending;

  const _TeamUser(
      {required this.name,
      required this.email,
      required this.initials,
      required this.isInvitePending});
}

class _TeamUserRow extends StatelessWidget {
  final _TeamUser user;

  const _TeamUserRow({required this.user});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final bg = user.isInvitePending
        ? cs.secondaryContainer.withValues(alpha: 0.22)
        : LightModeColors.surfaceContainerLowest;
    final border = user.isInvitePending
        ? cs.secondary.withValues(alpha: 0.6)
        : LightModeColors.outlineVariant.withValues(alpha: 0.6);
    final subtitleColor =
        user.isInvitePending ? cs.secondary : LightModeColors.onSurfaceVariant;

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: border),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: cs.primaryContainer.withValues(alpha: 0.20),
            child: Text(user.initials,
                style: Theme.of(context)
                    .textTheme
                    .labelLarge
                    ?.copyWith(fontWeight: FontWeight.w900, color: cs.primary)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(user.name,
                    style: Theme.of(context)
                        .textTheme
                        .titleSmall
                        ?.copyWith(fontWeight: FontWeight.w900)),
                const SizedBox(height: 2),
                Text(user.email,
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: subtitleColor)),
              ],
            ),
          ),
          IconButton(
              onPressed: () {},
              icon: Icon(Icons.more_vert,
                  color: LightModeColors.onSurfaceVariant)),
        ],
      ),
    );
  }
}

String _initialsFromName(String name) {
  final parts =
      name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
  if (parts.isEmpty) return 'SV';
  if (parts.length == 1)
    return parts.first.characters.take(2).toString().toUpperCase();
  final first = parts.first.characters.first.toString();
  final last = parts.last.characters.first.toString();
  return (first + last).toUpperCase();
}
