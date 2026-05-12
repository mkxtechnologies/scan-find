import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:scan__vind/services/container_service.dart';
import 'package:scan__vind/services/location_service.dart';
import 'package:scan__vind/services/item_service.dart';
import 'package:scan__vind/services/tag_service.dart';
import 'package:scan__vind/supabase/supabase_config.dart';
import 'package:uuid/uuid.dart';
import 'package:scan__vind/theme.dart';
import 'package:scan__vind/widgets/app_top_header.dart';

class ContainerDetailScreen extends StatelessWidget {
  final String containerId;

  const ContainerDetailScreen({super.key, required this.containerId});

  Future<void> _confirmDelete(BuildContext context) async {
    final cs = Theme.of(context).colorScheme;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Bak verwijderen?'),
        content: const Text('Deze bak wordt definitief verwijderd. Items die hierin zitten blijven bestaan, maar verliezen hun koppeling als je ze niet verplaatst.'),
        actions: [
          TextButton(onPressed: () => context.pop(false), child: const Text('Annuleren')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: cs.error),
            onPressed: () => context.pop(true),
            child: const Text('Verwijderen'),
          ),
        ],
      ),
    );
    if (ok != true) return;

    try {
      await context.read<ContainerService>().deleteContainer(containerId);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Bak verwijderd.'), behavior: SnackBarBehavior.floating));
      context.pop();
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Verwijderen mislukt. Probeer opnieuw.'), behavior: SnackBarBehavior.floating));
    }
  }

  Future<void> _archiveContainer(BuildContext context, container) async {
    try {
      final updated = container.copyWith(status: 'archived', updatedAt: DateTime.now());
      await context.read<ContainerService>().updateContainer(updated);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Bak gearchiveerd.'), behavior: SnackBarBehavior.floating));
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Archiveren mislukt.'), behavior: SnackBarBehavior.floating));
    }
  }

  Future<void> _showAddItemSheet(BuildContext context, {required container, required locationId}) async {
    final nameCtrl = TextEditingController();
    final categoryCtrl = TextEditingController();
    final qtyCtrl = TextEditingController(text: '1');
    final tagsCtrl = TextEditingController();
    bool saving = false;

    List<String> parseTags(String raw) => raw
        .split(RegExp(r'[,\n]'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toSet()
        .toList();

    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      backgroundColor: LightModeColors.surfaceContainerLowest,
      builder: (sheetContext) {
        final bottomInset = MediaQuery.of(sheetContext).viewInsets.bottom;
        final cs = Theme.of(sheetContext).colorScheme;
        final t = Theme.of(sheetContext).textTheme;
        return StatefulBuilder(builder: (context, setSheetState) {
          Future<void> save() async {
            final name = nameCtrl.text.trim();
            final qty = int.tryParse(qtyCtrl.text.trim()) ?? 1;
            if (name.isEmpty) {
              ScaffoldMessenger.of(sheetContext).showSnackBar(const SnackBar(content: Text('Geef het item een naam.'), behavior: SnackBarBehavior.floating));
              return;
            }
            setSheetState(() => saving = true);
            try {
              final uid = SupabaseApp.requireUid();
              final item = Item(
                id: const Uuid().v4(),
                name: name,
                containerId: container.id,
                locationId: locationId as String,
                ownerId: uid,
                category: categoryCtrl.text.trim().isEmpty ? null : categoryCtrl.text.trim(),
                quantity: qty.clamp(1, 9999),
                notes: null,
                imageUrl: null,
                createdAt: DateTime.now(),
                updatedAt: DateTime.now(),
              );
              await sheetContext.read<ItemService>().addItem(item, tagNames: parseTags(tagsCtrl.text));
              if (!sheetContext.mounted) return;
              await sheetContext.read<ItemService>().loadItems();
              if (!sheetContext.mounted) return;
              ScaffoldMessenger.of(sheetContext).showSnackBar(const SnackBar(content: Text('Item toegevoegd.'), behavior: SnackBarBehavior.floating));
              sheetContext.pop();
            } catch (e) {
              debugPrint('Add item failed: $e');
              ScaffoldMessenger.of(sheetContext).showSnackBar(const SnackBar(content: Text('Toevoegen mislukt.'), behavior: SnackBarBehavior.floating));
            } finally {
              if (sheetContext.mounted) setSheetState(() => saving = false);
            }
          }

          return Padding(
            padding: EdgeInsets.fromLTRB(20, 8, 20, 18 + bottomInset),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Item toevoegen', style: t.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
                  const SizedBox(height: 8),
                  Text('Voeg een item toe aan deze bak zodat je het later direct terugvindt.', style: t.bodyMedium?.copyWith(color: LightModeColors.onSurfaceVariant, height: 1.35)),
                  const SizedBox(height: 16),
                  TextField(
                    controller: nameCtrl,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Naam',
                      hintText: 'Bijv. oplader laptop',
                      prefixIcon: Icon(Icons.edit_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: categoryCtrl,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Categorie (optioneel)',
                      hintText: 'Bijv. elektronica',
                      prefixIcon: Icon(Icons.category_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: qtyCtrl,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Aantal',
                      prefixIcon: Icon(Icons.numbers_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: tagsCtrl,
                    textInputAction: TextInputAction.done,
                    decoration: const InputDecoration(
                      labelText: 'Tags (optioneel)',
                      hintText: 'Bijv. werk, kabels, 2026',
                      prefixIcon: Icon(Icons.sell_outlined),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 52,
                    child: ElevatedButton.icon(
                      onPressed: saving ? null : save,
                      icon: Icon(Icons.add, color: cs.onSecondary),
                      label: Text(saving ? 'Opslaan…' : 'Toevoegen', style: TextStyle(color: cs.onSecondary, fontWeight: FontWeight.w900)),
                      style: ElevatedButton.styleFrom(backgroundColor: cs.secondary),
                    ),
                  ),
                ],
              ),
            ),
          );
        });
      },
    );

    nameCtrl.dispose();
    categoryCtrl.dispose();
    qtyCtrl.dispose();
    tagsCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: const AppTopHeader(),
      body: Consumer4<ContainerService, LocationService, ItemService, TagService>(
        builder: (context, containerService, locationService, itemService, tagService, child) {
          final container = containerService.getContainerById(containerId);
          if (container == null) {
            return const Center(child: Text('Container niet gevonden'));
          }

          final location = locationService.getLocationById(container.locationId);
          final items = itemService.getItemsByContainer(containerId);
          final tagIds = containerService.getTagIdsForContainer(containerId);
          final tagNameById = {for (final t in tagService.tags) t.id: t.name};
          final tags = tagIds.map((id) => tagNameById[id]).whereType<String>().toList();

          return SingleChildScrollView(
            padding: AppSpacing.paddingMd,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(context, container, location),
                const SizedBox(height: AppSpacing.xl),
                _buildQRSection(context, container),
                const SizedBox(height: AppSpacing.xl),
                _buildInfoSection(context, container),
                const SizedBox(height: AppSpacing.xl),
                _buildTagsSection(context, tags),
                const SizedBox(height: AppSpacing.xl),
                _buildItemsSection(context, items),
                const SizedBox(height: AppSpacing.xl),
                _ActionsSection(
                  onEdit: () => context.pushNamed('container-edit', pathParameters: {'id': containerId}),
                  onArchive: () => _archiveContainer(context, container),
                  onDelete: () => _confirmDelete(context),
                ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: Consumer<ContainerService>(
        builder: (context, containerService, child) {
          final container = containerService.getContainerById(containerId);
          if (container == null) return const SizedBox.shrink();
          return FloatingActionButton.extended(
            onPressed: () => _showAddItemSheet(context, container: container, locationId: container.locationId),
            backgroundColor: cs.secondary,
            icon: Icon(Icons.add, color: cs.onSecondary),
            label: Text('Item toevoegen', style: TextStyle(color: cs.onSecondary, fontWeight: FontWeight.w700)),
          );
        },
      ),
    );
  }

  Widget _buildHeader(BuildContext context, container, location) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: cs.primaryContainer,
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.inventory_2, color: cs.onPrimary, size: 32),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(container.name, style: context.textStyles.titleLarge?.bold.copyWith(color: cs.onPrimary)),
                    if (container.category != null)
                      Text(container.category!, style: context.textStyles.bodyMedium?.copyWith(color: cs.onPrimary.withValues(alpha: 0.9))),
                  ],
                ),
              ),
            ],
          ),
          if (location != null) ...[
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Icon(Icons.location_on, color: cs.onPrimary, size: 18),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    '${location.name}${container.room != null ? ' · ${container.room}' : ''}',
                    style: context.textStyles.bodyMedium?.copyWith(color: cs.onPrimary),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildQRSection(BuildContext context, container) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: LightModeColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: LightModeColors.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: cs.primaryContainer.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.qr_code, color: cs.primary, size: 40),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('QR Code', style: context.textStyles.labelMedium?.copyWith(color: cs.onSurfaceVariant)),
                const SizedBox(height: 4),
                Text(container.qrCodeId, style: context.textStyles.titleMedium?.semiBold),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoSection(BuildContext context, container) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Informatie', style: context.textStyles.titleLarge?.semiBold),
        const SizedBox(height: AppSpacing.md),
        if (container.description != null && container.description!.isNotEmpty) ...[
          _InfoRow(
            icon: Icons.description,
            label: 'Beschrijving',
            value: container.description!,
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        _InfoRow(
          icon: Icons.check_circle,
          label: 'Status',
          value: container.status,
        ),
        if (container.lastScanned != null) ...[
          const SizedBox(height: AppSpacing.sm),
          _InfoRow(
            icon: Icons.access_time,
            label: 'Laatst gescand',
            value: _formatDate(container.lastScanned!),
          ),
        ],
      ],
    );
  }

  Widget _buildItemsSection(BuildContext context, List items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Items (${items.length})', style: context.textStyles.titleLarge?.semiBold),
            if (items.isNotEmpty)
              TextButton(
                onPressed: () {},
                child: const Text('Bekijk alles'),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        if (items.isEmpty)
          Container(
            padding: const EdgeInsets.all(AppSpacing.xl),
            decoration: BoxDecoration(
              color: LightModeColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Center(
              child: Column(
                children: [
                  Icon(Icons.category_outlined, size: 48, color: LightModeColors.onSurfaceVariant.withValues(alpha: 0.5)),
                  const SizedBox(height: AppSpacing.sm),
                  Text('Nog geen items', style: context.textStyles.bodyLarge?.copyWith(color: LightModeColors.onSurfaceVariant)),
                ],
              ),
            ),
          )
        else
          ...items.map((item) => Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: _ItemCard(item: item),
          )),
      ],
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}-${date.month}-${date.year}';
  }
}

class _ActionsSection extends StatelessWidget {
  final VoidCallback onEdit;
  final VoidCallback onArchive;
  final VoidCallback onDelete;

  const _ActionsSection({
    required this.onEdit,
    required this.onArchive,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: LightModeColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: LightModeColors.outlineVariant.withValues(alpha: 0.7)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Acties', style: t.titleMedium?.copyWith(fontWeight: FontWeight.w900, color: cs.primary)),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onEdit,
              icon: const Icon(Icons.edit_outlined),
              label: const Text('Bewerken'),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onArchive,
              icon: const Icon(Icons.archive_outlined),
              label: const Text('Archiveren'),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onDelete,
              icon: Icon(Icons.delete_outline, color: cs.error),
              label: Text('Verwijderen', style: TextStyle(color: cs.error, fontWeight: FontWeight.w800)),
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: cs.error.withValues(alpha: 0.55)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

extension on ContainerDetailScreen {
  Widget _buildTagsSection(BuildContext context, List<String> tags) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Tags', style: context.textStyles.titleLarge?.semiBold),
        const SizedBox(height: AppSpacing.md),
        if (tags.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: LightModeColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Icon(Icons.sell_outlined, color: cs.onSurfaceVariant),
                const SizedBox(width: 10),
                Expanded(
                  child: Text('Nog geen tags gekoppeld.', style: context.textStyles.bodyMedium?.copyWith(color: cs.onSurfaceVariant)),
                ),
              ],
            ),
          )
        else
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final t in tags)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                  decoration: BoxDecoration(
                    color: cs.primaryContainer.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(AppRadius.full),
                    border: Border.all(color: LightModeColors.outlineVariant.withValues(alpha: 0.6)),
                  ),
                  child: Text(
                    t,
                    style: context.textStyles.labelSmall?.copyWith(fontWeight: FontWeight.w900, color: cs.onSurfaceVariant),
                  ),
                ),
            ],
          ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: LightModeColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: LightModeColors.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: Row(
        children: [
          Icon(icon, color: cs.primary, size: 20),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: context.textStyles.labelSmall?.copyWith(color: cs.onSurfaceVariant)),
                const SizedBox(height: 2),
                Text(value, style: context.textStyles.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ItemCard extends StatelessWidget {
  final item;

  const _ItemCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: LightModeColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: LightModeColors.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: cs.primaryContainer.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(Icons.category, color: cs.primary, size: 20),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.name, style: context.textStyles.titleSmall?.semiBold),
                if (item.category != null)
                  Text('${item.category} · ${item.quantity}x', style: context.textStyles.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
