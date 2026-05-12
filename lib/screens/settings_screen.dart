import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:scan__vind/nav.dart';
import 'package:scan__vind/services/settings_service.dart';
import 'package:scan__vind/services/subscription_service.dart';
import 'package:scan__vind/services/tag_service.dart';
import 'package:scan__vind/services/user_service.dart';
import 'package:scan__vind/auth/supabase_auth_manager.dart';
import 'package:scan__vind/theme.dart';
import 'package:url_launcher/url_launcher.dart';

enum _SettingsSection { appearance, notifications, users, locations, tags }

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

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  _SettingsSection _section = _SettingsSection.appearance;

  String _titleFor(_SettingsSection section) => switch (section) {
        _SettingsSection.appearance => 'Weergave',
        _SettingsSection.notifications => 'Notificaties',
        _SettingsSection.users => 'Gebruikers',
        _SettingsSection.locations => 'Locaties',
        _SettingsSection.tags => 'Tags',
      };

  IconData _iconFor(_SettingsSection section) => switch (section) {
        _SettingsSection.appearance => Icons.palette_outlined,
        _SettingsSection.notifications => Icons.notifications_outlined,
        _SettingsSection.users => Icons.group_outlined,
        _SettingsSection.locations => Icons.place_outlined,
        _SettingsSection.tags => Icons.local_offer_outlined,
      };

  void _openMenu() => _scaffoldKey.currentState?.openEndDrawer();

  void _select(_SettingsSection section) {
    if (section != _section) setState(() => _section = section);
    // Close the drawer.
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final title = _titleFor(_section);

    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        title: Text(title),
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: Icon(Icons.arrow_back, color: cs.onPrimary),
        ),
        actions: [
          IconButton(
            tooltip: 'Menu',
            onPressed: _openMenu,
            icon: Icon(Icons.menu_rounded, color: cs.onPrimary),
          ),
          const SizedBox(width: 6),
        ],
      ),
      endDrawer: _SettingsMenuDrawer(
        selected: _section,
        onSelected: _select,
      ),
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          transitionBuilder: (child, anim) => FadeTransition(
            opacity: anim,
            child: SlideTransition(
              position: Tween<Offset>(begin: const Offset(0.02, 0), end: Offset.zero).animate(anim),
              child: child,
            ),
          ),
          child: _SettingsSectionBody(key: ValueKey(_section), section: _section, title: title, icon: _iconFor(_section)),
        ),
      ),
    );
  }
}

class _SettingsMenuDrawer extends StatelessWidget {
  final _SettingsSection selected;
  final ValueChanged<_SettingsSection> onSelected;

  const _SettingsMenuDrawer({required this.selected, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    Widget item({required _SettingsSection section, required String title, required IconData icon}) {
      final active = section == selected;
      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: active ? cs.secondaryContainer.withValues(alpha: 0.32) : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(
            color: active ? cs.secondary.withValues(alpha: 0.35) : LightModeColors.outlineVariant.withValues(alpha: 0.35),
          ),
        ),
        child: ListTile(
          onTap: () => onSelected(section),
          leading: Icon(icon, color: active ? cs.secondary : LightModeColors.onSurfaceVariant),
          title: Text(title, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w900)),
          trailing: Icon(Icons.chevron_right_rounded, color: LightModeColors.onSurfaceVariant),
        ),
      );
    }

    return Drawer(
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
              child: Text('Instellingen', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
            ),
            const SizedBox(height: 4),
            item(section: _SettingsSection.appearance, title: 'Weergave', icon: Icons.palette_outlined),
            item(section: _SettingsSection.notifications, title: 'Notificaties', icon: Icons.notifications_outlined),
            item(section: _SettingsSection.users, title: 'Gebruikers', icon: Icons.group_outlined),
            item(section: _SettingsSection.locations, title: 'Locaties', icon: Icons.place_outlined),
            item(section: _SettingsSection.tags, title: 'Tags', icon: Icons.local_offer_outlined),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
              child: Text(
                'Tip: functies worden vrijgegeven via je abonnement.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: LightModeColors.onSurfaceVariant),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsSectionBody extends StatelessWidget {
  final _SettingsSection section;
  final String title;
  final IconData icon;

  const _SettingsSectionBody({super.key, required this.section, required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    Widget child = switch (section) {
      _SettingsSection.appearance => const _AppearancePage(),
      _SettingsSection.notifications => const _NotificationsPage(),
      _SettingsSection.users => const _UsersPage(),
      _SettingsSection.locations => const _LocationsPage(),
      _SettingsSection.tags => const _TagsPage(),
    };

    return ListView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.containerMargin, 16, AppSpacing.containerMargin, 24),
      children: [
        _SectionHeader(title: title, icon: icon),
        const SizedBox(height: 12),
        child,
        const SizedBox(height: 14),
        const _DangerZoneCard(),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final IconData icon;

  const _SectionHeader({required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: LightModeColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: LightModeColors.outlineVariant.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          Container(
            height: 40,
            width: 40,
            decoration: BoxDecoration(
              color: cs.secondaryContainer.withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: cs.secondary.withValues(alpha: 0.25)),
            ),
            child: Icon(icon, color: cs.secondary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900, height: 1.1),
            ),
          ),
        ],
      ),
    );
  }
}

class _AppearancePage extends StatelessWidget {
  const _AppearancePage();

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsService>();
    final cs = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Kies je theme', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900)),
            const SizedBox(height: 6),
            Text('Systeem volgt je toestel. Light/Dark forceert de app-weergave.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: LightModeColors.onSurfaceVariant)),
            const SizedBox(height: 14),
            _ThemeModeTile(
              title: 'Systeem',
              subtitle: 'Volg de instellingen van je telefoon',
              icon: Icons.phone_android,
              value: ThemeMode.system,
              groupValue: settings.themeMode,
              onChanged: (v) => context.read<SettingsService>().setThemeMode(v),
            ),
            const SizedBox(height: 10),
            _ThemeModeTile(
              title: 'Light',
              subtitle: 'Altijd lichte weergave',
              icon: Icons.light_mode_outlined,
              value: ThemeMode.light,
              groupValue: settings.themeMode,
              onChanged: (v) => context.read<SettingsService>().setThemeMode(v),
            ),
            const SizedBox(height: 10),
            _ThemeModeTile(
              title: 'Dark',
              subtitle: 'Altijd donkere weergave',
              icon: Icons.dark_mode_outlined,
              value: ThemeMode.dark,
              groupValue: settings.themeMode,
              onChanged: (v) => context.read<SettingsService>().setThemeMode(v),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              decoration: BoxDecoration(
                color: cs.secondaryContainer.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(color: cs.secondary.withValues(alpha: 0.22)),
              ),
              child: Row(
                children: [
                  Icon(Icons.auto_awesome, color: cs.secondary, size: 18),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Tip: Dark mode werkt het mooist met je scan-achtergrond.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(color: LightModeColors.onSurfaceVariant, height: 1.4),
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

class _ThemeModeTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final ThemeMode value;
  final ThemeMode groupValue;
  final ValueChanged<ThemeMode> onChanged;

  const _ThemeModeTile(
      {required this.title,
      required this.subtitle,
      required this.icon,
      required this.value,
      required this.groupValue,
      required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final selected = value == groupValue;

    return InkWell(
      onTap: () => onChanged(value),
      borderRadius: BorderRadius.circular(AppRadius.xl),
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
        decoration: BoxDecoration(
          color: selected ? cs.secondaryContainer.withValues(alpha: 0.28) : LightModeColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(AppRadius.xl),
          border: Border.all(
            color: selected ? cs.secondary.withValues(alpha: 0.34) : LightModeColors.outlineVariant.withValues(alpha: 0.45),
          ),
        ),
        child: Row(
          children: [
            Container(
              height: 38,
              width: 38,
              decoration: BoxDecoration(
                color: selected ? cs.secondary.withValues(alpha: 0.12) : cs.primaryContainer.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: selected ? cs.secondary : cs.primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w900)),
                  const SizedBox(height: 2),
                  Text(subtitle, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: LightModeColors.onSurfaceVariant)),
                ],
              ),
            ),
            Radio<ThemeMode>(
              value: value,
              groupValue: groupValue,
              onChanged: (v) {
                if (v == null) return;
                onChanged(v);
              },
              activeColor: cs.secondary,
            ),
          ],
        ),
      ),
    );
  }
}

class _UsersPage extends StatelessWidget {
  const _UsersPage();

  void _notAvailableYet(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: const Text('Uitnodigingen en rollen komen binnenkort.'), backgroundColor: cs.primary),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sub = context.watch<SubscriptionService>();
    final cs = Theme.of(context).colorScheme;

    return Column(
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Beheer gebruikers', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900)),
                const SizedBox(height: 6),
                Text('Afhankelijk van je abonnement kun je gezin/team beheren.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: LightModeColors.onSurfaceVariant)),
                const SizedBox(height: 14),
                _GatedActionTile(
                  title: 'Beheer Gezin',
                  subtitle: 'Voor Family en hoger',
                  icon: Icons.family_restroom_outlined,
                  allowed: sub.hasFamily,
                  badge: 'Family',
                  onTap: () => _notAvailableYet(context),
                ),
                const SizedBox(height: 10),
                _GatedActionTile(
                  title: 'Beheer Teamleden',
                  subtitle: 'Alleen voor Business',
                  icon: Icons.apartment_outlined,
                  allowed: sub.hasBusiness,
                  badge: 'Business',
                  onTap: () => _notAvailableYet(context),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                  decoration: BoxDecoration(
                    color: cs.secondaryContainer.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    border: Border.all(color: cs.secondary.withValues(alpha: 0.22)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.lock_outline, color: cs.secondary, size: 18),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Ledenbeheer (uitnodigingen, rollen en statussen) wordt later toegevoegd. De basis (accounts, locaties, bakken, items) werkt al via Supabase.',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: LightModeColors.onSurfaceVariant, height: 1.45),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _NotificationsPage extends StatelessWidget {
  const _NotificationsPage();

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsService>();
    final cs = Theme.of(context).colorScheme;

    return Column(
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Notificaties', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900)),
                const SizedBox(height: 6),
                Text('Zet meldingen aan/uit voor reminders en updates.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: LightModeColors.onSurfaceVariant)),
                const SizedBox(height: 14),
                Container(
                  decoration: BoxDecoration(
                    color: LightModeColors.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(AppRadius.xl),
                    border: Border.all(color: LightModeColors.outlineVariant.withValues(alpha: 0.45)),
                  ),
                  child: SwitchListTile.adaptive(
                    value: settings.notificationsEnabled,
                    onChanged: (v) => context.read<SettingsService>().setNotificationsEnabled(v),
                    title: Text('Notificaties inschakelen', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w900)),
                    subtitle: Text(
                      'Lokaal opgeslagen. Push-notificaties vereisen later een backend/configuratie.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(color: LightModeColors.onSurfaceVariant, height: 1.35),
                    ),
                    activeColor: cs.secondary,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                  ),
                ),
                const SizedBox(height: 12),
                InkWell(
                  onTap: () => _openExternalUrl(context, 'https://example.com/notifications'),
                  borderRadius: BorderRadius.circular(AppRadius.xl),
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                    decoration: BoxDecoration(
                      color: cs.secondaryContainer.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(AppRadius.xl),
                      border: Border.all(color: cs.secondary.withValues(alpha: 0.22)),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.help_outline, color: cs.secondary),
                        const SizedBox(width: 12),
                        const Expanded(child: Text('Meer informatie over notificaties')),
                        Icon(Icons.open_in_new, color: LightModeColors.onSurfaceVariant),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _LocationsPage extends StatelessWidget {
  const _LocationsPage();

  @override
  Widget build(BuildContext context) {
    final sub = context.watch<SubscriptionService>();
    final cs = Theme.of(context).colorScheme;
    final allowed = sub.hasPlus;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Locaties beheren', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900)),
            const SizedBox(height: 6),
            Text('Voor Plus en hoger kun je locaties beheren vanuit Instellingen.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: LightModeColors.onSurfaceVariant)),
            const SizedBox(height: 14),
            _GatedActionTile(
              title: 'Open Locaties',
              subtitle: allowed ? 'Beheer je locaties' : 'Upgrade naar Plus om locaties te beheren',
              icon: Icons.place_outlined,
              allowed: allowed,
              badge: 'Plus',
              onTap: () => context.push('/locations'),
            ),
            const SizedBox(height: 14),
            if (!allowed)
              Container(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                decoration: BoxDecoration(
                  color: cs.errorContainer.withValues(alpha: 0.20),
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  border: Border.all(color: cs.error.withValues(alpha: 0.22)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.workspace_premium_outlined, color: cs.error, size: 18),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Locaties is een Plus-feature. In deze demo kun je je plan aanpassen in Account → Abonnement.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(color: LightModeColors.onSurfaceVariant, height: 1.45),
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

class _TagsPage extends StatelessWidget {
  const _TagsPage();

  Future<void> _addTag(BuildContext context) async {
    final cs = Theme.of(context).colorScheme;
    final controller = TextEditingController();

    final created = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) {
        final viewInsets = MediaQuery.viewInsetsOf(context);
        return Padding(
          padding: EdgeInsets.fromLTRB(20, 8, 20, 20 + viewInsets.bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Nieuwe tag', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
              const SizedBox(height: 8),
              Text('Gebruik korte, herkenbare woorden (bijv. “Keuken”, “Breekbaar”).',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: LightModeColors.onSurfaceVariant)),
              const SizedBox(height: 14),
              TextField(
                controller: controller,
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration(labelText: 'Tag naam'),
                onSubmitted: (v) => context.pop(v),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => context.pop(controller.text),
                  icon: Icon(Icons.add, color: cs.onPrimary, size: 18),
                  label: Text('Toevoegen', style: TextStyle(color: cs.onPrimary, fontWeight: FontWeight.w900)),
                ),
              ),
            ],
          ),
        );
      },
    );

    final name = created?.trim();
    if (name == null || name.isEmpty) return;
    await context.read<TagService>().addTag(name);
  }

  Future<void> _editTag(BuildContext context, {required String id, required String currentName}) async {
    final cs = Theme.of(context).colorScheme;
    final controller = TextEditingController(text: currentName);

    final updated = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) {
        final viewInsets = MediaQuery.viewInsetsOf(context);
        return Padding(
          padding: EdgeInsets.fromLTRB(20, 8, 20, 20 + viewInsets.bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Tag bewerken', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
              const SizedBox(height: 8),
              Text('Pas de naam aan. Tags worden per gebruiker opgeslagen.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: LightModeColors.onSurfaceVariant)),
              const SizedBox(height: 14),
              TextField(
                controller: controller,
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration(labelText: 'Tag naam'),
                onSubmitted: (v) => context.pop(v),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => context.pop(),
                      child: const Text('Annuleren'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => context.pop(controller.text),
                      icon: Icon(Icons.save, color: cs.onPrimary, size: 18),
                      label: Text('Opslaan', style: TextStyle(color: cs.onPrimary, fontWeight: FontWeight.w900)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );

    final name = updated?.trim();
    if (name == null || name.isEmpty || name == currentName) return;
    await context.read<TagService>().updateTag(id: id, name: name);
  }

  @override
  Widget build(BuildContext context) {
    final tags = context.watch<TagService>().tags;
    final cs = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text('Tags', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900))),
                IconButton(
                  tooltip: 'Nieuwe tag',
                  onPressed: () => _addTag(context),
                  icon: Icon(Icons.add_circle_outline, color: cs.secondary),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text('Tags helpen je sneller terugvinden. Beschikbaar voor alle abonnementen.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: LightModeColors.onSurfaceVariant)),
            const SizedBox(height: 12),
            if (tags.isEmpty)
              Container(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                decoration: BoxDecoration(
                  color: LightModeColors.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  border: Border.all(color: LightModeColors.outlineVariant.withValues(alpha: 0.45)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.local_offer_outlined, color: LightModeColors.onSurfaceVariant, size: 18),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text('Nog geen tags. Voeg er eentje toe met +',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: LightModeColors.onSurfaceVariant)),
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
                    _TagChip(
                      name: t.name,
                      onTap: () => _editTag(context, id: t.id, currentName: t.name),
                      onDeleted: () => context.read<TagService>().deleteTag(t.id),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _TagChip extends StatelessWidget {
  final String name;
  final VoidCallback onTap;
  final VoidCallback onDeleted;

  const _TagChip({required this.name, required this.onTap, required this.onDeleted});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
        decoration: BoxDecoration(
          color: cs.secondaryContainer.withValues(alpha: 0.22),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: cs.secondary.withValues(alpha: 0.22)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(name, style: Theme.of(context).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(width: 6),
            IconButton(
              tooltip: 'Verwijderen',
              onPressed: onDeleted,
              constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
              padding: EdgeInsets.zero,
              iconSize: 18,
              icon: Icon(Icons.close_rounded, color: cs.secondary),
            ),
          ],
        ),
      ),
    );
  }
}

class _GatedActionTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool allowed;
  final String badge;
  final VoidCallback onTap;

  const _GatedActionTile(
      {required this.title,
      required this.subtitle,
      required this.icon,
      required this.allowed,
      required this.badge,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      onTap: allowed ? onTap : null,
      borderRadius: BorderRadius.circular(AppRadius.xl),
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
        decoration: BoxDecoration(
          color: allowed ? LightModeColors.surfaceContainerLowest : LightModeColors.surfaceContainerLowest.withValues(alpha: 0.75),
          borderRadius: BorderRadius.circular(AppRadius.xl),
          border: Border.all(color: LightModeColors.outlineVariant.withValues(alpha: 0.45)),
        ),
        child: Row(
          children: [
            Container(
              height: 38,
              width: 38,
              decoration: BoxDecoration(
                color: allowed ? cs.secondaryContainer.withValues(alpha: 0.30) : LightModeColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: allowed ? cs.secondary.withValues(alpha: 0.22) : LightModeColors.outlineVariant.withValues(alpha: 0.45)),
              ),
              child: Icon(icon, color: allowed ? cs.secondary : LightModeColors.onSurfaceVariant),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(title, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w900)),
                      ),
                      _PlanBadge(text: badge, locked: !allowed),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(subtitle, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: LightModeColors.onSurfaceVariant)),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: LightModeColors.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}

class _PlanBadge extends StatelessWidget {
  final String text;
  final bool locked;

  const _PlanBadge({required this.text, required this.locked});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final bg = locked ? LightModeColors.surfaceContainerLowest : cs.secondaryContainer.withValues(alpha: 0.28);
    final fg = locked ? LightModeColors.onSurfaceVariant : cs.secondary;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: locked ? LightModeColors.outlineVariant.withValues(alpha: 0.5) : cs.secondary.withValues(alpha: 0.22)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (locked) ...[
            Icon(Icons.lock_outline, size: 14, color: fg),
            const SizedBox(width: 6),
          ],
          Text(text, style: Theme.of(context).textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w900, color: fg)),
        ],
      ),
    );
  }
}

class _DangerZoneCard extends StatelessWidget {
  const _DangerZoneCard();

  Future<void> _confirmDelete(BuildContext context) async {
    final cs = Theme.of(context).colorScheme;

    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Account verwijderen', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
            const SizedBox(height: 8),
            Text(
              'Voor nu loggen we u uit. Definitieve accountverwijdering vereist een server-side admin flow (Edge Function) en komt later.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: LightModeColors.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => context.pop(false),
                    child: const Text('Annuleren'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: cs.error, foregroundColor: cs.onError),
                    onPressed: () => context.pop(true),
                    child: const Text('Verwijderen'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );

    if (confirmed != true) return;

    // True deletion requires an admin context. For MVP we sign the user out.
    await SupabaseAuthManager().deleteUser(context);
    if (!context.mounted) return;
    context.go(AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Beveiliging', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900)),
            const SizedBox(height: 6),
            Text('Acties die je account beïnvloeden.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: LightModeColors.onSurfaceVariant)),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _confirmDelete(context),
                icon: Icon(Icons.delete_outline, color: cs.error),
                label: Text('Account verwijderen', style: TextStyle(color: cs.error, fontWeight: FontWeight.w900)),
                style: OutlinedButton.styleFrom(side: BorderSide(color: cs.error.withValues(alpha: 0.7))),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
