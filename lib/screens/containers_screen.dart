import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:scan__vind/models/container.dart' as model;
import 'package:scan__vind/services/container_service.dart';
import 'package:scan__vind/services/item_service.dart';
import 'package:scan__vind/services/location_service.dart';
import 'package:scan__vind/theme.dart';
import 'package:scan__vind/widgets/app_top_header.dart';

class ContainersScreen extends StatefulWidget {
  const ContainersScreen({super.key});

  @override
  State<ContainersScreen> createState() => _ContainersScreenState();
}

class _ContainersScreenState extends State<ContainersScreen> {
  final _searchController = TextEditingController();
  String _query = '';
  String? _selectedLocationId;
  String? _selectedTagId;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      final next = _searchController.text.trim();
      if (next == _query) return;
      setState(() => _query = next);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearFilters() {
    setState(() {
      _selectedLocationId = null;
      _selectedTagId = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = context.textStyles;

    return Scaffold(
      appBar: const AppTopHeader(),
      body: Consumer4<ContainerService, ItemService, LocationService, TagService>(
        builder: (context, containerService, itemService, locationService, tagService, child) {
          if (containerService.isLoading || itemService.isLoading || locationService.isLoading || tagService.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final containers = containerService.containers;
          final selectedLocationId = _selectedLocationId;
          final selectedTagId = _selectedTagId;

          final filtered = containers.where((c) {
            if (selectedLocationId != null && c.locationId != selectedLocationId) {
              return false;
            }
            if (selectedTagId != null) {
              final tagIds = containerService.getTagIdsForContainer(c.id);
              if (!tagIds.contains(selectedTagId)) return false;
            }

            if (_query.isEmpty) return true;
            final q = _query.toLowerCase();
            return c.name.toLowerCase().contains(q) ||
                (c.description?.toLowerCase().contains(q) ?? false) ||
                (c.category?.toLowerCase().contains(q) ?? false) ||
                c.qrCodeId.toLowerCase().contains(q);
          }).toList();

          final totalItems = itemService.items.length;
          final totalContainers = containers.length;
          final tagNameById = {for (final t in tagService.tags) t.id: t.name};

          return ListView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.xxl),
            children: [
              _SearchField(controller: _searchController),
              const SizedBox(height: AppSpacing.md),
              _HeaderActions(
                hasActiveFilters: _selectedLocationId != null || _selectedTagId != null,
                onClearFilters: _clearFilters,
                onNewContainer: () => context.pushNamed('container-new'),
              ),
              const SizedBox(height: AppSpacing.md),
              _FiltersRow(
                locations: locationService.locations,
                tags: tagService.tags,
                selectedLocationId: _selectedLocationId,
                selectedTagId: _selectedTagId,
                onLocationChanged: (id) => setState(() => _selectedLocationId = id),
                onTagChanged: (id) => setState(() => _selectedTagId = id),
              ),
              const SizedBox(height: AppSpacing.md),
              _InventoryStatsCard(
                totalItems: totalItems,
                checkedContainers: (totalContainers * 0.75).round().clamp(0, totalContainers),
                reports: 3,
              ),
              const SizedBox(height: AppSpacing.md),
              _QuickScanCard(onTap: () => context.go('/qr-scan')),
              const SizedBox(height: AppSpacing.md),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                switchInCurve: Curves.easeOut,
                switchOutCurve: Curves.easeIn,
                child: filtered.isEmpty
                    ? Padding(
                        key: const ValueKey('empty'),
                        padding: const EdgeInsets.only(top: AppSpacing.xl),
                        child: _EmptyContainersState(
                          query: _query,
                          onClearSearch: () {
                            _searchController.clear();
                            FocusScope.of(context).unfocus();
                          },
                          onCreate: () => context.pushNamed('container-new'),
                        ),
                      )
                    : _ContainersGrid(
                        key: const ValueKey('grid'),
                        containers: filtered,
                        getLocationName: (id) => locationService.getLocationById(id)?.name,
                        getItemCount: (id) => containerService.getItemCount(id),
                        getTags: (id) => containerService.getTagIdsForContainer(id).map((tid) => tagNameById[tid]).whereType<String>().toList(),
                        onOpen: (id) => context.pushNamed('container-detail', pathParameters: {'id': id}),
                      ),
              ),
              _CreateContainerCard(onTap: () => context.pushNamed('container-new')),
            ],
          );
        },
      ),
    );
  }
}

class _ContainersGrid extends StatelessWidget {
  final List<model.Container> containers;
  final String? Function(String locationId) getLocationName;
  final int Function(String containerId) getItemCount;
  final List<String> Function(String containerId) getTags;
  final ValueChanged<String> onOpen;

  const _ContainersGrid({
    super.key,
    required this.containers,
    required this.getLocationName,
    required this.getItemCount,
    required this.getTags,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        // 2 columns on phone, 3 on wide screens.
        final crossAxisCount = c.maxWidth >= 720 ? 3 : 2;
        final childAspectRatio = c.maxWidth >= 720 ? 0.92 : 0.86;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: AppSpacing.md,
            mainAxisSpacing: AppSpacing.md,
            childAspectRatio: childAspectRatio,
          ),
          itemCount: containers.length,
          itemBuilder: (context, i) {
            final ct = containers[i];
            return _BakGridCard(
              container: ct,
              locationName: getLocationName(ct.locationId),
              itemCount: getItemCount(ct.id),
              tags: getTags(ct.id),
              onTap: () => onOpen(ct.id),
            );
          },
        );
      },
    );
  }
}

class _BakGridCard extends StatelessWidget {
  final model.Container container;
  final int itemCount;
  final String? locationName;
  final List<String> tags;
  final VoidCallback onTap;

  const _BakGridCard({
    required this.container,
    required this.itemCount,
    required this.locationName,
    required this.tags,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = context.textStyles;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: Container(
        decoration: BoxDecoration(
          color: LightModeColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: LightModeColors.outlineVariant.withValues(alpha: 0.6)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(AppRadius.lg),
                  topRight: Radius.circular(AppRadius.lg),
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _ContainerImage(imageUrl: container.imageUrl),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.black.withValues(alpha: 0.0), Colors.black.withValues(alpha: 0.28)],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                    ),
                    Positioned(
                      left: 10,
                      top: 10,
                      child: Row(
                        children: [
                          if (container.colorKey != null && container.colorKey!.isNotEmpty)
                            _ColorDot(colorKey: container.colorKey!),
                          if ((locationName ?? '').trim().isNotEmpty)
                            Container(
                              margin: const EdgeInsets.only(left: 8),
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: cs.primary,
                                borderRadius: BorderRadius.circular(AppRadius.full),
                                border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
                              ),
                              child: Text(
                                locationName!.toUpperCase(),
                                style: text.labelSmall?.copyWith(color: cs.onPrimary, fontWeight: FontWeight.w800, letterSpacing: 0.6),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(container.name, style: text.titleSmall?.copyWith(color: cs.primary, fontWeight: FontWeight.w900), maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 4),
                  Text(
                    container.description ?? '',
                    style: text.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (tags.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final t in tags.take(3))
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                            decoration: BoxDecoration(
                              color: cs.primaryContainer.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(AppRadius.full),
                              border: Border.all(color: LightModeColors.outlineVariant.withValues(alpha: 0.55)),
                            ),
                            child: Text(
                              t,
                              style: text.labelSmall?.copyWith(fontWeight: FontWeight.w900, color: cs.onSurfaceVariant),
                            ),
                          ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Icon(Icons.inventory_2_outlined, size: 16, color: cs.onSurfaceVariant),
                      const SizedBox(width: 6),
                      Expanded(child: Text('$itemCount items', style: text.bodySmall?.copyWith(color: cs.onSurfaceVariant, fontWeight: FontWeight.w700), overflow: TextOverflow.ellipsis)),
                      Icon(Icons.chevron_right, color: cs.secondary),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Bijgewerkt: ${_formatShortDate(container.updatedAt)}',
                    style: text.labelSmall?.copyWith(color: cs.onSurfaceVariant, fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatShortDate(DateTime d) => '${d.day.toString().padLeft(2, '0')}-${d.month.toString().padLeft(2, '0')}-${d.year}';
}

class _ColorDot extends StatelessWidget {
  final String colorKey;
  const _ColorDot({required this.colorKey});

  Color _resolve(String k) => switch (k) {
    'blue' => Colors.blue,
    'red' => Colors.red,
    'green' => Colors.green,
    'yellow' => Colors.yellow,
    'orange' => Colors.orange,
    'purple' => Colors.purple,
    'pink' => Colors.pink,
    'gray' => Colors.blueGrey,
    'white' => Colors.white,
    'black' => Colors.black,
    _ => Colors.blueGrey,
  };

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final c = _resolve(colorKey);
    return Container(
      width: 26,
      height: 26,
      decoration: BoxDecoration(
        color: c,
        shape: BoxShape.circle,
        border: Border.all(color: c == Colors.white ? cs.onSurfaceVariant : Colors.white.withValues(alpha: 0.65), width: 2),
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  final TextEditingController controller;
  const _SearchField({required this.controller});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      textInputAction: TextInputAction.search,
      decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Zoek bakken...'),
    );
  }
}

class _EmptyContainersState extends StatelessWidget {
  final String query;
  final VoidCallback onClearSearch;
  final VoidCallback onCreate;

  const _EmptyContainersState({required this.query, required this.onClearSearch, required this.onCreate});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = context.textStyles;
    final hasQuery = query.trim().isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: LightModeColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.7)),
      ),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: cs.secondaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.inventory_2_outlined, color: cs.onSecondaryContainer, size: 34),
          ),
          const SizedBox(height: AppSpacing.md),
          Text('Geen bakken gevonden', style: text.titleLarge?.copyWith(color: cs.onSurface, fontWeight: FontWeight.w800), textAlign: TextAlign.center),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Pas je zoekopdracht aan of maak een nieuwe bak.',
            style: text.bodyMedium?.copyWith(color: cs.onSurfaceVariant, height: 1.45),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              if (hasQuery)
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onClearSearch,
                    icon: Icon(Icons.close, color: cs.primary),
                    label: Text('Wis zoekopdracht', style: TextStyle(color: cs.primary, fontWeight: FontWeight.w700)),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: cs.primary.withValues(alpha: 0.35)),
                      backgroundColor: LightModeColors.surfaceContainerLowest,
                    ),
                  ),
                ),
              if (hasQuery) const SizedBox(width: AppSpacing.md),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: onCreate,
                  icon: Icon(Icons.add, color: cs.onSecondary),
                  label: Text('Nieuwe bak', style: TextStyle(color: cs.onSecondary, fontWeight: FontWeight.w800)),
                  style: ElevatedButton.styleFrom(backgroundColor: cs.secondary),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeaderActions extends StatelessWidget {
  final bool hasActiveFilters;
  final VoidCallback onClearFilters;
  final VoidCallback onNewContainer;

  const _HeaderActions({
    required this.hasActiveFilters,
    required this.onClearFilters,
    required this.onNewContainer,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: hasActiveFilters ? onClearFilters : null,
            icon: const Icon(Icons.filter_alt_off),
            label: const Text('Wis filters'),
            style: OutlinedButton.styleFrom(
              backgroundColor: LightModeColors.surfaceContainerLowest,
              foregroundColor: cs.primary,
              side: BorderSide(color: LightModeColors.outlineVariant.withValues(alpha: 0.9)),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: onNewContainer,
            icon: Icon(Icons.add, color: cs.onSecondary),
            label: Text('Nieuwe Bak', style: TextStyle(color: cs.onSecondary, fontWeight: FontWeight.w700)),
            style: ElevatedButton.styleFrom(backgroundColor: cs.secondary),
          ),
        ),
      ],
    );
  }
}

class _FiltersRow extends StatelessWidget {
  final List<dynamic> locations;
  final List<dynamic> tags;
  final String? selectedLocationId;
  final String? selectedTagId;
  final ValueChanged<String?> onLocationChanged;
  final ValueChanged<String?> onTagChanged;

  const _FiltersRow({
    required this.locations,
    required this.tags,
    required this.selectedLocationId,
    required this.selectedTagId,
    required this.onLocationChanged,
    required this.onTagChanged,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final t = context.textStyles;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: LightModeColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: LightModeColors.outlineVariant.withValues(alpha: 0.75)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.tune, size: 18, color: cs.primary),
              const SizedBox(width: 8),
              Text('Filters', style: t.titleSmall?.copyWith(fontWeight: FontWeight.w900, color: cs.primary)),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: selectedLocationId,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.location_on_outlined),
                    hintText: 'Locatie',
                  ),
                  items: [
                    const DropdownMenuItem<String>(value: null, child: Text('Alle locaties')),
                    for (final l in locations)
                      DropdownMenuItem<String>(
                        value: (l as dynamic).id as String,
                        child: Text((l as dynamic).name as String),
                      ),
                  ],
                  onChanged: onLocationChanged,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: selectedTagId,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.sell_outlined),
                    hintText: 'Tag',
                  ),
                  items: [
                    const DropdownMenuItem<String>(value: null, child: Text('Alle tags')),
                    for (final tag in tags)
                      DropdownMenuItem<String>(
                        value: (tag as dynamic).id as String,
                        child: Text((tag as dynamic).name as String),
                      ),
                  ],
                  onChanged: onTagChanged,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InventoryStatsCard extends StatelessWidget {
  final int totalItems;
  final int checkedContainers;
  final int reports;

  const _InventoryStatsCard({
    required this.totalItems,
    required this.checkedContainers,
    required this.reports,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = context.textStyles;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.xl),
        gradient: LinearGradient(
          colors: [cs.primaryContainer, cs.primary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.xl),
        child: Stack(
          children: [
            Positioned(
              right: -30,
              top: -20,
              child: Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(42),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('ACTIEVE INVENTARIS', style: text.labelSmall?.copyWith(color: cs.onPrimary.withValues(alpha: 0.8), letterSpacing: 1.1, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('$totalItems', style: text.displayMedium?.copyWith(color: cs.onPrimary, height: 1.0, fontWeight: FontWeight.w800)),
                      const SizedBox(width: 10),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text('Items', style: text.titleMedium?.copyWith(color: cs.onPrimary.withValues(alpha: 0.9), fontWeight: FontWeight.w500)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      _BulletStat(text: '$checkedContainers Bakken Gecheckt'),
                      const SizedBox(width: 16),
                      _BulletStat(text: '$reports Meldingen'),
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

class _BulletStat extends StatelessWidget {
  final String text;
  const _BulletStat({required this.text});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final t = context.textStyles;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 6, height: 6, decoration: BoxDecoration(color: cs.secondary, borderRadius: BorderRadius.circular(AppRadius.full))),
        const SizedBox(width: 6),
        Text(text, style: t.labelSmall?.copyWith(color: cs.onPrimary.withValues(alpha: 0.9), fontWeight: FontWeight.w600)),
      ],
    );
  }
}

class _QuickScanCard extends StatelessWidget {
  final VoidCallback onTap;
  const _QuickScanCard({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = context.textStyles;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: LightModeColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: LightModeColors.outlineVariant.withValues(alpha: 0.7)),
        ),
        child: Column(
          children: [
            Icon(Icons.qr_code_2, size: 44, color: cs.secondary),
            const SizedBox(height: 8),
            Text('Snel Scannen', style: text.titleMedium?.copyWith(color: cs.primary, fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text(
              'Houd een QR-code voor de camera om direct details te zien.',
              style: text.bodySmall?.copyWith(color: cs.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _BakListCard extends StatelessWidget {
  final model.Container container;
  final int itemCount;
  final String? locationName;
  final VoidCallback onTap;

  const _BakListCard({
    required this.container,
    required this.itemCount,
    required this.locationName,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = context.textStyles;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: Container(
        decoration: BoxDecoration(
          color: LightModeColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: LightModeColors.outlineVariant.withValues(alpha: 0.6)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _BakImageHeader(
              imageUrl: container.imageUrl,
              badge: (locationName ?? '').isEmpty ? null : locationName,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.md),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(container.name, style: text.titleMedium?.copyWith(color: cs.primary, fontWeight: FontWeight.w800)),
                        const SizedBox(height: 4),
                        Text(
                          container.description ?? '',
                          style: text.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Icon(Icons.inventory_2_outlined, size: 16, color: cs.onSurfaceVariant),
                            const SizedBox(width: 6),
                            Text('$itemCount Items', style: text.bodySmall?.copyWith(color: cs.onSurfaceVariant, fontWeight: FontWeight.w500)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Padding(
                    padding: const EdgeInsets.only(top: 18),
                    child: Icon(Icons.chevron_right, color: cs.secondary),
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

class _BakImageHeader extends StatelessWidget {
  final String? imageUrl;
  final String? badge;

  const _BakImageHeader({
    required this.imageUrl,
    required this.badge,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return ClipRRect(
      borderRadius: const BorderRadius.only(
        topLeft: Radius.circular(AppRadius.lg),
        topRight: Radius.circular(AppRadius.lg),
      ),
      child: SizedBox(
        height: 140,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            _ContainerImage(imageUrl: imageUrl),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.black.withValues(alpha: 0.0), Colors.black.withValues(alpha: 0.28)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
            if (badge != null && badge!.trim().isNotEmpty)
              Positioned(
                top: 10,
                right: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: cs.primary,
                    borderRadius: BorderRadius.circular(AppRadius.full),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
                  ),
                  child: Text(
                    badge!.toUpperCase(),
                    style: context.textStyles.labelSmall?.copyWith(color: cs.onPrimary, fontWeight: FontWeight.w800, letterSpacing: 0.6),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ContainerImage extends StatelessWidget {
  final String? imageUrl;
  const _ContainerImage({required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    if (imageUrl == null || imageUrl!.trim().isEmpty) {
      return Container(
        color: cs.primaryContainer.withValues(alpha: 0.18),
        child: Icon(Icons.inventory_2_outlined, size: 44, color: cs.primary.withValues(alpha: 0.8)),
      );
    }

    final url = imageUrl!.trim();
    if (url.startsWith('assets/')) {
      return Image.asset(url, fit: BoxFit.cover);
    }
    return Image.network(url, fit: BoxFit.cover, errorBuilder: (context, error, stack) {
      return Container(
        color: cs.primaryContainer.withValues(alpha: 0.18),
        child: Icon(Icons.image_not_supported_outlined, size: 44, color: cs.primary.withValues(alpha: 0.8)),
      );
    });
  }
}

class _CreateContainerCard extends StatelessWidget {
  final VoidCallback onTap;
  const _CreateContainerCard({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = context.textStyles;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: LightModeColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: LightModeColors.outlineVariant.withValues(alpha: 0.75), style: BorderStyle.solid),
        ),
        child: Column(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: LightModeColors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(AppRadius.full),
                border: Border.all(color: LightModeColors.outlineVariant.withValues(alpha: 0.7)),
              ),
              child: Icon(Icons.add, color: cs.onSurfaceVariant),
            ),
            const SizedBox(height: 10),
            Text('Nieuwe Container', style: text.titleMedium?.copyWith(color: cs.onSurfaceVariant, fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text(
              'Scan een QR-code om een nieuwe bak te registreren.',
              style: text.bodySmall?.copyWith(color: cs.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
