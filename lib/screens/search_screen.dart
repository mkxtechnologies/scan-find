import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:scan__vind/services/item_service.dart';
import 'package:scan__vind/services/container_service.dart';
import 'package:scan__vind/services/location_service.dart';
import 'package:scan__vind/services/scanned_document_service.dart';
import 'package:scan__vind/theme.dart';
import 'package:scan__vind/widgets/app_top_header.dart';

enum _SearchFilter { all, quickStash, documents, recent }

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  _SearchFilter _filter = _SearchFilter.all;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: const AppTopHeader(),
      body: Column(
        children: [
          Padding(
            padding: AppSpacing.paddingMd,
            child: TextField(
              controller: _searchController,
              autofocus: true,
              decoration: InputDecoration(
                hintText: 'Zoek op naam, categorie, tag of notitie',
                prefixIcon: Icon(Icons.search, color: Theme.of(context).colorScheme.primary),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: Icon(Icons.clear, color: cs.onSurfaceVariant),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
              ),
              onChanged: (value) {
                setState(() => _searchQuery = value);
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.md),
            child: _FilterChips(
              value: _filter,
              onChanged: (v) => setState(() => _filter = v),
            ),
          ),
          Expanded(
            child: _searchQuery.isEmpty
                ? _buildEmptyState()
                : _buildSearchResults(),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search, size: 80, color: LightModeColors.onSurfaceVariant.withValues(alpha: 0.3)),
          const SizedBox(height: AppSpacing.md),
          Text('Zoek op naam, categorie, tag of notitie', style: context.textStyles.titleMedium?.copyWith(color: LightModeColors.onSurfaceVariant)),
          const SizedBox(height: AppSpacing.sm),
          Padding(
            padding: AppSpacing.horizontalXl,
            child: Text(
              'Tip: gebruik filters zoals QuickStash of Recent.',
              style: context.textStyles.bodyMedium?.copyWith(color: LightModeColors.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchResults() {
    return Consumer4<ItemService, ContainerService, LocationService, ScannedDocumentService>(
      builder: (context, itemService, containerService, locationService, docService, child) {
        final q = _searchQuery.trim();

        final items = _filteredItems(itemService, q);
        final documents = _filteredDocuments(docService, q);

        if (_filter == _SearchFilter.documents) {
          if (documents.isEmpty) return _EmptyResults(message: 'Geen resultaten gevonden');
          return ListView.separated(
            padding: AppSpacing.paddingMd,
            itemCount: documents.length,
            separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (context, index) {
              final doc = documents[index];
              return _DocumentResultCard(doc: doc);
            },
          );
        }

        if (items.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.search_off, size: 80, color: LightModeColors.onSurfaceVariant.withValues(alpha: 0.3)),
                const SizedBox(height: AppSpacing.md),
                Text('Geen resultaten gevonden', style: context.textStyles.titleMedium?.copyWith(color: LightModeColors.onSurfaceVariant)),
                const SizedBox(height: AppSpacing.sm),
                Text('Probeer een andere zoekterm', style: context.textStyles.bodyMedium?.copyWith(color: LightModeColors.onSurfaceVariant)),
              ],
            ),
          );
        }

        return ListView.separated(
          padding: AppSpacing.paddingMd,
          itemCount: items.length,
          separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
          itemBuilder: (context, index) {
            final item = items[index];
            final container = containerService.getContainerById(item.containerId);
            final location = container != null ? locationService.getLocationById(container.locationId) : null;

            return _SearchResultCard(
              item: item,
              container: container,
              location: location,
            );
          },
        );
      },
    );
  }

  List<dynamic> _filteredItems(ItemService itemService, String query) {
    List<dynamic> results = itemService.searchItems(query);
    if (_filter == _SearchFilter.quickStash) {
      results = results.where((it) {
        try {
          return (it.isQuickStash == true) ||
              ((it.status ?? '').toString().toLowerCase() == 'quickstash') ||
              ((it.category ?? '').toString().toLowerCase() == 'quickstash');
        } catch (_) {
          return false;
        }
      }).toList();
    } else if (_filter == _SearchFilter.recent) {
      results = [...results];
      results.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    }
    return results;
  }

  List<dynamic> _filteredDocuments(ScannedDocumentService docs, String query) {
    if (query.isEmpty) return [];
    final lower = query.toLowerCase();
    final res = docs.documents.where((d) {
      return d.title.toLowerCase().contains(lower) ||
          d.ocrText.toLowerCase().contains(lower) ||
          d.reminderType.toLowerCase().contains(lower);
    }).toList();
    res.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return res;
  }
}

class _SearchResultCard extends StatelessWidget {
  final item;
  final container;
  final location;

  const _SearchResultCard({
    required this.item,
    this.container,
    this.location,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isQuickStash = (item.isQuickStash == true) ||
        ((item.status ?? '').toString().toLowerCase() == 'quickstash') ||
        ((item.category ?? '').toString().toLowerCase() == 'quickstash');
    return InkWell(
      onTap: container != null ? () => context.push('/containers/detail/${container.id}') : null,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: LightModeColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: LightModeColors.outlineVariant.withValues(alpha: 0.6)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: cs.primaryContainer.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(isQuickStash ? Icons.flash_on : Icons.category, color: cs.primary, size: 24),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.name, style: context.textStyles.titleMedium?.semiBold, maxLines: 1, overflow: TextOverflow.ellipsis),
                      if (item.category != null)
                        Text('${item.category} · ${item.quantity}x', style: context.textStyles.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
                    ],
                  ),
                ),
                if (isQuickStash) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: cs.secondaryContainer.withValues(alpha: 0.30),
                      borderRadius: BorderRadius.circular(AppRadius.full),
                      border: Border.all(color: cs.secondary.withValues(alpha: 0.45)),
                    ),
                    child: Text('QuickStash', style: context.textStyles.labelSmall?.copyWith(fontWeight: FontWeight.w900, color: cs.onSurface)),
                  ),
                ],
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: LightModeColors.interactiveSoft,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.location_on, color: cs.primary, size: 16),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      container != null
                          ? 'Gevonden in: ${container.name}${location != null ? ' · ${location.name}' : ''}${container.room != null ? ' · ${container.room}' : ''}'
                          : 'Locatie onbekend',
                      style: context.textStyles.bodySmall?.semiBold.copyWith(color: cs.primary),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            if ((item.tags as List).isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final tag in (item.tags as List).take(6))
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                      decoration: BoxDecoration(
                        color: LightModeColors.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(AppRadius.full),
                        border: Border.all(color: LightModeColors.outlineVariant.withValues(alpha: 0.6)),
                      ),
                      child: Text(
                        tag.toString(),
                        style: context.textStyles.labelSmall?.copyWith(fontWeight: FontWeight.w900, color: cs.onSurfaceVariant),
                      ),
                    ),
                ],
              ),
            ],
            if (item.notes != null && item.notes!.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(item.notes!, style: context.textStyles.bodySmall?.copyWith(color: cs.onSurfaceVariant), maxLines: 2, overflow: TextOverflow.ellipsis),
            ],
          ],
        ),
      ),
    );
  }
}

class _FilterChips extends StatelessWidget {
  final _SearchFilter value;
  final ValueChanged<_SearchFilter> onChanged;

  const _FilterChips({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        ChoiceChip(
          label: const Text('Alle'),
          selected: value == _SearchFilter.all,
          onSelected: (_) => onChanged(_SearchFilter.all),
        ),
        ChoiceChip(
          label: const Text('QuickStash'),
          selected: value == _SearchFilter.quickStash,
          onSelected: (_) => onChanged(_SearchFilter.quickStash),
        ),
        ChoiceChip(
          label: const Text('Documenten'),
          selected: value == _SearchFilter.documents,
          onSelected: (_) => onChanged(_SearchFilter.documents),
        ),
        ChoiceChip(
          label: const Text('Recent'),
          selected: value == _SearchFilter.recent,
          onSelected: (_) => onChanged(_SearchFilter.recent),
        ),
      ],
    );
  }
}

class _EmptyResults extends StatelessWidget {
  final String message;
  const _EmptyResults({required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off, size: 80, color: LightModeColors.onSurfaceVariant.withValues(alpha: 0.3)),
          const SizedBox(height: AppSpacing.md),
          Text(message, style: context.textStyles.titleMedium?.copyWith(color: LightModeColors.onSurfaceVariant)),
        ],
      ),
    );
  }
}

class _DocumentResultCard extends StatelessWidget {
  final dynamic doc;
  const _DocumentResultCard({required this.doc});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: LightModeColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: LightModeColors.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: cs.primaryContainer.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.description_outlined, color: cs.primary),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(doc.title, style: context.textStyles.titleMedium?.semiBold, maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                Text(
                  '${doc.reminderType}${doc.reminderDate != null ? ' · ${doc.reminderDate.day}-${doc.reminderDate.month}-${doc.reminderDate.year}' : ''}',
                  style: context.textStyles.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
