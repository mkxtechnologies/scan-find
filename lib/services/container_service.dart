import 'package:flutter/foundation.dart';
import 'package:scan__vind/models/container.dart' as model;
import 'package:scan__vind/supabase/supabase_config.dart';

class ContainerService extends ChangeNotifier {
  List<model.Container> _containers = [];
  bool _isLoading = false;
  final Map<String, int> _itemCountByContainerId = {};
  final Map<String, List<String>> _tagIdsByContainerId = {};

  List<model.Container> get containers => _containers;
  bool get isLoading => _isLoading;

  Future<void> loadContainers() async {
    final uid = SupabaseApp.uid;
    _isLoading = true;
    notifyListeners();
    try {
      if (uid == null) {
        _containers = [];
        _itemCountByContainerId.clear();
        _tagIdsByContainerId.clear();
        return;
      }

      final rows = await SupabaseService.select(
        'containers',
        filters: {'owner_user_id': uid},
        orderBy: 'created_at',
        ascending: false,
      );
      // Hide QuickStash system container in general listings.
      _containers = rows.where((r) => (r['is_quickstash'] as bool?) != true).map((e) => model.Container.fromJson(e)).toList();

      // Preload item counts and tag links for a snappy containers UI.
      final ids = _containers.map((c) => c.id).toList();
      await Future.wait([
        _loadItemCounts(ownerUserId: uid, containerIds: ids),
        _loadContainerTagIds(ownerUserId: uid, containerIds: ids),
      ]);
    } catch (e) {
      debugPrint('ContainerService loadContainers failed: $e');
      _containers = [];
      _itemCountByContainerId.clear();
      _tagIdsByContainerId.clear();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<model.Container?> addContainer({
    required String name,
    required String qrCode,
    required String locationId,
    String? type,
    String? zone,
    String? description,
    String? imageUrl,
    String? colorKey,
    String? size,
    List<String>? tagIds,
  }) async {
    final uid = SupabaseApp.requireUid();
    try {
      final inserted = await SupabaseService.insert('containers', {
        'owner_user_id': uid,
        'location_id': locationId,
        'name': name.trim(),
        'type': type,
        'color_key': colorKey,
        'size': size,
        'qr_code': qrCode.trim(),
        'zone': zone,
        'description': description,
        'image_url': imageUrl,
        'is_archived': false,
        'is_quickstash': false,
      });
      final c = model.Container.fromJson(inserted.first);

      final ids = tagIds ?? const <String>[];
      if (ids.isNotEmpty) {
        await setContainerTags(containerId: c.id, tagIds: ids);
      }

      _containers = [c, ..._containers];
      notifyListeners();
      return c;
    } catch (e) {
      debugPrint('ContainerService addContainer failed: $e');
      rethrow;
    }
  }

  Future<void> updateContainer(model.Container container, {List<String>? tagIds}) async {
    try {
      await SupabaseService.update(
        'containers',
        {
          'name': container.name,
          'type': container.category,
          'color_key': container.colorKey,
          'size': container.size,
          'qr_code': container.qrCodeId,
          'zone': container.room,
          'description': container.description,
          'image_url': container.imageUrl,
          'updated_at': DateTime.now().toIso8601String(),
        },
        filters: {'id': container.id},
      );

      if (tagIds != null) {
        await setContainerTags(containerId: container.id, tagIds: tagIds);
      }

      final idx = _containers.indexWhere((c) => c.id == container.id);
      if (idx != -1) {
        _containers[idx] = container.copyWith(updatedAt: DateTime.now());
        notifyListeners();
      }
    } catch (e) {
      debugPrint('ContainerService updateContainer failed: $e');
      rethrow;
    }
  }

  Future<void> deleteContainer(String id) async {
    try {
      await SupabaseService.delete('containers', filters: {'id': id});
      _containers = _containers.where((c) => c.id != id).toList();
      notifyListeners();
    } catch (e) {
      debugPrint('ContainerService deleteContainer failed: $e');
      rethrow;
    }
  }

  model.Container? getContainerById(String id) {
    try {
      return _containers.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }

  model.Container? getContainerByQrCode(String qrCodeId) {
    try {
      return _containers.firstWhere((c) => c.qrCodeId == qrCodeId);
    } catch (_) {
      return null;
    }
  }

  List<model.Container> getContainersByLocation(String locationId) => _containers.where((c) => c.locationId == locationId).toList();

  int getItemCount(String containerId) => _itemCountByContainerId[containerId] ?? 0;

  List<String> getTagIdsForContainer(String containerId) => _tagIdsByContainerId[containerId] ?? const [];

  Future<void> _loadItemCounts({required String ownerUserId, required List<String> containerIds}) async {
    _itemCountByContainerId
      ..clear();
    if (containerIds.isEmpty) return;

    try {
      final rows = await SupabaseService.select(
        'items',
        select: 'container_id',
        filters: {'owner_user_id': ownerUserId},
        // No order/limit needed.
      );
      for (final r in rows) {
        final cid = r['container_id'];
        if (cid is! String || cid.isEmpty) continue;
        if (!containerIds.contains(cid)) continue;
        _itemCountByContainerId[cid] = (_itemCountByContainerId[cid] ?? 0) + 1;
      }
    } catch (e) {
      debugPrint('ContainerService _loadItemCounts failed: $e');
      _itemCountByContainerId.clear();
    }
  }

  Future<void> _loadContainerTagIds({required String ownerUserId, required List<String> containerIds}) async {
    _tagIdsByContainerId
      ..clear();
    if (containerIds.isEmpty) return;
    try {
      final links = await SupabaseService.from('tag_links')
          .select('entity_id, tag_id')
          .eq('owner_user_id', ownerUserId)
          .eq('entity_type', 'container')
          .inFilter('entity_id', containerIds);
      if (links is! List) return;
      for (final row in links) {
        if (row is! Map) continue;
        final entityId = row['entity_id'];
        final tagId = row['tag_id'];
        if (entityId is! String || tagId is! String) continue;
        (_tagIdsByContainerId[entityId] ??= []).add(tagId);
      }
    } catch (e) {
      debugPrint('ContainerService _loadContainerTagIds failed: $e');
      _tagIdsByContainerId.clear();
    }
  }

  Future<List<String>> getContainerTagIds(String containerId) async {
    final uid = SupabaseApp.uid;
    if (uid == null) return [];
    final cached = _tagIdsByContainerId[containerId];
    if (cached != null) return cached;
    try {
      final rows = await SupabaseService.select(
        'tag_links',
        filters: {
          'owner_user_id': uid,
          'entity_type': 'container',
          'entity_id': containerId,
        },
        orderBy: 'created_at',
        ascending: true,
      );
      final ids = rows.map((r) => (r['tag_id'] as String?) ?? '').where((e) => e.isNotEmpty).toList();
      _tagIdsByContainerId[containerId] = ids;
      return ids;
    } catch (e) {
      debugPrint('ContainerService getContainerTagIds failed: $e');
      return [];
    }
  }

  Future<void> setContainerTags({required String containerId, required List<String> tagIds}) async {
    final uid = SupabaseApp.requireUid();
    try {
      await SupabaseService.delete(
        'tag_links',
        filters: {
          'owner_user_id': uid,
          'entity_type': 'container',
          'entity_id': containerId,
        },
      );
      if (tagIds.isEmpty) return;

      await SupabaseService.insertMultiple(
        'tag_links',
        tagIds
            .map((id) => {
                  'owner_user_id': uid,
                  'tag_id': id,
                  'entity_type': 'container',
                  'entity_id': containerId,
                })
            .toList(),
      );
    } catch (e) {
      debugPrint('ContainerService setContainerTags failed: $e');
      rethrow;
    }
  }
}
