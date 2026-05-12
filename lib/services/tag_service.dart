import 'package:flutter/foundation.dart';
import 'package:scan__vind/models/tag.dart';
import 'package:scan__vind/supabase/supabase_config.dart';

class TagService extends ChangeNotifier {
  final List<Tag> _tags = [];
  bool _initialized = false;
  bool _isLoading = false;

  List<Tag> get tags => List.unmodifiable(_tags);
  bool get initialized => _initialized;
  bool get isLoading => _isLoading;

  Future<void> load() async {
    final uid = SupabaseApp.uid;
    _isLoading = true;
    notifyListeners();
    try {
      if (uid == null) {
        _tags
          ..clear();
        return;
      }
      final rows = await SupabaseService.select('tags', filters: {'owner_user_id': uid}, orderBy: 'name', ascending: true);
      final parsed = <Tag>[];
      for (final r in rows) {
        final tag = Tag.fromJson(r);
        if (tag != null) parsed.add(tag);
      }
      _tags
        ..clear()
        ..addAll(parsed);
    } catch (e) {
      debugPrint('TagService load failed: $e');
      _tags
        ..clear();
    } finally {
      _initialized = true;
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addTag(String name) async {
    final uid = SupabaseApp.requireUid();
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    if (_tags.any((t) => t.name.toLowerCase() == trimmed.toLowerCase())) return;
    try {
      final inserted = await SupabaseService.insert('tags', {'owner_user_id': uid, 'name': trimmed});
      final tag = Tag.fromJson(inserted.first);
      if (tag != null) {
        _tags.insert(0, tag);
        notifyListeners();
      }
    } catch (e) {
      debugPrint('TagService addTag failed: $e');
      rethrow;
    }
  }

  Future<void> deleteTag(String id) async {
    try {
      await SupabaseService.delete('tags', filters: {'id': id});
      _tags.removeWhere((t) => t.id == id);
      notifyListeners();
    } catch (e) {
      debugPrint('TagService deleteTag failed: $e');
      rethrow;
    }
  }

  Future<void> updateTag({required String id, required String name}) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    if (_tags.any((t) => t.id != id && t.name.toLowerCase() == trimmed.toLowerCase())) return;
    try {
      await SupabaseService.update(
        'tags',
        {'name': trimmed, 'updated_at': DateTime.now().toIso8601String()},
        filters: {'id': id},
      );
      final idx = _tags.indexWhere((t) => t.id == id);
      if (idx != -1) {
        _tags[idx] = _tags[idx].copyWith(name: trimmed, updatedAt: DateTime.now());
        // Keep UI stable: sort alphabetically.
        _tags.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
        notifyListeners();
      }
    } catch (e) {
      debugPrint('TagService updateTag failed: $e');
      rethrow;
    }
  }
}
