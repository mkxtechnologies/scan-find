import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:scan__vind/services/location_service.dart';
import 'package:scan__vind/services/container_service.dart';
import 'package:scan__vind/theme.dart';
import 'package:scan__vind/widgets/app_top_header.dart';

class LocationsScreen extends StatelessWidget {
  const LocationsScreen({super.key});

  void _comingSoon(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Binnenkort beschikbaar in deze demo.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: const AppTopHeader(),
      body: Consumer<LocationService>(
        builder: (context, locationService, child) {
          if (locationService.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final locations = locationService.locations;

          if (locations.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.location_on_outlined, size: 64, color: LightModeColors.onSurfaceVariant.withValues(alpha: 0.5)),
                  const SizedBox(height: AppSpacing.md),
                  Text('Geen locaties', style: context.textStyles.titleLarge?.copyWith(color: LightModeColors.onSurfaceVariant)),
                  const SizedBox(height: AppSpacing.sm),
                  Text('Voeg je eerste locatie toe', style: context.textStyles.bodyMedium?.copyWith(color: LightModeColors.onSurfaceVariant)),
                  const SizedBox(height: AppSpacing.lg),
                  ElevatedButton.icon(
                    onPressed: () => _comingSoon(context),
                    icon: Icon(Icons.add, color: cs.onSecondary),
                    label: const Text('Locatie toevoegen'),
                  ),
                ],
              ),
            );
          }

          return GridView.builder(
            padding: AppSpacing.paddingMd,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: AppSpacing.md,
              mainAxisSpacing: AppSpacing.md,
              childAspectRatio: 0.85,
            ),
            itemCount: locations.length,
            itemBuilder: (context, index) {
              final location = locations[index];
              return _LocationCard(location: location);
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _comingSoon(context),
        backgroundColor: cs.secondary,
        icon: Icon(Icons.add, color: cs.onSecondary),
        label: Text('Locatie toevoegen', style: TextStyle(color: cs.onSecondary, fontWeight: FontWeight.w700)),
      ),
    );
  }
}

class _LocationCard extends StatelessWidget {
  final location;

  const _LocationCard({required this.location});

  IconData _getLocationIcon(String type) {
    switch (type.toLowerCase()) {
      case 'woning':
        return Icons.home;
      case 'zolder':
        return Icons.stairs;
      case 'garage':
        return Icons.garage;
      case 'kantoor':
        return Icons.business;
      case 'magazijn':
        return Icons.warehouse;
      default:
        return Icons.location_on;
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final containerService = context.watch<ContainerService>();
    final containerCount = containerService.getContainersByLocation(location.id).length;

    return InkWell(
      onTap: () => context.push('/location/${location.id}'),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        decoration: BoxDecoration(
          color: LightModeColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: LightModeColors.outlineVariant.withValues(alpha: 0.6)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: cs.primaryContainer.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(_getLocationIcon(location.type), color: cs.primary, size: 32),
              ),
              const Spacer(),
              Text(location.name, style: context.textStyles.titleLarge?.bold.copyWith(color: cs.primary), maxLines: 1, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 4),
              Text(location.type, style: context.textStyles.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: LightModeColors.interactiveSoft,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.inventory_2, color: cs.primary, size: 14),
                        const SizedBox(width: 4),
                        Text('$containerCount bakken', style: context.textStyles.labelSmall?.semiBold.copyWith(color: cs.primary)),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
