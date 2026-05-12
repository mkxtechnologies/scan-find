import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:scan__vind/services/container_service.dart';
import 'package:scan__vind/services/item_service.dart';
import 'package:scan__vind/services/location_service.dart';
import 'package:scan__vind/services/scanned_document_service.dart';
import 'package:scan__vind/services/tag_service.dart';
import 'package:scan__vind/theme.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final locations = context.watch<LocationService>();
    final containers = context.watch<ContainerService>();
    final items = context.watch<ItemService>();
    final docs = context.watch<ScannedDocumentService>();
    final tags = context.watch<TagService>();

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _PageHeader(
            title: 'Dashboard',
            subtitle: 'Een snel overzicht van de belangrijkste data en activiteit.',
          ),
          const SizedBox(height: 18),
          LayoutBuilder(
            builder: (context, c) {
              final cols = c.maxWidth > 1100 ? 3 : (c.maxWidth > 720 ? 2 : 1);
              return GridView.count(
                crossAxisCount: cols,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: cols == 1 ? 3.4 : 2.0,
                children: [
                  _MetricCard(
                    title: 'Locaties',
                    value: '${locations.locations.length}',
                    icon: Icons.place_outlined,
                    tint: cs.primaryContainer,
                  ),
                  _MetricCard(
                    title: 'Bakken',
                    value: '${containers.containers.length}',
                    icon: Icons.inventory_2_outlined,
                    tint: cs.secondaryContainer,
                  ),
                  _MetricCard(
                    title: 'Items',
                    value: '${items.items.length}',
                    icon: Icons.category_outlined,
                    tint: cs.tertiaryContainer,
                  ),
                  _MetricCard(
                    title: 'Documenten',
                    value: '${docs.documents.length}',
                    icon: Icons.description_outlined,
                    tint: cs.primaryContainer,
                  ),
                  _MetricCard(
                    title: 'Tags',
                    value: '${tags.tags.length}',
                    icon: Icons.sell_outlined,
                    tint: cs.secondaryContainer,
                  ),
                  _MetricCard(
                    title: 'Open tickets',
                    value: '—',
                    icon: Icons.support_agent_outlined,
                    tint: cs.errorContainer,
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 3,
                child: _SectionCard(
                  icon: Icons.timeline_outlined,
                  title: 'Recente activiteit',
                  subtitle: 'Komt eraan: audit events, scans, abonnement-wijzigingen.',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: _SectionCard(
                  icon: Icons.health_and_safety_outlined,
                  title: 'Systeem status',
                  subtitle: 'Supabase verbonden · Auth actief · Realtime gereed.',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class AdminUsersScreen extends StatelessWidget {
  const AdminUsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return _AdminScaffoldPage(
      title: 'Gebruikers',
      subtitle: 'Zoek en beheer gebruikers, rollen en organisatie-toegang.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _MockSearchBar(hint: 'Zoek op naam, e-mail of organisatie'),
          const SizedBox(height: 12),
          _FilterRow(
            chips: const [
              _FilterChipModel('Alle', Icons.list_alt_outlined, selected: true),
              _FilterChipModel('Superadmin', Icons.shield_outlined),
              _FilterChipModel('Admin', Icons.admin_panel_settings_outlined),
              _FilterChipModel('Gebruiker', Icons.person_outline),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: _EmptyStatePanel(
              icon: Icons.people_outline,
              title: 'Gebruikersbeheer staat klaar voor data',
              description:
                  'De UI is gereed. Zodra we de Supabase-views voor users + members hebben aangesloten, '
                  'zie je hier een overzicht met rollen en toegang.',
            ),
          ),
        ],
      ),
    );
  }
}

class AdminDataScreen extends StatelessWidget {
  const AdminDataScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final locations = context.watch<LocationService>();
    final containers = context.watch<ContainerService>();
    final items = context.watch<ItemService>();
    final tags = context.watch<TagService>();
    final docs = context.watch<ScannedDocumentService>();

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _PageHeader(
            title: 'Data',
            subtitle: 'Live overzicht van entiteiten in jouw Supabase project.',
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _EntityCountCard(
                  label: 'Locaties', icon: Icons.place_outlined, count: locations.locations.length),
              _EntityCountCard(
                  label: 'Bakken', icon: Icons.inventory_2_outlined, count: containers.containers.length),
              _EntityCountCard(label: 'Items', icon: Icons.category_outlined, count: items.items.length),
              _EntityCountCard(label: 'Tags', icon: Icons.sell_outlined, count: tags.tags.length),
              _EntityCountCard(
                  label: 'Documenten', icon: Icons.description_outlined, count: docs.documents.length),
            ],
          ),
          const SizedBox(height: 18),
          _SectionCard(
            icon: Icons.cleaning_services_outlined,
            title: 'Data tooling',
            subtitle:
                'Verschijnt hier: bulk-acties, exports en archiveren van locaties, bakken, items, tags en documenten.',
          ),
        ],
      ),
    );
  }
}

class AdminAuditLogsScreen extends StatelessWidget {
  const AdminAuditLogsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return _AdminScaffoldPage(
      title: 'Audit logs',
      subtitle: 'Alle wijzigingen in het admin panel en (later) in de app.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _MockSearchBar(hint: 'Zoek op gebruiker, actie of entiteit'),
          const SizedBox(height: 12),
          _FilterRow(
            chips: const [
              _FilterChipModel('Alle', Icons.list_alt_outlined, selected: true),
              _FilterChipModel('Login', Icons.login_outlined),
              _FilterChipModel('Mutaties', Icons.edit_outlined),
              _FilterChipModel('Beheer', Icons.shield_outlined),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: _EmptyStatePanel(
              icon: Icons.history_outlined,
              title: 'Audit logs verschijnen hier',
              description:
                  'Zodra de audit-tabel met triggers in Supabase actief is, krijg je hier een doorzoekbaar overzicht.',
            ),
          ),
        ],
      ),
    );
  }
}

class AdminTicketsScreen extends StatelessWidget {
  const AdminTicketsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return _AdminScaffoldPage(
      title: 'Support tickets',
      subtitle: 'Inkomende vragen en feedback vanuit de app.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _MockSearchBar(hint: 'Zoek op onderwerp, e-mail of status'),
          const SizedBox(height: 12),
          _FilterRow(
            chips: const [
              _FilterChipModel('Open', Icons.mark_email_unread_outlined, selected: true),
              _FilterChipModel('In behandeling', Icons.pending_actions_outlined),
              _FilterChipModel('Gesloten', Icons.task_alt_outlined),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: _EmptyStatePanel(
              icon: Icons.support_agent_outlined,
              title: 'Nog geen openstaande tickets',
              description:
                  'Tickets komen automatisch binnen vanuit de “Hulp & Support” flow in de app. '
                  'Zodra die actief is, zie je hier de inkomende aanvragen met status en prioriteit.',
            ),
          ),
        ],
      ),
    );
  }
}

class AdminForbiddenScreen extends StatelessWidget {
  const AdminForbiddenScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: LightModeColors.surfaceContainerLowest,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 22, 22, 22),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: cs.errorContainer.withValues(alpha: 0.45),
                          borderRadius: BorderRadius.circular(AppRadius.lg),
                        ),
                        child: Icon(Icons.lock_outline, color: cs.error),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Geen toegang',
                                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
                            const SizedBox(height: 4),
                            Text('Dit account heeft geen admin-rechten voor het Scan & Vind admin panel.',
                                style:
                                    Theme.of(context).textTheme.bodyMedium?.copyWith(color: LightModeColors.onSurfaceVariant)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => context.canPop() ? context.pop() : context.go('/'),
                          icon: Icon(Icons.arrow_back, color: cs.primary, size: 18),
                          label: Text('Terug', style: TextStyle(color: cs.primary, fontWeight: FontWeight.w800)),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => context.go('/'),
                          icon: Icon(Icons.phone_iphone, color: cs.onPrimary, size: 18),
                          label: Text('Open app', style: TextStyle(color: cs.onPrimary, fontWeight: FontWeight.w900)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AdminScaffoldPage extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget child;

  const _AdminScaffoldPage({required this.title, required this.subtitle, required this.child});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _PageHeader(title: title, subtitle: subtitle),
        const SizedBox(height: 16),
        Expanded(child: child),
      ],
    );
  }
}

class _PageHeader extends StatelessWidget {
  final String title;
  final String subtitle;

  const _PageHeader({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900)),
        const SizedBox(height: 4),
        Text(subtitle,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: LightModeColors.onSurfaceVariant, height: 1.4)),
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color tint;

  const _MetricCard({required this.title, required this.value, required this.icon, required this.tint});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      decoration: BoxDecoration(
        color: tint.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: LightModeColors.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.lg),
              color: cs.surface,
              border: Border.all(color: LightModeColors.outlineVariant.withValues(alpha: 0.4)),
            ),
            child: Icon(icon, color: cs.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(title, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: LightModeColors.onSurfaceVariant)),
                const SizedBox(height: 2),
                Text(value, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EntityCountCard extends StatelessWidget {
  final String label;
  final IconData icon;
  final int count;

  const _EntityCountCard({required this.label, required this.icon, required this.count});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: 220,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: LightModeColors.outlineVariant.withValues(alpha: 0.55)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: cs.primaryContainer.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Icon(icon, color: cs.primary, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: LightModeColors.onSurfaceVariant)),
                Text('$count',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _SectionCard({required this.icon, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: LightModeColors.outlineVariant.withValues(alpha: 0.55)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: cs.primaryContainer.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Icon(icon, color: cs.primary, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w900)),
                const SizedBox(height: 4),
                Text(subtitle,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: LightModeColors.onSurfaceVariant,
                          height: 1.4,
                        )),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyStatePanel extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const _EmptyStatePanel({required this.icon, required this.title, required this.description});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(AppRadius.xl),
            border: Border.all(color: LightModeColors.outlineVariant.withValues(alpha: 0.55)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  color: cs.primaryContainer.withValues(alpha: 0.45),
                ),
                child: Icon(icon, color: cs.primary, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900)),
                    const SizedBox(height: 6),
                    Text(description,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: LightModeColors.onSurfaceVariant,
                              height: 1.45,
                            )),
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

class _MockSearchBar extends StatelessWidget {
  final String hint;
  const _MockSearchBar({required this.hint});

  @override
  Widget build(BuildContext context) {
    return TextField(
      enabled: false,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: const Icon(Icons.search),
        filled: true,
        fillColor: Theme.of(context).colorScheme.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          borderSide: BorderSide(color: LightModeColors.outlineVariant.withValues(alpha: 0.6)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          borderSide: BorderSide(color: LightModeColors.outlineVariant.withValues(alpha: 0.6)),
        ),
      ),
    );
  }
}

class _FilterRow extends StatelessWidget {
  final List<_FilterChipModel> chips;
  const _FilterRow({required this.chips});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: chips.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) => _FilterChip(model: chips[index]),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final _FilterChipModel model;
  const _FilterChip({required this.model});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final selected = model.selected;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: selected
            ? cs.secondaryContainer.withValues(alpha: 0.55)
            : Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.full),
        border: Border.all(
          color: selected
              ? cs.secondary.withValues(alpha: 0.55)
              : LightModeColors.outlineVariant.withValues(alpha: 0.55),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(model.icon, size: 16, color: selected ? cs.secondary : LightModeColors.onSurfaceVariant),
          const SizedBox(width: 8),
          Text(
            model.label,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: selected ? cs.secondary : LightModeColors.onSurfaceVariant,
                ),
          ),
        ],
      ),
    );
  }
}

class _FilterChipModel {
  final String label;
  final IconData icon;
  final bool selected;
  const _FilterChipModel(this.label, this.icon, {this.selected = false});
}
