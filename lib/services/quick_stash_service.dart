import 'package:flutter/foundation.dart';
import 'package:scan__vind/supabase/supabase_config.dart';

/// QuickStash does not have its own table.
///
/// This service creates normal `items` rows that reference the hidden
/// `containers.is_quickstash = true` container created during onboarding.
class QuickStashService extends ChangeNotifier {
  bool _isLoading = false;

  bool get isLoading => _isLoading;

  Future<void> load() async {
    // No-op for now; QuickStash items are part of ItemService.
  }

  Future<void> add({
    required String itemDescription,
    required String locationDescription,
    List<String> itemTags = const [],
    List<String> locationTags = const [],
    String? itemImagePath,
    String? locationImagePath,
  }) async {
    final uid = SupabaseApp.requireUid();
    _isLoading = true;
    notifyListeners();
    try {
      final profile = await SupabaseService.selectSingle('users', filters: {'id': uid});
      final containerId = profile?['quickstash_container_id'] as String?;
      final locationId = profile?['default_location_id'] as String?;
      if (containerId == null || containerId.isEmpty || locationId == null || locationId.isEmpty) {
        throw Exception('QuickStash container not initialized');
      }

      final combinedTags = {...itemTags, ...locationTags}.map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
      final description = 'QuickStash locatie: ${locationDescription.trim()}';

      final inserted = await SupabaseService.insert('items', {
        'owner_user_id': uid,
        'location_id': locationId,
        'container_id': containerId,
        'name': itemDescription.trim(),
        'description': description,
        'category': 'QuickStash',
        'quantity': 1,
        'image_url': itemImagePath,
        'status': 'quickstash',
        'is_quickstash': true,
      });

      final itemId = inserted.first['id'] as String;
      if (combinedTags.isNotEmpty) {
        await _upsertTagLinks(entityType: 'item', entityId: itemId, tagNames: combinedTags);
      }
    } catch (e) {
      debugPrint('QuickStashService add failed: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _upsertTagLinks({required String entityType, required String entityId, required List<String> tagNames}) async {
    final uid = SupabaseApp.requireUid();
    final uniqueNames = tagNames.map((e) => e.trim()).where((e) => e.isNotEmpty).toSet().toList();
    if (uniqueNames.isEmpty) return;

    final existing = await SupabaseService.from('tags').select('id,name').eq('owner_user_id', uid).inFilter('name', uniqueNames);
    final existingByName = <String, String>{};
    if (existing is List) {
      for (final r in existing) {
        if (r is! Map) continue;
        final id = r['id'];
        final name = r['name'];
        if (id is String && name is String) existingByName[name] = id;
      }
    }

    final toCreate = uniqueNames.where((n) => !existingByName.containsKey(n)).toList();
    if (toCreate.isNotEmpty) {
      final inserted = await SupabaseService.insertMultiple(
        'tags',
        toCreate.map((n) => {'owner_user_id': uid, 'name': n}).toList(),
      );
      for (final r in inserted) {
        final id = r['id'];
        final name = r['name'];
        if (id is String && name is String) existingByName[name] = id;
      }
    }

    final linkRows = <Map<String, dynamic>>[];
    for (final name in uniqueNames) {
      final tagId = existingByName[name];
      if (tagId == null) continue;
      linkRows.add({'owner_user_id': uid, 'tag_id': tagId, 'entity_type': entityType, 'entity_id': entityId});
    }
    if (linkRows.isEmpty) return;
    await SupabaseService.insertMultiple('tag_links', linkRows);
  }
}
