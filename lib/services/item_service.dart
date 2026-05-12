import 'package:flutter/foundation.dart';
import 'package:scan__vind/models/item.dart';
import 'package:scan__vind/supabase/supabase_config.dart';

class ItemService extends ChangeNotifier {
  List<Item> _items = [];
  bool _isLoading = false;

  List<Item> get items => _items;
  bool get isLoading => _isLoading;

  Future<void> loadItems() async {
    final uid = SupabaseApp.uid;
    _isLoading = true;
    notifyListeners();
    try {
      if (uid == null) {
        _items = [];
        return;
      }

      final rows = await SupabaseService.select(
        'items',
        filters: {'owner_user_id': uid},
        orderBy: 'created_at',
        ascending: false,
      );
      var loaded = rows.map((e) => Item.fromJson(e)).toList();
      loaded = await _attachTags(loaded);
      _items = loaded;
    } catch (e) {
      debugPrint('ItemService loadItems failed: $e');
      _items = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<List<Item>> _attachTags(List<Item> items) async {
    if (items.isEmpty) return items;
    try {
      final ids = items.map((e) => e.id).toList();
      final links = await SupabaseService.from('tag_links').select('tag_id, entity_id').eq('entity_type', 'item').inFilter('entity_id', ids);
      if (links is! List) return items;

      final tagIds = <String>{};
      final byEntity = <String, List<String>>{};
      for (final row in links) {
        if (row is! Map) continue;
        final tagId = row['tag_id'];
        final entityId = row['entity_id'];
        if (tagId is! String || entityId is! String) continue;
        tagIds.add(tagId);
        (byEntity[entityId] ??= []).add(tagId);
      }

      if (tagIds.isEmpty) return items;
      final tagsRows = await SupabaseService.from('tags').select('id,name').inFilter('id', tagIds.toList());
      if (tagsRows is! List) return items;
      final tagNameById = <String, String>{};
      for (final r in tagsRows) {
        if (r is! Map) continue;
        final id = r['id'];
        final name = r['name'];
        if (id is String && name is String) tagNameById[id] = name;
      }

      return items
          .map((it) {
            final tids = byEntity[it.id] ?? const <String>[];
            final names = tids.map((t) => tagNameById[t]).whereType<String>().toSet().toList();
            return it.copyWith(tags: names);
          })
          .toList();
    } catch (e) {
      debugPrint('ItemService attachTags failed: $e');
      return items;
    }
  }

  Future<Item?> addItem(Item item, {List<String> tagNames = const []}) async {
    try {
      final inserted = await SupabaseService.insert('items', item.toJson());
      final created = Item.fromJson(inserted.first);
      if (tagNames.isNotEmpty) await _upsertTagLinks(entityType: 'item', entityId: created.id, tagNames: tagNames);
      _items = [created.copyWith(tags: tagNames), ..._items];
      notifyListeners();
      return created;
    } catch (e) {
      debugPrint('ItemService addItem failed: $e');
      rethrow;
    }
  }

  Future<void> updateItem(Item item, {List<String>? tagNames}) async {
    try {
      await SupabaseService.update('items', {
        'name': item.name,
        'category': item.category,
        'quantity': item.quantity,
        'image_url': item.imageUrl,
        'description': item.notes,
        'container_id': item.containerId,
        'location_id': item.locationId,
        'status': item.status,
        'is_quickstash': item.isQuickStash,
        'updated_at': DateTime.now().toIso8601String(),
      }, filters: {'id': item.id});

      if (tagNames != null) {
        await _replaceTagLinks(entityType: 'item', entityId: item.id, tagNames: tagNames);
      }

      final idx = _items.indexWhere((i) => i.id == item.id);
      if (idx != -1) {
        _items[idx] = item.copyWith(updatedAt: DateTime.now(), tags: tagNames ?? _items[idx].tags);
        notifyListeners();
      }
    } catch (e) {
      debugPrint('ItemService updateItem failed: $e');
      rethrow;
    }
  }

  Future<void> deleteItem(String id) async {
    try {
      await SupabaseService.delete('items', filters: {'id': id});
      // Best-effort cleanup tag links.
      try {
        await SupabaseService.from('tag_links').delete().eq('entity_type', 'item').eq('entity_id', id);
      } catch (_) {}
      _items = _items.where((i) => i.id != id).toList();
      notifyListeners();
    } catch (e) {
      debugPrint('ItemService deleteItem failed: $e');
      rethrow;
    }
  }

  Item? getItemById(String id) {
    try {
      return _items.firstWhere((i) => i.id == id);
    } catch (_) {
      return null;
    }
  }

  List<Item> getItemsByContainer(String containerId) => _items.where((i) => i.containerId == containerId).toList();

  List<Item> searchItems(String query) {
    final lowerQuery = query.toLowerCase();
    return _items.where((item) {
      return item.name.toLowerCase().contains(lowerQuery) ||
          (item.category?.toLowerCase().contains(lowerQuery) ?? false) ||
          item.tags.any((tag) => tag.toLowerCase().contains(lowerQuery)) ||
          (item.notes?.toLowerCase().contains(lowerQuery) ?? false);
    }).toList();
  }

  Future<void> _replaceTagLinks({required String entityType, required String entityId, required List<String> tagNames}) async {
    try {
      await SupabaseService.from('tag_links').delete().eq('entity_type', entityType).eq('entity_id', entityId);
    } catch (e) {
      debugPrint('ItemService delete existing tag_links failed: $e');
    }
    await _upsertTagLinks(entityType: entityType, entityId: entityId, tagNames: tagNames);
  }

  Future<void> _upsertTagLinks({required String entityType, required String entityId, required List<String> tagNames}) async {
    final uid = SupabaseApp.requireUid();
    final uniqueNames = tagNames.map((e) => e.trim()).where((e) => e.isNotEmpty).toSet().toList();
    if (uniqueNames.isEmpty) return;

    // Ensure tags exist.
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
