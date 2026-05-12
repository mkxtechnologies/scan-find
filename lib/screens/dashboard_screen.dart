import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:scan__vind/models/item.dart';
import 'package:scan__vind/models/user.dart';
import 'package:scan__vind/services/location_service.dart';
import 'package:scan__vind/services/container_service.dart';
import 'package:scan__vind/services/item_service.dart';
import 'package:scan__vind/services/scanned_document_service.dart';
import 'package:scan__vind/services/subscription_service.dart';
import 'package:scan__vind/services/user_service.dart';
import 'package:scan__vind/theme.dart';
import 'package:scan__vind/widgets/app_top_header.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    if (!mounted) return;
    await Future.wait([
      context.read<LocationService>().loadLocations(),
      context.read<ContainerService>().loadContainers(),
      context.read<ItemService>().loadItems(),
      context.read<ScannedDocumentService>().load(),
      context.read<SubscriptionService>().refresh(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppTopHeader(),
      body: SafeArea(
        child: Consumer5<LocationService, ContainerService, ItemService,
            ScannedDocumentService, SubscriptionService>(
          builder: (context, locationService, containerService, itemService,
              documentService, subscriptionService, child) {
            if (locationService.isLoading ||
                containerService.isLoading ||
                itemService.isLoading ||
                documentService.isLoading ||
                subscriptionService.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            final roomsCount = containerService.containers
                .map((c) => (c.room ?? '').trim())
                .where((r) => r.isNotEmpty)
                .toSet()
                .length;

            final recentItems =
                _getRecentItems(itemService.items).take(3).toList();

            return SingleChildScrollView(
              padding: AppSpacing.paddingLg,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: AppSpacing.sm),
                  FutureBuilder<User?>(
                    future: UserService().getCurrentUser(),
                    builder: (context, snap) {
                      final name = snap.data?.name;
                      return _WelcomeHero(
                        name: name,
                        onScan: () => context.push('/qr-scan'),
                        onSearch: () => context.push('/search'),
                      );
                    },
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  _StatsGrid(
                    locationCount: locationService.locations.length,
                    roomCount: roomsCount,
                    containerCount: containerService.containers.length,
                    itemCount: itemService.items.length,
                    documentCount: documentService.documents.length,
                    onTapLocations: () => context.push('/locations'),
                    onTapContainers: () => context.push('/containers'),
                    onTapItems: () => context.push('/search'),
                    onTapDocuments: () => context.push('/qr-scan'),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  _QuickActionsRow(
                    canQuickStash: subscriptionService.canQuickStash,
                    canDocuments: subscriptionService.canDocumentScan,
                    onNewContainer: () => context.pushNamed('container-new'),
                    onSearch: () => context.push('/search'),
                    onQuickStash: () => context.push('/qr-scan'),
                    onDocScan: () => context.push('/qr-scan'),
                    onAddLocation: () => context.push('/locations'),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  _RecentScannedSection(
                    items: recentItems,
                    getLocationName: (id) => locationService.getLocationById(id)?.name,
                    onViewAll: () => context.push('/search'),
                    onTapItem: (item) => context.push('/containers/detail/${item.containerId}'),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  _UpgradeCard(
                    planId: subscriptionService.planId,
                    maxLocations: subscriptionService.maxLocations,
                    maxContainers: subscriptionService.maxContainers,
                    maxItems: subscriptionService.maxItems,
                    maxDocuments: subscriptionService.maxDocuments,
                    usedLocations: locationService.locations.length,
                    usedContainers: containerService.containers.length,
                    usedItems: itemService.items.length,
                    usedDocuments: documentService.documents.length,
                    canQuickStash: subscriptionService.canQuickStash,
                    canDocuments: subscriptionService.canDocumentScan,
                    onOpenAccount: () => context.push('/account'),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  const _PersonalTipCard(),
                  const SizedBox(height: AppSpacing.xxl),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  List<Item> _getRecentItems(List<Item> items) {
    final copy = [...items];
    copy.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return copy;
  }
}

class _StatsGrid extends StatelessWidget {
  final int locationCount;
  final int roomCount;
  final int containerCount;
  final int itemCount;
  final int documentCount;
  final VoidCallback onTapLocations;
  final VoidCallback onTapContainers;
  final VoidCallback onTapItems;
  final VoidCallback onTapDocuments;

  const _StatsGrid({
    required this.locationCount,
    required this.roomCount,
    required this.containerCount,
    required this.itemCount,
    required this.documentCount,
    required this.onTapLocations,
    required this.onTapContainers,
    required this.onTapItems,
    required this.onTapDocuments,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _DashboardStatTile(
                icon: Icons.location_on,
                value: locationCount,
                label: 'Locaties',
                onTap: onTapLocations,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: _DashboardStatTile(
                icon: Icons.meeting_room,
                value: roomCount,
                label: 'Ruimtes',
                onTap: onTapContainers,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(
              child: _DashboardStatTile(
                icon: Icons.inventory_2,
                value: containerCount,
                label: 'Bakken',
                onTap: onTapContainers,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: _DashboardStatTile(
                icon: Icons.category,
                value: itemCount,
                label: 'Items',
                onTap: onTapItems,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(
              child: _DashboardStatTile(
                icon: Icons.description_outlined,
                value: documentCount,
                label: 'Documenten',
                onTap: onTapDocuments,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: _DashboardStatTile(
                icon: Icons.qr_code_scanner,
                value: 0,
                label: 'Scan',
                onTap: onTapDocuments,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _WelcomeHero extends StatelessWidget {
  final String? name;
  final VoidCallback onScan;
  final VoidCallback onSearch;

  const _WelcomeHero({
    required this.name,
    required this.onScan,
    required this.onSearch,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;
    final r = BorderRadius.circular(AppRadius.xl);

    return Container(
      decoration: BoxDecoration(
        borderRadius: r,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            cs.primary,
            cs.primaryContainer,
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.10),
            blurRadius: 24,
            offset: const Offset(0, 14),
          )
        ],
      ),
      child: ClipRRect(
        borderRadius: r,
        child: Stack(
          children: [
            Positioned(
              right: -18,
              top: -12,
              child: Icon(Icons.qr_code_2,
                  size: 160, color: Colors.white.withValues(alpha: 0.09)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Welkom terug${(name ?? '').trim().isEmpty ? '' : ', ${name!.split(' ').first}'}',
                    style: t.titleLarge?.copyWith(
                        color: cs.onPrimary, fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Vind sneller wat je zoekt.',
                    style: t.bodyMedium?.copyWith(
                      color: cs.onPrimary.withValues(alpha: 0.92),
                      height: 1.35,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: onScan,
                          icon: Icon(Icons.qr_code_scanner,
                              color: cs.onSecondary),
                          label: Text(
                            'Scan QR-code',
                            style: t.titleSmall?.copyWith(
                              color: cs.onSecondary,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: cs.secondary,
                            foregroundColor: cs.onSecondary,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 14),
                            shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(AppRadius.md)),
                            elevation: 0,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: onSearch,
                          icon: Icon(Icons.search, color: cs.onPrimary),
                          label: Text(
                            'Item zoeken',
                            style: t.titleSmall?.copyWith(
                              color: cs.onPrimary,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(
                                color: Colors.white.withValues(alpha: 0.55)),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 14),
                            backgroundColor:
                                Colors.white.withValues(alpha: 0.08),
                            shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(AppRadius.md)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionsRow extends StatelessWidget {
  final bool canQuickStash;
  final bool canDocuments;
  final VoidCallback onNewContainer;
  final VoidCallback onSearch;
  final VoidCallback onQuickStash;
  final VoidCallback onDocScan;
  final VoidCallback onAddLocation;

  const _QuickActionsRow({
    required this.canQuickStash,
    required this.canDocuments,
    required this.onNewContainer,
    required this.onSearch,
    required this.onQuickStash,
    required this.onDocScan,
    required this.onAddLocation,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Snelle acties',
            style: t.titleLarge
                ?.copyWith(fontWeight: FontWeight.w900, color: cs.primary)),
        const SizedBox(height: AppSpacing.md),
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          children: [
            _ActionChip(
              icon: Icons.add,
              label: 'Nieuwe bak',
              onTap: onNewContainer,
            ),
            _ActionChip(
              icon: Icons.search,
              label: 'Item zoeken',
              onTap: onSearch,
            ),
            _ActionChip(
              icon: canQuickStash ? Icons.flash_on : Icons.lock_outline,
              label: 'QuickStash',
              onTap: onQuickStash,
              badge: canQuickStash ? null : 'Plus',
            ),
            _ActionChip(
              icon: canDocuments
                  ? Icons.document_scanner_outlined
                  : Icons.lock_outline,
              label: 'Document scannen',
              onTap: onDocScan,
              badge: canDocuments ? null : 'Pro',
            ),
            _ActionChip(
              icon: Icons.location_on_outlined,
              label: 'Locatie toevoegen',
              onTap: onAddLocation,
            ),
          ],
        ),
      ],
    );
  }
}

class _ActionChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final String? badge;

  const _ActionChip({
    required this.icon,
    required this.label,
    required this.onTap,
    this.badge,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;
    final r = BorderRadius.circular(AppRadius.full);
    return InkWell(
      onTap: onTap,
      borderRadius: r,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: LightModeColors.surfaceContainerLowest,
          borderRadius: r,
          border: Border.all(
              color: LightModeColors.outlineVariant.withValues(alpha: 0.75)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: cs.primary),
            const SizedBox(width: 8),
            Text(label,
                style: t.labelLarge
                    ?.copyWith(fontWeight: FontWeight.w800, color: cs.primary)),
            if (badge != null) ...[
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                decoration: BoxDecoration(
                  color: cs.primaryContainer.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(AppRadius.full),
                  border: Border.all(
                      color: LightModeColors.outlineVariant.withValues(alpha: 0.6)),
                ),
                child: Text(
                  badge!,
                  style: t.labelSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                    color: cs.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _UpgradeCard extends StatelessWidget {
  final String planId;
  final int maxLocations;
  final int maxContainers;
  final int maxItems;
  final int maxDocuments;
  final int usedLocations;
  final int usedContainers;
  final int usedItems;
  final int usedDocuments;
  final bool canQuickStash;
  final bool canDocuments;
  final VoidCallback onOpenAccount;

  const _UpgradeCard({
    required this.planId,
    required this.maxLocations,
    required this.maxContainers,
    required this.maxItems,
    required this.maxDocuments,
    required this.usedLocations,
    required this.usedContainers,
    required this.usedItems,
    required this.usedDocuments,
    required this.canQuickStash,
    required this.canDocuments,
    required this.onOpenAccount,
  });

  String get _planName => switch (planId) {
        SubscriptionService.planFree => 'Free',
        SubscriptionService.planPlus => 'Plus',
        SubscriptionService.planFamily => 'Family',
        SubscriptionService.planPro => 'Pro',
        SubscriptionService.planBusiness => 'Business',
        _ => 'Free',
      };

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;
    final isFree = planId == SubscriptionService.planFree;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: isFree
            ? cs.secondaryContainer.withValues(alpha: 0.22)
            : LightModeColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(
            color: isFree
                ? cs.secondary.withValues(alpha: 0.45)
                : LightModeColors.outlineVariant.withValues(alpha: 0.75)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text('Abonnement',
                    style: t.titleLarge?.copyWith(
                        fontWeight: FontWeight.w900, color: cs.primary)),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: cs.primaryContainer.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
                child: Text(_planName,
                    style: t.labelSmall?.copyWith(
                        fontWeight: FontWeight.w900,
                        color: cs.onSurfaceVariant)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            isFree
                ? 'Je gebruikt de gratis versie. Upgrade voor QuickStash, documenten en hogere limieten.'
                : 'Je hebt toegang tot premium functies en hogere limieten.',
            style: t.bodyMedium
                ?.copyWith(color: LightModeColors.onSurfaceVariant, height: 1.35),
          ),
          const SizedBox(height: 14),
          _UsageRow(
              label: 'Locaties',
              used: usedLocations,
              max: maxLocations,
              highlight: isFree),
          const SizedBox(height: 8),
          _UsageRow(
              label: 'Bakken',
              used: usedContainers,
              max: maxContainers,
              highlight: isFree),
          const SizedBox(height: 8),
          _UsageRow(
              label: 'Items', used: usedItems, max: maxItems, highlight: false),
          const SizedBox(height: 8),
          _UsageRow(
              label: 'Documenten',
              used: usedDocuments,
              max: maxDocuments,
              highlight: !canDocuments),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _FeaturePill(
                label: 'QuickStash',
                enabled: canQuickStash,
                requiredPlan: 'Plus',
              ),
              _FeaturePill(
                label: 'Document scanner',
                enabled: canDocuments,
                requiredPlan: 'Pro',
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onOpenAccount,
              icon: Icon(Icons.workspace_premium_outlined, color: cs.onSecondary),
              label: Text(
                isFree ? 'Bekijk upgrades' : 'Beheer abonnement',
                style: t.titleSmall?.copyWith(
                    color: cs.onSecondary, fontWeight: FontWeight.w900),
              ),
              style: ElevatedButton.styleFrom(backgroundColor: cs.secondary),
            ),
          ),
        ],
      ),
    );
  }
}

class _UsageRow extends StatelessWidget {
  final String label;
  final int used;
  final int max;
  final bool highlight;

  const _UsageRow({
    required this.label,
    required this.used,
    required this.max,
    required this.highlight,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;
    final ratio = max <= 0 ? 0.0 : (used / max).clamp(0.0, 1.0);
    final warn = highlight && ratio >= 0.95;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(label,
                  style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w700)),
            ),
            Text(
              max <= 0 ? '$used' : '$used / $max',
              style: t.bodySmall?.copyWith(
                fontWeight: FontWeight.w900,
                color: warn ? cs.error : cs.onSurfaceVariant,
              ),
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
            valueColor: AlwaysStoppedAnimation<Color>(
                warn ? cs.error : cs.secondary),
          ),
        ),
      ],
    );
  }
}

class _FeaturePill extends StatelessWidget {
  final String label;
  final bool enabled;
  final String requiredPlan;

  const _FeaturePill({
    required this.label,
    required this.enabled,
    required this.requiredPlan,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: enabled
            ? cs.secondaryContainer.withValues(alpha: 0.35)
            : LightModeColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppRadius.full),
        border: Border.all(
            color: enabled
                ? cs.secondary.withValues(alpha: 0.45)
                : LightModeColors.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(enabled ? Icons.check_circle : Icons.lock_outline,
              size: 16,
              color: enabled ? cs.secondary : cs.onSurfaceVariant),
          const SizedBox(width: 6),
          Text(
            enabled ? label : '$label · $requiredPlan',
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

class _DashboardStatTile extends StatefulWidget {
  final IconData icon;
  final int value;
  final String label;
  final VoidCallback onTap;

  const _DashboardStatTile(
      {required this.icon,
      required this.value,
      required this.label,
      required this.onTap});

  @override
  State<_DashboardStatTile> createState() => _DashboardStatTileState();
}

class _DashboardStatTileState extends State<_DashboardStatTile> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final border = LightModeColors.outlineVariant.withValues(alpha: 0.75);

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) => setState(() => _pressed = false),
      child: InkWell(
        onTap: widget.onTap,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        child: AnimatedScale(
          duration: const Duration(milliseconds: 140),
          curve: Curves.easeOut,
          scale: _pressed ? 0.98 : 1,
          child: Container(
            padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg, vertical: AppSpacing.md),
            decoration: BoxDecoration(
              color: LightModeColors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(AppRadius.xl),
              border: Border.all(color: border, width: 1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(widget.icon, color: cs.primary, size: 28),
                    const Spacer(),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeOutCubic,
                      child: Text(
                        '${widget.value}',
                        key: ValueKey(widget.value),
                        textAlign: TextAlign.right,
                        style: context.textStyles.headlineSmall?.copyWith(
                            color: cs.primary, fontWeight: FontWeight.w800),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(widget.label,
                    style: context.textStyles.bodyMedium
                        ?.copyWith(color: cs.onSurfaceVariant)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _QuickScanCard extends StatelessWidget {
  final VoidCallback onStartScan;

  const _QuickScanCard({required this.onStartScan});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final r = BorderRadius.circular(20);

    return Container(
      decoration: BoxDecoration(
        borderRadius: r,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [cs.primary, cs.primaryContainer],
        ),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.10),
              blurRadius: 24,
              offset: const Offset(0, 14))
        ],
      ),
      child: ClipRRect(
        borderRadius: r,
        child: Stack(
          children: [
            Positioned(
              right: -22,
              bottom: -30,
              child: Icon(Icons.qr_code_2,
                  size: 190, color: Colors.white.withValues(alpha: 0.08)),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Snel Scannen',
                      style: context.textStyles.headlineSmall?.copyWith(
                          color: cs.onPrimary, fontWeight: FontWeight.w900)),
                  const SizedBox(height: AppSpacing.lg),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: onStartScan,
                      icon: Icon(Icons.qr_code_scanner, color: cs.onSecondary),
                      label: Text('Start Scan',
                          style: TextStyle(color: cs.onSecondary)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: cs.secondary,
                        foregroundColor: cs.onSecondary,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 22, vertical: 16),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadius.md)),
                        elevation: 0,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecentScannedSection extends StatelessWidget {
  final List<Item> items;
  final String? Function(String locationId) getLocationName;
  final VoidCallback onViewAll;
  final ValueChanged<Item> onTapItem;

  const _RecentScannedSection(
      {required this.items,
      required this.getLocationName,
      required this.onViewAll,
      required this.onTapItem});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Recent bijgewerkt',
                style: context.textStyles.titleLarge
                    ?.copyWith(fontWeight: FontWeight.w800, color: cs.primary)),
            TextButton.icon(
              onPressed: onViewAll,
              icon: const Icon(Icons.arrow_forward, size: 18),
              label: const Text('Bekijk alles'),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        if (items.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: LightModeColors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(AppRadius.xl),
              border: Border.all(
                color: LightModeColors.outlineVariant.withValues(alpha: 0.75),
              ),
            ),
            child: Column(
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: cs.primaryContainer.withValues(alpha: 0.20),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.qr_code_scanner,
                      color: cs.primary, size: 34),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Nog geen items toegevoegd',
                  style: context.textStyles.titleMedium?.copyWith(
                      fontWeight: FontWeight.w900, color: cs.primary),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                Text(
                  'Scan je eerste QR-code of maak handmatig een bak aan om te starten.',
                  style: context.textStyles.bodyMedium
                      ?.copyWith(color: cs.onSurfaceVariant, height: 1.35),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          )
        else
        ...items.map((item) {
          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: _RecentScannedListTile(
              title: item.name,
              subtitle: getLocationName(item.locationId) ?? 'Onbekende locatie',
              imagePath: _itemImagePath(item),
              onTap: () => onTapItem(item),
            ),
          );
        }),
      ],
    );
  }

  String? _itemImagePath(Item item) {
    // Keep UI stable even without per-item images.
    return switch (item.category?.toLowerCase()) {
      'gereedschap' =>
        'assets/images/plastic_storage_bin_tools_close_up_blue_1778406406829.jpg',
      'elektronica' =>
        'assets/images/coiled_cables_closeup_black_1778406407994.jpg',
      'opslag' =>
        'assets/images/attic_storage_bright_minimal_white_1778406406054.jpg',
      _ => null,
    };
  }
}

class _RecentScannedListTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final String? imagePath;
  final VoidCallback onTap;

  const _RecentScannedListTile(
      {required this.title,
      required this.subtitle,
      required this.imagePath,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final r = BorderRadius.circular(AppRadius.xl);

    return InkWell(
      onTap: onTap,
      borderRadius: r,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: LightModeColors.surfaceContainerLowest,
          borderRadius: r,
          border: Border.all(
              color: LightModeColors.outlineVariant.withValues(alpha: 0.75),
              width: 1),
        ),
        child: Row(
          children: [
            _TileThumb(imagePath: imagePath),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textStyles.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(Icons.location_on_outlined,
                          size: 16, color: cs.onSurfaceVariant),
                      const SizedBox(width: 4),
                      Expanded(
                          child: Text(subtitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.textStyles.bodySmall
                                  ?.copyWith(color: cs.onSurfaceVariant))),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Icon(Icons.chevron_right, color: cs.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}

class _TileThumb extends StatelessWidget {
  final String? imagePath;

  const _TileThumb({required this.imagePath});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: 62,
      height: 52,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: cs.primaryContainer.withValues(alpha: 0.16),
        border: Border.all(
            color: LightModeColors.outlineVariant.withValues(alpha: 0.60)),
        image: imagePath == null
            ? null
            : DecorationImage(image: AssetImage(imagePath!), fit: BoxFit.cover),
      ),
      child: imagePath == null ? Icon(Icons.photo, color: cs.primary) : null,
    );
  }
}

class _PersonalTipCard extends StatelessWidget {
  const _PersonalTipCard();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final bg = cs.secondaryContainer.withValues(alpha: 0.45);
    final borderColor = cs.secondary.withValues(alpha: 0.55);
    final r = BorderRadius.circular(18);

    return CustomPaint(
      painter: _DashedBorderPainter(
          color: borderColor, radius: 18, dash: 7, gap: 5, strokeWidth: 1.3),
      child: ClipRRect(
        borderRadius: r,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(color: bg, borderRadius: r),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                    color: cs.secondary.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(12)),
                child: Icon(Icons.lightbulb_outline, color: cs.secondary),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Persoonlijke Tip',
                        style: context.textStyles.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800, color: cs.onSurface)),
                    const SizedBox(height: 6),
                    Text(
                      'Wist je dat je ook foto\'s aan je bakken kunt toevoegen? Zo zie je in één oogopslag wat erin zit zonder te openen!',
                      style: context.textStyles.bodyMedium
                          ?.copyWith(color: cs.onSurfaceVariant, height: 1.5),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  final Color color;
  final double radius;
  final double dash;
  final double gap;
  final double strokeWidth;

  const _DashedBorderPainter(
      {required this.color,
      required this.radius,
      required this.dash,
      required this.gap,
      required this.strokeWidth});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    final rrect =
        RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius));
    final path = Path()..addRRect(rrect);
    final metrics = path.computeMetrics();
    for (final metric in metrics) {
      double distance = 0;
      while (distance < metric.length) {
        final next = distance + dash;
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance = next + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.radius != radius ||
        oldDelegate.dash != dash ||
        oldDelegate.gap != gap ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
