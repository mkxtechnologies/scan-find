import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:scan__vind/models/container.dart' as container_model;
import 'package:scan__vind/models/location.dart' as location_model;
import 'package:scan__vind/models/tag.dart';
import 'package:scan__vind/services/container_service.dart';
import 'package:scan__vind/services/location_service.dart';
import 'package:scan__vind/services/settings_service.dart';
import 'package:scan__vind/services/subscription_service.dart';
import 'package:scan__vind/services/tag_service.dart';
import 'package:scan__vind/theme.dart';

class ContainerEditScreen extends StatefulWidget {
  final String? containerId;
  final String? prefillQrCode;
  const ContainerEditScreen({super.key, this.containerId, this.prefillQrCode});

  @override
  State<ContainerEditScreen> createState() => _ContainerEditScreenState();
}

class _ContainerEditScreenState extends State<ContainerEditScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _codeCtrl = TextEditingController();
  final _descCtrl = TextEditingController();

  String? _locationId;
  String _type = 'Bak';
  String? _colorKey;
  String? _size;
  final Set<String> _selectedTagIds = {};
  bool _saving = false;
  bool _didInit = false;

  static const _typeOptions = <String>['Bak', 'Doos', 'Kast', 'Krat', 'Opslagbox', 'Koffer', 'Tas', 'Overig'];
  static const _sizeOptions = <String>['Klein', 'Middel', 'Groot', 'Extra Groot'];

  static const _colorOptions = <_ColorOption>[
    _ColorOption('blue', Colors.blue),
    _ColorOption('red', Colors.red),
    _ColorOption('green', Colors.green),
    _ColorOption('yellow', Colors.yellow),
    _ColorOption('orange', Colors.orange),
    _ColorOption('purple', Colors.purple),
    _ColorOption('pink', Colors.pink),
    _ColorOption('gray', Colors.blueGrey),
    _ColorOption('white', Colors.white),
    _ColorOption('black', Colors.black),
  ];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _codeCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_didInit) return;
    _didInit = true;

    final containerService = context.read<ContainerService>();
    final locationService = context.read<LocationService>();
    final settings = context.read<SettingsService>();
    final sub = context.read<SubscriptionService>();
    final tagService = context.read<TagService>();

    // Ensure tags are loaded for selection.
    if (!tagService.initialized && !tagService.isLoading) {
      unawaited(tagService.load());
    }

    final locations = locationService.locations;
    final editing = widget.containerId != null ? containerService.getContainerById(widget.containerId!) : null;
    if (editing != null) {
      _nameCtrl.text = editing.name;
      _codeCtrl.text = editing.qrCodeId;
      _descCtrl.text = editing.description ?? '';
      _locationId = editing.locationId;
      _type = (editing.category?.trim().isNotEmpty ?? false) ? editing.category!.trim() : 'Bak';
      _colorKey = editing.colorKey;
      _size = editing.size;
      unawaited(_loadExistingTags(editing.id));
      return;
    }

    // Create flow: pick location behavior:
    // - If 0 locations (shouldn't happen after onboarding), leave null.
    // - If 1 location, auto select.
    // - If multiple, select last used if available, else first.
    // Subscription rule:
    // - Free plan: maxLocations == 1 → always force the first (default/Home) location.
    // - Higher plans: allow choosing (and default to last chosen if still exists).
    final last = settings.lastSelectedLocationId;
    if (locations.isEmpty) {
      _locationId = null;
    } else if (sub.maxLocations <= 1) {
      _locationId = locations.first.id;
    } else if (locations.length == 1) {
      _locationId = locations.first.id;
    } else {
      final exists = last != null && locations.any((l) => l.id == last);
      _locationId = exists ? last : locations.first.id;
    }

    // Prefer prefill QR code (e.g. scanned but unknown), otherwise generate one.
    final prefill = widget.prefillQrCode?.trim();
    if (prefill != null && prefill.isNotEmpty) {
      _codeCtrl.text = prefill;
    } else {
      _codeCtrl.text = _generateCode();
    }
  }

  Future<void> _loadExistingTags(String containerId) async {
    try {
      final service = context.read<ContainerService>();
      final tagIds = await service.getContainerTagIds(containerId);
      if (!mounted) return;
      setState(() {
        _selectedTagIds
          ..clear()
          ..addAll(tagIds);
      });
    } catch (e) {
      debugPrint('Failed to load container tags: $e');
    }
  }

  String _generateCode() {
    final rnd = Random();
    final n = 1000 + rnd.nextInt(9000);
    return 'U-$n';
  }

  Future<void> _save() async {
    if (_saving) return;
    final ok = _formKey.currentState?.validate() ?? false;
    if (!ok) return;
    if (_locationId == null || _locationId!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Selecteer een locatie.')));
      return;
    }

    setState(() => _saving = true);
    try {
      final containerService = context.read<ContainerService>();
      final settings = context.read<SettingsService>();

      final name = _nameCtrl.text.trim();
      final code = _codeCtrl.text.trim();
      final desc = _descCtrl.text.trim();
      final tags = _selectedTagIds.toList();

      if (widget.containerId == null) {
        final created = await containerService.addContainer(
          name: name,
          qrCode: code,
          locationId: _locationId!,
          type: _type,
          zone: null,
          description: desc.isEmpty ? null : desc,
          colorKey: _colorKey,
          size: _size,
          tagIds: tags,
        );
        if (created != null) {
          await settings.setLastSelectedLocationId(_locationId!);
        }
      } else {
        final existing = containerService.getContainerById(widget.containerId!);
        if (existing == null) throw StateError('Container not found');
        final updated = existing.copyWith(
          name: name,
          qrCodeId: code,
          locationId: _locationId!,
          category: _type,
          description: desc.isEmpty ? null : desc,
          colorKey: _colorKey,
          size: _size,
          updatedAt: DateTime.now(),
        );
        await containerService.updateContainer(updated, tagIds: tags);
        await settings.setLastSelectedLocationId(_locationId!);
      }

      if (!mounted) return;
      context.pop();
    } catch (e) {
      debugPrint('Save container failed: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Opslaan mislukt. Probeer opnieuw.')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = context.textStyles;
    final locationService = context.watch<LocationService>();
    final tagService = context.watch<TagService>();
    final containerService = context.watch<ContainerService>();
    final sub = context.watch<SubscriptionService>();

    final isEdit = widget.containerId != null;
    final locations = locationService.locations;
    final editing = isEdit ? containerService.getContainerById(widget.containerId!) : null;
    final title = isEdit ? 'Bak bewerken' : 'Nieuwe bak';

    // If services are still loading, avoid building a form with empty data.
    final isLoading = locationService.isLoading || tagService.isLoading || sub.isLoading;

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          TextButton.icon(
            onPressed: _saving ? null : _save,
            icon: Icon(Icons.check, color: cs.primary),
            label: Text('Opslaan', style: TextStyle(color: cs.primary, fontWeight: FontWeight.w800)),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.xxl),
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: LightModeColors.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(AppRadius.xl),
                      border: Border.all(color: LightModeColors.outlineVariant.withValues(alpha: 0.7)),
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                    Text('Locatie', style: text.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 8),
                    _LocationPicker(
                      locations: locations,
                      selectedId: _locationId,
                      enabled: sub.maxLocations > 1 && locations.length > 1,
                      onChanged: (id) => setState(() => _locationId = id),
                    ),
                    const SizedBox(height: AppSpacing.md),

                    Text('Naam', style: text.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _nameCtrl,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(hintText: 'Bijv. Kerstversiering'),
                      validator: (v) => (v == null || v.trim().isEmpty) ? 'Naam is verplicht' : null,
                    ),
                    const SizedBox(height: AppSpacing.md),

                    Text('Code', style: text.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _codeCtrl,
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(hintText: 'U-3696'),
                            validator: (v) => (v == null || v.trim().isEmpty) ? 'Code is verplicht' : null,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        OutlinedButton(
                          onPressed: _saving
                              ? null
                              : () {
                                  setState(() => _codeCtrl.text = _generateCode());
                                },
                          child: const Text('Genereer'),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),

                    Text('Type', style: text.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 10),
                    _TypeGrid(
                      value: _type,
                      options: _typeOptions,
                      onChanged: (v) => setState(() => _type = v),
                    ),
                    const SizedBox(height: AppSpacing.md),

                    Text('Kleur', style: text.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 10),
                    _ColorRow(
                      selectedKey: _colorKey,
                      options: _colorOptions,
                      onSelected: (key) => setState(() => _colorKey = key),
                    ),
                    const SizedBox(height: AppSpacing.md),

                    Text('Grootte', style: text.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: _size,
                      decoration: const InputDecoration(hintText: 'Selecteer grootte'),
                      items: [
                        for (final s in _sizeOptions) DropdownMenuItem(value: s, child: Text(s)),
                      ],
                      onChanged: (v) => setState(() => _size = v),
                    ),
                    const SizedBox(height: AppSpacing.md),

                    Text('Omschrijving', style: text.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _descCtrl,
                      minLines: 3,
                      maxLines: 5,
                      decoration: const InputDecoration(hintText: 'Bijv. kerstversiering en lichtjes'),
                    ),
                    const SizedBox(height: AppSpacing.md),

                    Row(
                      children: [
                        Expanded(child: Text('Tags', style: text.titleSmall?.copyWith(fontWeight: FontWeight.w800))),
                        IconButton(
                          tooltip: 'Nieuwe tag',
                          onPressed: () async {
                            final createdId = await _createTagFromBottomSheet(context);
                            if (!mounted || createdId == null) return;
                            setState(() => _selectedTagIds.add(createdId));
                          },
                          icon: Icon(Icons.add_circle_outline, color: cs.secondary),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    _TagPicker(
                      tags: tagService.tags,
                      selectedTagIds: _selectedTagIds,
                      onToggle: (id) {
                        setState(() {
                          if (_selectedTagIds.contains(id)) {
                            _selectedTagIds.remove(id);
                          } else {
                            _selectedTagIds.add(id);
                          }
                        });
                      },
                      onAddTag: () async {
                        final createdId = await _createTagFromBottomSheet(context);
                        if (!mounted || createdId == null) return;
                        setState(() => _selectedTagIds.add(createdId));
                      },
                    ),

                    if (editing != null)
                      Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.md),
                        child: Text('Laatste scan: ${editing.lastScanned?.toLocal().toString().split('.').first ?? '—'}', style: text.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
                      ),

                    const SizedBox(height: AppSpacing.lg),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _saving ? null : _save,
                        icon: Icon(Icons.save, color: cs.onPrimary),
                        label: Text(_saving ? 'Opslaan…' : 'Opslaan', style: TextStyle(color: cs.onPrimary, fontWeight: FontWeight.w800)),
                      ),
                    ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _LocationPicker extends StatelessWidget {
  final List<location_model.Location> locations;
  final String? selectedId;
  final bool enabled;
  final ValueChanged<String?> onChanged;

  const _LocationPicker({
    required this.locations,
    required this.selectedId,
    required this.enabled,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    if (locations.isEmpty) {
      return const InputDecorator(
        decoration: InputDecoration(),
        child: Text('Geen locaties gevonden'),
      );
    }

    if (locations.length == 1) {
      return InputDecorator(
        decoration: const InputDecoration(),
        child: Text(locations.first.name),
      );
    }

    return DropdownButtonFormField<String>(
      value: selectedId,
      decoration: const InputDecoration(hintText: 'Selecteer locatie'),
      items: [for (final l in locations) DropdownMenuItem(value: l.id, child: Text(l.name))],
      onChanged: enabled ? onChanged : null,
    );
  }
}

class _TypeGrid extends StatelessWidget {
  final String value;
  final List<String> options;
  final ValueChanged<String> onChanged;

  const _TypeGrid({required this.value, required this.options, required this.onChanged});

  IconData _iconFor(String type) => switch (type.toLowerCase()) {
    'bak' => Icons.inventory_2_outlined,
    'doos' => Icons.all_inbox_outlined,
    'kast' => Icons.kitchen_outlined,
    'krat' => Icons.grid_view,
    'opslagbox' => Icons.archive_outlined,
    'koffer' => Icons.luggage_outlined,
    'tas' => Icons.shopping_bag_outlined,
    _ => Icons.category_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final t = context.textStyles;

    return LayoutBuilder(
      builder: (context, c) {
        final crossAxisCount = c.maxWidth >= 520 ? 4 : 4;
        final childAspectRatio = c.maxWidth >= 520 ? 1.25 : 1.15;
        return GridView.count(
          crossAxisCount: crossAxisCount,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: childAspectRatio,
          children: [
            for (final o in options)
              InkWell(
                onTap: () => onChanged(o),
                borderRadius: BorderRadius.circular(AppRadius.lg),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeOut,
                  padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                  decoration: BoxDecoration(
                    color: LightModeColors.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    border: Border.all(
                      color: o == value ? cs.primary : LightModeColors.outlineVariant.withValues(alpha: 0.7),
                      width: o == value ? 2 : 1,
                    ),
                  ),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(_iconFor(o), color: o == value ? cs.primary : cs.onSurfaceVariant, size: 24),
                        const SizedBox(height: 6),
                        Text(
                          o.toLowerCase(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: t.labelSmall?.copyWith(color: cs.onSurfaceVariant, fontWeight: FontWeight.w800, height: 1.0),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _ColorRow extends StatelessWidget {
  final String? selectedKey;
  final List<_ColorOption> options;
  final ValueChanged<String?> onSelected;

  const _ColorRow({required this.selectedKey, required this.options, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (final o in options)
          InkWell(
            onTap: () => onSelected(o.key == selectedKey ? null : o.key),
            borderRadius: BorderRadius.circular(AppRadius.full),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: o.color,
                shape: BoxShape.circle,
                border: Border.all(
                  color: o.key == selectedKey ? cs.primary : LightModeColors.outlineVariant.withValues(alpha: 0.8),
                  width: o.key == selectedKey ? 3 : 1,
                ),
              ),
              child: o.color == Colors.white
                  ? Center(child: Container(width: 10, height: 10, decoration: BoxDecoration(color: cs.onSurfaceVariant, shape: BoxShape.circle)))
                  : null,
            ),
          ),
      ],
    );
  }
}

class _TagPicker extends StatelessWidget {
  final List<Tag> tags;
  final Set<String> selectedTagIds;
  final ValueChanged<String> onToggle;
  final VoidCallback? onAddTag;

  const _TagPicker({required this.tags, required this.selectedTagIds, required this.onToggle, this.onAddTag});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    if (tags.isEmpty) {
      return Row(
        children: [
          Expanded(child: Text('Nog geen tags.', style: context.textStyles.bodySmall?.copyWith(color: cs.onSurfaceVariant))),
          if (onAddTag != null)
            TextButton.icon(
              onPressed: onAddTag,
              icon: Icon(Icons.add, color: cs.primary, size: 18),
              label: Text('Tag toevoegen', style: TextStyle(color: cs.primary, fontWeight: FontWeight.w800)),
            ),
        ],
      );
    }

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (final t in tags)
          FilterChip(
            selected: selectedTagIds.contains(t.id),
            label: Text(t.name),
            onSelected: (_) => onToggle(t.id),
            selectedColor: cs.primaryContainer,
            checkmarkColor: cs.primary,
            labelStyle: TextStyle(color: cs.onSurface),
            side: BorderSide(color: LightModeColors.outlineVariant.withValues(alpha: 0.8)),
          ),
      ],
    );
  }
}

Future<String?> _createTagFromBottomSheet(BuildContext context) async {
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
            Text('Bijv. “Breekbaar”, “Keuken”, “Zolder”.', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: LightModeColors.onSurfaceVariant)),
            const SizedBox(height: 14),
            TextField(
              controller: controller,
              autofocus: true,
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
  if (name == null || name.isEmpty) return null;
  try {
    final service = context.read<TagService>();
    await service.addTag(name);
    final after = service.tags;
    for (final t in after) {
      if (t.name.toLowerCase() == name.toLowerCase()) return t.id;
    }
    return null;
  } catch (e) {
    debugPrint('Failed to create tag from container screen: $e');
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Tag toevoegen mislukt.')));
    }
    return null;
  }
}

class _ColorOption {
  final String key;
  final Color color;
  const _ColorOption(this.key, this.color);
}
